<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/uploads.php';
require_once __DIR__ . '/../../funciones/privacidad.php';
require_once __DIR__ . '/../../funciones/suscripcion.php';

$viewerUserId = rh_require_auth($conn);

$username = trim($_GET['username'] ?? '');
$targetUserId = (int) ($_GET['userId'] ?? 0);

if ($username !== '') {
    $stmt = $conn->prepare("SELECT * FROM Usuario WHERE Username = ? AND Estado = 'A'");
    $stmt->bind_param('s', $username);
} elseif ($targetUserId > 0) {
    $stmt = $conn->prepare("SELECT * FROM Usuario WHERE UserId = ? AND Estado = 'A'");
    $stmt->bind_param('i', $targetUserId);
} else {
    json_error('Falta username o userId');
}

$stmt->execute();
$usuario = $stmt->get_result()->fetch_assoc();
$stmt->close();

if (!$usuario) {
    json_error('Usuario no encontrado', 404);
}

$targetUserId = (int) $usuario['UserId'];
$esUnoMismo = $targetUserId === $viewerUserId;

// Si el otro lo bloqueó, su perfil directamente no existe. Si lo bloqueó uno
// mismo sí se abre, pero sin contenido: hace falta para poder desbloquear.
$loBloquee = rh_lo_bloquee($conn, $viewerUserId, $targetUserId);
if (!$loBloquee && rh_hay_bloqueo($conn, $viewerUserId, $targetUserId)
    && !rh_puede_ver_perfil($conn, $viewerUserId, $targetUserId)) {
    json_error('Usuario no encontrado', 404);
}

$stmt = $conn->prepare('SELECT COUNT(*) AS total FROM Seguimiento WHERE UserIdSeguido = ?');
$stmt->bind_param('i', $targetUserId);
$stmt->execute();
$totalSeguidores = (int) $stmt->get_result()->fetch_assoc()['total'];
$stmt->close();

$stmt = $conn->prepare('SELECT COUNT(*) AS total FROM Seguimiento WHERE UserIdSeguidor = ?');
$stmt->bind_param('i', $targetUserId);
$stmt->execute();
$totalSeguidos = (int) $stmt->get_result()->fetch_assoc()['total'];
$stmt->close();

$siguiendoYo = false;
if (!$esUnoMismo) {
    $stmt = $conn->prepare('SELECT SeguimientoId FROM Seguimiento WHERE UserIdSeguidor = ? AND UserIdSeguido = ?');
    $stmt->bind_param('ii', $viewerUserId, $targetUserId);
    $stmt->execute();
    $siguiendoYo = (bool) $stmt->get_result()->fetch_assoc();
    $stmt->close();
}

// La ficha de una cuenta privada se ve igual (nombre, avatar, contadores): si
// no, no habría forma de encontrar a alguien para pedirle seguirlo. Lo que se
// corta es el contenido, y de eso se encargan los endpoints de listado.
$puedeVer = rh_puede_ver_perfil($conn, $viewerUserId, $targetUserId);
$estadoSeguimiento = rh_estado_seguimiento($conn, $viewerUserId, $targetUserId);

// El WhatsApp sí es dato de contacto: en una cuenta privada no se filtra ni
// aunque esté marcado como público.
$whatsappVisible = $esUnoMismo || ($puedeVer && $usuario['WhatsappVisibilidad'] === 'publica');

json_success([
    'userId' => $targetUserId,
    'username' => $usuario['Username'],
    'nombreCompleto' => $usuario['NombreCompleto'],
    'zonaDescripcion' => $usuario['ZonaDescripcion'],
    'avatarPath' => $usuario['AvatarPath'],
    'avatarBust' => rh_avatar_bust($usuario['AvatarPath'] ?? null),
    'whatsappNumero' => $whatsappVisible ? $usuario['WhatsappNumero'] : null,
    'whatsappVisibilidad' => $usuario['WhatsappVisibilidad'],
    'totalSeguidores' => $totalSeguidores,
    'totalSeguidos' => $totalSeguidos,
    'siguiendoYo' => $siguiendoYo,
    'esUnoMismo' => $esUnoMismo,
    'perfilPrivado' => (bool) ($usuario['PerfilPrivado'] ?? 0),
    'puedeVerContenido' => $puedeVer && !$loBloquee,
    'bloqueado' => $loBloquee,
    'estadoSeguimiento' => $estadoSeguimiento,
    'mensajePersonal' => $usuario['MensajePersonal'] ?? null,
    'planCodigo' => rh_usuario_plan_codigo_activo($conn, $targetUserId),
]);
