<?php
/**
 * Integración con Mercado Pago vía cURL crudo contra la API REST (Preapproval
 * API para suscripciones recurrentes) — sin SDK, mismo patrón que usa el
 * proyecto hermano Contapp. Requiere inc/config/mercadopago.local.php (ver
 * mercadopago.local.php.example) con credenciales reales; sin ese archivo
 * rh_mp_configurado() devuelve false y los endpoints que dependen de MP
 * responden 503 en vez de intentar la llamada.
 */

const RH_MP_API_BASE = 'https://api.mercadopago.com';
const RH_MP_TIMEOUT_SEGUNDOS = 10;

/**
 * Base de la API. Sólo se puede desviar a un servidor de pruebas LOCAL (variable
 * de entorno, y únicamente 127.0.0.1): así los tests automáticos simulan pagos
 * sin tocar Mercado Pago, y en el hosting no hay forma de apuntarla afuera.
 */
function rh_mp_api_base(): string
{
    $prueba = (string) getenv('RH_MP_API_BASE_TEST');
    return preg_match('#^http://127\.0\.0\.1:\d+$#', $prueba) ? $prueba : RH_MP_API_BASE;
}

function rh_mp_config(): array
{
    $configFile = __DIR__ . '/../config/mercadopago.local.php';
    if (!is_file($configFile)) {
        return [];
    }
    return require $configFile;
}

function rh_mp_configurado(): bool
{
    $config = rh_mp_config();
    return !empty($config['MP_ACCESS_TOKEN']);
}

/**
 * true si además del Access Token también hay Client ID + Secret + redirect
 * para OAuth de vendedores (“Conectar cuenta”).
 *
 * Si MP_CLIENT_ID viene vacío, se intenta sacar del Access Token
 * (APP_USR-{clientId}-… / TEST-{clientId}-…), que es el ID de la misma app
 * que ya configuraste — sirve igual en prueba o producción.
 */
function rh_mp_client_id(): string
{
    $config = rh_mp_config();
    $id = trim((string) ($config['MP_CLIENT_ID'] ?? ''));
    if ($id !== '') {
        return $id;
    }

    $token = (string) ($config['MP_ACCESS_TOKEN'] ?? '');
    // APP_USR-5120…-072714-…-user  ó  TEST-5120…-…
    if (preg_match('/^(?:APP_USR|TEST)-(\d+)-/', $token, $m)) {
        return $m[1];
    }

    return '';
}

/**
 * Redirect URI de Marketplace sin doble-encode.
 * Si en el .local.php quedó con %20, http_build_query lo convertiría en %2520
 * y Mercado Pago rechaza la vinculación.
 */
function rh_mp_marketplace_redirect_uri(): string
{
    $config = rh_mp_config();
    $uri = trim((string) ($config['MP_MARKETPLACE_REDIRECT_URI'] ?? ''));
    if ($uri === '') {
        return '';
    }
    return str_replace('%20', ' ', $uri);
}

function rh_mp_marketplace_configurado(): bool
{
    $config = rh_mp_config();
    $clientId = rh_mp_client_id();
    return $clientId !== ''
        && !empty($config['MP_CLIENT_SECRET'])
        && rh_mp_marketplace_redirect_uri() !== '';
}

/**
 * Llama a la API de Mercado Pago. Lanza RuntimeException si no hay
 * credenciales configuradas o si la llamada falla a nivel transporte —
 * el llamador decide cómo traducir eso a una respuesta JSON. $tokenOverride
 * permite operar en nombre de un vendedor conectado (Fase 6c) en vez de la
 * cuenta propia de la plataforma.
 */
function rh_mp_api_request(string $method, string $path, ?array $body = null, ?string $tokenOverride = null): array
{
    $token = $tokenOverride;
    if ($token === null) {
        $config = rh_mp_config();
        $token = $config['MP_ACCESS_TOKEN'] ?? '';
    }
    if ($token === '') {
        throw new RuntimeException('Mercado Pago no está configurado');
    }

    $ch = curl_init(rh_mp_api_base() . $path);
    curl_setopt($ch, CURLOPT_CUSTOMREQUEST, $method);
    curl_setopt($ch, CURLOPT_HTTPHEADER, [
        'Authorization: Bearer ' . $token,
        'Content-Type: application/json',
    ]);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_TIMEOUT, RH_MP_TIMEOUT_SEGUNDOS);
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, true);
    if ($body !== null) {
        curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($body));
    }

    $response = curl_exec($ch);
    if ($response === false) {
        $error = curl_error($ch);
        curl_close($ch);
        throw new RuntimeException('Error de conexión con Mercado Pago: ' . $error);
    }
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    $data = json_decode($response, true) ?? [];
    return ['httpCode' => $httpCode, 'data' => $data];
}

