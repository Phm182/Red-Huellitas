<?php
/**
 * Autenticación por token bearer (tabla UsuarioSesion) para Red Huellitas.
 * Requiere que bd.php ($conn) y respuesta.php (json_error) ya estén incluidos.
 */

const RH_SESION_DURACION_DIAS = 30;

/**
 * Límite de intentos (tabla IntentoAcceso, migración 076).
 *
 * `rh_intentos_superado()` dice si (tipo, clave) ya juntó `$max` intentos en
 * los últimos `$minutos`; `rh_intentos_registrar()` anota uno más.
 *
 * Las tres funciones fallan ABIERTO: si la tabla todavía no existe (migración
 * sin correr) o la consulta falla, se comportan como si no hubiera límite y
 * dejan constancia en el log. Un problema con el contador nunca tiene que
 * dejar a la gente sin poder entrar.
 *
 * El tiempo se calcula del lado de MySQL (regla del proyecto: PHP y MySQL
 * pueden estar en zonas horarias distintas).
 */
function rh_intentos_superado(mysqli $conn, string $tipo, string $clave, int $max, int $minutos): bool
{
    try {
        $stmt = $conn->prepare(
            'SELECT COUNT(*) AS N FROM IntentoAcceso
              WHERE Tipo = ? AND Clave = ? AND CreatedAt > (NOW() - INTERVAL ? MINUTE)'
        );
        $stmt->bind_param('ssi', $tipo, $clave, $minutos);
        $stmt->execute();
        $n = (int) ($stmt->get_result()->fetch_assoc()['N'] ?? 0);
        $stmt->close();
        return $n >= $max;
    } catch (Throwable $e) {
        error_log('rh_intentos_superado: sin límite de intentos (¿falta correr sql/076?): ' . $e->getMessage());
        return false;
    }
}

function rh_intentos_registrar(mysqli $conn, string $tipo, string $clave): void
{
    try {
        $stmt = $conn->prepare('INSERT INTO IntentoAcceso (Tipo, Clave) VALUES (?, ?)');
        $stmt->bind_param('ss', $tipo, $clave);
        $stmt->execute();
        $stmt->close();
        // Limpieza oportunista: 1 de cada 50 registros barre lo de más de un día.
        if (random_int(1, 50) === 1) {
            $conn->query('DELETE FROM IntentoAcceso WHERE CreatedAt < (NOW() - INTERVAL 1 DAY)');
        }
    } catch (Throwable $e) {
        error_log('rh_intentos_registrar: ' . $e->getMessage());
    }
}

function rh_intentos_limpiar(mysqli $conn, string $tipo, string $clave): void
{
    try {
        $stmt = $conn->prepare('DELETE FROM IntentoAcceso WHERE Tipo = ? AND Clave = ?');
        $stmt->bind_param('ss', $tipo, $clave);
        $stmt->execute();
        $stmt->close();
    } catch (Throwable $e) {
        error_log('rh_intentos_limpiar: ' . $e->getMessage());
    }
}

/** Clave de límite para un email: minúsculas y recortado a lo que entra en la columna. */
function rh_intentos_clave_email(string $email): string
{
    return mb_substr(mb_strtolower(trim($email)), 0, 190);
}

function rh_hash_password(string $password): string
{
    return password_hash($password, PASSWORD_DEFAULT);
}

function rh_verify_password(string $password, ?string $hash): bool
{
    if ($hash === null || $hash === '') {
        return false;
    }
    return password_verify($password, $hash);
}

/**
 * Lo que se guarda en la base en lugar del token: si alguien llegara a leer la
 * tabla (un backup, una inyección), no puede usar esos valores para entrar.
 *
 * Entra en la misma columna de 64: una 'h' + 63 hexadecimales del sha256. La
 * 'h' no es hexadecimal, así que un valor guardado nunca se confunde con un
 * token de los viejos, que estaban en claro.
 */
function rh_token_guardado(string $token): string
{
    return 'h' . substr(hash('sha256', $token), 0, 63);
}

/**
 * Crea una sesión nueva para el usuario y devuelve el token en texto plano.
 */
