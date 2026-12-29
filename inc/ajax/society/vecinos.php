<?php
/**
 * Mascotas que se pueden ir a visitar: las otras propias y las de la gente que
 * seguís. Primero las que ya tienen casa.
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

$mascotaId = (int) ($_GET['mascotaId'] ?? 0);

$stmt = $conn->prepare(
    'SELECT Fila.*, MascotaAmistad.Puntos FROM (' . rh_society_sql_mascota() . "
        WHERE Mascota.Estado = 'A' AND Usuario.Estado = 'A' AND Mascota.MascotaId <> ? AND Mascota.Especie <> 'pez'
          AND (Mascota.UserId = ? OR EXISTS (
               SELECT 1 FROM Seguimiento
                WHERE Seguimiento.UserIdSeguidor = ? AND Seguimiento.UserIdSeguido = Mascota.UserId))
          " . rh_sql_sin_bloqueados('Usuario.UserId', $userId) . '
     ) AS Fila
     LEFT JOIN MascotaAmistad
       ON MascotaAmistad.MascotaIdA = LEAST(Fila.MascotaId, ?) AND MascotaAmistad.MascotaIdB = GREATEST(Fila.MascotaId, ?)
     ORDER BY (Fila.Nivel IS NULL), COALESCE(MascotaAmistad.Puntos, 0) DESC, Fila.Nivel DESC, Fila.MascotaId DESC
     LIMIT 60'
);
$stmt->bind_param('iiiii', $mascotaId, $userId, $userId, $mascotaId, $mascotaId);
$stmt->execute();
$result = $stmt->get_result();

$vecinos = [];
while ($row = $result->fetch_assoc()) {
    $vecinos[] = rh_society_ficha($row, $userId) + ['amistad' => (int) ($row['Puntos'] ?? 0)];
}
$stmt->close();

json_success(['vecinos' => $vecinos]);
