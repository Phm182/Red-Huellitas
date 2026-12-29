<?php
/**
 * Guarda la partida de una mascota propia.
 *
 * `version` es la que el juego tiene (0 si todavía no se guardó nunca). Si en el
 * medio se guardó desde otro teléfono contesta 409 con lo que hay en el servidor,
 * para no pisar lo que se jugó allá.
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
$version = (int) ($_POST['version'] ?? 0);
if ($mascotaId <= 0 || rh_society_propia($conn, $mascotaId, $userId) === null) {
    json_error('No tenés acceso a esta mascota', 403);
}

$datos = rh_society_limpiar($_POST['datos'] ?? '');
if ($datos === null) {
    json_error('No se pudo leer la partida');
}

$json = json_encode_rh($datos);
$nivel = rh_society_nivel($datos->xp);
$huesos = $datos->huesos;

if ($version <= 0) {
    // INSERT IGNORE: si justo se creó desde otro lado, no toca nada y sigue abajo.
    $stmt = $conn->prepare('INSERT IGNORE INTO SocietyCasa (MascotaId, Datos, Nivel, Huesos) VALUES (?, ?, ?, ?)');
    $stmt->bind_param('isii', $mascotaId, $json, $nivel, $huesos);
} else {
    $stmt = $conn->prepare(
        'UPDATE SocietyCasa SET Datos = ?, Nivel = ?, Huesos = ?, Version = Version + 1
          WHERE MascotaId = ? AND Version = ?'
    );
    $stmt->bind_param('siiii', $json, $nivel, $huesos, $mascotaId, $version);
}
$stmt->execute();
$guardo = $stmt->affected_rows > 0;
$stmt->close();

if ($guardo) {
    json_success(['version' => max(0, $version) + 1]);
}

$actual = rh_society_propia($conn, $mascotaId, $userId);
json_error('La casa cambió en otro teléfono', 409, [
    'version' => (int) ($actual['Version'] ?? 0),
    'datos' => ($actual['Datos'] ?? null) === null ? null : json_decode($actual['Datos']),
]);
