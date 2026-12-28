<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/suscripcion.php';

/*
 * Corta el débito automático de la suscripción. El plan sigue activo hasta la
 * fecha ya paga.
 */
$userId = rh_require_auth($conn);

$stmt = $conn->prepare('SELECT SuscripcionMpId FROM Usuario WHERE UserId = ?');
$stmt->bind_param('i', $userId);
$stmt->execute();
$mpId = (string) ($stmt->get_result()->fetch_assoc()['SuscripcionMpId'] ?? '');
$stmt->close();
if ($mpId === '') {
    json_error('No tenés un débito automático activo', 404);
}
if (!rh_suscripcion_cancelar_en_mp($mpId)) {
    json_error('Mercado Pago no respondió. Probá de nuevo en unos minutos, o cancelala desde tu cuenta de Mercado Pago → Suscripciones.', 502);
}

$stmt = $conn->prepare("UPDATE Usuario SET SuscripcionMpEstado = 'cancelled' WHERE UserId = ?");
$stmt->bind_param('i', $userId);
$stmt->execute();
$stmt->close();

$stmt = $conn->prepare('SELECT * FROM Usuario WHERE UserId = ?');
$stmt->bind_param('i', $userId);
$stmt->execute();
$usuario = $stmt->get_result()->fetch_assoc();
$stmt->close();

json_success(['suscripcion' => rh_suscripcion_publica($conn, $usuario)], 'Débito automático cancelado');
