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