/**
 * Llama al endpoint /oauth/token (canje de code / refresh) — no requiere
 * Authorization: Bearer, client_id/client_secret van en el body.
 */
function rh_mp_oauth_token_request(array $body): array
{
    $ch = curl_init(rh_mp_api_base() . '/oauth/token');
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($body));
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_TIMEOUT, RH_MP_TIMEOUT_SEGUNDOS);
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, true);

    $response = curl_exec($ch);
    if ($response === false) {
        $error = curl_error($ch);
        curl_close($ch);
        throw new RuntimeException('Error de conexión con Mercado Pago: ' . $error);
    }
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    $data = json_decode($response, true) ?? [];
    return ['httpCode' => $httpCode, 'data' => $data];
}

function rh_mp_parse_external_reference(?string $ref): ?array
{
    if ($ref === null) {
        return null;
    }
    $partes = explode(':', $ref);
    if (count($partes) !== 4 || $partes[0] !== 'rh' || $partes[1] !== 'suscripcion') {
        return null;
    }
    return ['userId' => (int) $partes[2], 'planId' => (int) $partes[3]];
}

/** Devuelve el PedidoId si $ref tiene la forma "rh:pedido:{id}", o null. */
function rh_mp_parse_pedido_reference(?string $ref): ?int
{
    if ($ref === null) {
        return null;
    }
    $partes = explode(':', $ref);
    if (count($partes) !== 3 || $partes[0] !== 'rh' || $partes[1] !== 'pedido') {
        return null;
    }
    return (int) $partes[2];
}

/**
 * Extrae nombre, email y teléfono del /users/me de Mercado Pago.
 *
 * @return array{nombre: ?string, email: ?string, telefono: ?string}
 */
function rh_mp_perfil_desde_api(array $data): array
{
    $first = trim((string) ($data['first_name'] ?? $data['firstName'] ?? ''));
    $last = trim((string) ($data['last_name'] ?? $data['lastName'] ?? ''));
    $nombre = trim($first . ' ' . $last);

    if ($nombre === '' && !empty($data['company']) && is_array($data['company'])) {
        $nombre = trim((string) (
            $data['company']['corporate_name']
            ?? $data['company']['brand_name']
            ?? $data['company']['business_name']
            ?? ''
        ));
    }

    if ($nombre === '') {
        $nick = trim((string) ($data['nickname'] ?? ''));
        // Evitar usar el email como “nombre”.
        if ($nick !== '' && strpos($nick, '@') === false) {
            $nombre = $nick;
        }
    }

    $email = trim((string) ($data['email'] ?? ''));
    $email = $email !== '' ? $email : null;

    $telefono = rh_mp_formatear_telefono($data['phone'] ?? null);
    if ($telefono === null) {
        $telefono = rh_mp_formatear_telefono($data['alternative_phone'] ?? null);
    }

    return [
        'nombre' => $nombre !== '' ? $nombre : null,
        'email' => $email,
        'telefono' => $telefono,
    ];
}

/**
 * @param mixed $phone
 */
function rh_mp_formatear_telefono($phone): ?string
{
    if (!is_array($phone)) {
        return null;
    }
    $area = trim((string) ($phone['area_code'] ?? ''));
    $number = trim((string) ($phone['number'] ?? ''));
    if ($number === '') {
        return null;
    }
    return trim($area . ' ' . $number);
}

/**
 * URL de la pantalla intermedia “cambiar cuenta” (mismo host que el redirect OAuth).
 */
function rh_mp_oauth_switch_base_url(): string
{
    $redirect = rh_mp_marketplace_redirect_uri();
    if ($redirect === '') {
        return '';
    }
    // Con el redirect apuntando directo al callback (producción), la pantalla
    // intermedia es su vecina. El otro nombre es el del puente que se usa en la
    // PC de desarrollo con ngrok.
    $vecina = str_ends_with($redirect, '/vendedor_oauth_callback.php')
        ? '/vendedor_oauth_switch.php'
        : '/mp-rh-oauth-switch.php';
    $switched = preg_replace('#/[^/]*$#', $vecina, $redirect);
    return is_string($switched) ? $switched : '';
}

/**
 * Solo la URL de autorización OAuth (sin logout).
 */
function rh_mp_oauth_authorize_url_direct(string $state): string
{
    $params = http_build_query(
        [
            'client_id' => rh_mp_client_id(),
            'response_type' => 'code',
            'platform_id' => 'mp',
            'state' => $state,
            'redirect_uri' => rh_mp_marketplace_redirect_uri(),
        ],
        '',
        '&',
        PHP_QUERY_RFC3986
    );
    return 'https://auth.mercadopago.com.ar/authorization?' . $params;
}

