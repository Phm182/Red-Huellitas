-- =============================================================================
-- Pasaje producción: migraciones 076 → 077
-- Base que ya tiene hasta la 075.
--
--   076_intentos_acceso.sql      límite de intentos de login
--   077_bloqueo_baja_tutela.sql  bloqueos, baja de cuenta, tutelas, pedidos vencidos
--
-- HACER ANTES UN BACKUP DE LA BASE. Correr ANTES de subir los archivos nuevos.
-- Es idempotente: si se corta por la mitad se puede volver a correr entero.
--
--   mysql --default-character-set=utf8mb4 -u USUARIO -p NOMBRE_BD < sql/pasaje_prod_076_a_077.sql
-- (o en phpMyAdmin: elegir la base → Importar → este archivo, juego de caracteres utf-8)
-- =============================================================================


-- ######## 076_intentos_acceso.sql ########

-- Límite de intentos para login y recuperación de contraseña.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/076_intentos_acceso.sql
--
-- Sin esto no había ningún tope: el código de recuperación tiene 6 dígitos
-- (1.000.000 de combinaciones) y se podía probar sin límite durante la hora
-- que dura, lo que alcanza para tomar una cuenta ajena conociendo sólo el
-- email. Lo mismo para adivinar contraseñas en el login.
--
-- Cada fila es un intento FALLIDO (o un pedido de código). Los endpoints
-- cuentan las filas recientes por (Tipo, Clave) y cortan con 429 al pasar el
-- tope. Si esta tabla no existe los endpoints siguen funcionando sin límite
-- (fallan abierto y lo dejan en el log): correr esta migración es lo que
-- activa la protección.

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS IntentoAcceso (
    IntentoId   BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Tipo        VARCHAR(30)  NOT NULL,   -- 'login' | 'reset_codigo' | 'reset_pedido'
    Clave       VARCHAR(190) NOT NULL,   -- email en minúsculas
    CreatedAt   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY IX_IntentoAcceso_Busqueda (Tipo, Clave, CreatedAt),
    KEY IX_IntentoAcceso_Limpieza (CreatedAt)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ######## 077_bloqueo_baja_tutela.sql ########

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


-- Control final: tiene que devolver 4.
SELECT COUNT(*) AS TablasNuevasMasColumna FROM (
    SELECT TABLE_NAME FROM information_schema.TABLES
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN ('IntentoAcceso', 'UsuarioBloqueo', 'ChatRechazo')
    UNION ALL
    SELECT COLUMN_NAME FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'EliminadoEn'
) AS c;
