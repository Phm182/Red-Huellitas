<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/mercadopago.php';
require_once __DIR__ . '/../../funciones/suscripcion.php';
require_once __DIR__ . '/../../funciones/validacion.php';

$userId = rh_require_auth($conn);

if (!rh_mp_configurado()) {
    json_error('Los pagos con Mercado Pago todavía no están disponibles', 503);
}

$planId = isset($_POST['planId']) && $_POST['planId'] !== '' ? (int) $_POST['planId'] : null;
if ($planId === null) {
    $stmt = $conn->prepare("SELECT PlanId FROM SuscripcionPlan WHERE Estado = 'A' ORDER BY PlanId ASC LIMIT 1");
    $stmt->execute();
    $row = $stmt->get_result()->fetch_assoc();
    $stmt->close();
    if (!$row) {
        json_error('No hay ningún plan de suscripción disponible', 404);
    }
    $planId = (int) $row['PlanId'];
}

$stmt = $conn->prepare("SELECT * FROM SuscripcionPlan WHERE PlanId = ? AND Estado = 'A'");
$stmt->bind_param('i', $planId);
$stmt->execute();
$plan = $stmt->get_result()->fetch_assoc();
$stmt->close();

if (!$plan) {
    json_error('Plan de suscripción no encontrado', 404);
}

$stmt = $conn->prepare('SELECT Email, SuscripcionMpId, SuscripcionMpEstado FROM Usuario WHERE UserId = ?');
$stmt->bind_param('i', $userId);
$stmt->execute();
$usuario = $stmt->get_result()->fetch_assoc();
$stmt->close();

// Con dos débitos automáticos activos se le cobraría dos veces por mes.
$anteriorId = (string) ($usuario['SuscripcionMpId'] ?? '');
if ($anteriorId !== '' && $usuario['SuscripcionMpEstado'] !== 'cancelled') {
    try {
        rh_mp_procesar_preapproval($conn, $anteriorId);
        $actual = rh_mp_api_request('GET', '/preapproval/' . rawurlencode($anteriorId));
        $estadoAnterior = (string) ($actual['data']['status'] ?? '');
    } catch (RuntimeException $e) {
        json_error('Mercado Pago no responde. Probá de nuevo en unos minutos.', 502);
    }
    if ($estadoAnterior === 'authorized') {
        json_error('Ya tenés el débito automático activo. Para cambiar de plan, cancelalo primero.', 409);
    }
    if ($estadoAnterior === 'pending') {
        rh_suscripcion_cancelar_en_mp($anteriorId);
    }
}

// El débito sólo se puede autorizar desde la cuenta de Mercado Pago con este
// email, que muchas veces no es el mismo con el que se registró en la app.
$payerEmail = is_string($_POST['payerEmail'] ?? null) ? trim($_POST['payerEmail']) : '';
if ($payerEmail === '') {
    $payerEmail = $usuario['Email'];
} elseif (!rh_validar_email($payerEmail)) {
    json_error('El email de Mercado Pago no es válido');
}

$backUrl = rh_mp_base_publica();
if ($backUrl === '') {
    error_log('mp_preapproval_crear: MP_BACK_URL no es una dirección https pública');
    json_error('Los pagos con Mercado Pago todavía no están disponibles', 503);
}
$backUrl .= 'suscripcion';
$externalReference = "rh:suscripcion:$userId:$planId";

try {
    $resultado = rh_mp_api_request('POST', '/preapproval', [
        'reason' => $plan['Nombre'],
        'external_reference' => $externalReference,
        'payer_email' => $payerEmail,
        'back_url' => $backUrl,
        'auto_recurring' => [
            'frequency' => 1,
            'frequency_type' => 'months',
            'transaction_amount' => (float) $plan['MontoMensual'],
            'currency_id' => 'ARS',
        ],
        'status' => 'pending',
    ]);
} catch (RuntimeException $e) {
    error_log('mp_preapproval_crear: ' . $e->getMessage());
    json_error('Mercado Pago no responde. Probá de nuevo en unos minutos.', 502);
}

if ($resultado['httpCode'] >= 400) {
    error_log('mp_preapproval_crear: HTTP ' . $resultado['httpCode'] . ' ' . substr((string) json_encode($resultado['data']), 0, 500));
    json_error('Mercado Pago rechazó la solicitud. Revisá que el email sea el de tu cuenta de Mercado Pago.', 502);
}

$mpId = $resultado['data']['id'] ?? null;
$mpEstado = $resultado['data']['status'] ?? null;
$metodoMp = 'mercadopago';

$stmt = $conn->prepare(
    'UPDATE Usuario SET SuscripcionMpId = ?, SuscripcionMpEstado = ?, SuscripcionMetodoActivo = ? WHERE UserId = ?'
);
$stmt->bind_param('sssi', $mpId, $mpEstado, $metodoMp, $userId);
$stmt->execute();
$stmt->close();

json_success([
    'initPoint' => $resultado['data']['init_point'] ?? $resultado['data']['sandbox_init_point'] ?? null,
    'mpEstado' => $mpEstado,
]);
