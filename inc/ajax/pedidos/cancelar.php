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

if ($pedido['Estado'] === 'pagado') {
    json_error(
        (int) $pedido['VendedorUserId'] === $userId
            ? 'Este pedido ya está pagado. Devolvé el pago desde tu cuenta de Mercado Pago y se cancela solo.'
            : 'Este pedido ya está pagado. Pedile la devolución al vendedor.',
        409
    );
}
if (!in_array($pedido['Estado'], ['pendiente', 'coordinando'], true)) {
    json_error('Este pedido ya no se puede cancelar', 409);
}

// Antes de liberar el stock, confirmar que no se haya pagado recién.
if ($pedido['Estado'] === 'pendiente') {
    try {
        rh_pedido_sincronizar_pago($conn, $pedidoId);
    } catch (RuntimeException $e) {
        error_log('pedidos/cancelar: ' . $e->getMessage());
    }
}
if (!rh_pedido_cancelar($conn, $pedidoId)) {
    json_error('El pedido cambió de estado mientras tanto. Actualizá la pantalla.', 409);
}

$soyVendedor = (int) $pedido['VendedorUserId'] === $userId;
rh_pedido_avisar(
    $conn,
    $pedido,
    $soyVendedor ? 'comprador' : 'vendedor',
    'Pedido cancelado',
    ($soyVendedor ? 'El vendedor canceló' : 'El comprador canceló') . ' el pedido ' . rh_pedido_numero_comprobante($pedidoId)
);

json_success(['pedido' => rh_pedido_publico($conn, rh_pedido_fila($conn, $pedidoId), $userId)], 'Pedido cancelado');
