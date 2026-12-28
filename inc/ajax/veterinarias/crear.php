<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/validacion.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/uploads.php';
require_once __DIR__ . '/../../funciones/veterinaria.php';

$userId = rh_require_auth($conn);

if (!rh_usuario_verificado($conn, $userId)) {
    json_error('Necesitás tu cuenta verificada para publicar una veterinaria', 403);
}

$nombre = trim($_POST['nombre'] ?? '');
$descripcion = trim($_POST['descripcion'] ?? '') ?: null;
$telefono = trim($_POST['telefono'] ?? '') ?: null;
$whatsappNumero = trim($_POST['whatsappNumero'] ?? '') ?: null;
$horario = trim($_POST['horario'] ?? '') ?: null;
// Una veterinaria tiene puerta a la calle: la dirección se publica exacta
// (a diferencia de las publicaciones de personas, que van difuminadas).
$direccion = trim($_POST['direccion'] ?? '') ?: null;
$zonaDescripcion = trim($_POST['zonaDescripcion'] ?? '');
$zonaLat = isset($_POST['zonaLat']) ? (float) $_POST['zonaLat'] : null;
$zonaLng = isset($_POST['zonaLng']) ? (float) $_POST['zonaLng'] : null;
if (!rh_ubicacion_post_valida('zonaLat', 'zonaLng')) {
    json_error('La ubicación indicada no es válida');
}

if ($nombre === '' || mb_strlen($nombre) > 150) {
    json_error('El nombre es obligatorio (máx 150 caracteres)');
}
if ($whatsappNumero !== null) {
    // La gente lo escribe con espacios, guiones o paréntesis.
    $whatsappNumero = preg_replace('/[\s().-]/', '', $whatsappNumero);
    if (!rh_validar_whatsapp($whatsappNumero)) {
        json_error('El número de WhatsApp no es válido');
    }
}
if ($telefono !== null && mb_strlen($telefono) > 30) {
    json_error('El teléfono no puede superar los 30 caracteres');
}
if ($telefono === null && $whatsappNumero === null) {
    json_error('Indicá al menos un teléfono o número de WhatsApp para contactar');
}
if ($direccion !== null && mb_strlen($direccion) > 200) {
    json_error('La dirección no puede superar los 200 caracteres');
}
if ($zonaDescripcion === '' || mb_strlen($zonaDescripcion) > 150) {
    json_error('La zona es obligatoria (máx 150 caracteres)');
}
if ($zonaLat === null || $zonaLng === null) {
    json_error('Falta la ubicación de la veterinaria');
}

$fotos = rh_normalizar_archivos_multiples($_FILES['fotos'] ?? null);
if (count($fotos) > 6) {
    json_error('Máximo 6 fotos por publicación');
}
foreach ($fotos as $foto) {
    $error = rh_validar_imagen_subida($foto);
    if ($error) {
        json_error("Foto inválida: $error");
    }
}

$stmt = $conn->prepare(
    'INSERT INTO Veterinaria (UserId, Nombre, Descripcion, Telefono, WhatsappNumero, Horario, Direccion, ZonaDescripcion, ZonaLat, ZonaLng)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)'
);
$stmt->bind_param(
    'isssssssdd',
    $userId,
    $nombre,
    $descripcion,
    $telefono,
    $whatsappNumero,
    $horario,
    $direccion,
    $zonaDescripcion,
    $zonaLat,
    $zonaLng
);
$stmt->execute();
$veterinariaId = (int) $stmt->insert_id;
$stmt->close();

foreach ($fotos as $index => $foto) {
    $path = rh_guardar_foto_veterinaria($foto, $veterinariaId);
    $stmt = $conn->prepare('INSERT INTO VeterinariaFoto (VeterinariaId, Path, Orden) VALUES (?, ?, ?)');
    $stmt->bind_param('isi', $veterinariaId, $path, $index);
    $stmt->execute();
    $stmt->close();
}

$stmt = $conn->prepare('SELECT * FROM Veterinaria WHERE VeterinariaId = ?');
$stmt->bind_param('i', $veterinariaId);
$stmt->execute();
$veterinaria = $stmt->get_result()->fetch_assoc();
$stmt->close();

json_success(['veterinaria' => rh_veterinaria_publico($conn, $veterinaria, $userId)], 'Veterinaria creada', 201);
