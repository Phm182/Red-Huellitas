<?php
/**
 * A dónde vuelve el comprador al terminar en Mercado Pago. Página pública (la
 * abre el navegador, sin sesión): no muestra ningún dato del pedido, sólo un
 * mensaje y el botón para volver. De paso sincroniza el pago, por si el aviso
 * automático se demora.
 */
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/pedido_pago.php';

$pedidoId = is_scalar($_GET['pedido'] ?? null) ? (int) $_GET['pedido'] : 0;
$estado = is_string($_GET['status'] ?? null) ? $_GET['status'] : '';

if ($pedidoId > 0 && $estado === 'approved') {
    $pedido = rh_pedido_fila($conn, $pedidoId);
    $clave = 'p' . $pedidoId;
    if ($pedido && $pedido['Estado'] === 'pendiente' && !rh_intentos_superado($conn, 'mp_retorno', $clave, 5, 10)) {
        rh_intentos_registrar($conn, 'mp_retorno', $clave);
        try {
            rh_pedido_sincronizar_pago($conn, $pedidoId);
        } catch (Throwable $e) {
            error_log('mp/retorno: ' . $e->getMessage());
        }
    }
}

[$titulo, $texto, $icono] = match ($estado) {
    'approved' => ['¡Listo, recibimos tu pago!', 'Le avisamos al vendedor. Desde el pedido podés coordinar la entrega.', '✓'],
    'pending', 'in_process' => ['Tu pago está en revisión', 'Mercado Pago lo está procesando. Te avisamos apenas se acredite.', '…'],
    default => ['El pago no se completó', 'No se te cobró nada. Podés intentar de nuevo desde el pedido.', '!'],
};

$app = trim((string) (rh_mp_config()['MP_APP_RETURN_URL'] ?? ''));
$base = $app !== '' ? preg_replace('#/suscripcion/?$#', '', $app) : rtrim(rh_mp_base_publica(), '/');
$web = htmlspecialchars($base . ($pedidoId > 0 ? "/pedidos/$pedidoId" : '/pedidos/mis-compras'), ENT_QUOTES, 'UTF-8');
$deep = 'redhuellitas://pedidos/' . $pedidoId;

header('Content-Type: text/html; charset=utf-8');
header('Referrer-Policy: no-referrer');
echo <<<HTML
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="robots" content="noindex">
  <title>Red Huellitas</title>
  <style>
    :root { --bg:#F4F7F6; --card:#fff; --text:#121816; --muted:#5F6F6A; --pri:#E23B4A; --prit:#fff; --line:#D7E2DE; }
    @media (prefers-color-scheme: dark) { :root { --bg:#0C1210; --card:#17211E; --text:#F2F7F5; --muted:#9AADA6; --pri:#FF5C6A; --prit:#0C1210; --line:#2A3A35; } }
    body { margin:0; min-height:100vh; display:flex; align-items:center; justify-content:center; padding:24px; box-sizing:border-box; background:var(--bg); color:var(--text); font-family:system-ui,sans-serif; }
    main { width:100%; max-width:400px; background:var(--card); border:1px solid var(--line); border-radius:20px; padding:32px 24px; text-align:center; }
    .i { font-size:34px; font-weight:800; color:var(--pri); }
    h1 { font-size:21px; margin:10px 0; } p { color:var(--muted); line-height:1.45; margin:0 0 22px; }
    a { display:block; padding:14px; border-radius:12px; font-weight:700; text-decoration:none; background:var(--pri); color:var(--prit); }
    [hidden] { display:none !important; } a.s { background:transparent; color:var(--text); border:1px solid var(--line); margin-top:10px; }
  </style>
</head>
<body>
  <main>
    <div class="i" aria-hidden="true">$icono</div>
    <h1>$titulo</h1>
    <p>$texto</p>
    <a href="$web">Ver mi pedido</a>
    <a class="s" id="app" href="$deep" hidden>Abrir la app</a>
  </main>
  <script>if (/Android|iPhone|iPad/i.test(navigator.userAgent)) document.getElementById('app').hidden = false;</script>
</body>
</html>
HTML;
