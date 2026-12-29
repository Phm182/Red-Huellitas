<?php
/**
 * Mascotas de la gente que seguís, para invitarlas de visita en HueGotchi.
 *
 * Devuelve solo lo que hace falta para dibujarlas (nombre, especie, raza y la
 * apariencia que les puso su dueño). Seguir a alguien ya da permiso para ver
 * sus mascotas, también si la cuenta es privada; los bloqueos se respetan
 * para los dos lados.
 */
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/bloqueo.php';
require_once __DIR__ . '/../../funciones/juego.php';

$userId = rh_require_auth($conn);

if (!rh_usuario_verificado($conn, $userId)) {
    json_error('Necesitás tu cuenta verificada para jugar', 403);
}

$stmt = $conn->prepare(
    "SELECT Mascota.MascotaId, Mascota.Nombre, Mascota.Especie, Mascota.EdadAnios, Mascota.EdadMeses,
            COALESCE(RazaCatalogo.Nombre, Mascota.RazaTexto) AS RazaNombre,
            MascotaJuego.Apariencia, Usuario.Username, Usuario.NombreCompleto
     FROM Seguimiento
     JOIN Usuario ON Usuario.UserId = Seguimiento.UserIdSeguido AND Usuario.Estado = 'A'
     JOIN Mascota ON Mascota.UserId = Usuario.UserId AND Mascota.Estado = 'A'
     LEFT JOIN MascotaJuego ON MascotaJuego.MascotaId = Mascota.MascotaId
     LEFT JOIN RazaCatalogo ON RazaCatalogo.RazaId = Mascota.RazaId
     WHERE Seguimiento.UserIdSeguidor = ?
     " . rh_sql_sin_bloqueados('Usuario.UserId', $userId) . "
     ORDER BY MascotaJuego.StatsActualizadoEn DESC, Mascota.MascotaId DESC
     LIMIT 40"
);
$stmt->bind_param('i', $userId);
$stmt->execute();
$result = $stmt->get_result();

$mascotas = [];
while ($row = $result->fetch_assoc()) {
    $mascotas[] = [
        'mascotaId' => (int) $row['MascotaId'],
        'nombre' => $row['Nombre'],
        'especie' => $row['Especie'],
        'raza' => $row['RazaNombre'],
        'cachorro' => rh_juego_es_cachorro($row),
        'apariencia' => rh_juego_apariencia_guardada($row['Apariencia']),
        'duenio' => $row['Username'] !== null ? '@' . $row['Username'] : $row['NombreCompleto'],
    ];
}
$stmt->close();

json_success(['mascotas' => $mascotas]);
