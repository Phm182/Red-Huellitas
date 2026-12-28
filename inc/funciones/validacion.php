<?php
/**
 * Validadores de input para Red Huellitas.
 */

function rh_validar_email(string $email): bool
{
    return filter_var($email, FILTER_VALIDATE_EMAIL) !== false && strlen($email) <= 190;
}

function rh_validar_password(string $password): bool
{
    return strlen($password) >= 8;
}

function rh_validar_username(string $username): bool
{
    return (bool) preg_match('/^[a-z0-9_.]{3,30}$/', $username);
}

function rh_validar_whatsapp(string $numero): bool
{
    // Acepta +54911xxxxxxx o variantes numéricas simples, 8 a 20 caracteres.
    return (bool) preg_match('/^\+?[0-9]{8,20}$/', $numero);
}

/**
 * Valida un par latitud/longitud que llega por POST, mirando el valor CRUDO.
 *
 * Los endpoints hacían `(float) $_POST['zonaLat']` y con eso aceptaban
 * cualquier cosa: "abc" y "NaN" terminaban guardados como 0,0 (un punto en el
 * Golfo de Guinea), y 999 o 1e400 pasaban de largo o reventaban en la base.
 * Una publicación con la ubicación rota no aparece en el mapa ni en los
 * filtros por radio, y no avisa a nadie por proximidad.
 *
 * Devuelve true si ninguno de los dos campos vino (que sea obligatorio lo
 * decide cada endpoint) o si los dos son números finitos dentro de rango.
 */
function rh_ubicacion_post_valida(string $campoLat, string $campoLng): bool
{
    $lat = $_POST[$campoLat] ?? null;
    $lng = $_POST[$campoLng] ?? null;
    $faltaLat = $lat === null || $lat === '';
    $faltaLng = $lng === null || $lng === '';
    if ($faltaLat && $faltaLng) {
        return true;
    }
    if ($faltaLat || $faltaLng || !is_scalar($lat) || !is_scalar($lng)) {
        return false;
    }
    if (!is_numeric($lat) || !is_numeric($lng)) {
        return false;
    }
    $lat = (float) $lat;
    $lng = (float) $lng;
    if (!is_finite($lat) || !is_finite($lng)) {
        return false;
    }
    return $lat >= -90.0 && $lat <= 90.0 && $lng >= -180.0 && $lng <= 180.0;
}

const RH_MIME_IMAGENES_PERMITIDAS = ['image/jpeg', 'image/png'];
const RH_EXT_IMAGENES_PERMITIDAS = ['jpg', 'jpeg', 'png'];
const RH_MAX_IMAGEN_BYTES = 8 * 1024 * 1024; // 8MB

/**
 * Valida un archivo subido vía $_FILES['campo'] usando el mime real (finfo),
 * no el Content-Type declarado por el cliente. Devuelve un mensaje de error
 * (string) o null si es válido.
 */
function rh_validar_imagen_subida(array $file): ?string
{
    if (($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
        return 'Error al subir el archivo';
    }

    if (($file['size'] ?? 0) > RH_MAX_IMAGEN_BYTES) {
        return 'El archivo supera el tamaño máximo permitido (8MB)';
    }

    $finfo = finfo_open(FILEINFO_MIME_TYPE);
    $mime = finfo_file($finfo, $file['tmp_name']);
    finfo_close($finfo);

    if (!in_array($mime, RH_MIME_IMAGENES_PERMITIDAS, true)) {
        return 'Formato de imagen no permitido (solo JPG/PNG)';
    }

    return null;
}

function rh_extension_para_mime(string $mime): string
{
    return $mime === 'image/png' ? 'png' : 'jpg';
}

const RH_MIME_VIDEOS_PERMITIDOS = ['video/mp4', 'video/quicktime', 'video/webm'];
const RH_MAX_VIDEO_BYTES = 60 * 1024 * 1024; // 60MB
const RH_MAX_VIDEO_DURACION_SEGUNDOS = 60;

/**
 * Valida un video subido vía $_FILES['campo']: tamaño, mime real (finfo, no
 * el Content-Type del cliente) y duración declarada por el picker del cliente
 * (no hay lector de duración de video en el servidor sin una librería extra
 * tipo getID3, así que la duración real del archivo no se re-verifica acá).
 * Devuelve un mensaje de error (string) o null si es válido.
 */
function rh_validar_video_subido(array $file, ?int $duracionSegundos): ?string
{
    if (($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
        return 'Error al subir el archivo';
    }

    if (($file['size'] ?? 0) > RH_MAX_VIDEO_BYTES) {
        return 'El video supera el tamaño máximo permitido (60MB)';
    }

    $finfo = finfo_open(FILEINFO_MIME_TYPE);
    $mime = finfo_file($finfo, $file['tmp_name']);
    finfo_close($finfo);

    if (!in_array($mime, RH_MIME_VIDEOS_PERMITIDOS, true)) {
        return 'Formato de video no permitido (solo MP4/MOV/WebM)';
    }

    // Duración: en web el cliente a veces no la manda; no bloqueamos el upload.
    // Si viene, tiene que ser positiva y dentro del tope.
    if ($duracionSegundos !== null && $duracionSegundos > 0 && $duracionSegundos > RH_MAX_VIDEO_DURACION_SEGUNDOS) {
        return 'El video supera la duración máxima permitida (60 segundos)';
    }

    return null;
}

function rh_extension_para_mime_video(string $mime): string
{
    if ($mime === 'video/quicktime') {
        return 'mov';
    }
    if ($mime === 'video/webm') {
        return 'webm';
    }
    return 'mp4';
}
