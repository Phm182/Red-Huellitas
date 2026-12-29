-- HueSociety: la casa de cada mascota y las visitas entre casas.
-- Idempotente. Correr ANTES de desplegar los PHP que la usan.
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS SocietyCasa (
    MascotaId INT UNSIGNED NOT NULL,
    Datos     MEDIUMTEXT NOT NULL COMMENT 'Partida en JSON, ya pasada por rh_society_limpiar()',
    Nivel     SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    Huesos    INT UNSIGNED NOT NULL DEFAULT 0,
    Version   INT UNSIGNED NOT NULL DEFAULT 1 COMMENT 'Sube en cada guardado: evita que un teléfono pise lo jugado en otro',
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (MascotaId),
    CONSTRAINT FK_SocietyCasa_Mascota FOREIGN KEY (MascotaId) REFERENCES Mascota(MascotaId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Una fila por día y por pareja: quién pasó por la casa, qué hizo y qué dejó.
CREATE TABLE IF NOT EXISTS SocietyVisita (
    MascotaId   INT UNSIGNED NOT NULL COMMENT 'La dueña de casa',
    VisitanteId INT UNSIGNED NOT NULL,
    Dia         DATE NOT NULL,
    Cosas       TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Cuántas cosas hicieron juntas',
    Regalo      VARCHAR(20) NULL,
    Vista       TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'La dueña de casa ya se enteró',
    CreatedAt   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (MascotaId, VisitanteId, Dia),
    KEY IX_SocietyVisita_Visitante (VisitanteId),
    CONSTRAINT FK_SocietyVisita_Casa FOREIGN KEY (MascotaId) REFERENCES Mascota(MascotaId) ON DELETE CASCADE,
    CONSTRAINT FK_SocietyVisita_Visitante FOREIGN KEY (VisitanteId) REFERENCES Mascota(MascotaId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
