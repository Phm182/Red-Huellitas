<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/baja_cuenta.php';
require_once __DIR__ . '/../../funciones/suscripcion.php';

/*
 * Baja definitiva de la propia cuenta. Pide la contraseña; quien entra sólo con
 * Google no tiene, así que escribe la palabra ELIMINAR.
 */
$userId = rh_require_auth($conn);

$stmt = $conn->prepare('SELECT PasswordHash, Rol, SuscripcionMpId, SuscripcionMpEstado FROM Usuario WHERE UserId = ?');
$stmt->bind_param('i', $userId);
$stmt->execute();
$yo = $stmt->get_result()->fetch_assoc();
$stmt->close();

$tieneClave = (string) ($yo['PasswordHash'] ?? '') !== '';
if (($_SERVER['REQUEST_METHOD'] ?? 'GET') !== 'POST') {
    json_success([
        'pideClave' => $tieneClave,
        'pedidosAbiertos' => rh_baja_pedidos_abiertos($conn, $userId),
    ]);
}

$claveIntento = 'u' . $userId;
if (rh_intentos_superado($conn, 'baja', $claveIntento, 5, 15)) {
    json_error('Demasiados intentos. Probá de nuevo en unos minutos.', 429);
}

if ($tieneClave) {
    $password = $_POST['password'] ?? '';
    if (!is_string($password) || !rh_verify_password($password, $yo['PasswordHash'])) {
        rh_intentos_registrar($conn, 'baja', $claveIntento);
        json_error('La contraseña no es correcta', 403);
    }
} elseif (mb_strtoupper(trim((string) ($_POST['confirmacion'] ?? ''))) !== 'ELIMINAR') {
    json_error('Escribí ELIMINAR para confirmar');
}

if ($yo['Rol'] === 'admin') {
    $otros = (int) $conn->query(
        "SELECT COUNT(*) AS N FROM Usuario WHERE Rol = 'admin' AND Estado = 'A' AND UserId <> $userId"
    )->fetch_assoc()['N'];
    if ($otros === 0) {
        json_error('Sos el único administrador. Nombrá a otro antes de eliminar tu cuenta.', 409);
    }
}

$abiertos = rh_baja_pedidos_abiertos($conn, $userId);
if ($abiertos > 0) {
    json_error(
        $abiertos === 1
            ? 'Tenés un pedido en curso. Terminalo o cancelalo antes de eliminar tu cuenta.'
            : "Tenés $abiertos pedidos en curso. Terminalos o cancelalos antes de eliminar tu cuenta.",
        409
    );
}

// Primero se corta el débito automático: si eso falla no seguimos, porque
// después nadie podría darlo de baja desde la app.
if (!empty($yo['SuscripcionMpId']) && $yo['SuscripcionMpEstado'] !== 'cancelled') {
    if (!rh_suscripcion_cancelar_en_mp((string) $yo['SuscripcionMpId'])) {
        json_error('No pudimos cancelar tu suscripción en Mercado Pago. Cancelala desde Suscripción y volvé a intentar.', 502);
    }
}

rh_baja_cuenta($conn, $userId);

json_success(['eliminada' => true], 'Tu cuenta fue eliminada');
