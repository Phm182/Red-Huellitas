<?php
/**
 * Guarda cómo se ve la mascota en HueGotchi (raza, color, edad y collar) y en
 * qué lugar está. Se puede mandar una cosa, la otra o las dos.
 */
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/mascotas.php';
require_once __DIR__ . '/../../funciones/juego.php';

$userId = rh_require_auth($conn);

if (!rh_usuario_verificado($conn, $userId)) {
    json_error('Necesitás tu cuenta verificada para jugar', 403);
}

$mascotaId = (int) ($_POST['mascotaId'] ?? 0);
if ($mascotaId <= 0) {
    json_error('Falta mascotaId');
}

$apariencia = null;
if (isset($_POST['apariencia'])) {
    $apariencia = rh_juego_apariencia_valida((string) $_POST['apariencia']);
    if ($apariencia === null) {
        json_error('Esa apariencia no existe');
    }
}

$lugar = null;
if (isset($_POST['lugar'])) {
    $lugar = (string) $_POST['lugar'];
    if (!in_array($lugar, RH_JUEGO_LUGARES, true)) {
        json_error('Ese lugar no existe');
    }
}

if ($apariencia === null && $lugar === null) {
    json_error('No hay nada para guardar');
}

$datos = rh_juego_obtener_o_crear($conn, $mascotaId, $userId);
if ($datos === null) {
    json_error('No tenés acceso a esta mascota', 403);
}

$json = $apariencia === null ? null : json_encode($apariencia, JSON_UNESCAPED_UNICODE);
$stmt = $conn->prepare(
    'UPDATE MascotaJuego
        SET Apariencia = COALESCE(?, Apariencia), Lugar = COALESCE(?, Lugar)
      WHERE MascotaId = ?'
);
$stmt->bind_param('ssi', $json, $lugar, $mascotaId);
$stmt->execute();
$stmt->close();

$datos = rh_juego_obtener_o_crear($conn, $mascotaId, $userId);
json_success(['juego' => rh_juego_publico($conn, $datos['juego'], $datos['mascota'])]);
