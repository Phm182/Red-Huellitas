<?php
/**
 * Baja definitiva de una cuenta pedida por su dueño.
 *
 * No se borra la fila de Usuario: de ella cuelgan pedidos, comprobantes,
 * mensajes y denuncias que también son de otra gente. Se hace lo que piden las
 * tiendas y la ley de datos personales: todo dato que identifique a la persona
 * se borra o se anonimiza, sus archivos se eliminan del disco, y su contenido
 * deja de ser visible.
 *
 * Lo único que se conserva con el UserId anónimo son los pedidos (respaldo de
 * una compraventa con otra persona) y las denuncias en su contra.
 */
require_once __DIR__ . '/uploads.php';

/** Pedidos en curso que impiden darse de baja (hay otra persona esperando). */
function rh_baja_pedidos_abiertos(mysqli $conn, int $userId): int
{
    $stmt = $conn->prepare(
        "SELECT COUNT(*) AS N FROM Pedido
          WHERE (CompradorUserId = ? OR VendedorUserId = ?) AND Estado IN ('pagado', 'coordinando', 'pendiente')"
    );
    $stmt->bind_param('ii', $userId, $userId);
    $stmt->execute();
    $n = (int) $stmt->get_result()->fetch_assoc()['N'];
    $stmt->close();
    return $n;
}

