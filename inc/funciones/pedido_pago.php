<?php
/**
 * Cobro de pedidos por Mercado Pago: armar el link, aplicar el resultado y
 * cancelar devolviendo el stock.
 *
 * El cobro se hace con el token del VENDEDOR (la plata le entra a él y Mercado
 * Pago separa la comisión de la plataforma), así que todo lo que se consulta
 * sobre un pedido también va con ese token.
 */
require_once __DIR__ . '/mercadopago.php';
require_once __DIR__ . '/pedido.php';
require_once __DIR__ . '/notificaciones.php';

/** Horas que el comprador tiene para pagar antes de que se libere el stock. */
const RH_PEDIDO_HORAS_PARA_PAGAR = 24;

function rh_pedido_fila(mysqli $conn, int $pedidoId, bool $bloquear = false): ?array
{
    $stmt = $conn->prepare('SELECT * FROM Pedido WHERE PedidoId = ?' . ($bloquear ? ' FOR UPDATE' : ''));
    $stmt->bind_param('i', $pedidoId);
    $stmt->execute();
    $fila = $stmt->get_result()->fetch_assoc();
    $stmt->close();
    return $fila ?: null;
}

/**
 * Crea el link de pago de un pedido y lo deja 'pendiente'. Devuelve la URL, o
 * null si no se pudo (vendedor sin cuenta conectada, Mercado Pago caído, o el
 * plazo ya venció).
 */
function rh_pedido_crear_link_pago(mysqli $conn, int $pedidoId): ?string
{
    $stmt = $conn->prepare(
        "SELECT p.*, DATE_FORMAT(p.CreatedAt + INTERVAL ? HOUR, '%Y-%m-%dT%H:%i:%s.000-03:00') AS VenceIso,
                (p.CreatedAt + INTERVAL ? HOUR) > (NOW() + INTERVAL 5 MINUTE) AS ATiempo
           FROM Pedido p WHERE p.PedidoId = ?"
    );
    $horas = RH_PEDIDO_HORAS_PARA_PAGAR;
    $stmt->bind_param('iii', $horas, $horas, $pedidoId);
    $stmt->execute();
    $pedido = $stmt->get_result()->fetch_assoc();
    $stmt->close();
    if (!$pedido || !(int) $pedido['ATiempo']) {
        return null;
    }

    $token = rh_mp_token_vendedor($conn, (int) $pedido['VendedorUserId']);
    if ($token === null) {
        return null;
    }

    $items = array_map(
        static fn (array $i): array => [
            'id' => (string) $i['productoId'],
            'title' => $i['nombreProducto'],
            'quantity' => $i['cantidad'],
            'unit_price' => $i['precioUnitario'],
            'currency_id' => 'ARS',
        ],
        rh_pedido_items($conn, $pedidoId)
    );

    $preferencia = [
        'items' => $items,
        'marketplace_fee' => (float) $pedido['MontoComision'],
        'external_reference' => "rh:pedido:$pedidoId",
        'statement_descriptor' => 'REDHUELLITAS',
        // Aprobado o rechazado en el momento, sin medios que se acreditan días
        // después: el stock queda reservado sólo por el plazo del pedido.
        'binary_mode' => true,
        'payment_methods' => [
            'excluded_payment_types' => [['id' => 'ticket'], ['id' => 'atm']],
        ],
        'expires' => true,
        'expiration_date_to' => $pedido['VenceIso'],
    ];

    $base = rh_mp_base_publica();
    if ($base !== '') {
        $volver = $base . 'inc/ajax/mp/retorno.php?pedido=' . $pedidoId;
        $preferencia['back_urls'] = ['success' => $volver, 'failure' => $volver, 'pending' => $volver];
        $preferencia['auto_return'] = 'approved';
    }
    $aviso = rh_mp_webhook_url(['pedido' => $pedidoId]);
    if ($aviso !== '') {
        $preferencia['notification_url'] = $aviso;
    }

    try {
        $r = rh_mp_api_request('POST', '/checkout/preferences', $preferencia, $token);
    } catch (RuntimeException $e) {
        error_log("rh_pedido_crear_link_pago($pedidoId): " . $e->getMessage());
        return null;
    }
    $link = $r['data']['init_point'] ?? null;
    if ($r['httpCode'] >= 400 || empty($r['data']['id']) || !$link) {
        error_log("rh_pedido_crear_link_pago($pedidoId): HTTP {$r['httpCode']} " . substr((string) json_encode($r['data']), 0, 500));
        return null;
    }

    $preferenceId = (string) $r['data']['id'];
    $stmt = $conn->prepare(
        "UPDATE Pedido SET MetodoPago = 'mercadopago', Estado = 'pendiente', MpPreferenceId = ?
          WHERE PedidoId = ? AND Estado IN ('pendiente', 'coordinando')"
    );
    $stmt->bind_param('si', $preferenceId, $pedidoId);
    $stmt->execute();
    $stmt->close();
    return (string) $link;
}

