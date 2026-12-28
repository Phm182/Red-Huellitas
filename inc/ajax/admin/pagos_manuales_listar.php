<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';

/* Pagos de suscripción por transferencia que esperan que un admin los confirme. */
rh_require_admin($conn);

$res = $conn->query(
    "SELECT s.SolicitudId, s.CreatedAt, p.Nombre AS PlanNombre, p.MontoMensual,
            u.UserId, u.NombreCompleto, u.Username, u.Email, u.WhatsappNumero
       FROM SuscripcionSolicitudManual s
       JOIN SuscripcionPlan p ON p.PlanId = s.PlanId
       JOIN Usuario u ON u.UserId = s.UserId
      WHERE s.Estado = 'pendiente' AND u.Estado = 'A'
      ORDER BY s.SolicitudId ASC LIMIT 100"
);
$items = [];
while ($f = $res->fetch_assoc()) {
    $items[] = [
        'solicitudId' => (int) $f['SolicitudId'],
        'creadaEn' => $f['CreatedAt'],
        'planNombre' => $f['PlanNombre'],
        'monto' => (float) $f['MontoMensual'],
        'usuario' => [
            'userId' => (int) $f['UserId'],
            'nombre' => $f['NombreCompleto'],
            'username' => $f['Username'],
            'email' => $f['Email'],
            'whatsapp' => $f['WhatsappNumero'],
        ],
    ];
}

json_success(['items' => $items]);
