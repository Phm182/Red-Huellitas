<?php
/**
 * Dejarle algo de la huerta a otra mascota: le aparece en su canasta la próxima vez
 * que entre. Uno por día y por casa.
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
$regalo = $_POST['regalo'] ?? '';
if (!in_array($regalo, RH_SOCIETY_REGALOS, true)) {
    json_error('Eso no se puede regalar');
}
if ($mascotaId <= 0 || $otraId <= 0 || $mascotaId === $otraId || rh_society_propia($conn, $mascotaId, $userId) === null) {
    json_error('No tenés acceso a esta mascota', 403);
}

$otra = rh_society_visitable($conn, $otraId, $userId);
if ($otra === null) {
    json_error('No se puede visitar esa casa', 403);
}

$stmt = $conn->prepare(
    'INSERT INTO SocietyVisita (MascotaId, VisitanteId, Dia, Regalo) VALUES (?, ?, CURDATE(), ?)
     ON DUPLICATE KEY UPDATE Vista = IF(Regalo IS NULL, 0, Vista), Regalo = COALESCE(Regalo, VALUES(Regalo))'
);
$stmt->bind_param('iis', $otraId, $mascotaId, $regalo);
$stmt->execute();
// 1 = fila nueva, 2 = la completó, 0 = ya le había dejado algo hoy.
$entro = $stmt->affected_rows > 0;
$stmt->close();

if (!$entro) {
    json_error('Hoy ya le dejaste un regalo. Mañana podés de nuevo.', 429);
}

json_success(['regalo' => $regalo, 'amistad' => rh_juego_amistad($conn, $mascotaId, $otraId, true)]);
