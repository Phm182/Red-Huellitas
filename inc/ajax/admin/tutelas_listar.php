<?php
require_once __DIR__ . '/../../funciones/bd.php';
require_once __DIR__ . '/../../funciones/respuesta.php';
require_once __DIR__ . '/../../funciones/auth.php';
require_once __DIR__ . '/../../funciones/menores.php';

rh_require_admin($conn);

$res = $conn->query(
    "SELECT t.TutelaId, t.IniciadaPor, t.CreatedAt, t.ResueltaEn,
            m.UserId AS MenorId, m.NombreCompleto AS MenorNombre, m.Username AS MenorUsuario,
            m.Email AS MenorEmail, m.FechaNacimiento AS MenorNacimiento, m.CreatedAt AS MenorAlta,
            u.UserId AS TutorId, u.NombreCompleto AS TutorNombre, u.Username AS TutorUsuario,
            u.Email AS TutorEmail, u.CreatedAt AS TutorAlta,
            v.EstadoRevision, v.NombreExtraido
       FROM Tutela t
       JOIN Usuario m ON m.UserId = t.UserIdMenor
       JOIN Usuario u ON u.UserId = t.UserIdTutor
       LEFT JOIN UsuarioVerificacion v ON v.UserId = t.UserIdTutor
      WHERE t.Estado = 'en_revision' AND m.Estado = 'A' AND u.Estado = 'A'
      ORDER BY t.ResueltaEn ASC LIMIT 100"
);
$items = [];
while ($f = $res->fetch_assoc()) {
    $items[] = [
        'tutelaId' => (int) $f['TutelaId'],
        'iniciadaPor' => $f['IniciadaPor'],
        'creadaEn' => $f['CreatedAt'],
        'menor' => [
            'userId' => (int) $f['MenorId'],
            'nombre' => $f['MenorNombre'],
            'usuario' => $f['MenorUsuario'],
            'email' => $f['MenorEmail'],
            'edad' => rh_edad_de($conn, (int) $f['MenorId']),
            'altaEn' => $f['MenorAlta'],
        ],
        'tutor' => [
            'userId' => (int) $f['TutorId'],
            'nombre' => $f['TutorNombre'],
            'usuario' => $f['TutorUsuario'],
            'email' => $f['TutorEmail'],
            'edad' => rh_edad_de($conn, (int) $f['TutorId']),
            'altaEn' => $f['TutorAlta'],
            'verificado' => $f['EstadoRevision'] === 'aprobado',
            'nombreDni' => $f['NombreExtraido'],
        ],
    ];
}

json_success(['items' => $items]);