function rh_crear_sesion(mysqli $conn, int $userId, ?string $dispositivo = null): string
{
    $token = bin2hex(random_bytes(32));
    $expira = date('Y-m-d H:i:s', strtotime('+' . RH_SESION_DURACION_DIAS . ' days'));

    $stmt = $conn->prepare(
        'INSERT INTO UsuarioSesion (UserId, Token, Dispositivo, ExpiraEn) VALUES (?, ?, ?, ?)'
    );
    $guardado = rh_token_guardado($token);
    $stmt->bind_param('isss', $userId, $guardado, $dispositivo, $expira);
    $stmt->execute();
    $stmt->close();

    return $token;
}

function rh_obtener_bearer_token(): ?string
{
    $header = $_SERVER['HTTP_AUTHORIZATION'] ?? null;

    if (!$header && function_exists('getallheaders')) {
        foreach (getallheaders() as $name => $value) {
            if (strcasecmp($name, 'Authorization') === 0) {
                $header = $value;
                break;
            }
        }
    }

    if (!$header || stripos($header, 'Bearer ') !== 0) {
        return null;
    }

    return trim(substr($header, 7));
}

/**
 * Valida el token bearer de la request actual.
 * Si es válido, devuelve el UserId asociado; si no, corta la ejecución con 401.
 */
function rh_require_auth(mysqli $conn): int
{
    $token = rh_obtener_bearer_token();
    if (!$token) {
        json_error('No autenticado', 401);
    }

    $buscar = static function (string $guardado) use ($conn): ?array {
        $stmt = $conn->prepare(
            'SELECT UserId FROM UsuarioSesion
             WHERE Token = ? AND RevocadoEn IS NULL AND ExpiraEn > NOW()'
        );
        $stmt->bind_param('s', $guardado);
        $stmt->execute();
        $fila = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        return $fila ?: null;
    };

    $hash = rh_token_guardado($token);
    $row = $buscar($hash);

    // Sesiones abiertas antes de este cambio: están guardadas en claro. Se
    // aceptan una vez y se convierten en el momento, así nadie pierde la sesión.
    // El formato se exige para que un hash leído de la base no sirva de token.
    if (!$row && preg_match('/^[0-9a-f]{64}$/', $token)) {
        $row = $buscar($token);
        if ($row) {
            $stmt = $conn->prepare('UPDATE UsuarioSesion SET Token = ? WHERE Token = ?');
            $stmt->bind_param('ss', $hash, $token);
            $stmt->execute();
            $stmt->close();
        }
    }

    if (!$row) {
        json_error('Sesión inválida o expirada', 401);
    }

    return (int) $row['UserId'];
}

/**
 * Igual que rh_require_auth, pero además exige que el usuario sea admin.
 * Corta con 401 si no hay sesión, o con 403 si la hay pero no es admin.
 *
 * Todo el panel de moderación pasa por acá: las bandejas exponen DNI y
 * selfies de terceros, así que el chequeo no puede quedar sólo en el
 * frontend ni repetirse a mano en cada endpoint.
 */
function rh_require_admin(mysqli $conn): int
{
    $userId = rh_require_auth($conn);

    $stmt = $conn->prepare('SELECT Rol FROM Usuario WHERE UserId = ?');
    $stmt->bind_param('i', $userId);
    $stmt->execute();
    $row = $stmt->get_result()->fetch_assoc();
    $stmt->close();

    if (!$row || $row['Rol'] !== 'admin') {
        json_error('No tenés permiso para esta acción', 403);
    }

    return $userId;
}

function rh_revocar_sesion_actual(mysqli $conn): void
{
    $token = rh_obtener_bearer_token();
    if (!$token) {
        return;
    }
    $guardado = rh_token_guardado($token);
    $stmt = $conn->prepare('UPDATE UsuarioSesion SET RevocadoEn = NOW() WHERE Token = ?');
    $stmt->bind_param('s', $guardado);
    $stmt->execute();
    $stmt->close();
}

/**
 * true si el usuario tiene su verificación de cuenta (DNI+selfie) aprobada.
 * Usado para gatear funciones que requieren cuenta verificada (ej. Mis Mascotas).
 */
function rh_usuario_verificado(mysqli $conn, int $userId): bool
{
    $stmt = $conn->prepare('SELECT EstadoRevision FROM UsuarioVerificacion WHERE UserId = ?');
    $stmt->bind_param('i', $userId);
    $stmt->execute();
    $row = $stmt->get_result()->fetch_assoc();
    $stmt->close();

    return $row !== null && $row['EstadoRevision'] === 'aprobado';
}

