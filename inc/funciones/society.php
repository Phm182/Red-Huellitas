<?php
/**
 * HueSociety: la casa de cada mascota y las visitas entre casas.
 *
 * El juego corre en huesociety/ (código en app-movil/huesociety) y guarda la
 * partida entera como un JSON: muebles, ropa, huesitos, nivel, huerta. Acá no
 * se conocen sus reglas, solo se cuida que lo guardado sea sano, porque una
 * parte (el living, la ropa) la ven también las otras personas.
 *
 * Los huesitos no valen plata ni se cambian por nada fuera del juego.
 */
require_once __DIR__ . '/juego.php';

/** Una casa muy llena ocupa unos 15 KB. */
const RH_SOCIETY_MAX_BYTES = 60000;

/** Lo que pueden hacer dos mascotas en una visita (ver app-movil/huesociety/juego/duos.js). */
const RH_SOCIETY_JUNTOS = [
    'oler', 'perseguir', 'soga', 'pelota', 'mimos', 'choque', 'bailar', 'comer', 'siesta',
    'cantar', 'rana', 'ronda', 'almohadas', 'secreto', 'foto', 'truco',
];

/** Lo que se cosecha y se puede regalar (HUERTA en catalogo_m.js). */
const RH_SOCIETY_REGALOS = ['zanahoria', 'frutilla', 'tomate', 'girasol', 'zapallo'];

/** Atajo para juntar huesitos y probar todo: solo fuera del sitio definitivo. */
function rh_society_modo_prueba(): bool
{
    $host = strtolower(explode(':', (string) ($_SERVER['HTTP_HOST'] ?? ''))[0]);

    return in_array($host, ['localhost', '127.0.0.1', 'redhuellitas.bitflow.com.ar'], true);
}

/** Nivel que corresponde a una cantidad de experiencia (misma cuenta que nivelDe() en datos.js). */
function rh_society_nivel(int $xp): int
{
    $nivel = 1;
    while ($nivel < 999 && $xp >= 50 + 35 * ($nivel - 1)) {
        $xp -= 50 + 35 * ($nivel - 1);
        $nivel++;
    }

    return $nivel;
}

/** Nivel de la casa más avanzada entre las mascotas de una persona. Null si ninguna se mudó. */
function rh_society_nivel_mayor(mysqli $conn, int $userId): ?int
{
    try {
        $stmt = $conn->prepare(
            "SELECT MAX(SocietyCasa.Nivel) AS Nivel FROM SocietyCasa
               JOIN Mascota ON Mascota.MascotaId = SocietyCasa.MascotaId
              WHERE Mascota.UserId = ? AND Mascota.Estado = 'A'"
        );
        $stmt->bind_param('i', $userId);
        $stmt->execute();
        $fila = $stmt->get_result()->fetch_assoc();
        $stmt->close();
    } catch (mysqli_sql_exception $e) {
        // Sin la migración 081 HuePlay tiene que abrir igual.
        return null;
    }

    return $fila['Nivel'] === null ? null : (int) $fila['Nivel'];
}

/**
 * Lee la partida que manda el juego y deja solo números, sí/no y textos sin
 * símbolos. Devuelve null si no es una partida.
 *
 * Se decodifica a objetos y no a arrays: un {} vacío tiene que volver como {}.
 */
function rh_society_limpiar(string $json): ?stdClass
{
    if ($json === '' || strlen($json) > RH_SOCIETY_MAX_BYTES) {
        return null;
    }
    $datos = json_decode($json, false, 16);
    if (!$datos instanceof stdClass || ($datos->v ?? null) !== 1 || !(($datos->casa ?? null) instanceof stdClass)) {
        return null;
    }
    // El nombre y la apariencia salen siempre de la ficha de la mascota.
    unset($datos->yo);

    $quedan = 8000;
    $datos = rh_society_limpiar_valor($datos, $quedan, 0);
    $datos->huesos = rh_society_entero($datos->huesos ?? 0, 2000000000);
    $datos->xp = rh_society_entero($datos->xp ?? 0, 50000000);

    return $datos;
}

function rh_society_entero($valor, int $tope): int
{
    return is_int($valor) || is_float($valor) ? (int) max(0, min($tope, $valor)) : 0;
}

/** @internal Recorre la partida. $quedan corta un JSON armado para ser enorme. */
function rh_society_limpiar_valor($valor, int &$quedan, int $nivel)
{
    if (--$quedan < 0 || $nivel > 9) {
        return null;
    }
    if (is_bool($valor) || $valor === null) {
        return $valor;
    }
    if (is_int($valor) || is_float($valor)) {
        return is_finite((float) $valor) && abs($valor) < 1e14 ? $valor : 0;
    }
    if (is_string($valor)) {
        return mb_substr((string) preg_replace('/[^\p{L}\p{N} _:.,+\-]/u', '', $valor), 0, 60);
    }
    if (is_array($valor)) {
        $lista = [];
        foreach ($valor as $x) {
            $lista[] = rh_society_limpiar_valor($x, $quedan, $nivel + 1);
        }

        return $lista;
    }

    $limpio = new stdClass();
    foreach (get_object_vars($valor) as $clave => $x) {
        if (preg_match('/^[A-Za-z0-9_]{1,24}$/', (string) $clave)) {
            $limpio->{$clave} = rh_society_limpiar_valor($x, $quedan, $nivel + 1);
        }
    }

    return $limpio;
}