function rh_baja_cuenta(mysqli $conn, int $userId): void
{
    $publicos = [];  // rutas relativas a uploads/
    $privados = [];  // rutas relativas a inc/storage/

    $juntar = static function (string $sql) use ($conn, $userId): array {
        $stmt = $conn->prepare($sql);
        $stmt->bind_param('i', $userId);
        $stmt->execute();
        $filas = $stmt->get_result()->fetch_all(MYSQLI_NUM);
        $stmt->close();
        $rutas = [];
        foreach ($filas as $fila) {
            foreach ($fila as $ruta) {
                if (is_string($ruta) && $ruta !== '') {
                    $rutas[] = $ruta;
                }
            }
        }
        return $rutas;
    };

    foreach ([
        'SELECT AvatarPath FROM Usuario WHERE UserId = ?',
        'SELECT VideoPath FROM Post WHERE UserId = ?',
        'SELECT f.Path FROM PostFoto f JOIN Post p ON p.PostId = f.PostId WHERE p.UserId = ?',
        'SELECT MediaPath FROM Historia WHERE UserId = ?',
        'SELECT BannerPath FROM Mascota WHERE UserId = ?',
        'SELECT f.Path FROM MascotaFoto f JOIN Mascota m ON m.MascotaId = f.MascotaId WHERE m.UserId = ?',
        'SELECT AvatarPath FROM MascotaJuego WHERE UserId = ?',
        'SELECT f.Path FROM AdopcionFoto f JOIN Adopcion a ON a.AdopcionId = f.AdopcionId WHERE a.UserId = ?',
        'SELECT f.Path FROM PerdidoFoto f JOIN Perdido p ON p.PerdidoId = f.PerdidoId WHERE p.UserId = ?',
        'SELECT f.Path FROM TransitoFoto f JOIN Transito t ON t.TransitoId = f.TransitoId WHERE t.UserId = ?',
        'SELECT f.Path FROM DonacionFoto f JOIN Donacion d ON d.DonacionId = f.DonacionId WHERE d.UserId = ?',
        'SELECT f.Path FROM ProductoFoto f JOIN Producto p ON p.ProductoId = f.ProductoId WHERE p.UserId = ?',
    ] as $sql) {
        $publicos = array_merge($publicos, $juntar($sql));
    }
    $privados = array_merge(
        array_map(
            static fn(string $r): string => "verificacion/$userId/" . basename($r),
            $juntar('SELECT DniFrentePath, DniDorsoPath, SelfiePath FROM UsuarioVerificacion WHERE UserId = ?')
        ),
        $juntar("SELECT CONCAT('carnets/', MascotaId, '/', CarnetVacunasPath) FROM Mascota
                  WHERE UserId = ? AND CarnetVacunasPath IS NOT NULL")
    );

    $conn->begin_transaction();
    try {
        // 1. Se va del todo: sesiones, credenciales, documentos, vínculos, avisos.
        foreach ([
            'DELETE FROM UsuarioSesion WHERE UserId = ?',
            'DELETE FROM PasswordReset WHERE UserId = ?',
            'DELETE FROM UsuarioVerificacion WHERE UserId = ?',
            'DELETE FROM UsuarioMpCuenta WHERE UserId = ?',
            'DELETE FROM UsuarioMpOauthPendiente WHERE UserId = ?',
            'DELETE FROM Seguimiento WHERE UserIdSeguidor = ?',
            'DELETE FROM Seguimiento WHERE UserIdSeguido = ?',
            'DELETE FROM SolicitudSeguimiento WHERE UserIdSolicitante = ?',
            'DELETE FROM SolicitudSeguimiento WHERE UserIdDestino = ?',
            'DELETE FROM Notificacion WHERE UserId = ?',
            'DELETE FROM AdopcionFavorito WHERE UserId = ?',
            'DELETE FROM ProductoFavorito WHERE UserId = ?',
            'DELETE FROM HuePlayFavorito WHERE UserId = ?',
            'DELETE FROM PostReaccion WHERE UserId = ?',
            'DELETE FROM HistoriaReaccion WHERE UserId = ?',
            'DELETE FROM HistoriaVista WHERE UserId = ?',
            'DELETE FROM HistoriaEncuestaVoto WHERE UserId = ?',
            'DELETE FROM HistoriaPreguntaRespuesta WHERE UserId = ?',
            'DELETE FROM HistoriaRespuesta WHERE UserId = ?',
            'DELETE FROM TransitoInteres WHERE UserId = ?',
            'DELETE FROM DonacionInteres WHERE UserId = ?',
            'DELETE FROM MascotaCarnetAcceso WHERE UserId = ?',
            'DELETE FROM MapaCargaUsuarioDia WHERE UserId = ?',
            'DELETE ci FROM CarritoItem ci JOIN Carrito c ON c.CarritoId = ci.CarritoId WHERE c.UserId = ?',
            'DELETE FROM Tutela WHERE UserIdMenor = ?',
            'DELETE FROM Tutela WHERE UserIdTutor = ?',
            'DELETE FROM EquipoMiembro WHERE UserId = ?',
            // Respuestas de postulaciones: dirección, composición del hogar, etc.
            'DELETE r FROM AdopcionRespuesta r JOIN AdopcionPostulacion p
                ON p.AdopcionPostulacionId = r.AdopcionPostulacionId WHERE p.UserId = ?',
            'DELETE FROM AdopcionPostulacion WHERE UserId = ?',
        ] as $sql) {
            $stmt = $conn->prepare($sql);
            $stmt->bind_param('i', $userId);
            $stmt->execute();
            $stmt->close();
        }

        // 2. Contenido propio: fuera de la vista y sin texto ni ubicación.
        foreach ([
            "UPDATE Post SET Estado = 'I', Texto = NULL, VideoPath = NULL WHERE UserId = ?",
            "UPDATE Comentario SET Estado = 'I', Texto = '' WHERE UserId = ?",
            "UPDATE Historia SET Estado = 'I' WHERE UserId = ?",
            "UPDATE Mascota SET Estado = 'I', DescripcionTexto = NULL, BannerPath = NULL, CarnetVacunasPath = NULL, DisponibleParaMatch = 0 WHERE UserId = ?",
            "UPDATE Adopcion SET Estado = 'I', Descripcion = '', ZonaDescripcion = '', ZonaLat = 0, ZonaLng = 0 WHERE UserId = ?",
            "UPDATE Perdido SET Estado = 'I', Descripcion = '', UltimoLugarDescripcion = '', UltimoLugarLat = 0, UltimoLugarLng = 0 WHERE UserId = ?",
            "UPDATE Transito SET Estado = 'I', Descripcion = '', ZonaDescripcion = '', ZonaLat = 0, ZonaLng = 0 WHERE UserId = ?",
            "UPDATE Donacion SET Estado = 'I', Descripcion = '', ZonaDescripcion = '', ZonaLat = 0, ZonaLng = 0 WHERE UserId = ?",
            "UPDATE Campania SET Estado = 'I' WHERE UserId = ? AND EquipoId IS NULL",
            "UPDATE Producto SET Estado = 'I', Descripcion = '', ZonaDescripcion = '', ZonaLat = 0, ZonaLng = 0 WHERE UserId = ?",
            "UPDATE Veterinaria SET Estado = 'I', Telefono = NULL, WhatsappNumero = NULL, Direccion = NULL WHERE UserId = ?",
            "UPDATE Mensaje SET Texto = '' WHERE UserIdEmisor = ?",
            "UPDATE MatchMensaje SET Texto = '' WHERE UserIdEmisor = ?",
            'DELETE f FROM PostFoto f JOIN Post p ON p.PostId = f.PostId WHERE p.UserId = ?',
            'DELETE f FROM MascotaFoto f JOIN Mascota m ON m.MascotaId = f.MascotaId WHERE m.UserId = ?',
            'DELETE f FROM AdopcionFoto f JOIN Adopcion a ON a.AdopcionId = f.AdopcionId WHERE a.UserId = ?',
            'DELETE f FROM PerdidoFoto f JOIN Perdido p ON p.PerdidoId = f.PerdidoId WHERE p.UserId = ?',
            'DELETE f FROM TransitoFoto f JOIN Transito t ON t.TransitoId = f.TransitoId WHERE t.UserId = ?',
            'DELETE f FROM DonacionFoto f JOIN Donacion d ON d.DonacionId = f.DonacionId WHERE d.UserId = ?',
            'DELETE f FROM ProductoFoto f JOIN Producto p ON p.ProductoId = f.ProductoId WHERE p.UserId = ?',
        ] as $sql) {
            $stmt = $conn->prepare($sql);
            $stmt->bind_param('i', $userId);
            $stmt->execute();
            $stmt->close();
        }

        // 3. La fila de Usuario queda vacía de datos personales. El email se
        // reemplaza por uno imposible: así el real queda libre para registrarse
        // de nuevo y el UNIQUE se respeta.
        $stmt = $conn->prepare(
            "UPDATE Usuario SET
                Email = CONCAT('eliminado-', UserId, '@invalid'),
                PasswordHash = NULL, GoogleSub = NULL, NombreCompleto = 'Cuenta eliminada', Username = NULL,
                ZonaLat = NULL, ZonaLng = NULL, ZonaDescripcion = NULL, Direccion = NULL,
                WhatsappNumero = NULL, WhatsappVisibilidad = 'privada', AvatarPath = NULL, MensajePersonal = NULL,
                FechaNacimiento = NULL, ExpoPushToken = NULL, SuscripcionMpId = NULL, Rol = 'usuario',
                Estado = 'I', EliminadoEn = NOW()
             WHERE UserId = ?"
        );
        $stmt->bind_param('i', $userId);
        $stmt->execute();
        $stmt->close();

        $conn->commit();
    } catch (Throwable $e) {
        $conn->rollback();
        throw $e;
    }

    // Los archivos se borran recién con la base confirmada: si algo fallara
    // antes, la cuenta sigue entera en vez de quedar con las fotos rotas.
    rh_baja_borrar_archivos(realpath(__DIR__ . '/../../uploads') ?: '', $publicos);
    rh_baja_borrar_archivos(realpath(__DIR__ . '/../storage') ?: '', $privados);
}

/** Borra archivos asegurándose de no salir nunca de la carpeta base. */
function rh_baja_borrar_archivos(string $base, array $rutas): void
{
    if ($base === '') {
        return;
    }
    foreach ($rutas as $ruta) {
        $real = realpath($base . '/' . ltrim($ruta, '/'));
        if ($real !== false && is_file($real) && str_starts_with($real, $base . DIRECTORY_SEPARATOR)) {
            @unlink($real);
        }
    }
}
