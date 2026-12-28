<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/mercadopago.php';

$userId = rh_require_auth($conn);

if (!rh_mp_marketplace_configurado()) {
    error_log('vendedor_conectar: falta MP_CLIENT_SECRET o MP_MARKETPLACE_REDIRECT_URI en mercadopago.local.php');
    json_error('Conectar Mercado Pago todavía no está disponible', 503);
}

$themeRaw = strtolower(trim((string) ($_POST['theme'] ?? $_GET['theme'] ?? 'light')));
$theme = $themeRaw === 'dark' ? 'dark' : 'light';

$forceRaw = strtolower(trim((string) ($_POST['forceLogin'] ?? $_GET['forceLogin'] ?? '')));
$forzarSelector = in_array($forceRaw, ['1', 'true', 'yes', 'si'], true);

$conn->query('DELETE FROM UsuarioMpOauthPendiente WHERE CreatedAt < (NOW() - INTERVAL 1 HOUR)');

$state = bin2hex(random_bytes(16));

$stmt = $conn->prepare('INSERT INTO UsuarioMpOauthPendiente (State, UserId, Theme) VALUES (?, ?, ?)');
if ($stmt === false) {
    $stmt = $conn->prepare('INSERT INTO UsuarioMpOauthPendiente (State, UserId) VALUES (?, ?)');
    $stmt->bind_param('si', $state, $userId);
} else {
    $stmt->bind_param('sis', $state, $userId, $theme);
}
$stmt->execute();
$stmt->close();

json_success(['authorizeUrl' => rh_mp_oauth_authorize_url($state, $forzarSelector)]);
