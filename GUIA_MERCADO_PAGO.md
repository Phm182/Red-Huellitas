# Probar Mercado Pago, paso a paso

Hacelo en producción, después de `DEPLOY_PRODUCCION.md`. Son tres circuitos: conectar un vendedor, vender un producto y la suscripción.

**Lo que ya se probó:** la lógica completa, contra un Mercado Pago simulado. **Lo que falta y sólo se puede ver con el real:** que tus credenciales y direcciones estén bien, y que los avisos lleguen.

## Antes de empezar

### Tres cuentas distintas

| Rol | Cuenta |
|---|---|
| Plataforma | La tuya, dueña de la aplicación. Recibe la comisión y las suscripciones |
| Vendedor | Otra cuenta de Mercado Pago (un familiar sirve) |
| Comprador | Una tercera, con algo de saldo |

No se puede pagar a uno mismo, y mezclar roles da errores que no van a pasar en la vida real. Lo más simple es usar cuentas reales con un producto de $100 y devolver la plata al final.

Si preferís no mover plata, creá cuentas de prueba en tu aplicación → Cuentas de prueba (Integrador, Vendedor y Comprador, las tres de Argentina). En ese caso el servidor tiene que usar las credenciales de una aplicación creada desde la cuenta Integrador. No mezcles cuentas de prueba con reales.

### En el panel de Mercado Pago
Entrá a [Tus integraciones](https://www.mercadopago.com.ar/developers/panel/app) → tu aplicación.

1. **Editar aplicación → URLs de redireccionamiento.** Agregá exactamente:
   `https://redhuellitas.bitflow.com.ar/inc/ajax/mp/vendedor_oauth_callback.php`
2. **Webhooks → Modo productivo.** Cargá:
   `https://redhuellitas.bitflow.com.ar/inc/ajax/suscripcion/mp_webhook.php`
   y marcá **Pagos** y **Planes y suscripciones**.
3. Tocá **Simular notificación**. Tiene que responder **200**.

### En el servidor
`inc/config/mercadopago.local.php` con estos valores (y tus credenciales):

```
'MP_BACK_URL' => 'https://redhuellitas.bitflow.com.ar/',
'MP_APP_RETURN_URL' => 'https://redhuellitas.bitflow.com.ar/suscripcion',
'MP_MARKETPLACE_REDIRECT_URI' => 'https://redhuellitas.bitflow.com.ar/inc/ajax/mp/vendedor_oauth_callback.php',
'MP_WEBHOOK_URL' => '',
```

## Prueba 1 — Conectar al vendedor

1. Entrá a Red Huellitas como el vendedor (con identidad verificada).
2. Suscripciones → **Conectar cuenta de Mercado Pago**.
3. Iniciá sesión con la cuenta del vendedor y autorizá.
4. **Tiene que pasar:** pantalla "Cuenta de Mercado Pago conectada" y, al volver, aparece su nombre.

Usá una ventana de incógnito: si ya tenías Mercado Pago abierto, conecta esa cuenta sin preguntar.

## Prueba 2 — Una venta completa

1. Como vendedor, publicá un producto de **$100** con stock **2**.
2. Como comprador, en otro navegador: agregalo al carrito y finalizá la compra.
3. **Tiene que pasar:** el pedido queda **Pendiente** y el stock baja a 1.
4. **Cerrá la pestaña de Mercado Pago sin pagar.** Entrá a Mis Compras → el pedido → **Pagar con Mercado Pago**. Se tiene que volver a abrir.
5. Pagá. Empezá con **dinero en cuenta**; si anda, repetí después con tarjeta.
6. **Tiene que pasar:**
   - Volvés a "¡Listo, recibimos tu pago!".
   - El pedido queda **Pagado** sin tocar nada.
   - A los dos les llega una notificación.
   - Al vendedor le entraron $100 menos la comisión de Mercado Pago y menos los $10 de Red Huellitas.
   - Los $10 están en tu cuenta de plataforma.
7. **Devolución:** el vendedor devuelve el pago desde su Mercado Pago. El pedido tiene que pasar a **Cancelado** y el stock volver a 2.

**Si el pedido no pasa solo a Pagado:** tocá **Ya pagué, actualizar**. Si ahí sí cambia, el pago está bien y lo que falla es el aviso automático: revisá los webhooks.

## Prueba 3 — Cancelar sin pagar

1. Comprá otra unidad y no pagues.
2. En el pedido, **Cancelar pedido**.
3. **Tiene que pasar:** queda Cancelado, el stock vuelve y el link viejo de Mercado Pago ya no deja pagar.

El vencimiento automático se ve al otro día: un pedido sin pagar se cancela solo a las 25 horas, si el cron está puesto.

## Prueba 4 — Suscripción

Bajá el precio del plan a un monto chico desde el panel (Planes HuePlus) y subilo al terminar.

1. Como comprador: Suscripciones → elegí el plan.
2. Si su email de Mercado Pago es distinto al de la app, escribilo en el campo. **Es el error más común.**
3. **Pagar con Mercado Pago** → autorizá.
4. **Tiene que pasar:** al volver dice que autorizaste el débito. El plan se activa cuando se acredita el primer cobro, que puede tardar **hasta una hora**. Es normal.
5. Tocá **Ya pagué, actualizar** pasado ese rato. Tiene que quedar activa por **un mes**, no por dos.
6. **Cancelar renovación.** El plan sigue activo hasta la fecha, y en Mercado Pago → Suscripciones figura cancelada.

## Prueba 5 — Transferencia

1. Con otro usuario: Suscripciones → **Pagar por transferencia**.
2. Como admin: Panel de moderación → **Pagos por transferencia** → **Confirmar pago**.
3. **Tiene que pasar:** el plan queda activo y al usuario le llega el aviso.

## Si algo falla

| Qué ves | Qué revisar |
|---|---|
| "Conectar Mercado Pago todavía no está disponible" | Falta `MP_CLIENT_SECRET` o la URL de redirección en el servidor |
| Error de Mercado Pago al autorizar al vendedor | La URL de redirección del panel no es idéntica a la del servidor |
| El pedido queda "Coordinando pago" en vez de "Pendiente" | El vendedor no tiene cuenta conectada, o Mercado Pago rechazó el cobro. El motivo está en el log de PHP |
| Mercado Pago no deja confirmar el pago | Comprador y vendedor son la misma cuenta, o se mezclaron cuentas reales y de prueba |
| Pagó y sigue Pendiente, incluso con "Ya pagué" | Buscá `rh_pedido_aplicar_pago` en el log: avisa si el monto o la cuenta no coinciden |
| "Mercado Pago rechazó la solicitud" al suscribirse | El email no es el de la cuenta de Mercado Pago |

Si te trabás, pasame el paso, lo que ves en pantalla y la línea del log.
