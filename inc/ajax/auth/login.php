<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/validacion.php';
require_once __DIR__ . '/../../funciones/auth.php';

$email = trim($_POST['email'] ?? '');
$password = (string) ($_POST['password'] ?? '');

if (!rh_validar_email($email) || $password === '') {
    json_error('Email o contraseña inválidos', 401);
}

// Tope de intentos por cuenta: 10 contraseñas incorrectas en 15 minutos.
$claveIntentos = rh_intentos_clave_email($email);
if (rh_intentos_superado($conn, 'login', $claveIntentos, 10, 15)) {
    json_error('Demasiados intentos fallidos. Esperá unos minutos y probá de nuevo, o restablecé tu contraseña.', 429);
}

$stmt = $conn->prepare('SELECT * FROM Usuario WHERE Email = ? AND Estado = \'A\'');
$stmt->bind_param('s', $email);
$stmt->execute();
$usuario = $stmt->get_result()->fetch_assoc();
$stmt->close();

if (!$usuario || !rh_verify_password($password, $usuario['PasswordHash'])) {
    rh_intentos_registrar($conn, 'login', $claveIntentos);
    json_error('Email o contraseña inválidos', 401);
}
rh_intentos_limpiar($conn, 'login', $claveIntentos);

$token = rh_crear_sesion($conn, (int) $usuario['UserId']);

json_success([
    'token' => $token,
    'user' => rh_usuario_publico($conn, $usuario),
], 'Login exitoso');
