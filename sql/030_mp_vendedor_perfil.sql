-- Perfil visible de la cuenta MP del vendedor + tema del callback OAuth.
-- Idempotente: sólo agrega las columnas que falten.
-- mysql -u root huellitas < sql/030_mp_vendedor_perfil.sql

SET NAMES utf8mb4;

SET @mig := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioMpCuenta' AND COLUMN_NAME = 'MpNombre');
SET @sql := IF(@mig = 0, 'ALTER TABLE UsuarioMpCuenta ADD COLUMN MpNombre VARCHAR(200) NULL AFTER MpEmail', 'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @mig := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioMpCuenta' AND COLUMN_NAME = 'MpTelefono');
SET @sql := IF(@mig = 0, 'ALTER TABLE UsuarioMpCuenta ADD COLUMN MpTelefono VARCHAR(40) NULL AFTER MpNombre', 'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @mig := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioMpOauthPendiente' AND COLUMN_NAME = 'Theme');
SET @sql := IF(@mig = 0, 'ALTER TABLE UsuarioMpOauthPendiente ADD COLUMN Theme VARCHAR(10) NOT NULL DEFAULT ''light'' AFTER UserId', 'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;
