<?php
/**
 * Dos mascotas hicieron algo juntas en una visita: suma un punto de amistad (la
 * misma que en HueGotchi, con el mismo tope por día) y devuelve el total.
 */
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/bloqueo.php';
require_once __DIR__ . '/../../funciones/society.php';

$userId = rh_require_auth($conn);

if (!rh_usuario_verificado($conn, $userId)) {
    json_error('Necesitás tu cuenta verificada para jugar', 403);
}

$mascotaId = (int) ($_POST['mascotaId'] ?? 0);
$otraId = (int) ($_POST['otraId'] ?? 0);
if (!in_array($_POST['tipo'] ?? '', RH_SOCIETY_JUNTOS, true)) {
    json_error('Esa acción no existe');
}
if ($mascotaId <= 0 || $otraId <= 0 || $mascotaId === $otraId || rh_society_propia($conn, $mascotaId, $userId) === null) {
    json_error('No tenés acceso a esta mascota', 403);
}

$otra = rh_society_visitable($conn, $otraId, $userId);
if ($otra === null) {
    json_error('No se puede visitar esa casa', 403);
}

if ((int) $otra['UserId'] !== $userId) {
    $stmt = $conn->prepare(
        'INSERT INTO SocietyVisita (MascotaId, VisitanteId, Dia, Cosas) VALUES (?, ?, CURDATE(), 1)
         ON DUPLICATE KEY UPDATE Cosas = LEAST(Cosas + 1, 200)'
    );
    $stmt->bind_param('ii', $otraId, $mascotaId);
    $stmt->execute();
    $stmt->close();
}

json_success(['amistad' => rh_juego_amistad($conn, $mascotaId, $otraId, true)]);
