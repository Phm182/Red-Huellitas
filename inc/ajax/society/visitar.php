<?php
/**
 * Entrar a la casa de otra mascota: devuelve lo que se ve (living, ropa, trucos) y
 * deja anotado que pasó, para que la dueña de casa se entere.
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
if ($mascotaId <= 0 || $otraId <= 0 || $mascotaId === $otraId || rh_society_propia($conn, $mascotaId, $userId) === null) {
    json_error('No tenés acceso a esta mascota', 403);
}

$otra = rh_society_visitable($conn, $otraId, $userId);
if ($otra === null) {
    json_error('No se puede visitar esa casa', 403);
}

// Entre mascotas de la misma persona no hace falta avisar.
if ((int) $otra['UserId'] !== $userId) {
    $stmt = $conn->prepare('INSERT IGNORE INTO SocietyVisita (MascotaId, VisitanteId, Dia) VALUES (?, ?, CURDATE())');
    $stmt->bind_param('ii', $otraId, $mascotaId);
    $stmt->execute();
    $stmt->close();
}

json_success([
    'vecino' => rh_society_ficha($otra, $userId),
    'casa' => rh_society_publica($otra['Datos']),
    'amistad' => rh_juego_amistad($conn, $mascotaId, $otraId, false),
]);
