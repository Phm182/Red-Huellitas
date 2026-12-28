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

if ($pedido['MetodoPago'] !== 'mercadopago') {
    json_error('Este pedido no se paga por Mercado Pago', 409);
}
try {
    rh_pedido_sincronizar_pago($conn, $pedidoId);
} catch (RuntimeException $e) {
    error_log('verificar_pago: ' . $e->getMessage());
    json_error('No pudimos consultar a Mercado Pago. Probá de nuevo en unos minutos.', 502);
}

$pedido = rh_pedido_fila($conn, $pedidoId);
json_success(
    ['pedido' => rh_pedido_publico($conn, $pedido, $userId)],
    $pedido['Estado'] === 'pendiente' ? 'Todavía no figura ningún pago aprobado' : 'Pedido actualizado'
);