/** Suma (o resta, con $signo -1) al stock lo que lleva el pedido. */
function rh_pedido_mover_stock(mysqli $conn, int $pedidoId, int $signo): bool
{
    $alcanzo = true;
    foreach (rh_pedido_items($conn, $pedidoId) as $item) {
        $n = (int) $item['cantidad'];
        $productoId = (int) $item['productoId'];
        if ($signo > 0) {
            // Se reactiva sólo si se había apagado por quedar en cero. Con stock
            // y apagada es que el vendedor la eliminó: no se toca.
            $stmt = $conn->prepare(
                "UPDATE Producto SET Estado = IF(Cantidad = 0, 'A', Estado), Cantidad = Cantidad + ? WHERE ProductoId = ?"
            );
            $stmt->bind_param('ii', $n, $productoId);
        } else {
            $stmt = $conn->prepare(
                "UPDATE Producto SET Estado = IF(Cantidad = ?, 'I', Estado), Cantidad = Cantidad - ?
                  WHERE ProductoId = ? AND Cantidad >= ?"
            );
            $stmt->bind_param('iiii', $n, $n, $productoId, $n);
        }
        $stmt->execute();
        $alcanzo = $stmt->affected_rows === 1 && $alcanzo;
        $stmt->close();
    }
    return $alcanzo;
}

function rh_pedido_avisar(mysqli $conn, array $pedido, string $aQuien, string $titulo, string $cuerpo): void
{
    $destino = $aQuien === 'ambos'
        ? [(int) $pedido['CompradorUserId'], (int) $pedido['VendedorUserId']]
        : [(int) $pedido[$aQuien === 'vendedor' ? 'VendedorUserId' : 'CompradorUserId']];
    rh_notificar($conn, $destino, 'pedido', $titulo, $cuerpo, '/(app)/pedidos/' . (int) $pedido['PedidoId']);
}

/**
 * Aplica a un pedido lo que Mercado Pago dice de un pago. $pago es la respuesta
 * de la API, nunca lo que llega en el aviso.
 *
 * Se controla que el pago sea de ESTE pedido, en pesos, por el total y cobrado
 * por la cuenta del vendedor. Idempotente.
 */
function rh_pedido_aplicar_pago(mysqli $conn, int $pedidoId, array $pago): void
{
    $pagoId = (string) ($pago['id'] ?? '');
    $estadoMp = (string) ($pago['status'] ?? '');
    if ($pagoId === '' || rh_mp_parse_pedido_reference($pago['external_reference'] ?? null) !== $pedidoId) {
        return;
    }
    $numero = rh_pedido_numero_comprobante($pedidoId);
    $avisos = [];

    $conn->begin_transaction();
    try {
        $pedido = rh_pedido_fila($conn, $pedidoId, true);
        if (!$pedido) {
            $conn->rollback();
            return;
        }

        if ($estadoMp === 'approved') {
            $stmt = $conn->prepare('SELECT MpUserId FROM UsuarioMpCuenta WHERE UserId = ?');
            $stmt->bind_param('i', $pedido['VendedorUserId']);
            $stmt->execute();
            $cuentaVendedor = (string) ($stmt->get_result()->fetch_assoc()['MpUserId'] ?? '');
            $stmt->close();

            $cobrador = (string) ($pago['collector_id'] ?? $pago['collector']['id'] ?? '');
            $monto = (float) ($pago['transaction_amount'] ?? 0);
            if (
                ($pago['currency_id'] ?? '') !== 'ARS'
                || $monto + 0.01 < (float) $pedido['MontoProductos']
                || $cobrador === '' || $cobrador !== $cuentaVendedor
            ) {
                $conn->rollback();
                error_log("rh_pedido_aplicar_pago: el pago $pagoId no corresponde al pedido $pedidoId (monto $monto, cobrador $cobrador)");
                return;
            }

            if (in_array($pedido['Estado'], ['pagado', 'entregado'], true)) {
                if ((string) $pedido['MpPaymentId'] !== $pagoId) {
                    error_log("rh_pedido_aplicar_pago: pago duplicado $pagoId para el pedido $pedidoId");
                    $clave = "$pedidoId:$pagoId";
                    if (!rh_intentos_superado($conn, 'pago_dup', $clave, 1, 1440)) {
                        rh_intentos_registrar($conn, 'pago_dup', $clave);
                        $avisos[] = ['vendedor', 'Pago repetido', "Entró un segundo pago por el pedido $numero. Devolvelo desde Mercado Pago"];
                    }
                }
            } else {
                // Si el pedido ya se había cancelado, el stock se liberó: hay que
                // volver a tomarlo. Si no alcanza, igual queda pagado (la plata
                // entró) y el vendedor decide si repone o devuelve.
                $conStock = $pedido['Estado'] !== 'cancelado' || rh_pedido_mover_stock($conn, $pedidoId, -1);
                $stmt = $conn->prepare(
                    "UPDATE Pedido SET Estado = 'pagado', MetodoPago = 'mercadopago', MpPaymentId = ? WHERE PedidoId = ?"
                );
                $stmt->bind_param('si', $pagoId, $pedidoId);
                $stmt->execute();
                $stmt->close();
                $avisos[] = ['comprador', 'Pago recibido', "Tu pago del pedido $numero se acreditó"];
                $avisos[] = ['vendedor', '¡Vendiste!', $conStock
                    ? "Se acreditó el pago del pedido $numero. Coordiná la entrega"
                    : "Se pagó el pedido $numero pero ya no queda stock. Reponé o devolvé el pago desde Mercado Pago"];
            }
        } elseif (in_array($estadoMp, ['refunded', 'charged_back', 'cancelled'], true)) {
            // Sólo importa si es el pago que tenía dado por bueno este pedido.
            if ((string) $pedido['MpPaymentId'] === $pagoId && $pedido['Estado'] === 'pagado') {
                rh_pedido_mover_stock($conn, $pedidoId, 1);
                $conn->query("UPDATE Pedido SET Estado = 'cancelado' WHERE PedidoId = $pedidoId");
                $avisos[] = ['ambos', 'Pago devuelto', "Se devolvió el pago del pedido $numero y quedó cancelado"];
            } elseif ((string) $pedido['MpPaymentId'] === $pagoId && $pedido['Estado'] === 'entregado') {
                error_log("rh_pedido_aplicar_pago: el pago $pagoId del pedido $pedidoId (ya entregado) pasó a $estadoMp");
            }
        }
        $conn->commit();
    } catch (Throwable $e) {
        $conn->rollback();
        throw $e;
    }

    foreach ($avisos as [$aQuien, $titulo, $cuerpo]) {
        rh_pedido_avisar($conn, $pedido, $aQuien, $titulo, $cuerpo);
    }
}

