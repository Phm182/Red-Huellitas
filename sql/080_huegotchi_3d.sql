-- HueGotchi en 3D: cómo se ve cada mascota (raza, color, edad y collar), en qué
-- lugar está, cuándo tomó agua y la acariciaron, y la amistad entre mascotas.
-- Apariencia NULL = todavía no la confirmó y el juego la adivina por su ficha.
-- Idempotente. Correr ANTES de desplegar los PHP que la usan.
SET NAMES utf8mb4;

SET @falta = (SELECT COUNT(*) = 0 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'MascotaJuego' AND COLUMN_NAME = 'Apariencia');
SET @sql = IF(@falta, 'ALTER TABLE MascotaJuego ADD COLUMN Apariencia VARCHAR(160) NULL AFTER AvatarPath', 'SELECT 1');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @falta = (SELECT COUNT(*) = 0 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'MascotaJuego' AND COLUMN_NAME = 'Lugar');
SET @sql = IF(@falta, 'ALTER TABLE MascotaJuego ADD COLUMN Lugar VARCHAR(20) NULL AFTER Apariencia', 'SELECT 1');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @falta = (SELECT COUNT(*) = 0 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'MascotaJuego' AND COLUMN_NAME = 'UltimoTomar');
SET @sql = IF(@falta, 'ALTER TABLE MascotaJuego ADD COLUMN UltimoTomar DATETIME NULL AFTER UltimoDormir', 'SELECT 1');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @falta = (SELECT COUNT(*) = 0 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'MascotaJuego' AND COLUMN_NAME = 'UltimoMimo');
SET @sql = IF(@falta, 'ALTER TABLE MascotaJuego ADD COLUMN UltimoMimo DATETIME NULL AFTER UltimoTomar', 'SELECT 1');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

-- La pareja va siempre con el id más chico en MascotaIdA.
CREATE TABLE IF NOT EXISTS MascotaAmistad (
    MascotaIdA INT UNSIGNED NOT NULL,
    MascotaIdB INT UNSIGNED NOT NULL,
    Puntos     INT UNSIGNED NOT NULL DEFAULT 0,
    Hoy        TINYINT UNSIGNED NOT NULL DEFAULT 0,
    Dia        DATE NOT NULL,
    CreatedAt  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (MascotaIdA, MascotaIdB),
    KEY IX_MascotaAmistad_B (MascotaIdB),
    CONSTRAINT FK_MascotaAmistad_A FOREIGN KEY (MascotaIdA) REFERENCES Mascota(MascotaId) ON DELETE CASCADE,
    CONSTRAINT FK_MascotaAmistad_B FOREIGN KEY (MascotaIdB) REFERENCES Mascota(MascotaId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
