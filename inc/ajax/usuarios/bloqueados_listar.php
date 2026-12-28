<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/uploads.php';

$userId = rh_require_auth($conn);

$stmt = $conn->prepare(
    "SELECT u.UserId, u.Username, u.NombreCompleto, u.AvatarPath, b.CreatedAt
       FROM UsuarioBloqueo b JOIN Usuario u ON u.UserId = b.UserIdBloqueado
      WHERE b.UserIdBloqueador = ? AND u.Estado = 'A'
      ORDER BY b.CreatedAt DESC LIMIT 200"
);
$stmt->bind_param('i', $userId);
$stmt->execute();
$res = $stmt->get_result();
$usuarios = [];
while ($f = $res->fetch_assoc()) {
    $usuarios[] = [
        'userId' => (int) $f['UserId'],
        'username' => $f['Username'],
        'nombreCompleto' => $f['NombreCompleto'],
        'avatarPath' => $f['AvatarPath'],
        'avatarBust' => rh_avatar_bust($f['AvatarPath'] ?? null),
        'bloqueadoEn' => $f['CreatedAt'],
    ];
}
$stmt->close();

json_success(['usuarios' => $usuarios]);
