<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/mascotas.php';
require_once __DIR__ . '/../../funciones/privacidad.php';

$viewerUserId = rh_require_auth($conn);

$mascotaId = (int) ($_GET['mascotaId'] ?? 0);
if ($mascotaId <= 0) {
    json_error('Falta mascotaId');
}

$stmt = $conn->prepare('SELECT * FROM Mascota WHERE MascotaId = ?');
$stmt->bind_param('i', $mascotaId);
$stmt->execute();
$mascota = $stmt->get_result()->fetch_assoc();
$stmt->close();

if (!$mascota) {
    json_error('Mascota no encontrada', 404);
}
if ($mascota['Estado'] !== 'A' && (int) $mascota['UserId'] !== $viewerUserId) {
    json_error('Mascota no encontrada', 404);
}
// Cuenta privada: la ficha de la mascota es contenido del perfil, igual que el
// listado (mascotas/listar_usuario.php ya lo chequea). Sin esto la ficha se
// podía abrir por id aunque el dueño tuviera el perfil privado.
if (!rh_puede_ver_perfil($conn, $viewerUserId, (int) $mascota['UserId'])) {
    json_error('Mascota no encontrada', 404);
}

json_success(['mascota' => rh_mascota_publica($conn, $mascota, $viewerUserId)]);