/**
 * Le pregunta a Mercado Pago qué pagos hay para este pedido y los aplica. Es la
 * red de seguridad por si el aviso automático no llegó.
 *
 * @throws RuntimeException si Mercado Pago no responde
 */
function rh_pedido_sincronizar_pago(mysqli $conn, int $pedidoId): void
{
    $pedido = rh_pedido_fila($conn, $pedidoId);
    if (!$pedido || $pedido['MetodoPago'] !== 'mercadopago') {
        return;
    }
    $token = rh_mp_token_vendedor($conn, (int) $pedido['VendedorUserId']);
    if ($token === null) {
        throw new RuntimeException('El vendedor no tiene Mercado Pago conectado');
    }
    $ref = rawurlencode("rh:pedido:$pedidoId");
    $r = rh_mp_api_request('GET', "/v1/payments/search?external_reference=$ref&sort=date_created&criteria=desc", null, $token);
    if ($r['httpCode'] >= 400) {
        throw new RuntimeException('payments/search: HTTP ' . $r['httpCode']);
    }
    $pagos = (array) ($r['data']['results'] ?? []);
    // Primero los aprobados: si hubo un intento rechazado y otro bueno, manda el bueno.
    usort($pagos, static fn ($a, $b) => (($b['status'] ?? '') === 'approved') <=> (($a['status'] ?? '') === 'approved'));
    foreach ($pagos as $pago) {
        rh_pedido_aplicar_pago($conn, $pedidoId, (array) $pago);
    }
}

/**
 * Cancela un pedido sin pagar y devuelve el stock. Devuelve false si mientras
 * tanto cambió de estado (por ejemplo, se pagó).
 */
function rh_pedido_cancelar(mysqli $conn, int $pedidoId): bool
{
    $conn->begin_transaction();
    try {
        $pedido = rh_pedido_fila($conn, $pedidoId, true);
        if (!$pedido || !in_array($pedido['Estado'], ['pendiente', 'coordinando'], true)) {
            $conn->rollback();
            return false;
        }
        rh_pedido_mover_stock($conn, $pedidoId, 1);
        $conn->query("UPDATE Pedido SET Estado = 'cancelado' WHERE PedidoId = $pedidoId");
        $conn->commit();
    } catch (Throwable $e) {
        $conn->rollback();
        throw $e;
    }

    // Que el link que quedó abierto ya no se pueda pagar. Si falla no pasa nada
    // grave: vence solo, y un pago tardío se resuelve en rh_pedido_aplicar_pago().
    if ((string) $pedido['MpPreferenceId'] !== '') {
        try {
            $token = rh_mp_token_vendedor($conn, (int) $pedido['VendedorUserId']);
            if ($token !== null) {
                rh_mp_api_request('PUT', '/checkout/preferences/' . rawurlencode($pedido['MpPreferenceId']), [
                    'expires' => true,
                    'expiration_date_to' => date('Y-m-d\TH:i:s.000P'),
                ], $token);
            }
        } catch (RuntimeException $e) {
            error_log("rh_pedido_cancelar($pedidoId): " . $e->getMessage());
        }
    }
    return true;
}
