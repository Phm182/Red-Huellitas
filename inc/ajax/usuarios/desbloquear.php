<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';

$userId = rh_require_auth($conn);
$otroId = (int) ($_POST['userId'] ?? 0);
if ($otroId <= 0) {
    json_error('Falta userId');
}

$stmt = $conn->prepare('DELETE FROM UsuarioBloqueo WHERE UserIdBloqueador = ? AND UserIdBloqueado = ?');
$stmt->bind_param('ii', $userId, $otroId);
$stmt->execute();
$stmt->close();

json_success(['bloqueado' => false], 'Cuenta desbloqueada');
