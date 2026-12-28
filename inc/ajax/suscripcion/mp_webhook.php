<?php
/**
 * Avisos de Mercado Pago. Endpoint público, sin sesión: lo llama Mercado Pago.
 *
 * Nunca se confía en lo que trae el aviso: sólo se usa el id para volver a
 * consultar el recurso real en la API antes de tocar nada.
 *
 * Los avisos de pedidos llegan con ?pedido=ID (lo pone la preferencia), porque
 * ese pago es del vendedor y hay que consultarlo con SU token.
 *
 * Si Mercado Pago no nos puede responder devolvemos 503 a propósito: así
 * reintenta más tarde. Cualquier otra cosa contesta 200.
 */
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/suscripcion.php';
require_once __DIR__ . '/../../funciones/pedido_pago.php';

if (!rh_mp_configurado()) {
    json_success(null, 'Mercado Pago no configurado, notificación ignorada');
}

$body = json_decode((string) file_get_contents('php://input'), true);
$body = is_array($body) ? $body : [];
$topic = $_GET['topic'] ?? $_GET['type'] ?? $body['type'] ?? $body['topic'] ?? null;
$id = $_GET['id'] ?? $_GET['data_id'] ?? $body['data']['id'] ?? null;

if (!is_string($topic) || !is_scalar($id) || !preg_match('/^[A-Za-z0-9]{1,64}$/', (string) $id)) {
    json_success(null, 'Notificación sin topic/id, ignorada');
}
$id = (string) $id;

try {
    if ($topic === 'payment') {
        $pedidoId = is_scalar($_GET['pedido'] ?? null) ? (int) $_GET['pedido'] : 0;
        if ($pedidoId > 0) {
            $pedido = rh_pedido_fila($conn, $pedidoId);
            $token = $pedido ? rh_mp_token_vendedor($conn, (int) $pedido['VendedorUserId']) : null;
            if ($token !== null) {
                $r = rh_mp_api_request('GET', "/v1/payments/$id", null, $token);
                if ($r['httpCode'] >= 500) {
                    throw new RuntimeException("payments/$id: HTTP {$r['httpCode']}");
                }
                if ($r['httpCode'] < 400) {
                    rh_pedido_aplicar_pago($conn, $pedidoId, $r['data']);
                }
            }
        } else {
            $r = rh_mp_api_request('GET', "/v1/payments/$id");
            if ($r['httpCode'] >= 500) {
                throw new RuntimeException("payments/$id: HTTP {$r['httpCode']}");
            }
            $pago = $r['data'];
            $pedidoRef = rh_mp_parse_pedido_reference($pago['external_reference'] ?? null);
            $ref = rh_mp_parse_external_reference($pago['external_reference'] ?? null);
            if ($pedidoRef !== null) {
                rh_pedido_aplicar_pago($conn, $pedidoRef, $pago);
            } elseif (
                $ref !== null
                && ($pago['status'] ?? '') === 'approved'
                // El token de la plataforma también ve pagos de los vendedores
                // conectados. Sin este control, un vendedor podía cobrarse $1 a sí
                // mismo con esta referencia y quedarse con el plan.
                && (string) ($pago['collector_id'] ?? $pago['collector']['id'] ?? '') === rh_mp_user_id_plataforma()
            ) {
                rh_suscripcion_aplicar_pago(
                    $conn,
                    $ref['userId'],
                    $ref['planId'],
                    'mercadopago',
                    (float) ($pago['transaction_amount'] ?? 0),
                    $id,
                    1
                );
            }
        }
    } elseif ($topic === 'preapproval' || $topic === 'subscription_preapproval') {
        rh_mp_procesar_preapproval($conn, $id);
    } elseif ($topic === 'subscription_authorized_payment' || $topic === 'authorized_payment') {
        $r = rh_mp_api_request('GET', "/authorized_payments/$id");
        if ($r['httpCode'] >= 500) {
            throw new RuntimeException("authorized_payments/$id: HTTP {$r['httpCode']}");
        }
        $preapprovalId = (string) ($r['data']['preapproval_id'] ?? '');
        if ($preapprovalId !== '') {
            rh_mp_procesar_preapproval($conn, $preapprovalId);
        }
    }
} catch (RuntimeException $e) {
    error_log('mp_webhook: ' . $e->getMessage());
    json_error('Reintentar', 503);
}

json_success(null, 'OK');
