-- ============================================================
-- Bloquear usuarios, eliminar la propia cuenta, revisión de tutelas
-- y pedidos vencidos.
-- Idempotente: se puede correr más de una vez sin error.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/077_bloqueo_baja_tutela.sql
--
-- IMPORTANTE: correr ANTES de desplegar los archivos PHP que la usan.
-- ============================================================

SET NAMES utf8mb4;

-- Quién bloqueó a quién. El efecto es para los dos lados (ninguno ve ni le
-- escribe al otro), pero sólo quien bloqueó puede desbloquear.
CREATE TABLE IF NOT EXISTS UsuarioBloqueo (
    UserIdBloqueador INT UNSIGNED NOT NULL,
    UserIdBloqueado  INT UNSIGNED NOT NULL,
    CreatedAt        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (UserIdBloqueador, UserIdBloqueado),
    KEY IX_Bloqueo_Bloqueado (UserIdBloqueado),
    CONSTRAINT FK_Bloqueo_Bloqueador FOREIGN KEY (UserIdBloqueador) REFERENCES Usuario(UserId) ON DELETE CASCADE,
    CONSTRAINT FK_Bloqueo_Bloqueado FOREIGN KEY (UserIdBloqueado) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Quién rechazó la solicitud de chat de quién. Rechazar borra la conversación,
-- y sin este registro la otra persona podía volver a escribir enseguida.
CREATE TABLE IF NOT EXISTS ChatRechazo (
    UserIdRechaza INT UNSIGNED NOT NULL,
    UserIdEmisor  INT UNSIGNED NOT NULL,
    CreatedAt     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (UserIdRechaza, UserIdEmisor),
    CONSTRAINT FK_ChatRechazo_Rechaza FOREIGN KEY (UserIdRechaza) REFERENCES Usuario(UserId) ON DELETE CASCADE,
    CONSTRAINT FK_ChatRechazo_Emisor FOREIGN KEY (UserIdEmisor) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Marca de baja voluntaria. Distingue "la borró su dueño" (datos anonimizados,
-- no se puede reactivar) de "la suspendió un admin" (Estado 'I' a secas).
SET @mig := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'EliminadoEn');
SET @sql := IF(@mig = 0,
    'ALTER TABLE Usuario ADD COLUMN EliminadoEn DATETIME NULL',
    'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- La tutela aceptada por las dos partes ya no queda activa sola: pasa a
-- 'en_revision' hasta que la moderación la aprueba.
ALTER TABLE Tutela
    MODIFY COLUMN Estado ENUM('pendiente','en_revision','aceptada','rechazada','revocada') NOT NULL DEFAULT 'pendiente';

-- Para encontrar rápido los pedidos de Mercado Pago que nadie pagó.
SET @mig := (SELECT COUNT(*) FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Pedido' AND INDEX_NAME = 'IX_Pedido_EstadoFecha');
SET @sql := IF(@mig = 0,
    'ALTER TABLE Pedido ADD INDEX IX_Pedido_EstadoFecha (Estado, MetodoPago, CreatedAt)',
    'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;
