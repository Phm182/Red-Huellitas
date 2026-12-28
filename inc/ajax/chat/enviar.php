<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/chat.php';
require_once __DIR__ . '/../../funciones/menores.php';
require_once __DIR__ . '/../../funciones/notificaciones.php';

$userId = rh_require_auth($conn);

$conversacionId = (int) ($_POST['conversacionId'] ?? 0);
$otroUserId = (int) ($_POST['userId'] ?? 0);
$texto = trim($_POST['texto'] ?? '');
$tipoPedido = $_POST['tipo'] ?? 'texto';
$tipo = in_array($tipoPedido, ['zumbido', 'sticker'], true) ? $tipoPedido : 'texto';

if ($conversacionId <= 0 && $otroUserId <= 0) {
    json_error('Falta conversacionId o userId');
}
if ($tipo === 'texto' && $texto === '') {
    json_error('El mensaje está vacío');
}
if (mb_strlen($texto) > 1000) {
    json_error('El mensaje es demasiado largo');
}
// En un sticker, `texto` es el id del dibujo, no un mensaje: se valida contra
// la lista blanca para que no entre cualquier cosa por ese campo.
if ($tipo === 'sticker' && !rh_sticker_valido($texto)) {
    json_error('Sticker desconocido');
}
// El zumbido no lleva texto propio: lo que se guarda es la marca, y la app
// dibuja el sacudón. Guardar algo permite que quede en el historial.
if ($tipo === 'zumbido') {
    $texto = '¡Zumbido!';
}

// Primer mensaje a alguien con quien todavía no hay charla: recién ahora nace
// la conversación (abrir.php no la crea, así que entrar a la pantalla y no
// escribir nada no deja rastro en el listado de nadie).
if ($conversacionId <= 0) {
    if ($otroUserId === $userId) {
        json_error('No podés chatear con vos mismo');
    }
    $stmt = $conn->prepare("SELECT UserId FROM Usuario WHERE UserId = ? AND Estado = 'A'");
    $stmt->bind_param('i', $otroUserId);
    $stmt->execute();
    $existeOtro = (bool) $stmt->get_result()->fetch_assoc();
    $stmt->close();
    if (!$existeOtro) {
        json_error('El usuario no existe', 404);
    }

    $permisoNuevo = rh_chat_permitido($conn, $userId, $otroUserId);
    if (!$permisoNuevo['ok'] && $permisoNuevo['motivo'] !== 'esperando_autorizacion') {
        json_error(rh_chat_motivo_texto($permisoNuevo['motivo']), 403);
    }

    if (rh_chat_fue_rechazado($conn, $userId, $otroUserId)) {
        json_error('Esta persona no aceptó tu solicitud de mensaje', 403);
    }

    $conversacionId = rh_chat_obtener_o_crear($conn, $userId, $otroUserId);

    // Igual que abrir.php: si hay un menor con tutor, queda la autorización
    // pendiente para que el adulto la vea.
    foreach ([$userId, $otroUserId] as $uid) {
        if (rh_es_menor($conn, $uid) && rh_tutor_de($conn, $uid) !== null) {
            rh_autorizacion_asegurar($conn, $conversacionId, $uid);
        }
    }
}

$estado = rh_chat_estado_participante($conn, $conversacionId, $userId);
if ($estado === null) {
    json_error('No participás de esta conversación', 403);
}

// ¡Acá también! Chequear sólo en abrir.php dejaría el bypass de pegarle directo
// a este endpoint con un conversacionId ya creado: la conversación existiría de
// antes (o de cuando ambos eran mayores) y el mensaje pasaría igual.
$otroPrevio = rh_chat_otro_participante($conn, $conversacionId, $userId);
if ($otroPrevio) {
    $permiso = rh_chat_permitido($conn, $userId, (int) $otroPrevio['userId'], $conversacionId);
    if (!$permiso['ok']) {
        json_error(rh_chat_motivo_texto($permiso['motivo']), 403);
    }
}

$stmt = $conn->prepare(
    'INSERT INTO Mensaje (ConversacionId, UserIdEmisor, Texto, Tipo) VALUES (?, ?, ?, ?)'
);
$stmt->bind_param('iiss', $conversacionId, $userId, $texto, $tipo);
$stmt->execute();
$mensajeId = (int) $stmt->insert_id;
$stmt->close();

$conn->query('UPDATE Conversacion SET UltimoMensajeEn = NOW() WHERE ConversacionId = ' . $conversacionId);

// El que escribe da por leído lo suyo: si no, su propio mensaje le contaría
// como no leído al recargar.
$stmt = $conn->prepare(
    'UPDATE ConversacionParticipante SET UltimaLecturaMensajeId = ? WHERE ConversacionId = ? AND UserId = ?'
);
$stmt->bind_param('iii', $mensajeId, $conversacionId, $userId);
$stmt->execute();
$stmt->close();

$otro = rh_chat_otro_participante($conn, $conversacionId, $userId);
if ($otro) {
    $estadoOtro = rh_chat_estado_participante($conn, $conversacionId, (int) $otro['userId']);
    // A una solicitud sin aceptar no se le manda push: sería exactamente el
    // spam que la bandeja intenta evitar. Igual queda el mensaje esperando.
    if ($estadoOtro === 'activa') {
        $stmt = $conn->prepare('SELECT NombreCompleto, Username FROM Usuario WHERE UserId = ?');
        $stmt->bind_param('i', $userId);
        $stmt->execute();
        $yo = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        $nombreYo = !empty($yo['Username']) ? '@' . $yo['Username'] : $yo['NombreCompleto'];

        // Push sí, fila de Notificacion no: el historial del chat es la
        // conversación misma, y guardarlo además como notificación llenaría la
        // campanita de ruido y contaría el mismo mensaje en dos badges.
        $stmt = $conn->prepare(
            "SELECT ExpoPushToken FROM Usuario WHERE UserId = ? AND ExpoPushToken IS NOT NULL AND ExpoPushToken <> ''"
        );
        $destinoId = (int) $otro['userId'];
        $stmt->bind_param('i', $destinoId);
        $stmt->execute();
        $tok = $stmt->get_result()->fetch_assoc();
        $stmt->close();

        if ($tok) {
            rh_enviar_push(
                [$tok['ExpoPushToken']],
                $nombreYo,
                $tipo === 'zumbido' ? 'Te mandó un zumbido' : $texto,
                ['ruta' => '/(app)/chat/' . $conversacionId]
            );
        }
    }
}

json_success([
    'mensajeId' => $mensajeId,
    'conversacionId' => $conversacionId,
    'tipo' => $tipo,
], 'Enviado', 201);
