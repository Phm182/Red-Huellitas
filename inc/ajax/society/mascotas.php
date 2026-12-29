<?php
/**
 * Mascotas propias que pueden tener casa en HueSociety, con su nivel si ya se
 * mudaron. `prueba` habilita el atajo para juntar huesitos (solo preproducción).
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

$stmt = $conn->prepare(rh_society_sql_mascota() . " WHERE Mascota.UserId = ? AND Mascota.Estado = 'A' ORDER BY SocietyCasa.UpdatedAt DESC, Mascota.MascotaId DESC");
$stmt->bind_param('i', $userId);
$stmt->execute();
$result = $stmt->get_result();

$mascotas = [];
while ($row = $result->fetch_assoc()) {
    $mascotas[] = rh_society_ficha($row, $userId);
}
$stmt->close();

json_success(['mascotas' => $mascotas, 'prueba' => rh_society_modo_prueba()]);
