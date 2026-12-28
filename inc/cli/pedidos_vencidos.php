<?php
/**
 * Cancela los pedidos de Mercado Pago que nadie pagó en el plazo (24 h) y
 * devuelve el stock. Antes de cancelar le pregunta a Mercado Pago, por si el
 * pago entró y el aviso no llegó. Si no puede preguntar, deja el pedido para la
 * próxima corrida (hasta 3 días; después cancela igual).
 *
 * Programar cada 15 minutos (ver AUTOMATIZACIONES_PENDIENTES.md).
 *   php inc/cli/pedidos_vencidos.php [--dry-run]
 */
if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}

require_once __DIR__ . '/../funciones/bd.php';
require_once __DIR__ . '/../funciones/auth.php';
require_once __DIR__ . '/../funciones/pedido_pago.php';

$dryRun = in_array('--dry-run', $argv ?? [], true);
$horas = RH_PEDIDO_HORAS_PARA_PAGAR + 1; // una hora de gracia

$res = $conn->query(
    "SELECT PedidoId, CreatedAt < (NOW() - INTERVAL 3 DAY) AS MuyViejo FROM Pedido
      WHERE Estado = 'pendiente' AND MetodoPago = 'mercadopago' AND CreatedAt < (NOW() - INTERVAL $horas HOUR)
      ORDER BY PedidoId LIMIT 200"
);
$cancelados = 0;
$pagados = 0;
foreach ($res->fetch_all(MYSQLI_ASSOC) as $fila) {
    $pedidoId = (int) $fila['PedidoId'];
    if ($dryRun) {
        echo "Pedido $pedidoId: vencido\n";
        continue;
    }
    try {
        try {
            rh_pedido_sincronizar_pago($conn, $pedidoId);
        } catch (RuntimeException $e) {
            if (!(int) $fila['MuyViejo']) {
                echo "Pedido $pedidoId: sin respuesta de Mercado Pago, se reintenta\n";
                continue;
            }
        }
        if (rh_pedido_cancelar($conn, $pedidoId)) {
            $cancelados++;
            rh_pedido_avisar(
                $conn,
                rh_pedido_fila($conn, $pedidoId),
                'ambos',
                'Pedido vencido',
                'El pedido ' . rh_pedido_numero_comprobante($pedidoId) . ' se canceló porque no se pagó a tiempo'
            );
        } else {
            $pagados++;
        }
    } catch (Throwable $e) {
        error_log("pedidos_vencidos: pedido $pedidoId: " . $e->getMessage());
        echo "Pedido $pedidoId: error, ver log\n";
    }
}
echo "Cancelados: $cancelados. Ya pagados: $pagados.\n";
