<?php
/**
 * La partida de una mascota propia y quiénes pasaron de visita desde la última
 * vez. `datos` es null si todavía no se mudó. Las visitas se avisan una sola vez.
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
$mascota = $mascotaId > 0 ? rh_society_propia($conn, $mascotaId, $userId) : null;
if ($mascota === null) {
    json_error('No tenés acceso a esta mascota', 403);
}

$stmt = $conn->prepare(
    "SELECT SocietyVisita.VisitanteId, MAX(SocietyVisita.Dia) AS Dia, SUM(SocietyVisita.Cosas) AS Cosas,
            GROUP_CONCAT(SocietyVisita.Regalo) AS Regalos,
            Mascota.Nombre, Usuario.Username, Usuario.NombreCompleto, MascotaJuego.Apariencia
     FROM SocietyVisita
     JOIN Mascota ON Mascota.MascotaId = SocietyVisita.VisitanteId AND Mascota.Estado = 'A'
     JOIN Usuario ON Usuario.UserId = Mascota.UserId AND Usuario.Estado = 'A'
     LEFT JOIN MascotaJuego ON MascotaJuego.MascotaId = Mascota.MascotaId
     WHERE SocietyVisita.MascotaId = ? AND SocietyVisita.Vista = 0
     " . rh_sql_sin_bloqueados('Usuario.UserId', $userId) . "
     GROUP BY SocietyVisita.VisitanteId, Mascota.Nombre, Usuario.Username, Usuario.NombreCompleto, MascotaJuego.Apariencia
     ORDER BY Dia DESC
     LIMIT 12"
);
$stmt->bind_param('i', $mascotaId);
$stmt->execute();
$visitas = [];
foreach ($stmt->get_result()->fetch_all(MYSQLI_ASSOC) as $v) {
    $visitas[] = [
        'mascotaId' => (int) $v['VisitanteId'],
        'nombre' => $v['Nombre'],
        'duenio' => $v['Username'] !== null ? '@' . $v['Username'] : $v['NombreCompleto'],
        'apariencia' => rh_juego_apariencia_guardada($v['Apariencia']),
        'cosas' => (int) $v['Cosas'],
        'regalos' => $v['Regalos'] === null ? [] : explode(',', $v['Regalos']),
    ];
}
$stmt->close();

if ($visitas) {
    $stmt = $conn->prepare('UPDATE SocietyVisita SET Vista = 1 WHERE MascotaId = ? AND Vista = 0');
    $stmt->bind_param('i', $mascotaId);
    $stmt->execute();
    $stmt->close();
}

json_success([
    'mascota' => rh_society_ficha($mascota, $userId),
    'version' => (int) ($mascota['Version'] ?? 0),
    'datos' => $mascota['Datos'] === null ? null : json_decode($mascota['Datos']),
    'visitas' => $visitas,
]);
