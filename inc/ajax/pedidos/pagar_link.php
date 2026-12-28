<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/pedido_pago.php';

$userId = rh_require_auth($conn);

$pedidoId = (int) ($_POST['pedidoId'] ?? 0);
if ($pedidoId <= 0) {
    json_error('Falta pedidoId');
}
$pedido = rh_pedido_cargar_con_acceso($conn, $pedidoId, $userId);
if (!$pedido) {
    json_error('No tenés acceso a este pedido', 403);
}

/*
 * Link para pagar un pedido pendiente. Antes el link sólo existía en la
 * respuesta de la compra: si se cerraba Mercado Pago no había cómo volver.
 */
if ((int) $pedido['CompradorUserId'] !== $userId) {
    json_error('Sólo quien compró puede pagar este pedido', 403);
}
if ($pedido['Estado'] !== 'pendiente' || $pedido['MetodoPago'] !== 'mercadopago') {
    json_error('Este pedido no tiene un pago pendiente', 409);
}

// Por si ya pagó y el aviso todavía no llegó: no hacerlo pagar dos veces.
try {
    rh_pedido_sincronizar_pago($conn, $pedidoId);
} catch (RuntimeException $e) {
    error_log('pagar_link: ' . $e->getMessage());
}
$pedido = rh_pedido_fila($conn, $pedidoId);
if ($pedido['Estado'] !== 'pendiente') {
    json_success(['initPoint' => null, 'pedido' => rh_pedido_publico($conn, $pedido, $userId)], 'El pedido ya está pagado');
}

$link = rh_pedido_crear_link_pago($conn, $pedidoId);
if ($link === null) {
    json_error('No pudimos generar el pago. Puede que el plazo haya vencido o que Mercado Pago no responda: probá de nuevo o cancelá el pedido.', 502);
}
json_success(['initPoint' => $link, 'pedido' => rh_pedido_publico($conn, rh_pedido_fila($conn, $pedidoId), $userId)]);
