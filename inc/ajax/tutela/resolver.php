<?php
/**
 * Acepta o rechaza una solicitud de tutela.
 *
 * Sólo puede resolverla quien NO la inició: si el menor la pidió, confirma el
 * tutor, y al revés. Sin esa regla cualquiera se auto-asignaría un tutor
 * inexistente y se destrabaría el chat solo.
 */
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/menores.php';
require_once __DIR__ . '/../../funciones/notificaciones.php';

$userId = rh_require_auth($conn);

$tutelaId = (int) ($_POST['tutelaId'] ?? 0);
$accion = trim($_POST['accion'] ?? '');

if ($tutelaId <= 0) {
    json_error('Falta tutelaId');
}
if (!in_array($accion, ['aceptar', 'rechazar'], true)) {
    json_error('Acción inválida');
}

$stmt = $conn->prepare('SELECT * FROM Tutela WHERE TutelaId = ?');
$stmt->bind_param('i', $tutelaId);
$stmt->execute();
$t = $stmt->get_result()->fetch_assoc();
$stmt->close();

if (!$t) {
    json_error('La solicitud no existe', 404);
}
if ($t['Estado'] !== 'pendiente') {
    json_error('Esa solicitud ya fue resuelta', 409);
}

$menorId = (int) $t['UserIdMenor'];
$tutorId = (int) $t['UserIdTutor'];

// Quien confirma es el lado opuesto al que inició.
$debeConfirmar = $t['IniciadaPor'] === 'menor' ? $tutorId : $menorId;
if ($userId !== $debeConfirmar) {
    json_error('No sos quien tiene que responder esta solicitud', 403);
}

// Aceptar no activa el vínculo: que las dos cuentas estén de acuerdo no prueba
// que el adulto sea responsable de ese menor (cualquiera podría convencer a un
// chico de aceptarlo). Queda en revisión y lo activa la moderación, con la
// identidad del adulto ya verificada — ver admin/tutela_resolver.php.
if ($accion === 'aceptar' && !rh_usuario_verificado($conn, $tutorId)) {
    json_error('El adulto responsable tiene que verificar su identidad antes de activar el vínculo', 403);
}
$nuevo = $accion === 'aceptar' ? 'en_revision' : 'rechazada';
$stmt = $conn->prepare('UPDATE Tutela SET Estado = ?, ResueltaEn = NOW() WHERE TutelaId = ?');
$stmt->bind_param('si', $nuevo, $tutelaId);
$stmt->execute();
$stmt->close();

$otro = $userId === $menorId ? $tutorId : $menorId;
rh_notificar(
    $conn,
    [$otro],
    'tutela_resuelta',
    'Vínculo familiar',
    $accion === 'aceptar' ? 'Aceptaron el vínculo. Lo revisa nuestro equipo antes de activarlo' : 'La solicitud fue rechazada',
    '/(app)/ajustes/familia',
    ['actorUserId' => $userId]
);

json_success(['tutelaId' => $tutelaId, 'estado' => $nuevo], $accion === 'aceptar' ? 'Vínculo aceptado. Queda en revisión de nuestro equipo' : 'Solicitud rechazada');
