<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/mercadopago.php';
require_once __DIR__ . '/../../funciones/suscripcion.php';
require_once __DIR__ . '/../../funciones/pedido_pago.php';
require_once __DIR__ . '/../../funciones/carrito.php';
require_once __DIR__ . '/../../funciones/bloqueo.php';
require_once __DIR__ . '/../../funciones/email.php';
require_once __DIR__ . '/../../funciones/comprobante.php';

$userId = rh_require_auth($conn);

$carritoId = rh_carrito_obtener_o_crear($conn, $userId);

/**
 * Error de negocio durante el armado de la compra (sin stock, publicación dada
 * de baja, carrito vacío). Se usa una excepción propia para poder deshacer la
 * transacción antes de responder: json_error() corta la ejecución y dejaría el
 * rollback librado a que se cierre la conexión.
 */
final class RhCheckoutError extends RuntimeException
{
}

// Todo lo que toca stock y crea pedidos va en UNA transacción, con las filas de
// Producto bloqueadas (FOR UPDATE) mientras dura.
//
// Antes esto eran consultas sueltas: se leía el stock, se creaba el Pedido y
// recién después se descontaba. Con dos personas comprando las últimas
// unidades al mismo tiempo, las dos pasaban el chequeo; la segunda reventaba
// en el descuento (la columna es UNSIGNED) y dejaba un Pedido huérfano por
// mercadería que no existía, visible para comprador y vendedor, mientras a
// quien compraba le llegaba un error 500 y el carrito le quedaba lleno.
$pedidosCreados = [];   // [pedidoId => true]

$conn->begin_transaction();
try {
    $stmt = $conn->prepare(
        'SELECT CarritoItem.CarritoItemId, CarritoItem.Cantidad, Producto.ProductoId, Producto.UserId AS VendedorUserId,
                Producto.Nombre, Producto.Precio, Producto.Cantidad AS Stock, Producto.Estado AS EstadoProducto
         FROM CarritoItem
         JOIN Producto ON Producto.ProductoId = CarritoItem.ProductoId
         WHERE CarritoItem.CarritoId = ?
         ORDER BY Producto.UserId, Producto.ProductoId
         FOR UPDATE'
    );
    $stmt->bind_param('i', $carritoId);
    $stmt->execute();
    $result = $stmt->get_result();

    $porVendedor = [];
    while ($row = $result->fetch_assoc()) {
        $vendedorId = (int) $row['VendedorUserId'];
        $cantidad = (int) $row['Cantidad'];
        // Una publicación que el vendedor eliminó (o que se agotó) después de
        // haberla agregado al carrito ya no se puede comprar.
        if ($row['EstadoProducto'] !== 'A') {
            throw new RhCheckoutError("\"{$row['Nombre']}\" ya no está disponible. Quitalo del carrito para continuar.");
        }
        if ($cantidad < 1 || $cantidad > (int) $row['Stock']) {
            throw new RhCheckoutError("No hay suficiente stock de \"{$row['Nombre']}\"");
        }
        if (rh_hay_bloqueo($conn, $userId, $vendedorId)) {
            throw new RhCheckoutError("\"{$row['Nombre']}\" ya no está disponible. Quitalo del carrito para continuar.");
        }
        $porVendedor[$vendedorId][] = $row;
    }
    $stmt->close();

    if (count($porVendedor) === 0) {
        throw new RhCheckoutError('El carrito está vacío');
    }

    foreach ($porVendedor as $vendedorId => $items) {
        $montoProductos = 0.0;
        foreach ($items as $item) {
            $montoProductos += (float) $item['Precio'] * (int) $item['Cantidad'];
        }
        $montoProductos = round($montoProductos, 2);

        // Comisión: 0% si el vendedor tiene suscripción activa, 10% si no.
        $sinComision = rh_usuario_sin_comision($conn, $vendedorId);
        $comision = rh_pedido_calcular_comision($montoProductos, $sinComision);

        // Arranca como "a coordinar"; si después se logra armar el cobro por
        // Mercado Pago (fuera de la transacción) se actualiza.
        $metodoPago = 'coordinar';
        $estado = 'coordinando';

        $stmt = $conn->prepare(
            'INSERT INTO Pedido (CompradorUserId, VendedorUserId, MontoProductos, PorcentajeComision, MontoComision, MontoVendedor, MetodoPago, Estado)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?)'
        );
        $stmt->bind_param(
            'iiddddss',
            $userId,
            $vendedorId,
            $montoProductos,
            $comision['porcentaje'],
            $comision['montoComision'],
            $comision['montoVendedor'],
            $metodoPago,
            $estado
        );
        $stmt->execute();
        $pedidoId = (int) $stmt->insert_id;
        $stmt->close();

        foreach ($items as $item) {
            $nombreProducto = $item['Nombre'];
            $precioUnitario = (float) $item['Precio'];
            $cantidadItem = (int) $item['Cantidad'];
            $productoId = (int) $item['ProductoId'];

            $stmt = $conn->prepare(
                'INSERT INTO PedidoItem (PedidoId, ProductoId, NombreProducto, PrecioUnitario, Cantidad) VALUES (?, ?, ?, ?, ?)'
            );
            $stmt->bind_param('iisdi', $pedidoId, $productoId, $nombreProducto, $precioUnitario, $cantidadItem);
            $stmt->execute();
            $stmt->close();

            // Descuento condicionado: sólo si todavía alcanza. Con el FOR UPDATE
            // de arriba no debería fallar nunca, pero si fallara no se vende de más.
            $stmt = $conn->prepare(
                "UPDATE Producto SET Cantidad = Cantidad - ?
                 WHERE ProductoId = ? AND Estado = 'A' AND Cantidad >= ?"
            );
            $stmt->bind_param('iii', $cantidadItem, $productoId, $cantidadItem);
            $stmt->execute();
            $descontado = $stmt->affected_rows === 1;
            $stmt->close();
            if (!$descontado) {
                throw new RhCheckoutError("No hay suficiente stock de \"$nombreProducto\"");
            }

            $stmt = $conn->prepare("UPDATE Producto SET Estado = 'I' WHERE ProductoId = ? AND Cantidad <= 0");
            $stmt->bind_param('i', $productoId);
            $stmt->execute();
            $stmt->close();
        }

        $pedidosCreados[$pedidoId] = true;
    }

    // El carrito se vacía en la misma transacción: o queda la compra completa
    // y el carrito vacío, o no queda nada.
    $stmt = $conn->prepare('DELETE FROM CarritoItem WHERE CarritoId = ?');
    $stmt->bind_param('i', $carritoId);
    $stmt->execute();
    $stmt->close();

    $conn->commit();
} catch (RhCheckoutError $e) {
    $conn->rollback();
    json_error($e->getMessage());
} catch (Throwable $e) {
    $conn->rollback();
    error_log('checkout: ' . get_class($e) . ': ' . $e->getMessage());
    json_error('No se pudo completar la compra. No se te cobró nada: probá de nuevo.', 500);
}