/**
 * URL de autorización OAuth para que un vendedor vincule su propia cuenta.
 * .com.ar para cuentas de Argentina (el .com genérico a veces rechaza la app).
 *
 * Si $forzarSelectorCuenta es true, abre una pantalla intermedia que cierra la
 * sesión de Mercado Libre/Pago y recién después pide login (para poder elegir
 * otra cuenta). Sin eso, MP reusa la sesión abierta y salta al callback.
 */
function rh_mp_oauth_authorize_url(string $state, bool $forzarSelectorCuenta = false): string
{
    $authorizeUrl = rh_mp_oauth_authorize_url_direct($state);

    if (!$forzarSelectorCuenta) {
        return $authorizeUrl;
    }

    $switchBase = rh_mp_oauth_switch_base_url();
    if ($switchBase !== '') {
        return $switchBase . '?' . http_build_query(
            ['state' => $state],
            '',
            '&',
            PHP_QUERY_RFC3986
        );
    }

    // Sin URL pública de switch: al menos ir al authorize de Mercado Pago.
    return $authorizeUrl;
}

function rh_mp_oauth_exchange_code(string $code): array
{
    $config = rh_mp_config();
    return rh_mp_oauth_token_request([
        'client_id' => rh_mp_client_id(),
        'client_secret' => $config['MP_CLIENT_SECRET'] ?? '',
        'grant_type' => 'authorization_code',
        'code' => $code,
        'redirect_uri' => rh_mp_marketplace_redirect_uri(),
    ]);
}

function rh_mp_oauth_refresh(string $refreshToken): array
{
    $config = rh_mp_config();
    return rh_mp_oauth_token_request([
        'client_id' => rh_mp_client_id(),
        'client_secret' => $config['MP_CLIENT_SECRET'] ?? '',
        'grant_type' => 'refresh_token',
        'refresh_token' => $refreshToken,
    ]);
}

/**
 * Dirección pública de la app, terminada en "/". Sale de MP_BACK_URL. Mercado
 * Pago no acepta volver ni avisar a localhost, así que en ese caso va vacía.
 */
function rh_mp_base_publica(): string
{
    $base = str_replace(' ', '%20', trim((string) (rh_mp_config()['MP_BACK_URL'] ?? '')));
    if (!str_starts_with($base, 'https://')) {
        return '';
    }
    $base = strtok($base, '?#');
    return rtrim((string) $base, '/') . '/';
}

/** URL a la que Mercado Pago avisa los pagos. Vacía si no hay dirección pública. */
function rh_mp_webhook_url(array $params = []): string
{
    $url = str_replace(' ', '%20', trim((string) (rh_mp_config()['MP_WEBHOOK_URL'] ?? '')));
    if ($url === '') {
        $base = rh_mp_base_publica();
        if ($base === '') {
            return '';
        }
        $url = $base . 'inc/ajax/suscripcion/mp_webhook.php';
    }
    return $params === [] ? $url : $url . (str_contains($url, '?') ? '&' : '?') . http_build_query($params);
}

/** Id de usuario de Mercado Pago dueño del token de la plataforma. */
function rh_mp_user_id_plataforma(): string
{
    static $id = null;
    if ($id !== null) {
        return $id;
    }
    // APP_USR-{app}-{fecha}-{hash}-{userId}
    $token = (string) (rh_mp_config()['MP_ACCESS_TOKEN'] ?? '');
    if (preg_match('/-(\d+)$/', $token, $m)) {
        return $id = $m[1];
    }
    $yo = rh_mp_api_request('GET', '/users/me');
    return $id = (string) ($yo['data']['id'] ?? '');
}

/**
 * Token vigente de un vendedor conectado, o null si no conectó cuenta.
 *
 * Los tokens de OAuth vencen a los 180 días. Cuando faltan menos de 15 se
 * renueva solo; si la renovación falla y todavía no venció, se usa el actual.
 */