/**
 * Resumen público mínimo de un usuario (para listas: búsqueda, seguidores,
 * seguidos). No incluye email/whatsapp/zona — solo lo necesario para
 * mostrar una fila clickeable en una lista.
 */
function rh_usuario_resumen(array $u): array
{
    require_once __DIR__ . '/uploads.php';
    return [
        'userId' => (int) $u['UserId'],
        'username' => $u['Username'],
        'nombreCompleto' => $u['NombreCompleto'],
        'avatarPath' => $u['AvatarPath'],
        'avatarBust' => rh_avatar_bust($u['AvatarPath'] ?? null),
        'planCodigo' => null,
    ];
}

/**
 * Serializa un row de Usuario (array asociativo de la DB) al shape público
 * que se devuelve al cliente (nunca expone PasswordHash/GoogleSub).
 * Recibe $conn para resolver el Codigo de TipoUsuarioCatalogo a partir de
 * Usuario.TipoUsuarioId (misma idea que rh_post_publico($conn, $row, ...)).
 */
function rh_usuario_publico(mysqli $conn, array $u): array
{
    require_once __DIR__ . '/uploads.php';
    require_once __DIR__ . '/suscripcion.php';
    $tipoUsuarioCodigo = null;
    if (!empty($u['TipoUsuarioId'])) {
        $stmt = $conn->prepare('SELECT Codigo FROM TipoUsuarioCatalogo WHERE TipoUsuarioId = ?');
        $stmt->bind_param('i', $u['TipoUsuarioId']);
        $stmt->execute();
        $tipo = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        $tipoUsuarioCodigo = $tipo['Codigo'] ?? null;
    }

    return [
        'userId' => (int) $u['UserId'],
        'email' => $u['Email'],
        'nombreCompleto' => $u['NombreCompleto'],
        'username' => $u['Username'],
        'zonaLat' => $u['ZonaLat'] !== null ? (float) $u['ZonaLat'] : null,
        'zonaLng' => $u['ZonaLng'] !== null ? (float) $u['ZonaLng'] : null,
        'zonaDescripcion' => $u['ZonaDescripcion'],
        'whatsappNumero' => $u['WhatsappNumero'],
        'whatsappVisibilidad' => $u['WhatsappVisibilidad'],
        'avatarPath' => $u['AvatarPath'],
        'avatarBust' => rh_avatar_bust($u['AvatarPath'] ?? null),
        'huesoccerSkinFicha' => $u['HueSoccerSkinFicha'] ?? 'clasica',
        'huesoccerSkinPelota' => $u['HueSoccerSkinPelota'] ?? 'clasica',
        'huesoccerColorFicha' => $u['HueSoccerColorFicha'] ?? 'rojo',
        'onboardingCompleto' => $u['OnboardingCompleto'] === 'Y',
        'fechaNacimiento' => $u['FechaNacimiento'] ?? null,
        // La app usa esto para mostrar la pantalla bloqueante del backfill.
        // Sin fecha la cuenta se trata como menor y no puede chatear, así que
        // conviene que lo sepa antes de chocar contra el 403.
        'requiereFechaNacimiento' => ($u['FechaNacimiento'] ?? null) === null,
        'edad' => isset($u['FechaNacimiento']) && $u['FechaNacimiento'] !== null
            ? (int) (new DateTimeImmutable($u['FechaNacimiento']))->diff(new DateTimeImmutable('today'))->y
            : null,
        'aceptoClausulaAntiCriaderos' => (bool) $u['AceptoClausulaAntiCriaderos'],
        'rol' => $u['Rol'],
        'tipoUsuarioCodigo' => $tipoUsuarioCodigo,
        'notificarProximidad' => (bool) ($u['NotificarProximidad'] ?? 1),
        'perfilPrivado' => (bool) ($u['PerfilPrivado'] ?? 0),
        'verJugadaRivalEnVivo' => (bool) ($u['VerJugadaRivalEnVivo'] ?? 0),
        'mensajePersonal' => $u['MensajePersonal'] ?? null,
        'planCodigo' => rh_usuario_plan_codigo_activo($conn, (int) $u['UserId']),
    ];
}
