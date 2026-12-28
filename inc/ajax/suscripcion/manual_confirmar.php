<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/suscripcion.php';
require_once __DIR__ . '/../../funciones/notificaciones.php';

$userId = rh_require_admin($conn);

$solicitudId = (int) ($_POST['solicitudId'] ?? 0);
if ($solicitudId <= 0) {
    json_error('Falta solicitudId');
}

$stmt = $conn->prepare('SELECT * FROM SuscripcionSolicitudManual WHERE SolicitudId = ?');
$stmt->bind_param('i', $solicitudId);
$stmt->execute();
$solicitud = $stmt->get_result()->fetch_assoc();
$stmt->close();

if (!$solicitud || $solicitud['Estado'] !== 'pendiente') {
    json_error('Solicitud no encontrada o ya resuelta', 404);
}

// Se marca resuelta ANTES de acreditar, y sólo si seguía pendiente: con dos
// toques seguidos (o dos admins a la vez) se acreditaban dos meses.
$accion = ($_POST['accion'] ?? 'aprobar') === 'rechazar' ? 'rechazada' : 'aprobada';
$stmt = $conn->prepare(
    "UPDATE SuscripcionSolicitudManual SET Estado = ?, ResueltoPorUserId = ?, ResueltoEn = NOW()
      WHERE SolicitudId = ? AND Estado = 'pendiente'"
);
$stmt->bind_param('sii', $accion, $userId, $solicitudId);
$stmt->execute();
$tomada = $stmt->affected_rows === 1;
$stmt->close();
if (!$tomada) {
    json_error('Solicitud no encontrada o ya resuelta', 404);
}
if ($accion === 'rechazada') {
    json_success(null, 'Solicitud rechazada');
}

$solicitudPlanId = (int) $solicitud['PlanId'];
$stmt = $conn->prepare('SELECT MontoMensual FROM SuscripcionPlan WHERE PlanId = ?');
$stmt->bind_param('i', $solicitudPlanId);
$stmt->execute();
$plan = $stmt->get_result()->fetch_assoc();
$stmt->close();

rh_suscripcion_aplicar_pago(
    $conn,
    (int) $solicitud['UserId'],
    (int) $solicitud['PlanId'],
    'manual',
    (float) $plan['MontoMensual'],
    null,
    1
);

rh_notificar(
    $conn,
    [(int) $solicitud['UserId']],
    'suscripcion_activa',
    'Suscripción activa',
    'Confirmamos tu pago. Ya tenés tu plan activo',
    '/(app)/suscripcion'
);

json_success(null, 'Pago confirmado');
