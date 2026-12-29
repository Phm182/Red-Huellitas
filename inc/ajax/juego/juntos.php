<?php
/**
 * Dos mascotas hicieron algo juntas en HueGotchi: suma un punto de amistad y
 * devuelve el total. Con tipo=llegar sólo consulta.
 *
 * La otra puede ser propia o de alguien que seguís (las mismas que devuelve
 * amigos.php). No cambia nada más de la mascota ajena.
 */
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/bloqueo.php';
require_once __DIR__ . '/../../funciones/mascotas.php';
require_once __DIR__ . '/../../funciones/juego.php';

$userId = rh_require_auth($conn);

if (!rh_usuario_verificado($conn, $userId)) {
    json_error('Necesitás tu cuenta verificada para jugar', 403);
}

$mascotaId = (int) ($_POST['mascotaId'] ?? 0);
$otraId = (int) ($_POST['otraId'] ?? 0);
$tipo = (string) ($_POST['tipo'] ?? '');

if ($mascotaId <= 0 || $otraId <= 0 || $mascotaId === $otraId) {
    json_error('Faltan las mascotas');
}
if ($tipo !== 'llegar' && !in_array($tipo, RH_JUEGO_JUNTOS, true)) {
    json_error('Esa acción no existe');
}

$stmt = $conn->prepare(
    "SELECT Mascota.MascotaId, Mascota.UserId,
            EXISTS (SELECT 1 FROM Seguimiento
                    WHERE Seguimiento.UserIdSeguidor = ? AND Seguimiento.UserIdSeguido = Mascota.UserId) AS Sigue
     FROM Mascota
     JOIN Usuario ON Usuario.UserId = Mascota.UserId AND Usuario.Estado = 'A'
     WHERE Mascota.MascotaId IN (?, ?) AND Mascota.Estado = 'A'"
);
$stmt->bind_param('iii', $userId, $mascotaId, $otraId);
$stmt->execute();
$filas = array_column($stmt->get_result()->fetch_all(MYSQLI_ASSOC), null, 'MascotaId');
$stmt->close();

if ((int) ($filas[$mascotaId]['UserId'] ?? 0) !== $userId) {
    json_error('No tenés acceso a esta mascota', 403);
}

$otra = $filas[$otraId] ?? null;
if ($otra === null || ((int) $otra['UserId'] !== $userId && !(int) $otra['Sigue'])) {
    json_error('Esa mascota no puede venir de visita', 403);
}
rh_require_sin_bloqueo($conn, $userId, (int) $otra['UserId']);

json_success(['puntos' => rh_juego_amistad($conn, $mascotaId, $otraId, $tipo !== 'llegar')]);