function rh_mp_token_vendedor(mysqli $conn, int $vendedorId): ?string
{
    $leer = static function () use ($conn, $vendedorId): ?array {
        $stmt = $conn->prepare(
            'SELECT AccessToken, RefreshToken,
                    (ExpiresAt IS NOT NULL AND ExpiresAt < NOW() + INTERVAL 15 DAY) AS PorVencer,
                    (ExpiresAt IS NOT NULL AND ExpiresAt < NOW()) AS Vencido
               FROM UsuarioMpCuenta WHERE UserId = ?'
        );
        $stmt->bind_param('i', $vendedorId);
        $stmt->execute();
        $fila = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        return $fila ?: null;
    };

    $cuenta = $leer();
    if (!$cuenta || (string) $cuenta['AccessToken'] === '') {
        return null;
    }
    if (!(int) $cuenta['PorVencer'] || (string) $cuenta['RefreshToken'] === '') {
        return (int) $cuenta['Vencido'] ? null : $cuenta['AccessToken'];
    }

    // El refresh token es de un solo uso: que no lo gasten dos requests a la vez.
    $candado = 'rh_mp_refresh_' . $vendedorId;
    $tengo = (int) ($conn->query("SELECT GET_LOCK('$candado', 5) AS L")->fetch_assoc()['L'] ?? 0) === 1;
    try {
        $cuenta = $leer() ?? $cuenta;
        if ($tengo && (int) $cuenta['PorVencer']) {
            $r = rh_mp_oauth_refresh((string) $cuenta['RefreshToken']);
            if ($r['httpCode'] < 400 && !empty($r['data']['access_token'])) {
                $nuevo = (string) $r['data']['access_token'];
                $refresh = (string) ($r['data']['refresh_token'] ?? $cuenta['RefreshToken']);
                $segundos = (int) ($r['data']['expires_in'] ?? 15552000);
                $stmt = $conn->prepare(
                    'UPDATE UsuarioMpCuenta SET AccessToken = ?, RefreshToken = ?, ExpiresAt = NOW() + INTERVAL ? SECOND
                      WHERE UserId = ?'
                );
                $stmt->bind_param('ssii', $nuevo, $refresh, $segundos, $vendedorId);
                $stmt->execute();
                $stmt->close();
                return $nuevo;
            }
            error_log("rh_mp_token_vendedor: no se pudo renovar el token del vendedor $vendedorId (HTTP {$r['httpCode']})");
        }
    } catch (RuntimeException $e) {
        error_log('rh_mp_token_vendedor: ' . $e->getMessage());
    } finally {
        if ($tengo) {
            $conn->query("DO RELEASE_LOCK('$candado')");
        }
    }
    return (int) $cuenta['Vencido'] ? null : $cuenta['AccessToken'];
}

/**
 * Trae el estado real de una suscripción desde Mercado Pago y acredita un mes
 * por cada cuota COBRADA que todavía no esté registrada.
 *
 * Que el preapproval figure 'authorized' significa que la persona autorizó el
 * débito, no que se haya cobrado: acreditar por eso regalaba un mes y encima se
 * sumaba al del pago. La clave es siempre el id del pago, así que da igual si
 * el aviso llega por 'payment', por 'preapproval' o por el botón de la app.
 *
 * Requiere funciones/suscripcion.php.
 */
function rh_mp_procesar_preapproval(mysqli $conn, string $preapprovalId): void
{
    $id = rawurlencode($preapprovalId);
    $resultado = rh_mp_api_request('GET', "/preapproval/$id");
    if ($resultado['httpCode'] >= 500) {
        throw new RuntimeException('preapproval: HTTP ' . $resultado['httpCode']);
    }
    $preapproval = $resultado['data'];
    $ref = rh_mp_parse_external_reference($preapproval['external_reference'] ?? null);
    if ($ref === null) {
        return;
    }

    $estado = $preapproval['status'] ?? null;
    $stmt = $conn->prepare(
        'UPDATE Usuario SET SuscripcionMpEstado = ?, SuscripcionMpId = ?
          WHERE UserId = ? AND (SuscripcionMpId = ? OR SuscripcionMpId IS NULL)'
    );
    $stmt->bind_param('ssis', $estado, $preapprovalId, $ref['userId'], $preapprovalId);
    $stmt->execute();
    $stmt->close();

    $cuotas = rh_mp_api_request('GET', "/authorized_payments/search?preapproval_id=$id");
    if ($cuotas['httpCode'] >= 500) {
        throw new RuntimeException('authorized_payments: HTTP ' . $cuotas['httpCode']);
    }
    foreach (array_reverse((array) ($cuotas['data']['results'] ?? [])) as $cuota) {
        $pagoId = (string) ($cuota['payment']['id'] ?? '');
        if ($pagoId === '' || ($cuota['payment']['status'] ?? '') !== 'approved') {
            continue;
        }
        rh_suscripcion_aplicar_pago(
            $conn,
            $ref['userId'],
            $ref['planId'],
            'mercadopago',
            (float) ($cuota['transaction_amount'] ?? $preapproval['auto_recurring']['transaction_amount'] ?? 0),
            $pagoId,
            1
        );
    }
}
