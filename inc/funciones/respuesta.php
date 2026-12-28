<?php
/**
 * Helpers de respuesta JSON para Red Huellitas.
 * No modifica ni depende de contapp_json_encode()/contapp_json_response() de bd.php.
 */

// CORS: la app Expo en web corre en un puerto propio (ej: localhost:8081),
// distinto del backend PHP servido por Apache/XAMPP, así que el navegador
// bloquea el fetch sin estos headers. En nativo (iOS/Android) esto no aplica
// (CORS es una restricción exclusiva de navegadores), pero no molesta dejarlo.
if (!headers_sent()) {
    header('Access-Control-Allow-Origin: *');
    header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, Authorization');
}
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
    http_response_code(204);
    exit;
}

/**
 * Red de seguridad: cualquier excepción que un endpoint no atrape termina acá
 * en vez de en un "500 con cuerpo vacío".
 *
 * Sin esto, la app recibía una respuesta sin JSON ("Servidor sin respuesta")
 * cada vez que llegaba un dato que el endpoint no esperaba: un parámetro
 * mandado como array (`texto[]=x` hace explotar a trim()), un número fuera de
 * rango, un texto más largo que la columna, una fecha que no existe, un id
 * que no cumple una clave foránea. Ninguno de esos casos es un error del
 * servidor: es input inválido y corresponde un 400 con un mensaje entendible.
 *
 * Lo que sí es un error real (cualquier otra excepción) se loguea completo y
 * al cliente sólo le llega un 500 genérico en JSON: nunca el mensaje interno,
 * la query ni la ruta del archivo.
 */
if (!function_exists('rh_manejar_excepcion_no_atrapada')) {
    function rh_manejar_excepcion_no_atrapada(Throwable $e): void
    {
        $codigo = 500;
        $mensaje = 'Ocurrió un error inesperado. Probá de nuevo en un momento.';

        if ($e instanceof TypeError) {
            // Típico: trim()/strlen() recibiendo un array porque el parámetro
            // vino como `campo[]=...` en vez de un valor simple.
            $codigo = 400;
            $mensaje = 'Alguno de los datos enviados tiene un formato inválido.';
        } elseif ($e instanceof mysqli_sql_exception) {
            // 1264 fuera de rango · 1406 texto demasiado largo · 1292/1366 valor
            // con formato incorrecto (fechas inexistentes, etc.) · 1265 truncado
            // · 1452 clave foránea inexistente · 1690 resta sin signo negativa.
            if (in_array((int) $e->getCode(), [1264, 1265, 1292, 1366, 1406, 1452, 1690], true)) {
                $codigo = 400;
                $mensaje = 'Alguno de los datos enviados es inválido, demasiado largo o está fuera de rango.';
            } elseif ((int) $e->getCode() === 1062) {
                // Doble toque: el segundo pedido choca con la clave única.
                $codigo = 409;
                $mensaje = 'Eso ya estaba registrado.';
            }
        }

        error_log(sprintf(
            'Excepción no atrapada (%s → HTTP %d): %s en %s:%d',
            get_class($e),
            $codigo,
            $e->getMessage(),
            $e->getFile(),
            $e->getLine()
        ));

        // Si el endpoint dejó una transacción abierta, no se confirma a medias.
        global $conn;
        if (isset($conn) && $conn instanceof mysqli) {
            try {
                @$conn->rollback();
            } catch (Throwable $ignorada) {
                // la conexión puede estar caída: no hay nada más para hacer
            }
        }

        while (ob_get_level() > 0) {
            ob_end_clean();
        }
        if (!headers_sent()) {
            header('Content-Type: application/json; charset=utf-8');
        }
        http_response_code($codigo);
        echo json_encode(
            ['success' => false, 'message' => $mensaje, 'data' => null],
            JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES
        );
        exit;
    }
}
// Sólo en requests web: los scripts de inc/cli tienen que seguir mostrando el
// error real por consola.
if (PHP_SAPI !== 'cli') {
    set_exception_handler('rh_manejar_excepcion_no_atrapada');
}

if (!function_exists('json_encode_rh')) {
    function json_encode_rh($data, int $extraFlags = 0): string
    {
        $flags = JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | $extraFlags;
        $json = json_encode($data, $flags);
        if ($json === false) {
            return '{"success":false,"message":"Error al codificar respuesta JSON","data":null}';
        }
        return $json;
    }
}

if (!function_exists('json_response')) {
    function json_response(array $data, int $httpCode = 200): void
    {
        // Descarta BOM/warnings accidentalmente bufferizados por includes previos.
        while (ob_get_level() > 0) {
            ob_end_clean();
        }
        if (!headers_sent()) {
            header('Content-Type: application/json; charset=utf-8');
        }
        http_response_code($httpCode);
        echo json_encode_rh($data);
        exit;
    }
}

if (!function_exists('json_success')) {
    function json_success($data = null, string $message = 'OK', int $httpCode = 200): void
    {
        json_response(['success' => true, 'message' => $message, 'data' => $data], $httpCode);
    }
}

if (!function_exists('json_error')) {
    function json_error(string $message, int $httpCode = 400, $data = null): void
    {
        json_response(['success' => false, 'message' => $message, 'data' => $data], $httpCode);
    }
}
