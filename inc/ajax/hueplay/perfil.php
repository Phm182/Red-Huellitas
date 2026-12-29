<?php
/**
 * Mi estado en HuePlay: nivel, puntos, récords y el podio.
 *
 * Va en `hueplay/` y no en `juego/`, que es HueGotchi: son cosas distintas.
 * HueGotchi tiene nivel POR MASCOTA (`MascotaJuego`); esto es el nivel de la
 * cuenta, que suma todos los juegos y es lo que se compara entre usuarios.
 */
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/juegos.php';
require_once __DIR__ . '/../../funciones/society.php';

$userId = rh_require_auth($conn);

$perfil = rh_juego_perfil($conn, $userId);
// El nivel de cuenta sube por objetivos: se cobra lo que ya esté cumplido (al
// estrenar el sistema, retroactivo) antes de leer la XP.
$porObjetivos = rh_obj_disponible($conn);
if ($porObjetivos) {
    rh_obj_evaluar($conn, $userId);
    $perfil = rh_juego_perfil($conn, $userId);
}
$total = (int) $perfil['PuntosTotales'];
$xp = (int) ($perfil['Xp'] ?? 0);
$orden = $porObjetivos ? 'Xp' : 'PuntosTotales';
$valorRanking = $porObjetivos ? $xp : $total;

// Por juego: record, puntos acumulados y nivel propio. El nivel por juego es
// lo que hace que probar un juego nuevo se sienta como progreso desde la
// primera partida, en vez de quedar clavado en el nivel de cuenta.
$records = [];
$porJuego = [];
$modosPorJuego = [];
foreach (array_keys(RH_JUEGOS) as $codigo) {
    $records[$codigo] = rh_juego_record($conn, $userId, $codigo);
    $porJuego[$codigo] = rh_juego_progreso_juego(rh_juego_puntos_de($conn, $userId, $codigo));
    $modosPorJuego[$codigo] = rh_juego_modo_cliente($codigo);
}
// HueSociety no suma puntos de HuePlay: su nivel es el de la casa más avanzada.
$nivelCasa = rh_society_nivel_mayor($conn, $userId);
if ($nivelCasa === null) {
    unset($porJuego['huesociety']);
} else {
    $porJuego['huesociety']['nivel'] = $nivelCasa;
}

// Top 10 global. Se lee de `UsuarioJuegoPerfil` y no de un GROUP BY sobre
// `JuegoPartida`: el total ya está sumado ahí, y el índice `idx_ranking` lo
// resuelve sin recorrer el historial entero de partidas.
$res = $conn->query(
    'SELECT p.UserId, p.PuntosTotales, p.' . $orden . ' AS Valor, p.Nivel, u.NombreCompleto, u.Username, u.AvatarPath
       FROM UsuarioJuegoPerfil p
       JOIN Usuario u ON u.UserId = p.UserId
      WHERE u.Estado = \'A\' AND p.' . $orden . ' > 0
      ORDER BY p.' . $orden . ' DESC
      LIMIT 10'
);

$ranking = [];
$posicion = 0;
while ($f = $res->fetch_assoc()) {
    $posicion++;
    $ranking[] = [
        'posicion' => $posicion,
        'userId' => (int) $f['UserId'],
        'nombreCompleto' => $f['NombreCompleto'],
        'username' => $f['Username'],
        'avatarPath' => $f['AvatarPath'],
        'puntos' => (int) $f['Valor'],
        'nivel' => (int) $f['Nivel'],
        'soyYo' => (int) $f['UserId'] === $userId,
    ];
}

// Mi puesto real, que casi nunca está en el top 10.
$stmt = $conn->prepare(
    'SELECT COUNT(*) + 1 AS Puesto FROM UsuarioJuegoPerfil WHERE ' . $orden . ' > ?'
);
$stmt->bind_param('i', $valorRanking);
$stmt->execute();
$miPuesto = (int) ($stmt->get_result()->fetch_assoc()['Puesto'] ?? 1);
$stmt->close();

// "Te toca a vos" — duelos + salas, para el globito del hub.
rh_juego_expirar_desafios($conn, $userId);
$pendientes = rh_juego_notif_turno_count($conn, $userId);

// Torneos ganados: total y desglose por juego (sólo los que tienen >= 1).
$torneosGanados = 0;
$torneosPorJuego = [];
$res = $conn->query(
    "SELECT JuegoCodigo, COUNT(*) AS N FROM Torneo
      WHERE GanadorUserId = " . (int) $userId . " AND Estado = 'terminado'
      GROUP BY JuegoCodigo"
);
if ($res) {
    while ($f = $res->fetch_assoc()) {
        $torneosPorJuego[$f['JuegoCodigo']] = (int) $f['N'];
        $torneosGanados += (int) $f['N'];
    }
}

json_success([
    'progreso' => $porObjetivos ? rh_cuenta_progreso($xp) : rh_juego_progreso($total),
    'porObjetivos' => $porObjetivos,
    'partidasJugadas' => (int) $perfil['PartidasJugadas'],
    'desafiosGanados' => (int) $perfil['DesafiosGanados'],
    'desafiosPerdidos' => (int) $perfil['DesafiosPerdidos'],
    'torneosGanados' => $torneosGanados,
    'torneosGanadosPorJuego' => (object) $torneosPorJuego,
    'records' => $records,
    'porJuego' => $porJuego,
    'modosPorJuego' => $modosPorJuego,
    'favoritos' => rh_juego_favoritos($conn, $userId),
    'ranking' => $ranking,
    'miPuesto' => $miPuesto,
    'desafiosPendientes' => $pendientes,
]);
