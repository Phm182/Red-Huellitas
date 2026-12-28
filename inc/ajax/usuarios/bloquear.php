<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/bloqueo.php';

$userId = rh_require_auth($conn);
$otroId = (int) ($_POST['userId'] ?? 0);
if ($otroId <= 0) {
    json_error('Falta userId');
}
if ($otroId === $userId) {
    json_error('No podés bloquearte a vos mismo');
}

$stmt = $conn->prepare("SELECT UserId, EsBot FROM Usuario WHERE UserId = ? AND Estado = 'A'");
$stmt->bind_param('i', $otroId);
$stmt->execute();
$otro = $stmt->get_result()->fetch_assoc();
$stmt->close();
if (!$otro || (int) $otro['EsBot'] === 1) {
    json_error('El usuario no existe', 404);
}

$conn->begin_transaction();
$stmt = $conn->prepare('INSERT IGNORE INTO UsuarioBloqueo (UserIdBloqueador, UserIdBloqueado) VALUES (?, ?)');
$stmt->bind_param('ii', $userId, $otroId);
$stmt->execute();
$stmt->close();

// Bloquear corta el vínculo en los dos sentidos. Al desbloquear no se rehace
// solo: el que quiera volver a seguir lo decide.
foreach ([
    'DELETE FROM Seguimiento WHERE (UserIdSeguidor = ? AND UserIdSeguido = ?) OR (UserIdSeguidor = ? AND UserIdSeguido = ?)',
    'DELETE FROM SolicitudSeguimiento WHERE (UserIdSolicitante = ? AND UserIdDestino = ?) OR (UserIdSolicitante = ? AND UserIdDestino = ?)',
] as $sql) {
    $stmt = $conn->prepare($sql);
    $stmt->bind_param('iiii', $userId, $otroId, $otroId, $userId);
    $stmt->execute();
    $stmt->close();
}
$conn->commit();

json_success(['bloqueado' => true], 'Cuenta bloqueada');
