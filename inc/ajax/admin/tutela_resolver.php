<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/menores.php';
require_once __DIR__ . '/../../funciones/notificaciones.php';

$adminId = rh_require_admin($conn);

$tutelaId = (int) ($_POST['tutelaId'] ?? 0);
$accion = trim((string) ($_POST['accion'] ?? ''));
if ($tutelaId <= 0) {
    json_error('Falta tutelaId');
}
if (!in_array($accion, ['aprobar', 'rechazar'], true)) {
    json_error('Acción inválida');
}

$conn->begin_transaction();
$stmt = $conn->prepare('SELECT * FROM Tutela WHERE TutelaId = ? FOR UPDATE');
$stmt->bind_param('i', $tutelaId);
$stmt->execute();
$t = $stmt->get_result()->fetch_assoc();
$stmt->close();
if (!$t) {
    $conn->rollback();
    json_error('El vínculo no existe', 404);
}
if ($t['Estado'] !== 'en_revision') {
    $conn->rollback();
    json_error('Ese vínculo ya no está en revisión', 409);
}

$menorId = (int) $t['UserIdMenor'];
$tutorId = (int) $t['UserIdTutor'];

if ($accion === 'aprobar') {
    if (in_array($adminId, [$menorId, $tutorId], true)) {
        $conn->rollback();
        json_error('No podés aprobar un vínculo en el que participás: lo tiene que revisar otro administrador', 403);
    }
    if (!rh_usuario_verificado($conn, $tutorId)) {
        $conn->rollback();
        json_error('El adulto no tiene la identidad verificada', 409);
    }
    rh_tutela_activar($conn, $tutelaId, $menorId, $tutorId);
    $nuevo = 'aceptada';
} else {
    $stmt = $conn->prepare("UPDATE Tutela SET Estado = 'rechazada', ResueltaEn = NOW() WHERE TutelaId = ?");
    $stmt->bind_param('i', $tutelaId);
    $stmt->execute();
    $stmt->close();
    $nuevo = 'rechazada';
}
$conn->commit();

rh_notificar(
    $conn,
    [$menorId, $tutorId],
    'tutela_resuelta',
    'Vínculo familiar',
    $nuevo === 'aceptada' ? 'Revisamos el vínculo y ya quedó activo' : 'No pudimos aprobar el vínculo familiar',
    '/(app)/ajustes/familia'
);

json_success(['tutelaId' => $tutelaId, 'estado' => $nuevo], $nuevo === 'aceptada' ? 'Vínculo aprobado' : 'Vínculo rechazado');