// ---------------------------------------------------------------------------
// A partir de acá la compra ya está confirmada. Lo que sigue (armar el cobro en
// Mercado Pago, mandar el comprobante por mail) son llamadas a servicios
// externos: lentas y falibles. Van fuera de la transacción para no tener filas
// bloqueadas mientras se espera a un tercero, y si fallan no deshacen la compra
// (el pedido queda "a coordinar", igual que antes).
// ---------------------------------------------------------------------------
$respuesta = [];
foreach (array_keys($pedidosCreados) as $pedidoId) {
    // Si el vendedor tiene Mercado Pago conectado se arma el link y el pedido
    // pasa a 'pendiente'; si no (o si falla), queda "a coordinar".
    $initPoint = rh_pedido_crear_link_pago($conn, $pedidoId);

    // Comprobante por mail a comprador y vendedor. rh_comprobante_enviar_email()
    // ya atrapa todo internamente: si el SMTP no está configurado o falla, la
    // compra queda hecha igual (mismo criterio que el fallback a 'coordinar').
    rh_comprobante_enviar_email($conn, $pedidoId);

    $stmt = $conn->prepare('SELECT * FROM Pedido WHERE PedidoId = ?');
    $stmt->bind_param('i', $pedidoId);
    $stmt->execute();
    $pedido = $stmt->get_result()->fetch_assoc();
    $stmt->close();

    $pedidoPublico = rh_pedido_publico($conn, $pedido, $userId);
    $pedidoPublico['initPoint'] = $initPoint;
    $respuesta[] = $pedidoPublico;
}

json_success(['pedidos' => $respuesta], 'Compra realizada', 201);
