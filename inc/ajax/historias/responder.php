<?php
/**
 * Responder directamente al autor de una historia.
 *
 * No se puede responder la propia: no tiene sentido y ensuciaría la bandeja
 * del autor con mensajes suyos.
 */
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/push.php';
require_once __DIR__ . '/../../funciones/notificaciones.php';
require_once __DIR__ . '/../../funciones/chat.php';
require_once __DIR__ . '/../../funciones/menores.php';
require_once __DIR__ . '/../../funciones/privacidad.php';

$userId = rh_require_auth($conn);

$historiaId = (int) ($_POST['historiaId'] ?? 0);
$texto = trim($_POST['texto'] ?? '');

if ($historiaId <= 0) {
    json_error('Falta historiaId');
}
if ($texto === '') {
    json_error('Escribí un mensaje');
}
if (mb_strlen($texto) > 500) {
    json_error('El mensaje no puede superar los 500 caracteres');
}

$stmt = $conn->prepare(
    "SELECT Historia.HistoriaId, Historia.UserId, Historia.TipoMedia, Historia.MediaPath,
            Usuario.ExpoPushToken, autor.NombreCompleto AS QuienResponde
     FROM Historia
     JOIN Usuario ON Usuario.UserId = Historia.UserId
     JOIN Usuario autor ON autor.UserId = ?
     WHERE Historia.HistoriaId = ? AND Historia.Estado = 'A' AND Historia.ExpiraEn > NOW()"
);
$stmt->bind_param('ii', $userId, $historiaId);
$stmt->execute();
$historia = $stmt->get_result()->fetch_assoc();
$stmt->close();

if (!$historia) {
    json_error('Esta historia ya no está disponible', 404);
}
if ((int) $historia['UserId'] === $userId) {
    json_error('No podés responder tu propia historia');
}
// Misma regla que historias/reaccionar.php: la historia de una cuenta privada
// que no seguís no se puede responder.
if (!rh_puede_ver_perfil($conn, $userId, (int) $historia['UserId'])) {
    json_error('Esta historia ya no está disponible', 404);
}
// Responder una historia es escribirle a su autor. Si alguno de los dos es
// menor de 13 aplica la misma puerta que el chat: antes la respuesta se
// guardaba igual (el menor la veía) aunque el chat estuviera bloqueado.
$permisoMenores = rh_chat_permitido($conn, $userId, (int) $historia['UserId']);
if (!$permisoMenores['ok']) {
    json_error(rh_chat_motivo_texto($permisoMenores['motivo']), 403, ['motivo' => $permisoMenores['motivo']]);
}

$stmt = $conn->prepare('INSERT INTO HistoriaRespuesta (HistoriaId, UserId, Texto) VALUES (?, ?, ?)');
$stmt->bind_param('iis', $historiaId, $userId, $texto);
$stmt->execute();
$stmt->close();

// La respuesta también queda en la charla con el autor, con la miniatura de la
// historia, para poder seguir la conversación desde el chat.
rh_chat_mensaje_de_historia($conn, $userId, $historia, 'historia', $texto);

if (!empty($historia['ExpoPushToken'])) {
    try {
        rh_notificar(
            $conn,
            [(int) $historia['UserId']],
            'historia_respuesta',
            'Respondieron tu Huellita',
            sprintf('%s: %s', $historia['QuienResponde'], mb_substr($texto, 0, 80)),
            '/(app)/historias/ver/' . (int) $historia['UserId'],
            ['actorUserId' => $userId]
        );
    } catch (Throwable $e) {
        error_log('historias/responder.php: ' . $e->getMessage());
    }
}

json_success(null, 'Respuesta enviada', 201);
