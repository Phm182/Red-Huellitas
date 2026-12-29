<?php
/**
 * Guarda cómo se ve la mascota (tipo, raza, color y edad). Es la misma apariencia
 * que usa HueGotchi: si se cambia en un juego, se ve igual en el otro.
 */
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/bloqueo.php';
require_once __DIR__ . '/../../funciones/society.php';

$userId = rh_require_auth($conn);

if (!rh_usuario_verificado($conn, $userId)) {
    json_error('Necesitás tu cuenta verificada para jugar', 403);
}

$mascotaId = (int) ($_POST['mascotaId'] ?? 0);
$apariencia = rh_juego_apariencia_valida($_POST['apariencia'] ?? '');
if ($apariencia === null) {
    json_error('Esa apariencia no existe');
}

$juego = $mascotaId > 0 ? rh_juego_obtener_o_crear($conn, $mascotaId, $userId) : null;
if ($juego === null) {
    json_error('No tenés acceso a esta mascota', 403);
}

// El collar es de HueGotchi: si ya eligió uno, se conserva.
$antes = rh_juego_apariencia_guardada($juego['juego']['Apariencia'] ?? null);
if ($apariencia['k'] === null && $antes !== null) {
    $apariencia['k'] = $antes['k'] ?? null;
}

$json = json_encode_rh($apariencia);
$stmt = $conn->prepare('UPDATE MascotaJuego SET Apariencia = ? WHERE MascotaId = ?');
$stmt->bind_param('si', $json, $mascotaId);
$stmt->execute();
$stmt->close();

json_success(['apariencia' => $apariencia]);