/** Lo único de una casa que ven las otras personas: el living, la ropa y los trucos que sabe. */
function rh_society_publica(?string $json): ?array
{
    $datos = $json === null ? null : json_decode($json);
    if (!$datos instanceof stdClass) {
        return null;
    }
    $living = $datos->casa->living ?? null;
    $sabe = $datos->sabe ?? null;

    return [
        'piso' => is_string($living->piso ?? null) ? $living->piso : null,
        'pared' => is_string($living->pared ?? null) ? $living->pared : null,
        'items' => is_array($living->items ?? null) ? array_slice($living->items, 0, 90) : [],
        'tam' => rh_society_entero($datos->tam->living ?? 0, 3),
        'ropa' => ($datos->ropa ?? null) instanceof stdClass ? $datos->ropa : new stdClass(),
        'trucos' => $sabe instanceof stdClass ? array_slice(array_keys(array_filter(get_object_vars($sabe))), 0, 20) : [],
    ];
}

/** Una mascota propia y activa, con su apariencia. Null si no es de esa persona. */
function rh_society_propia(mysqli $conn, int $mascotaId, int $userId): ?array
{
    $stmt = $conn->prepare(rh_society_sql_mascota(true) . " WHERE Mascota.MascotaId = ? AND Mascota.UserId = ? AND Mascota.Estado = 'A'");
    $stmt->bind_param('ii', $mascotaId, $userId);
    $stmt->execute();
    $fila = $stmt->get_result()->fetch_assoc();
    $stmt->close();

    return $fila ?: null;
}

/**
 * Una mascota a la que se puede ir de visita: otra propia, o la de alguien que
 * seguís (seguir ya da permiso para ver sus mascotas). Corta con 403 si hay un
 * bloqueo en cualquiera de los dos sentidos.
 */
function rh_society_visitable(mysqli $conn, int $mascotaId, int $userId): ?array
{
    $stmt = $conn->prepare(
        rh_society_sql_mascota(true) . "
         WHERE Mascota.MascotaId = ? AND Mascota.Estado = 'A' AND Usuario.Estado = 'A'
           AND (Mascota.UserId = ? OR EXISTS (
                SELECT 1 FROM Seguimiento
                 WHERE Seguimiento.UserIdSeguidor = ? AND Seguimiento.UserIdSeguido = Mascota.UserId))"
    );
    $stmt->bind_param('iii', $mascotaId, $userId, $userId);
    $stmt->execute();
    $fila = $stmt->get_result()->fetch_assoc();
    $stmt->close();

    if (!$fila) {
        return null;
    }
    if ((int) $fila['UserId'] !== $userId) {
        rh_require_sin_bloqueo($conn, $userId, (int) $fila['UserId']);
    }

    return $fila;
}

/** @param bool $conCasa la partida entera pesa: para una lista de mascotas no hace falta */
function rh_society_sql_mascota(bool $conCasa = false): string
{
    return 'SELECT Mascota.MascotaId, Mascota.UserId, Mascota.Nombre, Mascota.Especie, Mascota.EdadAnios, Mascota.EdadMeses,
                   COALESCE(RazaCatalogo.Nombre, Mascota.RazaTexto) AS RazaNombre,
                   MascotaJuego.Apariencia, Usuario.Username, Usuario.NombreCompleto,
                   SocietyCasa.Nivel, SocietyCasa.Huesos, SocietyCasa.Version' . ($conCasa ? ', SocietyCasa.Datos' : '') . '
              FROM Mascota
              JOIN Usuario ON Usuario.UserId = Mascota.UserId
              LEFT JOIN MascotaJuego ON MascotaJuego.MascotaId = Mascota.MascotaId
              LEFT JOIN RazaCatalogo ON RazaCatalogo.RazaId = Mascota.RazaId
              LEFT JOIN SocietyCasa ON SocietyCasa.MascotaId = Mascota.MascotaId';
}

/** Ficha corta para el cliente. */
function rh_society_ficha(array $fila, int $userId): array
{
    $propia = (int) $fila['UserId'] === $userId;

    return [
        'mascotaId' => (int) $fila['MascotaId'],
        'nombre' => $fila['Nombre'],
        'especie' => $fila['Especie'],
        'raza' => $fila['RazaNombre'],
        'cachorro' => rh_juego_es_cachorro($fila),
        'apariencia' => rh_juego_apariencia_guardada($fila['Apariencia']),
        'propia' => $propia,
        'duenio' => $propia ? null : ($fila['Username'] !== null ? '@' . $fila['Username'] : $fila['NombreCompleto']),
        'nivel' => $fila['Nivel'] === null ? null : (int) $fila['Nivel'],
    ];
}
