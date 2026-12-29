-- =============================================================================
-- Red Huellitas — schema completo (001 … 081)
--
-- ARCHIVO GENERADO — no editar a mano.
-- Se regenera con:  php inc/cli/build_schema.php
-- Si agregás una migración a sql/, volvé a correr eso y commiteá el resultado.
--
-- Última generación: 2026-12-29  ·  Migraciones incluidas: 81
--
-- Sirve para crear la base desde cero con la versión final del esquema:
--   mysql --default-character-set=utf8mb4 -u root < sql/000_todo_schema.sql
--
-- ⚠️ Correr SIEMPRE con --default-character-set=utf8mb4. El cliente de MySQL
--    asume latin1 y sin eso los acentos de los seeds entran rotos.
-- =============================================================================

CREATE DATABASE IF NOT EXISTS huellitas
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE huellitas;

SET NAMES utf8mb4;

-- -----------------------------------------------------------------------------
-- 001_fase1_schema.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 1: Setup & Autenticación
-- Ejecutar contra la base `huellitas` (ya debe existir, ver inc/funciones/bd.php)
-- mysql -u root huellitas < sql/001_fase1_schema.sql

SET NAMES utf8mb4;

-- ============================================================
-- Usuario
-- ============================================================
CREATE TABLE IF NOT EXISTS Usuario (
    UserId              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Email               VARCHAR(190) NOT NULL,
    PasswordHash        VARCHAR(255) NULL,
    GoogleSub           VARCHAR(64) NULL,
    NombreCompleto      VARCHAR(150) NOT NULL,
    Username            VARCHAR(30) NULL,
    ZonaLat             DECIMAL(10,7) NULL,
    ZonaLng             DECIMAL(10,7) NULL,
    ZonaDescripcion     VARCHAR(150) NULL,
    WhatsappNumero      VARCHAR(20) NULL,
    AvatarPath          VARCHAR(255) NULL,
    OnboardingCompleto  CHAR(1) NOT NULL DEFAULT 'N',
    AceptoClausulaAntiCriaderos TINYINT(1) NOT NULL DEFAULT 0,
    AceptoClausulaFecha DATETIME NULL,
    Rol                 VARCHAR(20) NOT NULL DEFAULT 'usuario',
    Estado              CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_Usuario_Email (Email),
    UNIQUE KEY UQ_Usuario_Username (Username),
    UNIQUE KEY UQ_Usuario_GoogleSub (GoogleSub),
    KEY IX_Usuario_Estado (Estado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- UsuarioSesion (bearer tokens)
-- ============================================================
CREATE TABLE IF NOT EXISTS UsuarioSesion (
    SesionId        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId          INT UNSIGNED NOT NULL,
    Token           CHAR(64) NOT NULL,
    Dispositivo     VARCHAR(150) NULL,
    ExpiraEn        DATETIME NOT NULL,
    RevocadoEn      DATETIME NULL,
    CreatedAt       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_Sesion_Token (Token),
    KEY IX_Sesion_User (UserId),
    CONSTRAINT FK_Sesion_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- UsuarioVerificacion (DNI frente/dorso + selfie)
-- ============================================================
CREATE TABLE IF NOT EXISTS UsuarioVerificacion (
    VerificacionId   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId           INT UNSIGNED NOT NULL,
    DniFrentePath    VARCHAR(255) NULL,
    DniDorsoPath     VARCHAR(255) NULL,
    SelfiePath       VARCHAR(255) NULL,
    EstadoRevision   VARCHAR(20) NOT NULL DEFAULT 'pendiente',
    MotivoRechazo    VARCHAR(255) NULL,
    AutoScore          DECIMAL(4,3) NULL,
    FaceMatchScore     DECIMAL(4,3) NULL,
    AutoMetodo         VARCHAR(40) NULL,
    AutoDetalle        TEXT NULL,
    DniNumeroExtraido  VARCHAR(20) NULL,
    NombreExtraido     VARCHAR(150) NULL,
    KycExternoId       VARCHAR(100) NULL,
    KycEstado          VARCHAR(40) NULL,
    RevisadoPor      INT UNSIGNED NULL,
    RevisadoEn       DATETIME NULL,
    CreatedAt        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_Verificacion_User (UserId),
    CONSTRAINT FK_Verificacion_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- ReporteSolicitud (botón flotante Reportar/Solicitar)
-- ============================================================
CREATE TABLE IF NOT EXISTS ReporteSolicitud (
    ReporteId       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId          INT UNSIGNED NOT NULL,
    Tipo            ENUM('mejora','falla') NOT NULL,
    Detalle         TEXT NOT NULL,
    PantallaOrigen  VARCHAR(100) NULL,
    EstadoRevision  VARCHAR(20) NOT NULL DEFAULT 'pendiente',
    CreatedAt       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY IX_Reporte_User (UserId),
    KEY IX_Reporte_Tipo (Tipo),
    CONSTRAINT FK_Reporte_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Denuncia (sistema anti-criaderos: denunciar usuario/publicación)
-- ============================================================
CREATE TABLE IF NOT EXISTS Denuncia (
    DenunciaId        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserIdDenunciante INT UNSIGNED NOT NULL,
    UserIdDenunciado  INT UNSIGNED NOT NULL,
    PostId            INT UNSIGNED NULL,
    Motivo            VARCHAR(50) NOT NULL,
    Detalle           TEXT NULL,
    EstadoRevision    VARCHAR(20) NOT NULL DEFAULT 'pendiente',
    CreatedAt         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY IX_Denuncia_Denunciado (UserIdDenunciado),
    KEY IX_Denuncia_Denunciante (UserIdDenunciante),
    CONSTRAINT FK_Denuncia_Denunciante FOREIGN KEY (UserIdDenunciante) REFERENCES Usuario(UserId),
    CONSTRAINT FK_Denuncia_Denunciado FOREIGN KEY (UserIdDenunciado) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 002_fase2_mascotas_social.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 2: Perfiles & "Mis Mascotas"
-- mysql -u root huellitas < sql/002_fase2_mascotas_social.sql

SET NAMES utf8mb4;

-- ============================================================
-- RazaCatalogo (catálogo curado por especie + fallback a texto libre en Mascota.RazaTexto)
-- ============================================================
CREATE TABLE IF NOT EXISTS RazaCatalogo (
    RazaId    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Especie   ENUM('perro','gato','otro') NOT NULL,
    Nombre    VARCHAR(60) NOT NULL,
    UNIQUE KEY UQ_Raza (Especie, Nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO RazaCatalogo (Especie, Nombre) VALUES
('perro','Sin raza'),
('perro','Mestizo'),
('perro','Labrador Retriever'),
('perro','Golden Retriever'),
('perro','Caniche'),
('perro','Bulldog Francés'),
('perro','Bulldog Inglés'),
('perro','Chihuahua'),
('perro','Pastor Alemán'),
('perro','Boxer'),
('perro','Beagle'),
('perro','Dálmata'),
('perro','Dogo Argentino'),
('perro','Cocker Spaniel'),
('perro','Salchicha (Dachshund)'),
('perro','Husky Siberiano'),
('perro','Pug'),
('perro','Rottweiler'),
('perro','Shih Tzu'),
('perro','Yorkshire Terrier'),
('perro','Border Collie'),
('gato','Sin raza'),
('gato','Mestizo / Común Europeo'),
('gato','Atigrado Marrón'),
('gato','Atigrado Gris'),
('gato','Siamés'),
('gato','Persa'),
('gato','Maine Coon'),
('gato','Angora'),
('gato','Bengalí'),
('gato','Ragdoll'),
('gato','Sphynx (Esfinge)'),
('gato','Británico de Pelo Corto'),
('gato','Azul Ruso'),
('gato','Himalayo'),
('gato','Bosque de Noruega'),
('otro','Otra especie');

-- ============================================================
-- Mascota
-- ============================================================
CREATE TABLE IF NOT EXISTS Mascota (
    MascotaId            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId               INT UNSIGNED NOT NULL,
    Nombre               VARCHAR(60) NOT NULL,
    Sexo                 ENUM('macho','hembra') NOT NULL,
    EdadAnios            TINYINT UNSIGNED NULL,
    EdadMeses            TINYINT UNSIGNED NULL,
    Especie              ENUM('perro','gato','otro') NOT NULL,
    RazaId               INT UNSIGNED NULL,
    RazaTexto            VARCHAR(80) NULL,
    DescripcionTexto     TEXT NULL,
    CarnetVacunasPath    VARCHAR(255) NULL,
    CarnetVisibilidad    ENUM('publica','privada') NOT NULL DEFAULT 'privada',
    DisponibleParaMatch  TINYINT(1) NOT NULL DEFAULT 0,
    Estado               CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    KEY IX_Mascota_User (UserId),
    KEY IX_Mascota_Estado (Estado),
    KEY IX_Mascota_Raza (RazaId),
    CONSTRAINT FK_Mascota_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId),
    CONSTRAINT FK_Mascota_Raza FOREIGN KEY (RazaId) REFERENCES RazaCatalogo(RazaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- MascotaFoto (galería, máx 6 fotos enforced en PHP)
-- ============================================================
CREATE TABLE IF NOT EXISTS MascotaFoto (
    MascotaFotoId  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    MascotaId      INT UNSIGNED NOT NULL,
    Path           VARCHAR(255) NOT NULL,
    Orden          TINYINT UNSIGNED NOT NULL DEFAULT 0,
    CreatedAt      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY IX_MascotaFoto_Mascota (MascotaId),
    CONSTRAINT FK_MascotaFoto_Mascota FOREIGN KEY (MascotaId) REFERENCES Mascota(MascotaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- MascotaCarnetAcceso (grants manuales cuando el carnet es privado)
-- ============================================================
CREATE TABLE IF NOT EXISTS MascotaCarnetAcceso (
    AccesoId    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    MascotaId   INT UNSIGNED NOT NULL,
    UserId      INT UNSIGNED NOT NULL,
    CreatedAt   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_CarnetAcceso (MascotaId, UserId),
    CONSTRAINT FK_CarnetAcceso_Mascota FOREIGN KEY (MascotaId) REFERENCES Mascota(MascotaId),
    CONSTRAINT FK_CarnetAcceso_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Seguimiento (follow/follower)
-- ============================================================
CREATE TABLE IF NOT EXISTS Seguimiento (
    SeguimientoId    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserIdSeguidor   INT UNSIGNED NOT NULL,
    UserIdSeguido    INT UNSIGNED NOT NULL,
    CreatedAt        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_Seguimiento (UserIdSeguidor, UserIdSeguido),
    KEY IX_Seguimiento_Seguidor (UserIdSeguidor),
    KEY IX_Seguimiento_Seguido (UserIdSeguido),
    CONSTRAINT FK_Seguimiento_Seguidor FOREIGN KEY (UserIdSeguidor) REFERENCES Usuario(UserId),
    CONSTRAINT FK_Seguimiento_Seguido FOREIGN KEY (UserIdSeguido) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Extiende Usuario (Fase 1) con visibilidad del WhatsApp
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'WhatsappVisibilidad'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN WhatsappVisibilidad ENUM(''publica'',''privada'') NOT NULL DEFAULT ''privada'' AFTER WhatsappNumero',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 003_fase3_publicaciones.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 3a: Publicaciones (Módulo Social — Feed)
-- mysql -u root huellitas < sql/003_fase3_publicaciones.sql

SET NAMES utf8mb4;

-- ============================================================
-- Post
-- ============================================================
CREATE TABLE IF NOT EXISTS Post (
    PostId        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId        INT UNSIGNED NOT NULL,
    Texto         TEXT NULL,
    Estado        CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    KEY IX_Post_User (UserId),
    KEY IX_Post_Estado (Estado),
    KEY IX_Post_CreatedAt (CreatedAt),
    CONSTRAINT FK_Post_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- PostFoto (galería, máx 6 fotos enforced en PHP)
-- ============================================================
CREATE TABLE IF NOT EXISTS PostFoto (
    PostFotoId    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    PostId        INT UNSIGNED NOT NULL,
    Path          VARCHAR(255) NOT NULL,
    Orden         TINYINT UNSIGNED NOT NULL DEFAULT 0,
    CreatedAt     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY IX_PostFoto_Post (PostId),
    CONSTRAINT FK_PostFoto_Post FOREIGN KEY (PostId) REFERENCES Post(PostId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- PostReaccion (Like / Me divierte — una sola reacción por usuario y post)
-- ============================================================
CREATE TABLE IF NOT EXISTS PostReaccion (
    PostReaccionId  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    PostId          INT UNSIGNED NOT NULL,
    UserId          INT UNSIGNED NOT NULL,
    Tipo            ENUM('like','me_divierte') NOT NULL,
    CreatedAt       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_PostReaccion_User (PostId, UserId),
    KEY IX_PostReaccion_Post (PostId),
    CONSTRAINT FK_PostReaccion_Post FOREIGN KEY (PostId) REFERENCES Post(PostId),
    CONSTRAINT FK_PostReaccion_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Conecta Denuncia.PostId (reservado desde Fase 1, siempre NULL hasta ahora)
-- ============================================================
SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND INDEX_NAME = 'IX_Denuncia_Post'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Denuncia ADD INDEX IX_Denuncia_Post (PostId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @fk_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND CONSTRAINT_NAME = 'FK_Denuncia_Post'
);
SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE Denuncia ADD CONSTRAINT FK_Denuncia_Post FOREIGN KEY (PostId) REFERENCES Post(PostId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 004_fase3b_noticias.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 3b: Noticias
-- mysql -u root huellitas < sql/004_fase3b_noticias.sql

SET NAMES utf8mb4;

-- ============================================================
-- TipoUsuarioCatalogo (Individual, Refugio/Protectora, ampliable después)
-- ============================================================
CREATE TABLE IF NOT EXISTS TipoUsuarioCatalogo (
    TipoUsuarioId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Codigo        VARCHAR(30) NOT NULL,
    Nombre        VARCHAR(60) NOT NULL,
    Orden         TINYINT UNSIGNED NOT NULL DEFAULT 0,
    UNIQUE KEY UQ_TipoUsuario_Codigo (Codigo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO TipoUsuarioCatalogo (Codigo, Nombre, Orden) VALUES
('individual', 'Individual', 1),
('refugio', 'Refugio / Protectora', 2);

-- ============================================================
-- Usuario.TipoUsuarioId (ALTER guardado, backfill a 'individual', FK guardada)
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'TipoUsuarioId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN TipoUsuarioId INT UNSIGNED NULL AFTER Rol',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

UPDATE Usuario
SET TipoUsuarioId = (SELECT TipoUsuarioId FROM TipoUsuarioCatalogo WHERE Codigo = 'individual')
WHERE TipoUsuarioId IS NULL;

SET @fk_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND CONSTRAINT_NAME = 'FK_Usuario_TipoUsuario'
);
SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE Usuario ADD CONSTRAINT FK_Usuario_TipoUsuario FOREIGN KEY (TipoUsuarioId) REFERENCES TipoUsuarioCatalogo(TipoUsuarioId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND INDEX_NAME = 'IX_Usuario_TipoUsuario'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Usuario ADD INDEX IX_Usuario_TipoUsuario (TipoUsuarioId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ============================================================
-- NoticiaExterna (agregación de RSS/scraping externo, dedupe por UrlHash)
-- ============================================================
CREATE TABLE IF NOT EXISTS NoticiaExterna (
    NoticiaExternaId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Fuente           VARCHAR(40) NOT NULL,
    UrlOriginal      VARCHAR(500) NOT NULL,
    UrlHash          CHAR(64) NOT NULL,
    Titulo           VARCHAR(300) NOT NULL,
    Resumen          TEXT NULL,
    ImagenUrl        VARCHAR(500) NULL,
    PublicadoEn      DATETIME NULL,
    IngestadoEn      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Estado           CHAR(1) NOT NULL DEFAULT 'A',
    UNIQUE KEY UQ_NoticiaExterna_UrlHash (UrlHash),
    KEY IX_NoticiaExterna_Fuente (Fuente),
    KEY IX_NoticiaExterna_Publicado (PublicadoEn),
    KEY IX_NoticiaExterna_Estado (Estado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 005_fase3c_shorts_historias.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 3c: Shorts & Historias
-- mysql -u root huellitas < sql/005_fase3c_shorts_historias.sql

SET NAMES utf8mb4;

-- ============================================================
-- Post.VideoPath / Post.DuracionSegundos (ALTER guardado)
-- Un "Short" = Post WHERE VideoPath IS NOT NULL. Reusa reacciones, follow-
-- gating, denuncia, soft-delete y paginación por cursor ya existentes en Post.
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Post' AND COLUMN_NAME = 'VideoPath'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Post ADD COLUMN VideoPath VARCHAR(255) NULL AFTER Texto',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Post' AND COLUMN_NAME = 'DuracionSegundos'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Post ADD COLUMN DuracionSegundos SMALLINT UNSIGNED NULL AFTER VideoPath',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- MariaDB 10.4.32: sin índice funcional, KEY simple sobre la columna alcanza
-- para el filtro "WHERE VideoPath IS NOT NULL" de shorts_feed.php.
SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Post' AND INDEX_NAME = 'IX_Post_VideoPath'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Post ADD INDEX IX_Post_VideoPath (VideoPath)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ============================================================
-- Historia (contenido efímero — ciclo de vida distinto de Post, sin
-- reacciones/comentarios, expira sin necesidad de cron: cada lectura
-- filtra por ExpiraEn > NOW())
-- ============================================================
CREATE TABLE IF NOT EXISTS Historia (
    HistoriaId       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId           INT UNSIGNED NOT NULL,
    TipoMedia        ENUM('foto','video') NOT NULL,
    MediaPath        VARCHAR(255) NOT NULL,
    DuracionSegundos SMALLINT UNSIGNED NULL,
    Estado           CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ExpiraEn         DATETIME NOT NULL,
    KEY IX_Historia_User (UserId),
    KEY IX_Historia_Expira (ExpiraEn),
    KEY IX_Historia_Estado (Estado),
    CONSTRAINT FK_Historia_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- HistoriaVista (qué usuario ya vio qué historia puntual)
-- ============================================================
CREATE TABLE IF NOT EXISTS HistoriaVista (
    HistoriaVistaId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    HistoriaId      INT UNSIGNED NOT NULL,
    UserId          INT UNSIGNED NOT NULL,
    CreatedAt       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_HistoriaVista (HistoriaId, UserId),
    CONSTRAINT FK_HistoriaVista_Historia FOREIGN KEY (HistoriaId) REFERENCES Historia(HistoriaId),
    CONSTRAINT FK_HistoriaVista_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Denuncia.HistoriaId (mismo patrón guardado que Denuncia.PostId en 003)
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'HistoriaId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Denuncia ADD COLUMN HistoriaId INT UNSIGNED NULL AFTER PostId',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND INDEX_NAME = 'IX_Denuncia_Historia'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Denuncia ADD INDEX IX_Denuncia_Historia (HistoriaId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @fk_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND CONSTRAINT_NAME = 'FK_Denuncia_Historia'
);
SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE Denuncia ADD CONSTRAINT FK_Denuncia_Historia FOREIGN KEY (HistoriaId) REFERENCES Historia(HistoriaId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 006_fase4a_adopcion.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 4a: Adopción (formulario dinámico + postulaciones + favoritos)
-- mysql -u root huellitas < sql/006_fase4a_adopcion.sql

SET NAMES utf8mb4;

-- ============================================================
-- Adopcion (listado de un animal en adopción)
-- ============================================================
CREATE TABLE IF NOT EXISTS Adopcion (
    AdopcionId       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId           INT UNSIGNED NOT NULL,
    Nombre           VARCHAR(60) NOT NULL,
    Sexo             ENUM('macho','hembra') NOT NULL,
    EdadAnios        TINYINT UNSIGNED NULL,
    EdadMeses        TINYINT UNSIGNED NULL,
    Especie          ENUM('perro','gato','otro') NOT NULL,
    RazaId           INT UNSIGNED NULL,
    RazaTexto        VARCHAR(60) NULL,
    Descripcion      TEXT NULL,
    EstadoAdopcion   ENUM('disponible','en_proceso','adoptado') NOT NULL DEFAULT 'disponible',
    Estado           CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    KEY IX_Adopcion_User (UserId),
    KEY IX_Adopcion_Estado (Estado),
    KEY IX_Adopcion_EstadoAdopcion (EstadoAdopcion),
    CONSTRAINT FK_Adopcion_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId),
    CONSTRAINT FK_Adopcion_Raza FOREIGN KEY (RazaId) REFERENCES RazaCatalogo(RazaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- AdopcionFoto (galería, máx 6 fotos enforced en PHP)
-- ============================================================
CREATE TABLE IF NOT EXISTS AdopcionFoto (
    AdopcionFotoId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    AdopcionId     INT UNSIGNED NOT NULL,
    Path           VARCHAR(255) NOT NULL,
    Orden          TINYINT UNSIGNED NOT NULL DEFAULT 0,
    KEY IX_AdopcionFoto_Adopcion (AdopcionId),
    CONSTRAINT FK_AdopcionFoto_Adopcion FOREIGN KEY (AdopcionId) REFERENCES Adopcion(AdopcionId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- AdopcionPregunta (formulario dinámico armado por el rescatista)
-- ============================================================
CREATE TABLE IF NOT EXISTS AdopcionPregunta (
    AdopcionPreguntaId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    AdopcionId         INT UNSIGNED NOT NULL,
    Tipo               ENUM('texto','si_no','opcion_multiple') NOT NULL,
    Texto              VARCHAR(255) NOT NULL,
    Orden              TINYINT UNSIGNED NOT NULL DEFAULT 0,
    KEY IX_AdopcionPregunta_Adopcion (AdopcionId),
    CONSTRAINT FK_AdopcionPregunta_Adopcion FOREIGN KEY (AdopcionId) REFERENCES Adopcion(AdopcionId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- AdopcionPreguntaOpcion (solo para Tipo='opcion_multiple')
-- ============================================================
CREATE TABLE IF NOT EXISTS AdopcionPreguntaOpcion (
    AdopcionPreguntaOpcionId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    AdopcionPreguntaId       INT UNSIGNED NOT NULL,
    Texto                    VARCHAR(150) NOT NULL,
    Orden                    TINYINT UNSIGNED NOT NULL DEFAULT 0,
    KEY IX_AdopcionPreguntaOpcion_Pregunta (AdopcionPreguntaId),
    CONSTRAINT FK_AdopcionPreguntaOpcion_Pregunta FOREIGN KEY (AdopcionPreguntaId) REFERENCES AdopcionPregunta(AdopcionPreguntaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- AdopcionPostulacion (un adoptante se postula a un listado — una vez)
-- ============================================================
CREATE TABLE IF NOT EXISTS AdopcionPostulacion (
    AdopcionPostulacionId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    AdopcionId            INT UNSIGNED NOT NULL,
    UserId                INT UNSIGNED NOT NULL,
    EstadoRevision        VARCHAR(20) NOT NULL DEFAULT 'pendiente',
    CreatedAt             DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_AdopcionPostulacion (AdopcionId, UserId),
    KEY IX_AdopcionPostulacion_Adopcion (AdopcionId),
    KEY IX_AdopcionPostulacion_User (UserId),
    CONSTRAINT FK_AdopcionPostulacion_Adopcion FOREIGN KEY (AdopcionId) REFERENCES Adopcion(AdopcionId),
    CONSTRAINT FK_AdopcionPostulacion_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- AdopcionRespuesta (respuestas del adoptante a cada pregunta del listado)
-- ============================================================
CREATE TABLE IF NOT EXISTS AdopcionRespuesta (
    AdopcionRespuestaId      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    AdopcionPostulacionId    INT UNSIGNED NOT NULL,
    AdopcionPreguntaId       INT UNSIGNED NOT NULL,
    RespuestaTexto           TEXT NULL,
    AdopcionPreguntaOpcionId INT UNSIGNED NULL,
    KEY IX_AdopcionRespuesta_Postulacion (AdopcionPostulacionId),
    CONSTRAINT FK_AdopcionRespuesta_Postulacion FOREIGN KEY (AdopcionPostulacionId) REFERENCES AdopcionPostulacion(AdopcionPostulacionId),
    CONSTRAINT FK_AdopcionRespuesta_Pregunta FOREIGN KEY (AdopcionPreguntaId) REFERENCES AdopcionPregunta(AdopcionPreguntaId),
    CONSTRAINT FK_AdopcionRespuesta_Opcion FOREIGN KEY (AdopcionPreguntaOpcionId) REFERENCES AdopcionPreguntaOpcion(AdopcionPreguntaOpcionId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- AdopcionFavorito (corazón — guardar un listado)
-- ============================================================
CREATE TABLE IF NOT EXISTS AdopcionFavorito (
    AdopcionFavoritoId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    AdopcionId         INT UNSIGNED NOT NULL,
    UserId             INT UNSIGNED NOT NULL,
    CreatedAt          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_AdopcionFavorito (AdopcionId, UserId),
    CONSTRAINT FK_AdopcionFavorito_Adopcion FOREIGN KEY (AdopcionId) REFERENCES Adopcion(AdopcionId),
    CONSTRAINT FK_AdopcionFavorito_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Denuncia.AdopcionId (mismo patrón guardado que Denuncia.HistoriaId en 005)
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'AdopcionId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Denuncia ADD COLUMN AdopcionId INT UNSIGNED NULL AFTER HistoriaId',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND INDEX_NAME = 'IX_Denuncia_Adopcion'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Denuncia ADD INDEX IX_Denuncia_Adopcion (AdopcionId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @fk_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND CONSTRAINT_NAME = 'FK_Denuncia_Adopcion'
);
SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE Denuncia ADD CONSTRAINT FK_Denuncia_Adopcion FOREIGN KEY (AdopcionId) REFERENCES Adopcion(AdopcionId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 007_fase4b_campanias.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 4b: Campañas (castración/vacunación territorial)
-- mysql -u root huellitas < sql/007_fase4b_campanias.sql

SET NAMES utf8mb4;

-- ============================================================
-- Campania
-- ============================================================
CREATE TABLE IF NOT EXISTS Campania (
    CampaniaId          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId              INT UNSIGNED NOT NULL,
    Tipo                ENUM('castracion','vacunacion') NOT NULL,
    Titulo              VARCHAR(150) NOT NULL,
    Descripcion         TEXT NULL,
    FechaDesde          DATE NOT NULL,
    FechaHasta          DATE NULL,
    ZonaDescripcion     VARCHAR(150) NOT NULL,
    ZonaLat             DECIMAL(10,7) NOT NULL,
    ZonaLng             DECIMAL(10,7) NOT NULL,
    RequiereInscripcion TINYINT(1) NOT NULL DEFAULT 0,
    CupoMaximo          INT UNSIGNED NULL,
    Estado              CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    KEY IX_Campania_User (UserId),
    KEY IX_Campania_Estado (Estado),
    KEY IX_Campania_Tipo (Tipo),
    KEY IX_Campania_Fecha (FechaDesde),
    CONSTRAINT FK_Campania_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- CampaniaInscripcion (RSVP simple, sin preguntas dinámicas)
-- ============================================================
CREATE TABLE IF NOT EXISTS CampaniaInscripcion (
    CampaniaInscripcionId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    CampaniaId            INT UNSIGNED NOT NULL,
    UserId                INT UNSIGNED NOT NULL,
    CreatedAt             DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_CampaniaInscripcion (CampaniaId, UserId),
    KEY IX_CampaniaInscripcion_Campania (CampaniaId),
    CONSTRAINT FK_CampaniaInscripcion_Campania FOREIGN KEY (CampaniaId) REFERENCES Campania(CampaniaId),
    CONSTRAINT FK_CampaniaInscripcion_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Usuario.ExpoPushToken (ALTER guardado) — un solo device por cuenta (MVP)
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'ExpoPushToken'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN ExpoPushToken VARCHAR(255) NULL AFTER TipoUsuarioId',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ============================================================
-- Denuncia.CampaniaId (mismo patrón guardado que PostId/HistoriaId/AdopcionId)
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'CampaniaId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Denuncia ADD COLUMN CampaniaId INT UNSIGNED NULL AFTER AdopcionId',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND INDEX_NAME = 'IX_Denuncia_Campania'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Denuncia ADD INDEX IX_Denuncia_Campania (CampaniaId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @fk_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND CONSTRAINT_NAME = 'FK_Denuncia_Campania'
);
SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE Denuncia ADD CONSTRAINT FK_Denuncia_Campania FOREIGN KEY (CampaniaId) REFERENCES Campania(CampaniaId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 008_fase4c_perdidos.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 4c: Perdidos & Reencontrados
-- mysql -u root huellitas < sql/008_fase4c_perdidos.sql

SET NAMES utf8mb4;

-- ============================================================
-- Perdido (reporte de mascota perdida o encontrada)
-- ============================================================
CREATE TABLE IF NOT EXISTS Perdido (
    PerdidoId               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId                  INT UNSIGNED NOT NULL,
    Tipo                    ENUM('perdido','encontrado') NOT NULL,
    MascotaId               INT UNSIGNED NULL,
    Nombre                  VARCHAR(60) NULL,
    Sexo                    ENUM('macho','hembra') NULL,
    Especie                 ENUM('perro','gato','otro') NULL,
    RazaId                  INT UNSIGNED NULL,
    RazaTexto               VARCHAR(60) NULL,
    Descripcion             TEXT NULL,
    UltimoLugarDescripcion  VARCHAR(150) NOT NULL,
    UltimoLugarLat          DECIMAL(10,7) NOT NULL,
    UltimoLugarLng          DECIMAL(10,7) NOT NULL,
    FechaSuceso             DATE NOT NULL,
    EstadoPerdido           ENUM('activo','reencontrado') NOT NULL DEFAULT 'activo',
    Estado                  CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt               DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt               DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    KEY IX_Perdido_User (UserId),
    KEY IX_Perdido_Estado (Estado),
    KEY IX_Perdido_EstadoPerdido (EstadoPerdido),
    KEY IX_Perdido_Tipo (Tipo),
    KEY IX_Perdido_Mascota (MascotaId),
    CONSTRAINT FK_Perdido_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId),
    CONSTRAINT FK_Perdido_Mascota FOREIGN KEY (MascotaId) REFERENCES Mascota(MascotaId),
    CONSTRAINT FK_Perdido_Raza FOREIGN KEY (RazaId) REFERENCES RazaCatalogo(RazaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- PerdidoFoto (galería propia, solo usada cuando MascotaId IS NULL)
-- ============================================================
CREATE TABLE IF NOT EXISTS PerdidoFoto (
    PerdidoFotoId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    PerdidoId     INT UNSIGNED NOT NULL,
    Path          VARCHAR(255) NOT NULL,
    Orden         TINYINT UNSIGNED NOT NULL DEFAULT 0,
    KEY IX_PerdidoFoto_Perdido (PerdidoId),
    CONSTRAINT FK_PerdidoFoto_Perdido FOREIGN KEY (PerdidoId) REFERENCES Perdido(PerdidoId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Usuario.NotificarProximidad (ALTER guardado) — opt-out de push por
-- cercanía (Campañas y Perdidos comparten esta preferencia).
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'NotificarProximidad'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN NotificarProximidad TINYINT(1) NOT NULL DEFAULT 1 AFTER ExpoPushToken',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ============================================================
-- Denuncia.PerdidoId (mismo patrón guardado que PostId/HistoriaId/AdopcionId/CampaniaId)
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'PerdidoId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Denuncia ADD COLUMN PerdidoId INT UNSIGNED NULL AFTER CampaniaId',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND INDEX_NAME = 'IX_Denuncia_Perdido'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Denuncia ADD INDEX IX_Denuncia_Perdido (PerdidoId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @fk_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND CONSTRAINT_NAME = 'FK_Denuncia_Perdido'
);
SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE Denuncia ADD CONSTRAINT FK_Denuncia_Perdido FOREIGN KEY (PerdidoId) REFERENCES Perdido(PerdidoId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 009_fase4d_transito.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 4d: Tránsito (necesito / ofrezco)
-- mysql -u root huellitas < sql/009_fase4d_transito.sql

SET NAMES utf8mb4;

-- ============================================================
-- Transito (necesita alojamiento temporal / ofrece alojarlo)
-- ============================================================
CREATE TABLE IF NOT EXISTS Transito (
    TransitoId        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId            INT UNSIGNED NOT NULL,
    Tipo              ENUM('necesito','ofrezco') NOT NULL,
    MascotaId         INT UNSIGNED NULL,
    Nombre            VARCHAR(60) NULL,
    Sexo              ENUM('macho','hembra') NULL,
    Especie           ENUM('perro','gato','otro') NULL,
    RazaId            INT UNSIGNED NULL,
    RazaTexto         VARCHAR(60) NULL,
    Descripcion       TEXT NULL,
    DuracionDias      INT UNSIGNED NULL,
    ZonaDescripcion   VARCHAR(150) NOT NULL,
    ZonaLat           DECIMAL(10,7) NOT NULL,
    ZonaLng           DECIMAL(10,7) NOT NULL,
    Estado            CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    KEY IX_Transito_User (UserId),
    KEY IX_Transito_Estado (Estado),
    KEY IX_Transito_Tipo (Tipo),
    KEY IX_Transito_Mascota (MascotaId),
    CONSTRAINT FK_Transito_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId),
    CONSTRAINT FK_Transito_Mascota FOREIGN KEY (MascotaId) REFERENCES Mascota(MascotaId),
    CONSTRAINT FK_Transito_Raza FOREIGN KEY (RazaId) REFERENCES RazaCatalogo(RazaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- TransitoFoto (galería propia, solo usada cuando MascotaId IS NULL)
-- ============================================================
CREATE TABLE IF NOT EXISTS TransitoFoto (
    TransitoFotoId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    TransitoId     INT UNSIGNED NOT NULL,
    Path           VARCHAR(255) NOT NULL,
    Orden          TINYINT UNSIGNED NOT NULL DEFAULT 0,
    KEY IX_TransitoFoto_Transito (TransitoId),
    CONSTRAINT FK_TransitoFoto_Transito FOREIGN KEY (TransitoId) REFERENCES Transito(TransitoId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Denuncia.TransitoId (mismo patrón guardado que PostId/HistoriaId/AdopcionId/CampaniaId/PerdidoId)
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'TransitoId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Denuncia ADD COLUMN TransitoId INT UNSIGNED NULL AFTER PerdidoId',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND INDEX_NAME = 'IX_Denuncia_Transito'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Denuncia ADD INDEX IX_Denuncia_Transito (TransitoId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @fk_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND CONSTRAINT_NAME = 'FK_Denuncia_Transito'
);
SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE Denuncia ADD CONSTRAINT FK_Denuncia_Transito FOREIGN KEY (TransitoId) REFERENCES Transito(TransitoId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 010_fase4e_donaciones.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 4e: Donaciones (necesito / ofrezco alimento o insumos)
-- mysql -u root huellitas < sql/010_fase4e_donaciones.sql

SET NAMES utf8mb4;

-- ============================================================
-- Donacion (necesita alimento/insumos / ofrece alimento/insumos)
-- ============================================================
CREATE TABLE IF NOT EXISTS Donacion (
    DonacionId        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId            INT UNSIGNED NOT NULL,
    Tipo              ENUM('necesito','ofrezco') NOT NULL,
    Categoria         ENUM('alimento','insumo') NOT NULL,
    Descripcion       TEXT NOT NULL,
    Especie           ENUM('perro','gato','otro') NULL,
    ZonaDescripcion   VARCHAR(150) NOT NULL,
    ZonaLat           DECIMAL(10,7) NOT NULL,
    ZonaLng           DECIMAL(10,7) NOT NULL,
    Estado            CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    KEY IX_Donacion_User (UserId),
    KEY IX_Donacion_Estado (Estado),
    KEY IX_Donacion_Tipo (Tipo),
    KEY IX_Donacion_Categoria (Categoria),
    CONSTRAINT FK_Donacion_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- DonacionFoto (galería propia, siempre opcional)
-- ============================================================
CREATE TABLE IF NOT EXISTS DonacionFoto (
    DonacionFotoId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    DonacionId     INT UNSIGNED NOT NULL,
    Path           VARCHAR(255) NOT NULL,
    Orden          TINYINT UNSIGNED NOT NULL DEFAULT 0,
    KEY IX_DonacionFoto_Donacion (DonacionId),
    CONSTRAINT FK_DonacionFoto_Donacion FOREIGN KEY (DonacionId) REFERENCES Donacion(DonacionId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Denuncia.DonacionId (mismo patrón guardado que PostId/HistoriaId/AdopcionId/CampaniaId/PerdidoId/TransitoId)
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'DonacionId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Denuncia ADD COLUMN DonacionId INT UNSIGNED NULL AFTER TransitoId',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND INDEX_NAME = 'IX_Denuncia_Donacion'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Denuncia ADD INDEX IX_Denuncia_Donacion (DonacionId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @fk_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND CONSTRAINT_NAME = 'FK_Denuncia_Donacion'
);
SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE Denuncia ADD CONSTRAINT FK_Denuncia_Donacion FOREIGN KEY (DonacionId) REFERENCES Donacion(DonacionId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 011_fase4f_veterinarias.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 4f: Veterinarias Cercanas
-- mysql -u root huellitas < sql/011_fase4f_veterinarias.sql

SET NAMES utf8mb4;

-- ============================================================
-- Veterinaria (directorio público simple, sin cuenta propia de la veterinaria)
-- ============================================================
CREATE TABLE IF NOT EXISTS Veterinaria (
    VeterinariaId     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId            INT UNSIGNED NOT NULL,
    Nombre            VARCHAR(150) NOT NULL,
    Descripcion       TEXT NULL,
    Telefono          VARCHAR(30) NULL,
    WhatsappNumero    VARCHAR(30) NULL,
    Horario           VARCHAR(150) NULL,
    ZonaDescripcion   VARCHAR(150) NOT NULL,
    ZonaLat           DECIMAL(10,7) NOT NULL,
    ZonaLng           DECIMAL(10,7) NOT NULL,
    Estado            CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    KEY IX_Veterinaria_User (UserId),
    KEY IX_Veterinaria_Estado (Estado),
    CONSTRAINT FK_Veterinaria_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- VeterinariaFoto (galería propia, siempre opcional)
-- ============================================================
CREATE TABLE IF NOT EXISTS VeterinariaFoto (
    VeterinariaFotoId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    VeterinariaId     INT UNSIGNED NOT NULL,
    Path              VARCHAR(255) NOT NULL,
    Orden             TINYINT UNSIGNED NOT NULL DEFAULT 0,
    KEY IX_VeterinariaFoto_Veterinaria (VeterinariaId),
    CONSTRAINT FK_VeterinariaFoto_Veterinaria FOREIGN KEY (VeterinariaId) REFERENCES Veterinaria(VeterinariaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Denuncia.VeterinariaId (mismo patrón guardado que PostId/HistoriaId/AdopcionId/CampaniaId/PerdidoId/TransitoId/DonacionId)
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'VeterinariaId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Denuncia ADD COLUMN VeterinariaId INT UNSIGNED NULL AFTER DonacionId',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND INDEX_NAME = 'IX_Denuncia_Veterinaria'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Denuncia ADD INDEX IX_Denuncia_Veterinaria (VeterinariaId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @fk_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND CONSTRAINT_NAME = 'FK_Denuncia_Veterinaria'
);
SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE Denuncia ADD CONSTRAINT FK_Denuncia_Veterinaria FOREIGN KEY (VeterinariaId) REFERENCES Veterinaria(VeterinariaId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 012_fase5_match.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 5: Match de Mascotas
-- mysql -u root huellitas < sql/012_fase5_match.sql

SET NAMES utf8mb4;

-- ============================================================
-- MascotaMatchSwipe (like/pass de una mascota propia sobre una candidata)
-- ============================================================
CREATE TABLE IF NOT EXISTS MascotaMatchSwipe (
    SwipeId           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    MascotaIdOrigen   INT UNSIGNED NOT NULL,
    MascotaIdDestino  INT UNSIGNED NOT NULL,
    Direccion         ENUM('like','pass') NOT NULL,
    CreatedAt         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_Swipe (MascotaIdOrigen, MascotaIdDestino),
    KEY IX_Swipe_Destino (MascotaIdDestino),
    CONSTRAINT FK_Swipe_Origen FOREIGN KEY (MascotaIdOrigen) REFERENCES Mascota(MascotaId),
    CONSTRAINT FK_Swipe_Destino FOREIGN KEY (MascotaIdDestino) REFERENCES Mascota(MascotaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- MascotaMatch (match mutuo entre dos mascotas — MascotaIdA < MascotaIdB siempre)
-- ============================================================
CREATE TABLE IF NOT EXISTS MascotaMatch (
    MatchId      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    MascotaIdA   INT UNSIGNED NOT NULL,
    MascotaIdB   INT UNSIGNED NOT NULL,
    UserIdA      INT UNSIGNED NOT NULL,
    UserIdB      INT UNSIGNED NOT NULL,
    Estado       CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_Match (MascotaIdA, MascotaIdB),
    KEY IX_Match_UserA (UserIdA),
    KEY IX_Match_UserB (UserIdB),
    CONSTRAINT FK_Match_MascotaA FOREIGN KEY (MascotaIdA) REFERENCES Mascota(MascotaId),
    CONSTRAINT FK_Match_MascotaB FOREIGN KEY (MascotaIdB) REFERENCES Mascota(MascotaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- MatchMensaje (chat interno 1:1 asociado a un match)
-- ============================================================
CREATE TABLE IF NOT EXISTS MatchMensaje (
    MensajeId     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    MatchId       INT UNSIGNED NOT NULL,
    UserIdEmisor  INT UNSIGNED NOT NULL,
    Texto         VARCHAR(1000) NOT NULL,
    CreatedAt     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY IX_Mensaje_Match (MatchId, MensajeId),
    CONSTRAINT FK_Mensaje_Match FOREIGN KEY (MatchId) REFERENCES MascotaMatch(MatchId),
    CONSTRAINT FK_Mensaje_Usuario FOREIGN KEY (UserIdEmisor) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- MatchWhatsappConsentimiento (consentimiento mutuo para revelar WhatsApp)
-- ============================================================
CREATE TABLE IF NOT EXISTS MatchWhatsappConsentimiento (
    MatchId    INT UNSIGNED NOT NULL,
    UserId     INT UNSIGNED NOT NULL,
    CreatedAt  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (MatchId, UserId),
    CONSTRAINT FK_Consent_Match FOREIGN KEY (MatchId) REFERENCES MascotaMatch(MatchId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 013_fase6a_suscripcion.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 6a: Suscripción "Vitrina Comercial" (pago dual Manual + Mercado Pago)
-- mysql -u root huellitas < sql/013_fase6a_suscripcion.sql

SET NAMES utf8mb4;

-- ============================================================
-- SuscripcionPlan (catálogo — hoy un solo plan, mismo criterio que TipoUsuarioCatalogo/RazaCatalogo)
-- ============================================================
CREATE TABLE IF NOT EXISTS SuscripcionPlan (
    PlanId          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Codigo          VARCHAR(40) NOT NULL UNIQUE,
    Nombre          VARCHAR(80) NOT NULL,
    MontoMensual    DECIMAL(10,2) NOT NULL,
    Estado          CHAR(1) NOT NULL DEFAULT 'A'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO SuscripcionPlan (Codigo, Nombre, MontoMensual, Estado)
SELECT 'vitrina_comercial', 'Vitrina Comercial', 5000.00, 'A'
WHERE NOT EXISTS (SELECT 1 FROM SuscripcionPlan WHERE Codigo = 'vitrina_comercial');

-- ============================================================
-- SuscripcionPago (historial de pagos confirmados, manual o Mercado Pago)
-- ============================================================
CREATE TABLE IF NOT EXISTS SuscripcionPago (
    PagoId          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId          INT UNSIGNED NOT NULL,
    PlanId          INT UNSIGNED NOT NULL,
    Origen          ENUM('mercadopago','manual') NOT NULL,
    MpPaymentId     VARCHAR(60) NULL,
    MontoPagado     DECIMAL(10,2) NOT NULL,
    PeriodoDesde    DATE NOT NULL,
    PeriodoHasta    DATE NOT NULL,
    CreatedAt       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_Pago_MpPaymentId (MpPaymentId),
    KEY IX_Pago_User (UserId),
    CONSTRAINT FK_Pago_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId),
    CONSTRAINT FK_Pago_Plan FOREIGN KEY (PlanId) REFERENCES SuscripcionPlan(PlanId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- SuscripcionSolicitudManual (registro de auditoría/notificación del flujo manual)
-- ============================================================
CREATE TABLE IF NOT EXISTS SuscripcionSolicitudManual (
    SolicitudId         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId              INT UNSIGNED NOT NULL,
    PlanId              INT UNSIGNED NOT NULL,
    Estado              VARCHAR(20) NOT NULL DEFAULT 'pendiente',
    CreatedAt           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ResueltoPorUserId   INT UNSIGNED NULL,
    ResueltoEn          DATETIME NULL,
    KEY IX_Solicitud_User (UserId),
    KEY IX_Solicitud_Estado (Estado),
    CONSTRAINT FK_Solicitud_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId),
    CONSTRAINT FK_Solicitud_Plan FOREIGN KEY (PlanId) REFERENCES SuscripcionPlan(PlanId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Usuario: columnas de estado de suscripción (guardado idempotente, columna→índice→FK)
-- ============================================================

-- SuscripcionPlanId (FK -> SuscripcionPlan)
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'SuscripcionPlanId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN SuscripcionPlanId INT UNSIGNED NULL AFTER NotificarProximidad',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND INDEX_NAME = 'IX_Usuario_SuscripcionPlan'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Usuario ADD INDEX IX_Usuario_SuscripcionPlan (SuscripcionPlanId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @fk_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND CONSTRAINT_NAME = 'FK_Usuario_SuscripcionPlan'
);
SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE Usuario ADD CONSTRAINT FK_Usuario_SuscripcionPlan FOREIGN KEY (SuscripcionPlanId) REFERENCES SuscripcionPlan(PlanId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- SuscripcionPagaHasta
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'SuscripcionPagaHasta'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN SuscripcionPagaHasta DATE NULL AFTER SuscripcionPlanId',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- SuscripcionUltimoPago
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'SuscripcionUltimoPago'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN SuscripcionUltimoPago DATETIME NULL AFTER SuscripcionPagaHasta',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- SuscripcionMetodoActivo
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'SuscripcionMetodoActivo'
);
SET @sql = IF(@col_exists = 0,
    "ALTER TABLE Usuario ADD COLUMN SuscripcionMetodoActivo ENUM('mercadopago','manual') NULL AFTER SuscripcionUltimoPago",
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- SuscripcionMpId
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'SuscripcionMpId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN SuscripcionMpId VARCHAR(60) NULL AFTER SuscripcionMetodoActivo',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- SuscripcionMpEstado
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'SuscripcionMpEstado'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN SuscripcionMpEstado VARCHAR(30) NULL AFTER SuscripcionMpId',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 014_fase6b_productos.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 6b: Catálogo de Producto/Servicio (E-Commerce PetShop/PetServices)
-- mysql -u root huellitas < sql/014_fase6b_productos.sql

SET NAMES utf8mb4;

-- ============================================================
-- ProductoCategoriaCatalogo (catálogo plano, mismo shape que TipoUsuarioCatalogo)
-- ============================================================
CREATE TABLE IF NOT EXISTS ProductoCategoriaCatalogo (
    CategoriaId  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Codigo       VARCHAR(40) NOT NULL UNIQUE,
    Nombre       VARCHAR(60) NOT NULL,
    Orden        TINYINT UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO ProductoCategoriaCatalogo (Codigo, Nombre, Orden) VALUES
    ('alimento', 'Alimento', 1),
    ('accesorios', 'Accesorios', 2),
    ('higiene', 'Higiene', 3),
    ('juguetes', 'Juguetes', 4),
    ('salud', 'Salud', 5),
    ('adiestramiento', 'Adiestramiento', 6),
    ('paseo', 'Paseo', 7),
    ('peluqueria', 'Peluquería', 8),
    ('hospedaje', 'Hospedaje', 9),
    ('otros', 'Otros', 10);

-- ============================================================
-- Producto (listado C2C de venta — producto o servicio, sin duplicidad necesito/ofrezco)
-- ============================================================
CREATE TABLE IF NOT EXISTS Producto (
    ProductoId       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId           INT UNSIGNED NOT NULL,
    TipoListado      ENUM('producto','servicio') NOT NULL,
    CategoriaId      INT UNSIGNED NOT NULL,
    Nombre           VARCHAR(150) NOT NULL,
    Descripcion      TEXT NULL,
    Precio           DECIMAL(10,2) NOT NULL,
    Cantidad         INT UNSIGNED NOT NULL DEFAULT 1,
    Especie          ENUM('perro','gato','otro') NULL,
    ZonaDescripcion  VARCHAR(150) NOT NULL,
    ZonaLat          DECIMAL(10,7) NOT NULL,
    ZonaLng          DECIMAL(10,7) NOT NULL,
    Estado           CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    KEY IX_Producto_User (UserId),
    KEY IX_Producto_Categoria (CategoriaId),
    KEY IX_Producto_Estado (Estado),
    CONSTRAINT FK_Producto_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId),
    CONSTRAINT FK_Producto_Categoria FOREIGN KEY (CategoriaId) REFERENCES ProductoCategoriaCatalogo(CategoriaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- ProductoFoto (galería propia, siempre opcional)
-- ============================================================
CREATE TABLE IF NOT EXISTS ProductoFoto (
    ProductoFotoId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ProductoId     INT UNSIGNED NOT NULL,
    Path           VARCHAR(255) NOT NULL,
    Orden          TINYINT UNSIGNED NOT NULL DEFAULT 0,
    KEY IX_ProductoFoto_Producto (ProductoId),
    CONSTRAINT FK_ProductoFoto_Producto FOREIGN KEY (ProductoId) REFERENCES Producto(ProductoId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- ProductoFavorito (mismo patrón idempotente que AdopcionFavorito)
-- ============================================================
CREATE TABLE IF NOT EXISTS ProductoFavorito (
    ProductoFavoritoId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ProductoId         INT UNSIGNED NOT NULL,
    UserId             INT UNSIGNED NOT NULL,
    CreatedAt          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_ProductoFavorito (ProductoId, UserId),
    CONSTRAINT FK_ProductoFavorito_Producto FOREIGN KEY (ProductoId) REFERENCES Producto(ProductoId),
    CONSTRAINT FK_ProductoFavorito_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Denuncia.ProductoId (mismo patrón guardado que ...VeterinariaId)
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'ProductoId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Denuncia ADD COLUMN ProductoId INT UNSIGNED NULL AFTER VeterinariaId',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND INDEX_NAME = 'IX_Denuncia_Producto'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Denuncia ADD INDEX IX_Denuncia_Producto (ProductoId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @fk_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND CONSTRAINT_NAME = 'FK_Denuncia_Producto'
);
SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE Denuncia ADD CONSTRAINT FK_Denuncia_Producto FOREIGN KEY (ProductoId) REFERENCES Producto(ProductoId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 015_fase6c_carrito_pedido.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 6c: Carrito + Pedido + Comisión real vía Mercado Pago Marketplace
-- mysql -u root huellitas < sql/015_fase6c_carrito_pedido.sql

SET NAMES utf8mb4;

-- ============================================================
-- UsuarioMpCuenta (vinculación OAuth de la cuenta de Mercado Pago del vendedor)
-- ============================================================
CREATE TABLE IF NOT EXISTS UsuarioMpCuenta (
    UserId        INT UNSIGNED PRIMARY KEY,
    MpUserId      VARCHAR(60) NOT NULL,
    MpEmail       VARCHAR(150) NULL,
    AccessToken   TEXT NOT NULL,
    RefreshToken  TEXT NULL,
    ExpiresAt     DATETIME NULL,
    ConectadoEn   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT FK_MpCuenta_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- UsuarioMpOauthPendiente (state de un flujo OAuth iniciado, un solo uso)
-- ============================================================
CREATE TABLE IF NOT EXISTS UsuarioMpOauthPendiente (
    State      VARCHAR(64) PRIMARY KEY,
    UserId     INT UNSIGNED NOT NULL,
    CreatedAt  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT FK_OauthPendiente_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Carrito / CarritoItem (uno activo por usuario)
-- ============================================================
CREATE TABLE IF NOT EXISTS Carrito (
    CarritoId  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId     INT UNSIGNED NOT NULL UNIQUE,
    CreatedAt  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT FK_Carrito_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS CarritoItem (
    CarritoItemId  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    CarritoId      INT UNSIGNED NOT NULL,
    ProductoId     INT UNSIGNED NOT NULL,
    Cantidad       INT UNSIGNED NOT NULL DEFAULT 1,
    CreatedAt      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_CarritoItem (CarritoId, ProductoId),
    CONSTRAINT FK_CarritoItem_Carrito FOREIGN KEY (CarritoId) REFERENCES Carrito(CarritoId),
    CONSTRAINT FK_CarritoItem_Producto FOREIGN KEY (ProductoId) REFERENCES Producto(ProductoId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Pedido / PedidoItem (un vendedor por pedido — el checkout separa el carrito)
-- ============================================================
CREATE TABLE IF NOT EXISTS Pedido (
    PedidoId            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    CompradorUserId     INT UNSIGNED NOT NULL,
    VendedorUserId      INT UNSIGNED NOT NULL,
    MontoProductos      DECIMAL(10,2) NOT NULL,
    PorcentajeComision  DECIMAL(5,2) NOT NULL,
    MontoComision       DECIMAL(10,2) NOT NULL,
    MontoVendedor       DECIMAL(10,2) NOT NULL,
    MetodoPago          ENUM('mercadopago','coordinar') NOT NULL,
    MpPreferenceId      VARCHAR(60) NULL,
    MpPaymentId         VARCHAR(60) NULL,
    Estado              ENUM('pendiente','pagado','coordinando','entregado','cancelado') NOT NULL DEFAULT 'pendiente',
    CreatedAt           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    KEY IX_Pedido_Comprador (CompradorUserId),
    KEY IX_Pedido_Vendedor (VendedorUserId),
    CONSTRAINT FK_Pedido_Comprador FOREIGN KEY (CompradorUserId) REFERENCES Usuario(UserId),
    CONSTRAINT FK_Pedido_Vendedor FOREIGN KEY (VendedorUserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS PedidoItem (
    PedidoItemId    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    PedidoId        INT UNSIGNED NOT NULL,
    ProductoId      INT UNSIGNED NOT NULL,
    NombreProducto  VARCHAR(150) NOT NULL,
    PrecioUnitario  DECIMAL(10,2) NOT NULL,
    Cantidad        INT UNSIGNED NOT NULL,
    CONSTRAINT FK_PedidoItem_Pedido FOREIGN KEY (PedidoId) REFERENCES Pedido(PedidoId),
    CONSTRAINT FK_PedidoItem_Producto FOREIGN KEY (ProductoId) REFERENCES Producto(ProductoId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 016_fase6d_comprobantes.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Fase 6d — Comprobantes PDF + envío por email
-- Idempotente: se puede correr más de una vez sin error.
-- ============================================================

-- ------------------------------------------------------------
-- Pedido.ComprobanteEnviadoEn
-- Marca de cuándo se mandó el comprobante por mail. Sirve para
-- mostrarlo en la UI y para distinguir "nunca se envió" de
-- "se envió y el usuario quiere reenviarlo".
-- ------------------------------------------------------------
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Pedido' AND COLUMN_NAME = 'ComprobanteEnviadoEn'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Pedido ADD COLUMN ComprobanteEnviadoEn DATETIME NULL AFTER Estado',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- PedidoComprobanteToken
-- Token efímero de un solo uso para descargar el PDF del
-- comprobante. Existe porque Linking.openURL() (la forma en que
-- la app abre un archivo, tanto en web como en nativo) no puede
-- mandar el header Authorization, así que el endpoint del PDF no
-- puede exigir Bearer. Mismo patrón que UsuarioMpOauthPendiente
-- de 6c: se crea desde un endpoint autenticado, se consume una
-- sola vez, y vence a los 10 minutos.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS PedidoComprobanteToken (
    Token      VARCHAR(64) PRIMARY KEY,
    PedidoId   INT UNSIGNED NOT NULL,
    UserId     INT UNSIGNED NOT NULL,
    CreatedAt  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY IX_ComprobanteToken_Pedido (PedidoId),
    CONSTRAINT FK_ComprobanteToken_Pedido FOREIGN KEY (PedidoId) REFERENCES Pedido(PedidoId),
    CONSTRAINT FK_ComprobanteToken_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 017_fase7_minijuego.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 7a: Minijuego "Pet Society" (Tamagotchi con la mascota propia)
-- mysql -u root huellitas < sql/017_fase7_minijuego.sql
-- Idempotente: se puede correr más de una vez sin error.

SET NAMES utf8mb4;

-- ============================================================
-- MascotaJuego — estado de juego de una mascota (1:1 con Mascota)
--
-- Los 4 stats se guardan junto a StatsActualizadoEn, y el valor REAL se
-- deriva al leer descontando el tiempo transcurrido. La fila no se toca
-- salvo que el usuario haga una acción — mismo criterio que Historias
-- ("no hay cron, la expiración es puramente a nivel de query").
--
-- Por decisión de producto la mascota NUNCA muere ni se enferma: los stats
-- tienen piso en 0 y de ahí sale un ánimo "decaído", nada más. El avatar es
-- la foto de una mascota real, en una app de bienestar animal.
-- ============================================================
CREATE TABLE IF NOT EXISTS MascotaJuego (
    MascotaId           INT UNSIGNED PRIMARY KEY,
    UserId              INT UNSIGNED NOT NULL,

    Hambre              TINYINT UNSIGNED NOT NULL DEFAULT 100,
    Felicidad           TINYINT UNSIGNED NOT NULL DEFAULT 100,
    Energia             TINYINT UNSIGNED NOT NULL DEFAULT 100,
    Higiene             TINYINT UNSIGNED NOT NULL DEFAULT 100,
    StatsActualizadoEn  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Cooldown por acción: cuándo se usó cada una por última vez.
    UltimoAlimentar     DATETIME NULL,
    UltimoJugar         DATETIME NULL,
    UltimoBanar         DATETIME NULL,
    UltimoDormir        DATETIME NULL,

    -- Progresión
    Nivel               SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    Experiencia         INT UNSIGNED NOT NULL DEFAULT 0,
    RachaDias           SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    UltimaVisita        DATE NULL,

    -- Enganche para Fase 7b (avatar generado por IA). Si tiene algo, se usa
    -- en lugar de la foto real de la mascota. Nada más del juego cambia.
    AvatarPath          VARCHAR(255) NULL,

    CreatedAt           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    KEY IX_MascotaJuego_User (UserId),
    CONSTRAINT FK_MascotaJuego_Mascota FOREIGN KEY (MascotaId) REFERENCES Mascota(MascotaId),
    CONSTRAINT FK_MascotaJuego_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Usuario.NotificarJuego — opt-out de los recordatorios del minijuego.
-- Propio, no reusa NotificarProximidad (que es sólo para avisos por cercanía
-- geográfica). Mismo patrón que el ALTER guardado de 008.
-- ============================================================
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'NotificarJuego'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN NotificarJuego TINYINT(1) NOT NULL DEFAULT 1 AFTER NotificarProximidad',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 018_fase7b_avatar_ia.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Fase 7b: Avatar de la mascota generado por IA
-- mysql -u root huellitas < sql/018_fase7b_avatar_ia.sql
-- Idempotente: se puede correr más de una vez sin error.

SET NAMES utf8mb4;

-- ============================================================
-- MascotaAvatarGeneracion — log de generaciones de avatar.
--
-- Sirve para dos cosas: contar el consumo (la cuota gratuita de Gemini es
-- global de la app, no por usuario, así que hay que limitar de los dos lados)
-- y poder auditar qué se generó y por qué falló.
--
-- Los intentos fallidos se registran con Exito = 0 pero NO consumen cuota.
--
-- No hace falta tocar MascotaJuego: la columna AvatarPath ya existe desde 7a,
-- justamente como enganche para esta fase.
-- ============================================================
CREATE TABLE IF NOT EXISTS MascotaAvatarGeneracion (
    GeneracionId  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    MascotaId     INT UNSIGNED NOT NULL,
    UserId        INT UNSIGNED NOT NULL,
    Exito         TINYINT(1) NOT NULL DEFAULT 0,
    Detalle       VARCHAR(255) NULL,
    CreatedAt     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Los dos índices cubren las dos consultas de cuota: por usuario en el día
    -- y global en el día.
    KEY IX_AvatarGen_User_Fecha (UserId, CreatedAt),
    KEY IX_AvatarGen_Fecha (CreatedAt),

    CONSTRAINT FK_AvatarGen_Mascota FOREIGN KEY (MascotaId) REFERENCES Mascota(MascotaId),
    CONSTRAINT FK_AvatarGen_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 019_password_reset.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — Recuperación de contraseña
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS PasswordReset (
    PasswordResetId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId          INT UNSIGNED NOT NULL,
    CodigoHash      VARCHAR(255) NOT NULL,
    ExpiraEn        DATETIME NOT NULL,
    UsadoEn         DATETIME NULL,
    CreatedAt       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX IX_PasswordReset_UserId (UserId),
    INDEX IX_PasswordReset_Expira (ExpiraEn),
    CONSTRAINT FK_PasswordReset_Usuario
        FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 020_verificacion_auto.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Verificación automática (Gemini + opcional Renaper/SID facial)
-- Idempotente: se puede correr más de una vez sin error.
--
-- Correr con cliente UTF-8:
--   mysql --default-character-set=utf8mb4 -u root huellitas < sql/020_verificacion_auto.sql
-- ============================================================

-- ------------------------------------------------------------
-- Por qué esto está guardado columna por columna.
--
-- Estas 8 columnas nacieron acá, pero después `001_fase1_schema`
-- se editó y las incluyó en su CREATE TABLE. Resultado: en una
-- base nueva 001 ya las crea y este archivo fallaba con
-- "Duplicate column name 'AutoScore'", cortando la instalación
-- desde cero por la mitad.
--
-- No alcanza con borrar este archivo: las bases creadas ANTES de
-- aquella edición de 001 no tienen las columnas y necesitan este
-- ALTER. Guardando cada una, el archivo sirve para los dos casos
-- y no molesta en ninguno.
-- ------------------------------------------------------------

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioVerificacion' AND COLUMN_NAME = 'AutoScore');
SET @sql = IF(@c = 0, 'ALTER TABLE UsuarioVerificacion ADD COLUMN AutoScore DECIMAL(4,3) NULL AFTER MotivoRechazo', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioVerificacion' AND COLUMN_NAME = 'FaceMatchScore');
SET @sql = IF(@c = 0, 'ALTER TABLE UsuarioVerificacion ADD COLUMN FaceMatchScore DECIMAL(4,3) NULL AFTER AutoScore', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioVerificacion' AND COLUMN_NAME = 'AutoMetodo');
SET @sql = IF(@c = 0, 'ALTER TABLE UsuarioVerificacion ADD COLUMN AutoMetodo VARCHAR(40) NULL AFTER FaceMatchScore', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioVerificacion' AND COLUMN_NAME = 'AutoDetalle');
SET @sql = IF(@c = 0, 'ALTER TABLE UsuarioVerificacion ADD COLUMN AutoDetalle TEXT NULL AFTER AutoMetodo', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioVerificacion' AND COLUMN_NAME = 'DniNumeroExtraido');
SET @sql = IF(@c = 0, 'ALTER TABLE UsuarioVerificacion ADD COLUMN DniNumeroExtraido VARCHAR(20) NULL AFTER AutoDetalle', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioVerificacion' AND COLUMN_NAME = 'NombreExtraido');
SET @sql = IF(@c = 0, 'ALTER TABLE UsuarioVerificacion ADD COLUMN NombreExtraido VARCHAR(150) NULL AFTER DniNumeroExtraido', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioVerificacion' AND COLUMN_NAME = 'KycExternoId');
SET @sql = IF(@c = 0, 'ALTER TABLE UsuarioVerificacion ADD COLUMN KycExternoId VARCHAR(100) NULL AFTER NombreExtraido', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioVerificacion' AND COLUMN_NAME = 'KycEstado');
SET @sql = IF(@c = 0, 'ALTER TABLE UsuarioVerificacion ADD COLUMN KycEstado VARCHAR(40) NULL AFTER KycExternoId', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 021_moderacion.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Panel de moderación — trazabilidad de denuncias y reportes
-- Idempotente: se puede correr más de una vez sin error.
--
-- UsuarioVerificacion ya tenía RevisadoPor/RevisadoEn/MotivoRechazo
-- desde el schema original, así que sólo faltaba lo equivalente en
-- las otras dos bandejas.
-- ============================================================

-- ------------------------------------------------------------
-- Denuncia: quién la resolvió, cuándo, y con qué nota interna.
-- ------------------------------------------------------------
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'ResueltoPorUserId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Denuncia ADD COLUMN ResueltoPorUserId INT UNSIGNED NULL AFTER EstadoRevision',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'ResueltoEn'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Denuncia ADD COLUMN ResueltoEn DATETIME NULL AFTER ResueltoPorUserId',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'NotaAdmin'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Denuncia ADD COLUMN NotaAdmin VARCHAR(255) NULL AFTER ResueltoEn',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- ReporteSolicitud: lo mismo.
-- ------------------------------------------------------------
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ReporteSolicitud' AND COLUMN_NAME = 'ResueltoPorUserId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE ReporteSolicitud ADD COLUMN ResueltoPorUserId INT UNSIGNED NULL AFTER EstadoRevision',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ReporteSolicitud' AND COLUMN_NAME = 'ResueltoEn'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE ReporteSolicitud ADD COLUMN ResueltoEn DATETIME NULL AFTER ResueltoPorUserId',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ReporteSolicitud' AND COLUMN_NAME = 'NotaAdmin'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE ReporteSolicitud ADD COLUMN NotaAdmin VARCHAR(255) NULL AFTER ResueltoEn',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- Índices sobre EstadoRevision: las tres bandejas del panel
-- filtran siempre por ahí y ordenan por Id DESC.
-- ------------------------------------------------------------
SET @ix_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND INDEX_NAME = 'IX_Denuncia_Estado'
);
SET @sql = IF(@ix_exists = 0,
    'CREATE INDEX IX_Denuncia_Estado ON Denuncia (EstadoRevision, DenunciaId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ix_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ReporteSolicitud' AND INDEX_NAME = 'IX_Reporte_Estado'
);
SET @sql = IF(@ix_exists = 0,
    'CREATE INDEX IX_Reporte_Estado ON ReporteSolicitud (EstadoRevision, ReporteId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ix_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioVerificacion' AND INDEX_NAME = 'IX_Verificacion_Estado'
);
SET @sql = IF(@ix_exists = 0,
    'CREATE INDEX IX_Verificacion_Estado ON UsuarioVerificacion (EstadoRevision, VerificacionId)',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 022_historia_overlay.sql
-- -----------------------------------------------------------------------------

-- Overlay de editor de historias (filtros / texto / dibujo) renderizado en el visor.
SET @col_exists := (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Historia' AND COLUMN_NAME = 'OverlayJson'
);
SET @sql := IF(
    @col_exists = 0,
    'ALTER TABLE Historia ADD COLUMN OverlayJson TEXT NULL AFTER DuracionSegundos',
    'SELECT 1'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 023_historias_cadenas.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Historias: Cadenas, recorte de video e interactivos
-- Idempotente: se puede correr más de una vez sin error.
-- ============================================================

-- ------------------------------------------------------------
-- Recorte no destructivo + silenciado.
--
-- No se re-encodea el video: se guarda el tramo elegido y el
-- reproductor arranca y corta ahí. ffmpeg-kit-react-native fue
-- retirado y las alternativas exigen build nativo, que rompería
-- la verificación en browser. Para algo que vence a las 24hs no
-- vale la pena: el archivo pesa igual pero la historia dura lo
-- que el usuario eligió.
-- ------------------------------------------------------------
SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Historia' AND COLUMN_NAME = 'RecorteInicioSeg');
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Historia ADD COLUMN RecorteInicioSeg DECIMAL(6,2) NULL AFTER DuracionSegundos',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Historia' AND COLUMN_NAME = 'RecorteFinSeg');
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Historia ADD COLUMN RecorteFinSeg DECIMAL(6,2) NULL AFTER RecorteInicioSeg',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Historia' AND COLUMN_NAME = 'SinAudio');
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Historia ADD COLUMN SinAudio TINYINT(1) NOT NULL DEFAULT 0 AFTER RecorteFinSeg',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- Cadena
--
-- Alguien propone un tema ("Chapuzón") y sube su historia; el
-- resto la continúa con la suya. Es lo que diferencia esto de
-- Instagram, donde cada historia es una isla.
--
-- LA CADENA NO EXPIRA aunque sus historias sí (vencen a las
-- 24hs como cualquier otra). Si la cadena muriera con su primera
-- historia nadie llegaría a sumarse, y el feature no tendría
-- sentido. Queda viva mostrando las historias vigentes que
-- tenga, y una cadena sin historias vigentes puede reactivarse
-- — así "Chapuzón" puede volver cada verano.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Cadena (
    CadenaId       INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    CreadorUserId  INT UNSIGNED NOT NULL,
    Tema           VARCHAR(60) NOT NULL,
    Descripcion    VARCHAR(200) NULL,
    Estado         CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY IX_Cadena_Creador (CreadorUserId),
    KEY IX_Cadena_Estado (Estado, CadenaId),
    CONSTRAINT FK_Cadena_Usuario FOREIGN KEY (CreadorUserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Se llena al publicar una historia en la cadena. La PK compuesta
-- hace que sumarse dos veces no duplique: se es participante o no.
CREATE TABLE IF NOT EXISTS CadenaParticipante (
    CadenaId   INT UNSIGNED NOT NULL,
    UserId     INT UNSIGNED NOT NULL,
    CreatedAt  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (CadenaId, UserId),
    KEY IX_CadenaParticipante_User (UserId),
    CONSTRAINT FK_CadenaParticipante_Cadena FOREIGN KEY (CadenaId) REFERENCES Cadena(CadenaId),
    CONSTRAINT FK_CadenaParticipante_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS CadenaInvitacion (
    CadenaId          INT UNSIGNED NOT NULL,
    UserId            INT UNSIGNED NOT NULL,
    InvitadoPorUserId INT UNSIGNED NOT NULL,
    CreatedAt         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (CadenaId, UserId),
    CONSTRAINT FK_CadenaInvitacion_Cadena FOREIGN KEY (CadenaId) REFERENCES Cadena(CadenaId),
    CONSTRAINT FK_CadenaInvitacion_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Historia' AND COLUMN_NAME = 'CadenaId');
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Historia ADD COLUMN CadenaId INT UNSIGNED NULL AFTER SinAudio, ADD KEY IX_Historia_Cadena (CadenaId)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- Stickers interactivos: encuesta y caja de preguntas.
--
-- La POSICIÓN del sticker vive en Historia.OverlayJson (junto al
-- texto y el dibujo); acá van sólo los datos y los votos, que
-- necesitan integridad y consultas propias.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS HistoriaEncuesta (
    EncuestaId  INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    HistoriaId  INT UNSIGNED NOT NULL,
    Pregunta    VARCHAR(120) NOT NULL,
    OpcionA     VARCHAR(40) NOT NULL,
    OpcionB     VARCHAR(40) NOT NULL,
    CreatedAt   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY IX_HistoriaEncuesta_Historia (HistoriaId),
    CONSTRAINT FK_HistoriaEncuesta_Historia FOREIGN KEY (HistoriaId) REFERENCES Historia(HistoriaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- PK compuesta: un voto por usuario. Cambiar de opción actualiza
-- la fila, no agrega otra.
CREATE TABLE IF NOT EXISTS HistoriaEncuestaVoto (
    EncuestaId  INT UNSIGNED NOT NULL,
    UserId      INT UNSIGNED NOT NULL,
    Opcion      CHAR(1) NOT NULL,
    CreatedAt   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (EncuestaId, UserId),
    CONSTRAINT FK_HistoriaEncuestaVoto_Encuesta FOREIGN KEY (EncuestaId) REFERENCES HistoriaEncuesta(EncuestaId),
    CONSTRAINT FK_HistoriaEncuestaVoto_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS HistoriaPregunta (
    PreguntaId  INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    HistoriaId  INT UNSIGNED NOT NULL,
    Texto       VARCHAR(120) NOT NULL,
    CreatedAt   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY IX_HistoriaPregunta_Historia (HistoriaId),
    CONSTRAINT FK_HistoriaPregunta_Historia FOREIGN KEY (HistoriaId) REFERENCES Historia(HistoriaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS HistoriaPreguntaRespuesta (
    RespuestaId INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    PreguntaId  INT UNSIGNED NOT NULL,
    UserId      INT UNSIGNED NOT NULL,
    Texto       VARCHAR(300) NOT NULL,
    CreatedAt   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY IX_HistoriaPreguntaRespuesta_Pregunta (PreguntaId),
    CONSTRAINT FK_HPR_Pregunta FOREIGN KEY (PreguntaId) REFERENCES HistoriaPregunta(PreguntaId),
    CONSTRAINT FK_HPR_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Responder directo al autor de una historia.
CREATE TABLE IF NOT EXISTS HistoriaRespuesta (
    RespuestaId INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    HistoriaId  INT UNSIGNED NOT NULL,
    UserId      INT UNSIGNED NOT NULL,
    Texto       VARCHAR(500) NOT NULL,
    LeidaEn     DATETIME NULL,
    CreatedAt   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY IX_HistoriaRespuesta_Historia (HistoriaId),
    CONSTRAINT FK_HistoriaRespuesta_Historia FOREIGN KEY (HistoriaId) REFERENCES Historia(HistoriaId),
    CONSTRAINT FK_HistoriaRespuesta_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- La lista de espectadores ordena por más reciente primero.
SET @ix_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'HistoriaVista' AND INDEX_NAME = 'IX_HistoriaVista_Historia_Fecha');
SET @sql = IF(@ix_exists = 0,
    'CREATE INDEX IX_HistoriaVista_Historia_Fecha ON HistoriaVista (HistoriaId, CreatedAt)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 024_historias_velocidad.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Historias: velocidad de reproducción (cámara lenta / rápida)
-- Idempotente: se puede correr más de una vez sin error.
-- ============================================================

-- ------------------------------------------------------------
-- Velocidad, igual que el recorte: no se toca el archivo.
--
-- En TikTok la velocidad se elige ANTES de grabar y queda
-- horneada en el video. Acá se guarda el factor y el reproductor
-- lo aplica, que para el que mira es idéntico: grabar 10s a 2x
-- se ve en 5s igual que si se hubiera re-encodeado. La ventaja
-- es que no hace falta build nativo (ver 023 y el porqué de
-- ffmpeg-kit), y que el autor puede cambiar de idea en el editor
-- sin volver a grabar.
--
-- 0.50 = cámara lenta, 1.00 = normal, 2.00 = cámara rápida.
-- ------------------------------------------------------------
SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Historia' AND COLUMN_NAME = 'VelocidadReproduccion');
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Historia ADD COLUMN VelocidadReproduccion DECIMAL(3,2) NOT NULL DEFAULT 1.00 AFTER SinAudio',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 025_privacidad.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Cuenta privada + solicitudes de seguimiento
-- Idempotente: se puede correr más de una vez sin error.
-- ============================================================

-- ------------------------------------------------------------
-- Perfil privado. Arranca en 0 (público) porque cambiarle la
-- visibilidad a cuentas que ya existen sin que nadie lo pida
-- sería peor que el default menos restrictivo.
--
-- Al pasar a privado los seguidores actuales SE CONSERVAN: son
-- gente que ya tenía acceso, echarla es destruir datos por un
-- cambio de setting.
-- ------------------------------------------------------------
SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'PerfilPrivado');
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN PerfilPrivado TINYINT(1) NOT NULL DEFAULT 0',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Mensaje personal estilo MSN, debajo del nombre en el chat.
SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'MensajePersonal');
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN MensajePersonal VARCHAR(120) NULL',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- Solicitudes de seguimiento.
--
-- El único por (Solicitante, Destino) evita que apretar dos
-- veces "Seguir" genere dos pedidos. Las resueltas se conservan
-- para saber si a alguien ya lo rechazaste antes.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS SolicitudSeguimiento (
    SolicitudId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    UserIdSolicitante INT UNSIGNED NOT NULL,
    UserIdDestino INT UNSIGNED NOT NULL,
    Estado ENUM('pendiente','aceptada','rechazada') NOT NULL DEFAULT 'pendiente',
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ResueltaEn DATETIME NULL,
    PRIMARY KEY (SolicitudId),
    UNIQUE KEY uq_solicitud (UserIdSolicitante, UserIdDestino),
    KEY idx_destino_estado (UserIdDestino, Estado),
    CONSTRAINT fk_solsig_solicitante FOREIGN KEY (UserIdSolicitante) REFERENCES Usuario(UserId) ON DELETE CASCADE,
    CONSTRAINT fk_solsig_destino FOREIGN KEY (UserIdDestino) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 026_notificaciones.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Centro de notificaciones
-- Idempotente: se puede correr más de una vez sin error.
-- ============================================================

-- ------------------------------------------------------------
-- Hasta ahora los avisos salían sólo por push (rh_enviar_push)
-- y no se guardaban en ningún lado: si el celular estaba
-- apagado o el token vencido, la notificación no existió nunca.
-- Con esta tabla el push pasa a ser el aviso y esta fila, el
-- registro.
--
-- `Ruta` es el destino en la app (ej. /(app)/adopcion/12), para
-- que tocar la notificación lleve a algún lado.
--
-- `MascotaId` es lo que permite el pedido de agrupar por animal:
-- las notificaciones que nacen de una mascota se cuentan aparte
-- y se muestran dentro de esa mascota.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Notificacion (
    NotificacionId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    UserId INT UNSIGNED NOT NULL,
    Tipo VARCHAR(40) NOT NULL,
    Titulo VARCHAR(120) NOT NULL,
    Cuerpo VARCHAR(255) NOT NULL,
    Ruta VARCHAR(160) NULL,
    ActorUserId INT UNSIGNED NULL,
    MascotaId INT UNSIGNED NULL,
    Leida TINYINT(1) NOT NULL DEFAULT 0,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (NotificacionId),
    KEY idx_user_leida (UserId, Leida, NotificacionId),
    KEY idx_user_mascota (UserId, MascotaId, Leida),
    CONSTRAINT fk_notif_user FOREIGN KEY (UserId) REFERENCES Usuario(UserId) ON DELETE CASCADE,
    CONSTRAINT fk_notif_actor FOREIGN KEY (ActorUserId) REFERENCES Usuario(UserId) ON DELETE SET NULL,
    CONSTRAINT fk_notif_mascota FOREIGN KEY (MascotaId) REFERENCES Mascota(MascotaId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 027_chat.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Chat directo entre cuentas, con bandeja de solicitudes
-- Idempotente: se puede correr más de una vez sin error.
-- ============================================================

CREATE TABLE IF NOT EXISTS Conversacion (
    ConversacionId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UltimoMensajeEn DATETIME NULL,
    PRIMARY KEY (ConversacionId),
    KEY idx_ultimo (UltimoMensajeEn)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- El estado vive POR PARTICIPANTE, no por conversación.
--
-- Es la decisión que hace posible la bandeja de solicitudes: para el
-- que escribe es una charla normal ('activa') y para el que recibe,
-- si no hay relación previa, es una solicitud. Con un estado global
-- en Conversacion no se podría representar esa asimetría.
--
-- `UltimaLecturaMensajeId` es lo que permite contar no leídos sin
-- una fila por mensaje y por usuario.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ConversacionParticipante (
    ConversacionId INT UNSIGNED NOT NULL,
    UserId INT UNSIGNED NOT NULL,
    Estado ENUM('activa','solicitud','archivada') NOT NULL DEFAULT 'activa',
    UltimaLecturaMensajeId INT UNSIGNED NULL,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ConversacionId, UserId),
    KEY idx_user_estado (UserId, Estado),
    CONSTRAINT fk_cp_conv FOREIGN KEY (ConversacionId) REFERENCES Conversacion(ConversacionId) ON DELETE CASCADE,
    CONSTRAINT fk_cp_user FOREIGN KEY (UserId) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- `Tipo` distingue el zumbido del MSN: viaja como mensaje para que
-- quede en el historial, pero la app lo dibuja distinto y sacude la
-- pantalla en vez de mostrar una burbuja.
CREATE TABLE IF NOT EXISTS Mensaje (
    MensajeId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    ConversacionId INT UNSIGNED NOT NULL,
    UserIdEmisor INT UNSIGNED NOT NULL,
    Texto VARCHAR(1000) NOT NULL,
    Tipo ENUM('texto','zumbido') NOT NULL DEFAULT 'texto',
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (MensajeId),
    KEY idx_conv (ConversacionId, MensajeId),
    CONSTRAINT fk_msg_conv FOREIGN KEY (ConversacionId) REFERENCES Conversacion(ConversacionId) ON DELETE CASCADE,
    CONSTRAINT fk_msg_emisor FOREIGN KEY (UserIdEmisor) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 028_cuidados.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Recomendaciones de cuidados por especie
-- Idempotente: se puede correr más de una vez sin error.
--
-- ⚠️ CORRER CON --default-character-set=utf8mb4
--     mysql -u root --default-character-set=utf8mb4 huellitas < 028_cuidados.sql
--
-- Sin eso el cliente de MySQL asume latin1 y todos los acentos entran
-- rotos ("Cu├íntas veces por d├¡a"). El archivo está en UTF-8; el que
-- traduce mal es el cliente, no la base.
-- ============================================================
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS CuidadoRecomendacion (
    CuidadoId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    Especie ENUM('perro','gato','otro') NOT NULL,
    Categoria ENUM('alimentacion','higiene','salud','ejercicio','convivencia') NOT NULL,
    Titulo VARCHAR(120) NOT NULL,
    Resumen VARCHAR(200) NOT NULL,
    Cuerpo TEXT NOT NULL,
    Orden INT NOT NULL DEFAULT 0,
    Estado CHAR(1) NOT NULL DEFAULT 'A',
    PRIMARY KEY (CuidadoId),
    UNIQUE KEY uq_cuidado (Especie, Categoria, Titulo),
    KEY idx_especie (Especie, Estado, Orden)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Contenido semilla.
--
-- El único por (Especie, Categoria, Titulo) hace que re-correr la
-- migración no duplique nada, y el INSERT IGNORE que no falle.
--
-- Es contenido general y de sentido común a propósito: la app no da
-- diagnósticos ni dosis. Donde hace falta un profesional, el texto lo
-- dice y manda a la veterinaria.
-- ------------------------------------------------------------
INSERT IGNORE INTO CuidadoRecomendacion (Especie, Categoria, Titulo, Resumen, Cuerpo, Orden) VALUES
('perro','alimentacion','Cuántas veces por día darle de comer','Los cachorros comen más seguido que los adultos.','Hasta los 4 meses, tres o cuatro comidas por día. De los 4 a los 12 meses, dos o tres. De adulto, dos comidas alcanzan y ayudan a evitar el hambre nocturna.\n\nDejá siempre agua fresca disponible. Si cambiás de alimento, hacelo de a poco durante una semana mezclando el nuevo con el viejo: un cambio de golpe suele terminar en diarrea.',1),
('perro','alimentacion','Alimentos que no puede comer','Hay comida nuestra que para un perro es tóxica.','Nunca le des chocolate, uva ni pasas de uva, cebolla, ajo, palta, alcohol ni nada con xilitol (un endulzante común en chicles y golosinas sin azúcar). Tampoco huesos cocidos: se astillan y pueden perforar el intestino.\n\nSi comió algo de esto, no esperes a ver si le hace mal: llamá a una veterinaria.',2),
('perro','higiene','Cada cuánto bañarlo','Bañarlo de más le arruina la piel.','Un baño por mes suele ser suficiente, o cada dos si no se ensucia mucho. Bañarlo todas las semanas le saca la grasa natural que protege la piel y termina en picazón y caspa.\n\nUsá shampoo para perros: el nuestro tiene un pH que no les sirve. Secalo bien, sobre todo en las orejas.',1),
('perro','higiene','Uñas, orejas y dientes','Lo que se olvida y termina en el veterinario.','Las uñas se cortan cuando se escuchan contra el piso al caminar. Cortá de a poco, lejos de la parte rosada.\n\nLas orejas se revisan una vez por semana: si hay olor fuerte, cera oscura o se rasca mucho, es consulta veterinaria.\n\nLos dientes se cepillan con pasta para perros. El sarro no es estético: termina en infecciones que afectan el corazón y los riñones.',2),
('perro','salud','Vacunas y desparasitación','El calendario que no conviene atrasar.','El plan arranca a las 6-8 semanas y sigue con refuerzos cada 3-4 semanas hasta los 4 meses. Después, refuerzo anual. La antirrábica es obligatoria en la mayoría de los municipios.\n\nLa desparasitación interna se repite según edad y ambiente; la externa (pulgas y garrapatas) es todo el año, no sólo en verano.\n\nEl calendario exacto lo arma la veterinaria según dónde vivís.',1),
('perro','salud','Señales de que algo anda mal','Cuándo dejar de esperar y consultar.','Consultá sin demora si ves: decaimiento que dura más de un día, no comer por más de 24 horas, vómitos o diarrea repetidos, panza dura e hinchada, dificultad para respirar, encías pálidas o azuladas, o intentos de vomitar sin resultado.\n\nEsto último, sobre todo en perros grandes y de pecho profundo, puede ser torsión gástrica: es una urgencia de minutos, no de horas.',2),
('perro','ejercicio','Cuánto paseo necesita','No todos los perros necesitan lo mismo.','Como piso, dos salidas diarias. Las razas de trabajo y los perros jóvenes necesitan bastante más, y sin eso aparecen los destrozos y los ladridos: casi siempre son aburrimiento, no maldad.\n\nEn verano, paseos temprano o de noche: el asfalto caliente les quema las almohadillas. Si no podés apoyar la mano cinco segundos, no puede caminar ahí.',1),
('perro','convivencia','Llegar a una casa nueva','Los primeros días definen mucho.','Dale un lugar propio y tranquilo, y no lo abrumes con visitas la primera semana. Las rutinas fijas de comida y paseo lo ordenan más rápido que cualquier premio.\n\nSi hay otros animales, presentalos de a poco y en territorio neutral. Si hay chicos, enseñales a no molestarlo mientras come o duerme.',1),
('gato','alimentacion','Comida y agua','El gato bebe menos de lo que necesita.','Dejá comida seca disponible y sumá húmeda: es la forma más simple de que tome agua sin darse cuenta, y previene problemas urinarios que en gatos son muy frecuentes.\n\nEl bebedero lejos del comedero (en la naturaleza no beben donde comen) y mejor si es una fuente con agua en movimiento.',1),
('gato','alimentacion','Nada de leche','La leche de vaca les cae mal.','La mayoría de los gatos adultos no digiere la lactosa: la leche de vaca les da diarrea. La imagen del gato con el platito de leche es de las cosas más instaladas y más equivocadas.\n\nTampoco cebolla, ajo, chocolate ni atún en lata de forma habitual.',2),
('gato','higiene','La bandeja sanitaria','La causa número uno de que haga fuera.','La regla es una bandeja por gato más una. Lejos de la comida, en un lugar tranquilo y con salida a la vista: si se siente acorralado, no la usa.\n\nSe limpia todos los días. Si de golpe empieza a hacer fuera de la bandeja, antes de retarlo consultá: muchas veces es dolor al orinar, no un capricho.',1),
('gato','higiene','Cepillado y bolas de pelo','Se cepilla más de lo que se baña.','Los gatos se bañan solos; salvo caso puntual, no necesitan baño. Lo que sí necesitan es cepillado, sobre todo los de pelo largo: lo que no sacás con el cepillo se lo traga y termina en bolas de pelo.\n\nVomitar pelo de vez en cuando es normal; hacerlo seguido, o hacer arcadas sin sacar nada, no lo es.',2),
('gato','salud','Vacunas y castración','Lo básico que alarga la vida.','La triple felina y la antirrábica son el piso, con refuerzo anual. Si sale al exterior, consultá también por leucemia felina.\n\nLa castración evita camadas no deseadas y baja mucho el riesgo de tumores mamarios y de infecciones uterinas, además de las peleas y las escapadas.',1),
('gato','salud','Señales de alarma','Los gatos disimulan el dolor.','Consultá si: deja de comer más de un día, se esconde de golpe, respira con la boca abierta, orina poco o con esfuerzo, o baja de peso sin explicación.\n\nUn gato macho que va y viene a la bandeja sin poder orinar es una urgencia de horas: la obstrucción urinaria puede ser mortal.',2),
('gato','ejercicio','Jugar y trepar','Un gato aburrido se pone gordo o ansioso.','Diez o quince minutos de juego con caña o señuelo, dos veces por día, cambian el carácter de un gato. Terminá siempre dejándolo "cazar" el juguete: quedarse sin atrapar nada lo frustra.\n\nSumá altura: repisas, rascadores altos o el techo de un mueble. Para un gato, el espacio se mide para arriba, no en metros cuadrados.',1),
('gato','convivencia','Rascar es normal','No se le saca, se le redirige.','Rascar les marca territorio y les mantiene las uñas. No se corrige retándolo: se le da un rascador firme y alto, al lado de donde ya rasca, y se lo premia cuando lo usa.\n\nLa amputación de uñas está prohibida en muchos países y es una mutilación: nunca es una opción.',1),
('otro','alimentacion','Cada especie come distinto','Lo que sirve para un perro no sirve para un conejo.','Los conejos y cobayos necesitan heno disponible todo el día: es lo que les desgasta los dientes, que crecen toda la vida. El pellet es un complemento, no la base.\n\nLos cobayos además no fabrican vitamina C y hay que dársela.\n\nAntes de decidir la dieta de un animal que no es perro ni gato, consultá con una veterinaria de exóticos: la información suelta de internet suele estar mal.',1),
('otro','salud','Veterinaria de exóticos','No cualquier clínica atiende cualquier especie.','Conejos, aves, roedores y reptiles necesitan profesionales con formación específica. Buscá y guardá el contacto ANTES de tener una urgencia: a las tres de la mañana no es momento de averiguar quién atiende.\n\nEstas especies esconden los síntomas hasta que están muy comprometidas: cualquier cambio de conducta o de apetito ya es motivo de consulta.',1),
('otro','convivencia','El espacio importa más de lo que parece','Las jaulas de venta suelen ser demasiado chicas.','La mayoría de las jaulas que se venden son el mínimo para transportar, no para vivir. Un conejo necesita varias horas fuera por día; un ave, poder desplegar las alas del todo.\n\nUn animal en un espacio insuficiente desarrolla conductas repetitivas y problemas de huesos y músculos.',1);


-- -----------------------------------------------------------------------------
-- 029_razas_sin_raza_atigrados.sql
-- -----------------------------------------------------------------------------

-- "Sin raza" primero en perro/gato + atigrados en gatos
-- mysql -u root huellitas < sql/029_razas_sin_raza_atigrados.sql

SET NAMES utf8mb4;

INSERT IGNORE INTO RazaCatalogo (Especie, Nombre) VALUES
('perro', 'Sin raza'),
('gato', 'Sin raza'),
('gato', 'Atigrado Marrón'),
('gato', 'Atigrado Gris');


-- -----------------------------------------------------------------------------
-- 030_mp_vendedor_perfil.sql
-- -----------------------------------------------------------------------------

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


-- -----------------------------------------------------------------------------
-- 031_hueplus_planes.sql
-- -----------------------------------------------------------------------------

-- Red Huellitas — HuePlus + HuePlus Comercial (catálogo editable)
-- mysql -u root huellitas < sql/031_hueplus_planes.sql
-- Idempotente.

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- Columnas nuevas en SuscripcionPlan
-- ------------------------------------------------------------
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'SuscripcionPlan' AND COLUMN_NAME = 'Descripcion'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE SuscripcionPlan ADD COLUMN Descripcion TEXT NULL AFTER Nombre',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'SuscripcionPlan' AND COLUMN_NAME = 'Orden'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE SuscripcionPlan ADD COLUMN Orden INT NOT NULL DEFAULT 0 AFTER MontoMensual',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'SuscripcionPlan' AND COLUMN_NAME = 'SinComision'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE SuscripcionPlan ADD COLUMN SinComision TINYINT(1) NOT NULL DEFAULT 0 AFTER Orden',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- Ítems de beneficios por plan (editables desde admin)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS SuscripcionPlanItem (
    ItemId      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    PlanId      INT UNSIGNED NOT NULL,
    Texto       VARCHAR(220) NOT NULL,
    Orden       INT NOT NULL DEFAULT 0,
    Estado      CHAR(1) NOT NULL DEFAULT 'A',
    KEY IX_PlanItem_Plan (PlanId),
    CONSTRAINT FK_PlanItem_Plan FOREIGN KEY (PlanId) REFERENCES SuscripcionPlan(PlanId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Migrar plan legado → HuePlus Comercial
UPDATE SuscripcionPlan
SET Codigo = 'hue_plus_comercial',
    Nombre = 'HuePlus Comercial',
    Descripcion = 'Todo lo de HuePlus, y además vendés en la tienda sin retención por comisión.',
    MontoMensual = GREATEST(MontoMensual, 8000.00),
    Orden = 2,
    SinComision = 1,
    Estado = 'A'
WHERE Codigo = 'vitrina_comercial';

UPDATE SuscripcionPlan
SET Nombre = 'HuePlus Comercial',
    Descripcion = COALESCE(Descripcion, 'Todo lo de HuePlus, y además vendés en la tienda sin retención por comisión.'),
    Orden = 2,
    SinComision = 1
WHERE Codigo = 'hue_plus_comercial';

INSERT INTO SuscripcionPlan (Codigo, Nombre, Descripcion, MontoMensual, Orden, SinComision, Estado)
SELECT 'hue_plus',
       'HuePlus',
       'La suscripción de Red Huellitas: insignia, mascota real con IA y beneficios de la comunidad.',
       3500.00,
       1,
       0,
       'A'
WHERE NOT EXISTS (SELECT 1 FROM SuscripcionPlan WHERE Codigo = 'hue_plus');

INSERT INTO SuscripcionPlan (Codigo, Nombre, Descripcion, MontoMensual, Orden, SinComision, Estado)
SELECT 'hue_plus_comercial',
       'HuePlus Comercial',
       'Todo lo de HuePlus, y además vendés en la tienda sin retención por comisión.',
       8000.00,
       2,
       1,
       'A'
WHERE NOT EXISTS (SELECT 1 FROM SuscripcionPlan WHERE Codigo = 'hue_plus_comercial');

-- Ítems HuePlus (sólo si el plan no tiene ninguno)
INSERT INTO SuscripcionPlanItem (PlanId, Texto, Orden, Estado)
SELECT p.PlanId, v.Texto, v.Orden, 'A'
FROM SuscripcionPlan p
JOIN (
    SELECT 1 AS Orden, 'Insignia HuePlus en tu perfil' AS Texto
    UNION ALL SELECT 2, 'Crear tu mascota real con IA'
    UNION ALL SELECT 3, 'Acceso anticipado a novedades de la comunidad'
) v
WHERE p.Codigo = 'hue_plus'
  AND NOT EXISTS (SELECT 1 FROM SuscripcionPlanItem i WHERE i.PlanId = p.PlanId);

-- Ítems HuePlus Comercial
INSERT INTO SuscripcionPlanItem (PlanId, Texto, Orden, Estado)
SELECT p.PlanId, v.Texto, v.Orden, 'A'
FROM SuscripcionPlan p
JOIN (
    SELECT 1 AS Orden, 'Todo lo incluido en HuePlus' AS Texto
    UNION ALL SELECT 2, 'Insignia HuePlus Comercial (distinta)'
    UNION ALL SELECT 3, 'Sin retención por comisión de venta, vendas lo que vendas'
    UNION ALL SELECT 4, 'Vitrina destacada en la tienda'
) v
WHERE p.Codigo = 'hue_plus_comercial'
  AND NOT EXISTS (SELECT 1 FROM SuscripcionPlanItem i WHERE i.PlanId = p.PlanId);


-- -----------------------------------------------------------------------------
-- 032_mascota_banner.sql
-- -----------------------------------------------------------------------------

-- Banner / foco de recorte en Mis mascotas
-- mysql -u root huellitas < sql/032_mascota_banner.sql

SET NAMES utf8mb4;

SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Mascota' AND COLUMN_NAME = 'ModoBanner'
);
SET @sql = IF(@col_exists = 0,
    "ALTER TABLE Mascota ADD COLUMN ModoBanner ENUM('portada','banner') NOT NULL DEFAULT 'portada' AFTER DescripcionTexto",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Mascota' AND COLUMN_NAME = 'BannerPath'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Mascota ADD COLUMN BannerPath VARCHAR(255) NULL AFTER ModoBanner',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Mascota' AND COLUMN_NAME = 'BannerFocusY'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Mascota ADD COLUMN BannerFocusY DECIMAL(4,3) NOT NULL DEFAULT 0.500 AFTER BannerPath',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 033_fix_hueplus_acentos.sql
-- -----------------------------------------------------------------------------

-- Fix acentos en planes HuePlus (corrige ?? por SOURCE mal codificado en Windows)
-- Ejecutar con cliente UTF-8: mysql --default-character-set=utf8mb4 -u root huellitas < sql/033_fix_hueplus_acentos.sql

SET NAMES utf8mb4;

UPDATE SuscripcionPlan
SET Nombre = 'HuePlus',
    Descripcion = 'La suscripción de Red Huellitas: insignia, mascota real con IA y beneficios de la comunidad.'
WHERE Codigo = 'hue_plus';

UPDATE SuscripcionPlan
SET Nombre = 'HuePlus Comercial',
    Descripcion = 'Todo lo de HuePlus, y además vendés en la tienda sin retención por comisión.'
WHERE Codigo IN ('hue_plus_comercial', 'vitrina_comercial');

UPDATE SuscripcionPlanItem i
JOIN SuscripcionPlan p ON p.PlanId = i.PlanId
SET i.Texto = 'Sin retención por comisión de venta, vendas lo que vendas'
WHERE p.Codigo IN ('hue_plus_comercial', 'vitrina_comercial')
  AND (i.Texto LIKE 'Sin retenci%' OR i.Texto LIKE '%comisi%venta%');

UPDATE SuscripcionPlanItem i
JOIN SuscripcionPlan p ON p.PlanId = i.PlanId
SET i.Texto = 'Insignia HuePlus en tu perfil'
WHERE p.Codigo = 'hue_plus' AND i.Orden = 1;

UPDATE SuscripcionPlanItem i
JOIN SuscripcionPlan p ON p.PlanId = i.PlanId
SET i.Texto = 'Crear tu mascota real con IA'
WHERE p.Codigo = 'hue_plus' AND i.Orden = 2;

UPDATE SuscripcionPlanItem i
JOIN SuscripcionPlan p ON p.PlanId = i.PlanId
SET i.Texto = 'Acceso anticipado a novedades de la comunidad'
WHERE p.Codigo = 'hue_plus' AND i.Orden = 3;

UPDATE SuscripcionPlanItem i
JOIN SuscripcionPlan p ON p.PlanId = i.PlanId
SET i.Texto = 'Todo lo incluido en HuePlus'
WHERE p.Codigo IN ('hue_plus_comercial', 'vitrina_comercial') AND i.Orden = 1;

UPDATE SuscripcionPlanItem i
JOIN SuscripcionPlan p ON p.PlanId = i.PlanId
SET i.Texto = 'Insignia HuePlus Comercial (distinta)'
WHERE p.Codigo IN ('hue_plus_comercial', 'vitrina_comercial') AND i.Orden = 2;

UPDATE SuscripcionPlanItem i
JOIN SuscripcionPlan p ON p.PlanId = i.PlanId
SET i.Texto = 'Sin retención por comisión de venta, vendas lo que vendas'
WHERE p.Codigo IN ('hue_plus_comercial', 'vitrina_comercial') AND i.Orden = 3;

UPDATE SuscripcionPlanItem i
JOIN SuscripcionPlan p ON p.PlanId = i.PlanId
SET i.Texto = 'Vitrina destacada en la tienda'
WHERE p.Codigo IN ('hue_plus_comercial', 'vitrina_comercial') AND i.Orden = 4;


-- -----------------------------------------------------------------------------
-- 034_verificacion_reintentos.sql
-- -----------------------------------------------------------------------------

-- Reintentos de verificación automática (Gemini/IA)
-- mysql --default-character-set=utf8mb4 -u root huellitas < sql/034_verificacion_reintentos.sql

SET NAMES utf8mb4;

SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioVerificacion' AND COLUMN_NAME = 'AutoReintentoEn'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE UsuarioVerificacion ADD COLUMN AutoReintentoEn DATETIME NULL AFTER KycEstado',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioVerificacion' AND COLUMN_NAME = 'AutoReintentos'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE UsuarioVerificacion ADD COLUMN AutoReintentos INT UNSIGNED NOT NULL DEFAULT 0 AFTER AutoReintentoEn',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @idx = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioVerificacion' AND INDEX_NAME = 'IX_Verif_AutoReintento'
);
SET @sql = IF(@idx = 0,
    'ALTER TABLE UsuarioVerificacion ADD KEY IX_Verif_AutoReintento (EstadoRevision, AutoReintentoEn)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 035_transito_donacion_acordado.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Tránsito y Donaciones: estado del trato ("acordado")
-- Idempotente: se puede correr más de una vez sin error.
--
-- Correr con cliente UTF-8:
--   mysql --default-character-set=utf8mb4 -u root huellitas < sql/035_transito_donacion_acordado.sql
-- ============================================================

-- ------------------------------------------------------------
-- Por qué hace falta una columna nueva y no alcanzaba con algo
-- que ya estaba.
--
-- El resto de los módulos puede bloquear la edición porque tiene
-- de dónde deducir que hay otra persona involucrada: Adopción
-- mira las postulaciones, Perdidos mira si ya se reencontró.
-- Tránsito y Donaciones no tenían ninguna señal: el acuerdo se
-- arregla por WhatsApp o por chat y en la base no queda rastro.
-- Sólo existía Estado A/I, que es "publicada / dada de baja".
--
-- Deducirlo de "alguien abrió una conversación" sería peor que
-- no bloquear nada: congelaría una publicación por una simple
-- consulta, y preguntar es justamente lo que uno quiere que
-- pase seguido.
--
-- Así que el estado lo marca el dueño a mano, y es reversible:
-- si el acuerdo se cae, vuelve a 'disponible' y la publicación
-- se puede volver a editar. Mismo criterio que Adopción, donde
-- cancelar la última postulación devuelve la edición.
-- ------------------------------------------------------------

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Transito' AND COLUMN_NAME = 'EstadoTransito');
SET @sql = IF(@col_exists = 0,
    "ALTER TABLE Transito ADD COLUMN EstadoTransito ENUM('disponible','acordado') NOT NULL DEFAULT 'disponible' AFTER DuracionDias",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Donacion' AND COLUMN_NAME = 'EstadoDonacion');
SET @sql = IF(@col_exists = 0,
    "ALTER TABLE Donacion ADD COLUMN EstadoDonacion ENUM('disponible','acordado') NOT NULL DEFAULT 'disponible' AFTER Especie",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- Índices: los listados filtran por estado para poder mostrar
-- primero lo que todavía está disponible.
-- ------------------------------------------------------------
SET @idx_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Transito' AND INDEX_NAME = 'IX_Transito_EstadoTransito');
SET @sql = IF(@idx_exists = 0,
    'CREATE INDEX IX_Transito_EstadoTransito ON Transito (EstadoTransito, Estado)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @idx_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Donacion' AND INDEX_NAME = 'IX_Donacion_EstadoDonacion');
SET @sql = IF(@idx_exists = 0,
    'CREATE INDEX IX_Donacion_EstadoDonacion ON Donacion (EstadoDonacion, Estado)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 036_adopcion_ubicacion.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Adopción: ubicación propia de la publicación
-- Idempotente: se puede correr más de una vez sin error.
--
-- Correr con cliente UTF-8:
--   mysql --default-character-set=utf8mb4 -u root huellitas < sql/036_adopcion_ubicacion.sql
-- ============================================================

-- ------------------------------------------------------------
-- Adopción era el único módulo publicable sin ubicación propia.
--
-- Todos los demás (Tránsito, Perdidos, Donaciones, Productos,
-- Veterinarias, Campañas) ya guardan dónde pasa la cosa. Adopción
-- no, y se venía resolviendo mostrando la zona del dueño — que es
-- justamente lo que no sirve: la zona del usuario lo sigue a él,
-- y si se muda cambia de lugar un animal que se sigue dando en
-- adopción en el mismo barrio de siempre.
--
-- Para el mapa esto es la diferencia entre un pin correcto y un
-- pin que miente, así que la ubicación pasa a ser de la
-- publicación, fijada cuando se publica.
--
-- Nullable porque las filas viejas no la tienen; se rellenan más
-- abajo con la del dueño, que es la mejor aproximación que hay
-- para lo ya cargado. De acá en adelante crear.php la exige.
-- ------------------------------------------------------------
SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Adopcion' AND COLUMN_NAME = 'ZonaDescripcion');
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Adopcion ADD COLUMN ZonaDescripcion VARCHAR(150) NULL AFTER Descripcion',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Adopcion' AND COLUMN_NAME = 'ZonaLat');
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Adopcion ADD COLUMN ZonaLat DECIMAL(10,7) NULL AFTER ZonaDescripcion',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Adopcion' AND COLUMN_NAME = 'ZonaLng');
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Adopcion ADD COLUMN ZonaLng DECIMAL(10,7) NULL AFTER ZonaLat',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- Backfill: sólo donde falta y sólo si el dueño tiene zona.
-- Idempotente por el IS NULL — una segunda corrida no pisa nada.
-- ------------------------------------------------------------
UPDATE Adopcion a
JOIN Usuario u ON u.UserId = a.UserId
SET a.ZonaDescripcion = COALESCE(a.ZonaDescripcion, u.ZonaDescripcion),
    a.ZonaLat         = COALESCE(a.ZonaLat, u.ZonaLat),
    a.ZonaLng         = COALESCE(a.ZonaLng, u.ZonaLng)
WHERE (a.ZonaLat IS NULL OR a.ZonaLng IS NULL)
  AND u.ZonaLat IS NOT NULL AND u.ZonaLng IS NOT NULL;

-- ------------------------------------------------------------
-- El mapa barre por caja de coordenadas antes de calcular
-- distancias, así que el índice va sobre el par.
-- ------------------------------------------------------------
SET @idx_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Adopcion' AND INDEX_NAME = 'IX_Adopcion_Zona');
SET @sql = IF(@idx_exists = 0,
    'CREATE INDEX IX_Adopcion_Zona ON Adopcion (Estado, ZonaLat, ZonaLng)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 037_mapa_indices_geo.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Mapa: índices geográficos en los módulos que se dibujan
-- Idempotente: se puede correr más de una vez sin error.
--
-- Correr con cliente UTF-8:
--   mysql --default-character-set=utf8mb4 -u root huellitas < sql/037_mapa_indices_geo.sql
-- ============================================================

-- ------------------------------------------------------------
-- El mapa consulta siete tablas de una, filtrando por una caja
-- de coordenadas alrededor del usuario. Sin índice cada una es
-- un full scan, y multiplicado por siete se nota enseguida.
--
-- El orden de las columnas importa: `Estado` primero porque
-- descarta de entrada todo lo dado de baja, y recién después el
-- par de coordenadas para el rango. Al revés MySQL no puede usar
-- el índice para el filtro de estado.
--
-- MySQL no tiene índice espacial usable acá sin migrar a columnas
-- POINT y SRID, que sería rehacer el modelo de siete módulos por
-- una ganancia que a esta escala no se ve. La caja + haversine
-- sobre el subconjunto alcanza de sobra.
-- ------------------------------------------------------------

-- Transito
SET @idx = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Transito' AND INDEX_NAME = 'IX_Transito_Zona');
SET @sql = IF(@idx = 0, 'CREATE INDEX IX_Transito_Zona ON Transito (Estado, ZonaLat, ZonaLng)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Donacion
SET @idx = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Donacion' AND INDEX_NAME = 'IX_Donacion_Zona');
SET @sql = IF(@idx = 0, 'CREATE INDEX IX_Donacion_Zona ON Donacion (Estado, ZonaLat, ZonaLng)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Perdido (sus coordenadas se llaman UltimoLugar*)
SET @idx = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Perdido' AND INDEX_NAME = 'IX_Perdido_Lugar');
SET @sql = IF(@idx = 0, 'CREATE INDEX IX_Perdido_Lugar ON Perdido (Estado, UltimoLugarLat, UltimoLugarLng)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Producto
SET @idx = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Producto' AND INDEX_NAME = 'IX_Producto_Zona');
SET @sql = IF(@idx = 0, 'CREATE INDEX IX_Producto_Zona ON Producto (Estado, ZonaLat, ZonaLng)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Veterinaria
SET @idx = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Veterinaria' AND INDEX_NAME = 'IX_Veterinaria_Zona');
SET @sql = IF(@idx = 0, 'CREATE INDEX IX_Veterinaria_Zona ON Veterinaria (Estado, ZonaLat, ZonaLng)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Campania
SET @idx = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Campania' AND INDEX_NAME = 'IX_Campania_Zona');
SET @sql = IF(@idx = 0, 'CREATE INDEX IX_Campania_Zona ON Campania (Estado, ZonaLat, ZonaLng)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Usuario: los refugios salen de acá (TipoUsuario = 'refugio')
SET @idx = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND INDEX_NAME = 'IX_Usuario_Zona');
SET @sql = IF(@idx = 0, 'CREATE INDEX IX_Usuario_Zona ON Usuario (Estado, ZonaLat, ZonaLng)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 038_mapa_consumo.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Mapa: contador de cargas para no pasarse de la cuota de Mapbox
-- Idempotente: se puede correr más de una vez sin error.
--
-- Correr con cliente UTF-8:
--   mysql --default-character-set=utf8mb4 -u root huellitas < sql/038_mapa_consumo.sql
-- ============================================================

-- ------------------------------------------------------------
-- Mapbox cobra por "map load": cada vez que el navegador crea un
-- mapa. El plan gratuito da 50.000 por mes y arriba de eso
-- empieza a facturar, así que hace falta contarlas nosotros.
--
-- El contador vive en la base y no en la sesión ni en un archivo
-- porque tiene que ser uno solo para toda la app, sobrevivir a
-- reinicios y no depender de que el cliente diga la verdad.
--
-- Cuando el mes se llena, el servidor deja de entregar el token y
-- la app cae a MapLibre, que no tiene cuota. El mapa sigue
-- funcionando: cambia el proveedor de los mosaicos, nada más.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS MapaCargaMes (
    Periodo   CHAR(7)          NOT NULL PRIMARY KEY,  -- 'YYYY-MM'
    Cargas    INT UNSIGNED     NOT NULL DEFAULT 0,
    UpdatedAt DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Tope por usuario y por día: sin esto, una sola persona dejando
-- la pantalla abierta y recargando se come el cupo de todos antes
-- de fin de mes. El límite global solo no alcanza para eso.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS MapaCargaUsuarioDia (
    UserId  INT UNSIGNED NOT NULL,
    Dia     DATE         NOT NULL,
    Cargas  INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (UserId, Dia),
    CONSTRAINT FK_MapaCargaUsuarioDia_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 039_cuidados_especies.sql
-- -----------------------------------------------------------------------------

-- Amplía especies de Cuidados más allá de perro/gato/otro.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/039_cuidados_especies.sql

SET NAMES utf8mb4;

ALTER TABLE CuidadoRecomendacion
    MODIFY Especie VARCHAR(20) NOT NULL;

INSERT IGNORE INTO CuidadoRecomendacion (Especie, Categoria, Titulo, Resumen, Cuerpo, Orden) VALUES
('conejo','alimentacion','Heno todo el día','El heno no es un snack: es la base.','Los conejos necesitan heno de buena calidad disponible las 24 horas. Les desgasta los dientes (que crecen toda la vida) y les mantiene el aparato digestivo en marcha.\n\nEl pellet es un complemento medido, no el plato principal. Sumá verduras de hoja frescas y agua limpia siempre.',1),
('conejo','salud','No lo levantes mal','La columna de un conejo es frágil.','Nunca lo tomes solo de las orejas ni lo dejes colgando. Sostené el pecho y el tren trasero juntos.\n\nSi deja de comer aunque sea un día, es urgencia: su digestión no tolera el ayuno. Buscá veterinaria de exóticos antes de necesitarla.',1),
('conejo','convivencia','Espacio para saltar','La jaula chica no alcanza.','Necesita varias horas diarias fuera de la jaula en un espacio seguro. Sin eso aparecen obesidad, aburrimiento y problemas óseos.\n\nOjo con cables y plantas tóxicas: si llega, lo muerde.',1),

('ave','alimentacion','Semillas solas no alcanzan','Una dieta solo de semillas engorda y desnutre.','Mezclá pellets formulados para su especie, frutas y verduras aptas, y muy pocas semillas como premio.\n\nEl agua se cambia todos los días. Nunca aguacate, chocolate, cafeína ni alcohol.',1),
('ave','ejercicio','Vuelo y juguetes','Un ave aburrida se despluma.','La jaula tiene que permitir abrir las alas por completo. Sacala a volar o trepar en un ambiente seguro todos los días.\n\nRotá juguetes: necesitan destruir, forrajear y resolver cosas con el pico.',1),
('ave','salud','Corrientes y noches','Las aves se resfrían fácil.','Evitá corrientes y cambios bruscos de temperatura. Necesitan 10–12 horas de oscuridad y silencio para dormir bien.\n\nCualquier cambio de voz, postura o apetito merece consulta con un veterinario de aves.',1),

('pez','alimentacion','Poco y seguido','El exceso de comida pudre el agua.','Dale solo lo que coman en dos o tres minutos, una o dos veces al día. Lo que sobra ensucia y enferma.\n\nCada especie tiene su alimento: no uses el mismo para todos.',1),
('pez','salud','El agua es el hábitat','Si el agua falla, el pez enferma.','Ciclo el acuario antes de agregar peces, controlá amoníaco/nitritos y hacé cambios parciales de agua con regularidad.\n\nNo laves el filtro con agua de la canilla con cloro: matás las bacterias buenas.',1),
('pez','convivencia','Compatibilidad','No todos los peces pueden vivir juntos.','Investigá tamaño adulto, temperamento y parámetros (temperatura, pH) antes de mezclar especies.\n\nUn pez grande y territorial puede estresar o comerse a los chicos.',1),

('hamster','alimentacion','De noche comen','Son crepusculares/nocturnos.','Usá alimento específico para hámster y sumá snacks aptos con medida. Siempre hay agua limpia.\n\nNunca chocolate, cítricos ácidos en exceso ni comida chatarra humana.',1),
('hamster','convivencia','Uno por jaula','Suelen ser territoriales.','La mayoría de hámsteres viven solos. Juntarlos puede terminar en peleas graves.\n\nLa rueda debe ser sólida (sin barrotes) y del diámetro adecuado para no arquearles la espalda.',1),
('hamster','higiene','Sustrato seguro','El aserrín aromático irrita.','Usá sustrato apto para roedores, sin polvo fuerte. Limpiá la jaula con frecuencia pero dejá un rincón con olor familiar para que no se estrese.',1),

('cobayo','alimentacion','Vitamina C obligatoria','No la fabrican solos.','Además de heno ilimitado, necesitan fuente diaria de vitamina C (verduras aptas o suplemento indicado por el vet).\n\nSin eso aparecen problemas de piel, dientes y articulaciones.',1),
('cobayo','convivencia','Compañía','Son animales sociales.','Viven mejor en pareja o grupo compatible, con espacio amplio. Una jaula de pet shop suele ser chica.\n\nPresentalos con cuidado y observá peleas.',1),
('cobayo','salud','Dientes y pelo','Crece todo el tiempo.','El heno desgasta los dientes. Si babea, deja de comer o adelgaza, consultá.\n\nLos de pelo largo necesitan cepillado frecuente para evitar nudos y moscas.',1),

('tortuga','alimentacion','Según la especie','No hay una dieta única.','Tortugas terrestres, de agua y semiacuáticas comen distinto. Investigá la tuya: muchas necesitan calcio y exposición a UVB.\n\nLa lechuga sola no es una dieta completa.',1),
('tortuga','salud','Calor y luz UVB','Sin UVB enferman los huesos.','Necesitan gradiente térmico y lámpara UVB adecuada (se renueva según vida útil del fabricante).\n\nUn caparazón blando o deformado es señal de alarma.',1),
('tortuga','convivencia','Terrario amplio','Crecen más de lo que parece.','Calculá el tamaño adulto antes de comprarla. El hacinamiento genera estrés e infecciones.\n\nAgua limpia si es acuática; escondites secos y húmedos según especie.',1),

('huron','alimentacion','Dieta carnívora','No son roedores.','Necesitan alimento alto en proteína animal y bajo en fibra vegetal. La comida de gato de calidad a veces se usa bajo consejo vet, nunca comida de perro como base.\n\nChocolate, uvas y cebolla también les son tóxicos.',1),
('huron','ejercicio','Horas fuera','Duermen mucho, pero despiertos explotan.','Varias horas diarias de juego supervisado fuera de la jaula. Escondé cables y huecos peligrosos.\n\nSin estímulo destruyen o se deprimen.',1),
('huron','salud','Vacunas y olores','Requieren controles específicos.','Consultá vacunas y desparasitación con un vet que conozca hurones. El olor baja mucho con castración/histerectomía y higiene del ambiente, no con baños constantes.',1);


-- -----------------------------------------------------------------------------
-- 040_donacion_categoria_ropa.sql
-- -----------------------------------------------------------------------------

-- Categoría ropa/comodidades en Donaciones.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/040_donacion_categoria_ropa.sql

SET NAMES utf8mb4;

ALTER TABLE Donacion
    MODIFY Categoria ENUM('alimento','insumo','ropa') NOT NULL;


-- -----------------------------------------------------------------------------
-- 041_especies_ampliadas.sql
-- -----------------------------------------------------------------------------

-- Amplía Especie en tablas de mascotas / rescate / tienda (como Cuidados).
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/041_especies_ampliadas.sql

SET NAMES utf8mb4;

ALTER TABLE RazaCatalogo
    MODIFY Especie VARCHAR(20) NOT NULL;

ALTER TABLE Mascota
    MODIFY Especie VARCHAR(20) NOT NULL;

ALTER TABLE Adopcion
    MODIFY Especie VARCHAR(20) NOT NULL;

ALTER TABLE Perdido
    MODIFY Especie VARCHAR(20) NOT NULL;

ALTER TABLE Transito
    MODIFY Especie VARCHAR(20) NULL;

ALTER TABLE Donacion
    MODIFY Especie VARCHAR(20) NULL;

ALTER TABLE Producto
    MODIFY Especie VARCHAR(20) NULL;


-- -----------------------------------------------------------------------------
-- 042_reacciones_ampliadas.sql
-- -----------------------------------------------------------------------------

-- Amplía reacciones de publicaciones.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/042_reacciones_ampliadas.sql

SET NAMES utf8mb4;

ALTER TABLE PostReaccion
    MODIFY Tipo ENUM(
        'like',
        'me_divierte',
        'amor',
        'asombro',
        'triste',
        'abrazo',
        'huella',
        'apoyo',
        'guau',
        'michi'
    ) NOT NULL;


-- -----------------------------------------------------------------------------
-- 043_campanias_inscripcion.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Campañas: inscripción con formulario, cupo y lista de espera
-- Idempotente: se puede correr más de una vez sin error.
--
-- Correr con cliente UTF-8:
--   mysql --default-character-set=utf8mb4 -u root huellitas < sql/043_campanias_inscripcion.sql
-- ============================================================

-- ------------------------------------------------------------
-- Campania: mensaje de aviso y límite para darse de baja.
--
-- `CupoMaximo` NULL ya significaba "sin límite", así que no hace
-- falta un flag aparte: agregarlo daría dos fuentes para el mismo
-- dato y tarde o temprano se contradicen.
-- ------------------------------------------------------------
SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Campania' AND COLUMN_NAME = 'MensajeAviso');
SET @sql = IF(@c = 0,
    'ALTER TABLE Campania ADD COLUMN MensajeAviso TEXT NULL AFTER Descripcion',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Horas antes de FechaDesde hasta las que se admite la baja.
-- NULL = se puede dar de baja siempre.
SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Campania' AND COLUMN_NAME = 'BajaLimiteHoras');
SET @sql = IF(@c = 0,
    'ALTER TABLE Campania ADD COLUMN BajaLimiteHoras INT UNSIGNED NULL AFTER CupoMaximo',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- CampaniaInscripcion: estado y posición.
--
-- `Posicion` es el número de orden en que se anotó, y NO se
-- recalcula al cancelar. Si se renumerara, alguien que se anotó
-- primero podría terminar detrás de otro por una baja ajena, y el
-- orden de la lista de espera es justamente lo que hay que poder
-- defender ante un reclamo.
--
-- Las canceladas se conservan (Estado='cancelada') en vez de
-- borrarse: hacen falta para saber quién se dio de baja y cuándo,
-- sobre todo con el aviso de ausencia.
-- ------------------------------------------------------------
SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'CampaniaInscripcion' AND COLUMN_NAME = 'Estado');
SET @sql = IF(@c = 0,
    "ALTER TABLE CampaniaInscripcion ADD COLUMN Estado ENUM('confirmada','lista_espera','cancelada','ausente') NOT NULL DEFAULT 'confirmada' AFTER UserId",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'CampaniaInscripcion' AND COLUMN_NAME = 'Posicion');
SET @sql = IF(@c = 0,
    'ALTER TABLE CampaniaInscripcion ADD COLUMN Posicion INT UNSIGNED NOT NULL DEFAULT 0 AFTER Estado',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'CampaniaInscripcion' AND COLUMN_NAME = 'CanceladaEn');
SET @sql = IF(@c = 0,
    'ALTER TABLE CampaniaInscripcion ADD COLUMN CanceladaEn DATETIME NULL',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'CampaniaInscripcion' AND COLUMN_NAME = 'AvisoAusenciaEn');
SET @sql = IF(@c = 0,
    'ALTER TABLE CampaniaInscripcion ADD COLUMN AvisoAusenciaEn DATETIME NULL',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'CampaniaInscripcion' AND COLUMN_NAME = 'NotaAusencia');
SET @sql = IF(@c = 0,
    'ALTER TABLE CampaniaInscripcion ADD COLUMN NotaAusencia VARCHAR(255) NULL',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @idx = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'CampaniaInscripcion' AND INDEX_NAME = 'IX_CampaniaInscripcion_Orden');
SET @sql = IF(@idx = 0,
    'CREATE INDEX IX_CampaniaInscripcion_Orden ON CampaniaInscripcion (CampaniaId, Estado, Posicion)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- Formulario: mismas tres tablas que Adopción, mismos nombres de
-- columna. Un formulario dinámico ya resuelto en este proyecto no
-- se reinventa con otra forma.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS CampaniaPregunta (
    CampaniaPreguntaId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    CampaniaId         INT UNSIGNED NOT NULL,
    Tipo               ENUM('texto','si_no','opcion_multiple') NOT NULL DEFAULT 'texto',
    Texto              VARCHAR(255) NOT NULL,
    Obligatoria        TINYINT(1) NOT NULL DEFAULT 1,
    Orden              TINYINT UNSIGNED NOT NULL DEFAULT 0,
    CONSTRAINT FK_CampaniaPregunta_Campania FOREIGN KEY (CampaniaId) REFERENCES Campania(CampaniaId),
    INDEX IX_CampaniaPregunta_Campania (CampaniaId, Orden)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS CampaniaPreguntaOpcion (
    CampaniaPreguntaOpcionId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    CampaniaPreguntaId       INT UNSIGNED NOT NULL,
    Texto                    VARCHAR(150) NOT NULL,
    Orden                    TINYINT UNSIGNED NOT NULL DEFAULT 0,
    CONSTRAINT FK_CampaniaPreguntaOpcion_Pregunta FOREIGN KEY (CampaniaPreguntaId) REFERENCES CampaniaPregunta(CampaniaPreguntaId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS CampaniaRespuesta (
    CampaniaRespuestaId      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    CampaniaInscripcionId    INT UNSIGNED NOT NULL,
    CampaniaPreguntaId       INT UNSIGNED NOT NULL,
    RespuestaTexto           TEXT NULL,
    CampaniaPreguntaOpcionId INT UNSIGNED NULL,
    CONSTRAINT FK_CampaniaRespuesta_Inscripcion FOREIGN KEY (CampaniaInscripcionId) REFERENCES CampaniaInscripcion(CampaniaInscripcionId),
    CONSTRAINT FK_CampaniaRespuesta_Pregunta FOREIGN KEY (CampaniaPreguntaId) REFERENCES CampaniaPregunta(CampaniaPreguntaId),
    INDEX IX_CampaniaRespuesta_Inscripcion (CampaniaInscripcionId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 044_direccion_lugares.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Dirección exacta para los lugares con puerta a la calle
-- Idempotente: se puede correr más de una vez sin error.
--
-- Correr con cliente UTF-8:
--   mysql --default-character-set=utf8mb4 -u root huellitas < sql/044_direccion_lugares.sql
-- ============================================================

-- ------------------------------------------------------------
-- Hasta ahora sólo existía `ZonaDescripcion`, que es el barrio
-- ("Palermo"). Sirve para filtrar y para las publicaciones de
-- personas, donde la dirección justamente NO se publica.
--
-- Pero en una veterinaria, un refugio o una campaña, la calle y
-- el número son el dato que la gente necesita para llegar. Va en
-- una columna aparte y no reusando ZonaDescripcion porque los dos
-- se muestran juntos y significan cosas distintas.
--
-- Nullable: no todos los cargan, y una campaña en una plaza puede
-- no tener dirección postal.
-- ------------------------------------------------------------

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Veterinaria' AND COLUMN_NAME = 'Direccion');
SET @sql = IF(@c = 0,
    'ALTER TABLE Veterinaria ADD COLUMN Direccion VARCHAR(200) NULL AFTER Horario',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Campania' AND COLUMN_NAME = 'Direccion');
SET @sql = IF(@c = 0,
    'ALTER TABLE Campania ADD COLUMN Direccion VARCHAR(200) NULL AFTER ZonaDescripcion',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Los refugios son usuarios (TipoUsuario = 'refugio'), no tienen
-- tabla propia, así que la dirección va en Usuario.
SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'Direccion');
SET @sql = IF(@c = 0,
    'ALTER TABLE Usuario ADD COLUMN Direccion VARCHAR(200) NULL AFTER ZonaDescripcion',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 045_equipos.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Equipos (organizaciones) y calificaciones cruzadas
-- Idempotente: se puede correr más de una vez sin error.
--
-- Correr con cliente UTF-8:
--   mysql --default-character-set=utf8mb4 -u root huellitas < sql/045_equipos.sql
-- ============================================================

-- ------------------------------------------------------------
-- Por qué una tabla de equipos y no reusar TipoUsuario.
--
-- Hasta ahora "refugio" era un tipo de cuenta: una persona se
-- registraba como refugio y ese era todo el modelo. Eso rompe en
-- cuanto la organización tiene más de una persona (la que atiende
-- el teléfono y la que hace las campañas) o cuando la organización
-- no es ninguna de las categorías que teníamos —el gobierno de la
-- ciudad no es una veterinaria ni un refugio, pero hace campañas.
--
-- Un equipo es una entidad aparte con miembros. Cada persona
-- conserva su usuario propio y pertenece (o no) a un equipo. Así
-- se puede entrar a un equipo existente en vez de crear uno nuevo
-- y duplicar la misma organización cinco veces.
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS TipoEquipoCatalogo (
    TipoEquipoId    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    Codigo          VARCHAR(30)  NOT NULL,
    Nombre          VARCHAR(80)  NOT NULL,
    -- Nombre de ícono de Ionicons y color de la insignia: el catálogo
    -- decide cómo se ve cada tipo, así el día que se suma uno nuevo no
    -- hay que tocar el frontend.
    Icono           VARCHAR(40)  NOT NULL DEFAULT 'people',
    Color           VARCHAR(9)   NOT NULL DEFAULT '#6C8CFF',
    Orden           INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (TipoEquipoId),
    UNIQUE KEY uq_tipoequipo_codigo (Codigo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO TipoEquipoCatalogo (Codigo, Nombre, Icono, Color, Orden) VALUES
    ('refugio',     'Refugio',              'home',            '#F97362', 1),
    ('protectora',  'Protectora',           'shield-checkmark','#FF8A4C', 2),
    ('veterinaria', 'Veterinaria',          'medkit',          '#4FC3F7', 3),
    ('ong',         'ONG',                  'heart',           '#B76CFF', 4),
    ('gobierno',    'Organismo público',    'business',        '#59D9A5', 5),
    ('rescatista',  'Grupo de rescatistas', 'paw',             '#FFC857', 6),
    ('otro',        'Otro',                 'people',          '#8FA0B5', 9)
ON DUPLICATE KEY UPDATE Nombre = VALUES(Nombre), Icono = VALUES(Icono),
    Color = VALUES(Color), Orden = VALUES(Orden);

CREATE TABLE IF NOT EXISTS Equipo (
    EquipoId        INT UNSIGNED NOT NULL AUTO_INCREMENT,
    TipoEquipoId    INT UNSIGNED NOT NULL,
    Nombre          VARCHAR(150) NOT NULL,
    Descripcion     TEXT         NULL,
    AvatarPath      VARCHAR(255) NULL,
    Email           VARCHAR(150) NULL,
    Telefono        VARCHAR(30)  NULL,
    SitioWeb        VARCHAR(200) NULL,
    -- Un equipo es una organización con puerta a la calle: igual que
    -- las veterinarias, su ubicación se publica exacta (ver sql/044).
    Direccion       VARCHAR(200) NULL,
    ZonaDescripcion VARCHAR(150) NULL,
    ZonaLat         DECIMAL(10,7) NULL,
    ZonaLng         DECIMAL(10,7) NULL,
    -- Lo pone moderación. Es lo que separa "me puse Gobierno de la Ciudad
    -- en el nombre" de serlo, así que no puede ser autoservicio.
    Verificado      TINYINT(1)   NOT NULL DEFAULT 0,
    Estado          CHAR(1)      NOT NULL DEFAULT 'A',
    CreatedAt       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (EquipoId),
    KEY idx_equipo_tipo (TipoEquipoId, Estado),
    KEY idx_equipo_geo (ZonaLat, ZonaLng),
    CONSTRAINT fk_equipo_tipo FOREIGN KEY (TipoEquipoId)
        REFERENCES TipoEquipoCatalogo (TipoEquipoId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Membresías.
--
-- `Estado = 'pendiente'` es el pedido de unirse: lo aprueba alguien
-- que ya está adentro con rol dueño/admin. Sin esa aprobación
-- cualquiera se colgaría del nombre de una organización conocida.
--
-- Las salidas y los rechazos no se borran: quedan como historial
-- para poder responder "¿quién estuvo en este equipo?".
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS EquipoMiembro (
    EquipoMiembroId   INT UNSIGNED NOT NULL AUTO_INCREMENT,
    EquipoId          INT UNSIGNED NOT NULL,
    UserId            INT UNSIGNED NOT NULL,
    Rol               ENUM('dueno','admin','miembro') NOT NULL DEFAULT 'miembro',
    Estado            ENUM('pendiente','activo','rechazado','salio') NOT NULL DEFAULT 'pendiente',
    Mensaje           VARCHAR(300) NULL,
    CreatedAt         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ResueltoEn        DATETIME NULL,
    ResueltoPorUserId INT UNSIGNED NULL,
    PRIMARY KEY (EquipoMiembroId),
    UNIQUE KEY uq_equipo_usuario (EquipoId, UserId),
    KEY idx_miembro_usuario (UserId, Estado),
    KEY idx_miembro_equipo (EquipoId, Estado),
    CONSTRAINT fk_miembro_equipo FOREIGN KEY (EquipoId)
        REFERENCES Equipo (EquipoId) ON DELETE CASCADE,
    CONSTRAINT fk_miembro_usuario FOREIGN KEY (UserId)
        REFERENCES Usuario (UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Una campaña puede ser de un equipo o de una persona suelta.
-- NULL = la organiza la persona de `UserId`, como hasta ahora.
-- `UserId` se conserva igual porque sigue haciendo falta saber
-- quién la cargó, aunque la organice el equipo.
-- ------------------------------------------------------------
SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Campania' AND COLUMN_NAME = 'EquipoId');
SET @sql = IF(@c = 0,
    'ALTER TABLE Campania ADD COLUMN EquipoId INT UNSIGNED NULL AFTER UserId',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Campania' AND INDEX_NAME = 'idx_campania_equipo');
SET @sql = IF(@c = 0,
    'ALTER TABLE Campania ADD KEY idx_campania_equipo (EquipoId, Estado)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- Asistencia real, distinta del aviso de ausencia.
--
-- `Estado = 'ausente'` ya existía y significa "avisó que no venía",
-- que es buena fe. Lo que hacía falta es lo otro: se anotó, no
-- avisó y no apareció. Se marca después de la campaña desde el
-- panel del organizador.
--
-- NULL = todavía no se pasó lista. No es lo mismo que "no vino",
-- y usar 0 por defecto convertiría en faltador a todo el que
-- participó de una campaña donde nadie tomó asistencia.
-- ------------------------------------------------------------
SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'CampaniaInscripcion' AND COLUMN_NAME = 'Asistio');
SET @sql = IF(@c = 0,
    "ALTER TABLE CampaniaInscripcion ADD COLUMN Asistio ENUM('si','no') NULL AFTER NotaAusencia",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'CampaniaInscripcion' AND COLUMN_NAME = 'AsistenciaEn');
SET @sql = IF(@c = 0,
    'ALTER TABLE CampaniaInscripcion ADD COLUMN AsistenciaEn DATETIME NULL AFTER Asistio',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- Calificaciones cruzadas.
--
-- Una sola tabla para los dos sentidos (el usuario califica al
-- organizador y el organizador al usuario) porque es exactamente
-- el mismo dato: quién califica, a quién, en qué contexto, cuánto
-- y por qué. Dos tablas simétricas obligarían a duplicar cada
-- consulta de promedio y a mantener las dos iguales para siempre.
--
-- `DeTipo`/`ParaTipo` existen porque un extremo puede ser una
-- persona o un equipo: una campaña puede organizarla el gobierno
-- de la ciudad o un vecino, y en los dos casos hay que poder
-- calificar al organizador.
--
-- `DeUserId` es quién apretó el botón aunque califique el equipo:
-- hace falta para auditar y para no dejar que la misma persona
-- califique dos veces cambiando de sombrero.
--
-- `Contexto` deja lugar para calificar adopciones o compras más
-- adelante sin migrar nada; hoy sólo se usa 'campania'.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Calificacion (
    CalificacionId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    Contexto       ENUM('campania') NOT NULL DEFAULT 'campania',
    ContextoId     INT UNSIGNED NOT NULL,
    DeTipo         ENUM('usuario','equipo') NOT NULL,
    DeId           INT UNSIGNED NOT NULL,
    DeUserId       INT UNSIGNED NOT NULL,
    ParaTipo       ENUM('usuario','equipo') NOT NULL,
    ParaId         INT UNSIGNED NOT NULL,
    Puntaje        TINYINT UNSIGNED NOT NULL,
    Comentario     VARCHAR(600) NULL,
    Estado         CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (CalificacionId),
    -- Una calificación por par y contexto. Editar la propia es un
    -- UPDATE, no una fila nueva: si no, el promedio se infla votando
    -- muchas veces lo mismo.
    UNIQUE KEY uq_calificacion (Contexto, ContextoId, DeTipo, DeId, ParaTipo, ParaId),
    KEY idx_calificacion_para (ParaTipo, ParaId, Estado),
    KEY idx_calificacion_de (DeUserId, Estado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Las denuncias también pueden apuntar a un equipo o a una calificación.
SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'EquipoId');
SET @sql = IF(@c = 0,
    'ALTER TABLE Denuncia ADD COLUMN EquipoId INT UNSIGNED NULL',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'CalificacionId');
SET @sql = IF(@c = 0,
    'ALTER TABLE Denuncia ADD COLUMN CalificacionId INT UNSIGNED NULL',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 046_menores_tutela.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Seguridad infantil: edad, tutela y autorización de chats
-- Idempotente: se puede correr más de una vez sin error.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/046_menores_tutela.sql
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- Fecha de nacimiento del usuario.
--
-- Se guarda la FECHA y no la edad: una edad en TINYINT queda
-- vieja sola con el paso del tiempo, y alguien que hoy tiene 12
-- mañana tiene 13 sin que nadie toque nada. Arranca NULL porque
-- las cuentas que ya existen no la declararon nunca.
--
-- OJO: en `rh_es_menor()` un NULL se trata como MENOR, no como
-- adulto. Si el dato falta, la opción segura es restringir.
-- ------------------------------------------------------------
SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'FechaNacimiento');
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN FechaNacimiento DATE NULL',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Quién cargó la fecha: el propio usuario o su tutor. Sirve para
-- auditar y para no dejar que un menor se "corrija" la edad solo
-- si fue un adulto el que la declaró.
SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'EdadOrigen');
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Usuario ADD COLUMN EdadOrigen ENUM(''autodeclarada'',''tutor'') NULL',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Índice para poder listar menores sin tutor desde moderación.
SET @idx_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND INDEX_NAME = 'IX_Usuario_Nacimiento');
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Usuario ADD INDEX IX_Usuario_Nacimiento (FechaNacimiento)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- Tutela: vínculo entre un menor y un adulto responsable.
--
-- `IniciadaPor` existe porque la puede arrancar cualquiera de los
-- dos lados, y quien la inicia NO es quien la acepta: el otro
-- tiene que confirmar. Sin ese dato no se sabe a quién mostrarle
-- el botón de aceptar.
--
-- Las rechazadas y revocadas se conservan en vez de borrarse,
-- para que quede el rastro de que el vínculo existió.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Tutela (
    TutelaId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    UserIdMenor INT UNSIGNED NOT NULL,
    UserIdTutor INT UNSIGNED NOT NULL,
    Estado ENUM('pendiente','aceptada','rechazada','revocada') NOT NULL DEFAULT 'pendiente',
    IniciadaPor ENUM('menor','tutor') NOT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ResueltaEn DATETIME NULL,
    PRIMARY KEY (TutelaId),
    UNIQUE KEY UQ_Tutela_Par (UserIdMenor, UserIdTutor),
    KEY IX_Tutela_Menor (UserIdMenor, Estado),
    KEY IX_Tutela_Tutor (UserIdTutor, Estado),
    CONSTRAINT fk_tutela_menor FOREIGN KEY (UserIdMenor) REFERENCES Usuario(UserId) ON DELETE CASCADE,
    CONSTRAINT fk_tutela_tutor FOREIGN KEY (UserIdTutor) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Autorización por conversación.
--
-- Una fila por cada conversación en la que participa un menor.
-- El tutor la pasa a 'autorizada' o 'bloqueada'; mientras esté
-- 'pendiente' el chat no deja mandar nada.
--
-- La PK es (ConversacionId, UserIdMenor) y no incluye al tutor:
-- si el menor cambia de tutor, la decisión sigue siendo sobre la
-- misma conversación, y el tutor nuevo la revisa. Guardamos
-- UserIdTutor igual para saber quién resolvió.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ConversacionAutorizacion (
    ConversacionId INT UNSIGNED NOT NULL,
    UserIdMenor INT UNSIGNED NOT NULL,
    UserIdTutor INT UNSIGNED NULL,
    Estado ENUM('pendiente','autorizada','bloqueada') NOT NULL DEFAULT 'pendiente',
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ResueltaEn DATETIME NULL,
    PRIMARY KEY (ConversacionId, UserIdMenor),
    KEY IX_ConvAut_Tutor (UserIdTutor, Estado),
    KEY IX_ConvAut_Menor (UserIdMenor, Estado),
    CONSTRAINT fk_convaut_conv FOREIGN KEY (ConversacionId) REFERENCES Conversacion(ConversacionId) ON DELETE CASCADE,
    CONSTRAINT fk_convaut_menor FOREIGN KEY (UserIdMenor) REFERENCES Usuario(UserId) ON DELETE CASCADE,
    CONSTRAINT fk_convaut_tutor FOREIGN KEY (UserIdTutor) REFERENCES Usuario(UserId) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 047_chat_stickers.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Stickers propios en el chat + reacciones rápidas en Huellitas
-- Idempotente: se puede correr más de una vez sin error.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/047_chat_stickers.sql
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- Mensaje.Tipo suma 'sticker'.
--
-- El sticker viaja como un mensaje más (queda en el historial, cuenta como no
-- leído, respeta el candado de menores) pero la app lo dibuja sin burbuja.
-- Es la misma decisión que ya se había tomado con 'zumbido'.
--
-- En Texto se guarda el ID del sticker, no una URL: los dibujos son nuestros y
-- viven en el bundle de la app. Guardar una URL ataría los mensajes viejos a
-- una ruta que puede cambiar, y obligaría a bajar una imagen para algo que ya
-- está instalado.
-- ------------------------------------------------------------
SET @sql = (SELECT IF(
    (SELECT LOCATE('sticker', COLUMN_TYPE) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Mensaje' AND COLUMN_NAME = 'Tipo') = 0,
    'ALTER TABLE Mensaje MODIFY Tipo ENUM(''texto'',''zumbido'',''sticker'') NOT NULL DEFAULT ''texto''',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- ------------------------------------------------------------
-- Reacciones rápidas a una Huellita.
--
-- Una fila por (Historia, Usuario): tocar otra reacción reemplaza la anterior
-- en vez de acumular, que es como se comportan las reacciones en el resto de
-- la app. Por eso la PK es compuesta y no un id propio.
--
-- Es distinto de HistoriaRespuesta, que es un mensaje escrito: esto es un
-- toque y no abre conversación.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS HistoriaReaccion (
    HistoriaId INT UNSIGNED NOT NULL,
    UserId INT UNSIGNED NOT NULL,
    Tipo ENUM('huella','amor','divertido','asombro','triste','abrazo','guau','michi') NOT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (HistoriaId, UserId),
    KEY idx_historia_tipo (HistoriaId, Tipo),
    CONSTRAINT fk_hr_historia FOREIGN KEY (HistoriaId) REFERENCES Historia(HistoriaId) ON DELETE CASCADE,
    CONSTRAINT fk_hr_user FOREIGN KEY (UserId) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 048_hueplay_juegos.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- HuePlay: puntaje por usuario, partidas y desafíos entre cuentas
-- Idempotente: se puede correr más de una vez sin error.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/048_hueplay_juegos.sql
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- Progreso de juegos POR USUARIO.
--
-- Es distinto de MascotaJuego.nivel, que es el nivel de una mascota en
-- HueGotchi. Acá el nivel es de la cuenta y suma de todos los juegos, que es
-- lo que permite compararse con otros y retar a alguien.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS UsuarioJuegoPerfil (
    UserId INT UNSIGNED NOT NULL,
    PuntosTotales INT UNSIGNED NOT NULL DEFAULT 0,
    Nivel SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    PartidasJugadas INT UNSIGNED NOT NULL DEFAULT 0,
    DesafiosGanados INT UNSIGNED NOT NULL DEFAULT 0,
    DesafiosPerdidos INT UNSIGNED NOT NULL DEFAULT 0,
    UpdatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (UserId),
    KEY idx_ranking (PuntosTotales DESC),
    CONSTRAINT fk_ujp_user FOREIGN KEY (UserId) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Una fila por partida jugada, para historial y para el récord personal.
--
-- `JuegoCodigo` es texto y no una FK a un catálogo en base: los juegos viven
-- en el código (pantallas, reglas, dibujos), así que una tabla de catálogo
-- sería un espejo que hay que mantener sincronizado a mano.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS JuegoPartida (
    PartidaId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    JuegoCodigo VARCHAR(32) NOT NULL,
    UserId INT UNSIGNED NOT NULL,
    Puntos INT UNSIGNED NOT NULL DEFAULT 0,
    DuracionSegundos SMALLINT UNSIGNED NULL,
    /** Si nació de un desafío, para no contar dos veces el puntaje. */
    DesafioId INT UNSIGNED NULL,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (PartidaId),
    KEY idx_user_juego (UserId, JuegoCodigo, Puntos DESC),
    KEY idx_juego_puntos (JuegoCodigo, Puntos DESC),
    CONSTRAINT fk_jp_user FOREIGN KEY (UserId) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Desafío entre dos cuentas.
--
-- Decisión central: `Semilla` guarda la semilla del tablero y LOS DOS JUGADORES
-- JUEGAN EXACTAMENTE EL MISMO TABLERO. Con eso el duelo es justo sin necesidad
-- de tiempo real: cada uno juega cuando puede, gana el que hace más puntos.
-- En hosting compartido con PHP no hay websockets, así que un "tiempo real"
-- de verdad no era posible; esto da un duelo competitivo igual de emocionante
-- sin fingir una infraestructura que no existe.
--
-- Se puede retar a cualquiera, lo sigas o no, que es lo pedido. La protección
-- de menores no aplica acá porque un desafío no abre un canal de mensajes.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS JuegoDesafio (
    DesafioId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    JuegoCodigo VARCHAR(32) NOT NULL,
    UserIdRetador INT UNSIGNED NOT NULL,
    UserIdRetado INT UNSIGNED NOT NULL,
    Estado ENUM('pendiente','aceptado','terminado','rechazado','expirado') NOT NULL DEFAULT 'pendiente',
    Semilla INT UNSIGNED NOT NULL,
    PuntosRetador INT UNSIGNED NULL,
    PuntosRetado INT UNSIGNED NULL,
    GanadorUserId INT UNSIGNED NULL,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ExpiraEn DATETIME NOT NULL,
    PRIMARY KEY (DesafioId),
    KEY idx_retado (UserIdRetado, Estado),
    KEY idx_retador (UserIdRetador, Estado),
    CONSTRAINT fk_jd_retador FOREIGN KEY (UserIdRetador) REFERENCES Usuario(UserId) ON DELETE CASCADE,
    CONSTRAINT fk_jd_retado FOREIGN KEY (UserIdRetado) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 049_hueplay_turnos.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- HuePlay: partidas por turnos sobre un tablero compartido
-- Idempotente con el patrón information_schema + PREPARE de sql/025.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/049_hueplay_turnos.sql
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- Hasta ahora un desafío era siempre "cada uno juega su partida y se comparan
-- los puntajes" (HueMatch). Conecta 4 necesita otra cosa: UN tablero que los
-- dos van modificando por turnos.
--
-- Se agrega a `JuegoDesafio` en vez de crear una tabla nueva porque todo lo que
-- rodea al duelo —la bandeja, las notificaciones, el vencimiento, quién puede
-- rechazarlo— ya está resuelto ahí y sirve igual para los dos modos.
--
-- La diferencia importante contra el modo 'puntaje': acá **el servidor valida
-- cada jugada y decide quién ganó**. En HueMatch el puntaje lo calcula el
-- celular y sólo se le puede poner un techo; en un tablero por turnos el
-- servidor sabe si la columna es legal y si hay 4 en línea, así que no hay nada
-- que confiarle al cliente.
-- ------------------------------------------------------------

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'Modo') = 0,
    "ALTER TABLE JuegoDesafio ADD COLUMN Modo ENUM('puntaje','turnos') NOT NULL DEFAULT 'puntaje' AFTER JuegoCodigo",
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- Estado del tablero serializado. Para Conecta 4 son 42 caracteres
-- ('0' vacío, '1' retador, '2' retado), leídos de arriba hacia abajo.
-- Es texto y no una tabla de jugadas: el tablero completo entra en una celda,
-- se lee de un saque y no hace falta reconstruirlo movimiento por movimiento.
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'Tablero') = 0,
    'ALTER TABLE JuegoDesafio ADD COLUMN Tablero VARCHAR(128) NULL AFTER Semilla',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- De quién es el turno. NULL en el modo 'puntaje', donde no hay turnos.
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'TurnoDeUserId') = 0,
    'ALTER TABLE JuegoDesafio ADD COLUMN TurnoDeUserId INT UNSIGNED NULL AFTER Tablero',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- Cuántas fichas se pusieron. Sirve para detectar el empate sin recorrer el
-- tablero y para que el front sepa si tiene que refrescar.
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'Movimientos') = 0,
    'ALTER TABLE JuegoDesafio ADD COLUMN Movimientos SMALLINT UNSIGNED NOT NULL DEFAULT 0 AFTER TurnoDeUserId',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- `GanadorUserId` ya existe y se reusa. Para marcar el empate hace falta
-- distinguir "terminado sin ganador" de "todavía no terminó", y eso ya lo dice
-- `Estado`, así que no se agrega nada más.

-- Índice para la bandeja: "los duelos donde me toca mover".
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND INDEX_NAME = 'idx_turno') = 0,
    'ALTER TABLE JuegoDesafio ADD INDEX idx_turno (TurnoDeUserId, Estado)',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 050_hueplay_trivia.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- HueTrivia: preguntas de cuidado animal
-- Idempotente: se puede correr más de una vez sin duplicar preguntas.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/050_hueplay_trivia.sql
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- Las preguntas van en base y no en el código de la app.
--
-- Tres razones: se pueden agregar sin sacar una versión nueva de la app; se
-- pueden traducir de a poco (una fila por idioma) en vez de tener que tener los
-- 10 idiomas listos antes de publicar; y si una pregunta sale mal o está
-- desactualizada se apaga con `Estado` sin tocar nada más.
--
-- `Clave` agrupa la misma pregunta en distintos idiomas. Es lo que permite que
-- un duelo entre alguien en español y alguien en inglés reciba **las mismas
-- preguntas**, cada uno en su idioma: se sortean claves, no filas.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS TriviaPregunta (
    PreguntaId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    Clave VARCHAR(48) NOT NULL,
    Idioma CHAR(2) NOT NULL,
    Texto VARCHAR(400) NOT NULL,
    OpcionA VARCHAR(200) NOT NULL,
    OpcionB VARCHAR(200) NOT NULL,
    OpcionC VARCHAR(200) NOT NULL,
    OpcionD VARCHAR(200) NOT NULL,
    /** Nunca viaja al cliente: el servidor corrige. */
    Correcta ENUM('A','B','C','D') NOT NULL,
    Explicacion VARCHAR(400) NULL,
    Estado CHAR(1) NOT NULL DEFAULT 'A',
    PRIMARY KEY (PreguntaId),
    UNIQUE KEY uk_clave_idioma (Clave, Idioma),
    KEY idx_idioma (Idioma, Estado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Preguntas iniciales. `INSERT IGNORE` contra el único (Clave, Idioma) hace que
-- correr la migración de nuevo no duplique nada, y que agregar preguntas más
-- adelante sea sumar filas acá abajo.
--
-- Hoy están cargadas en español e inglés. Los otros 8 idiomas caen a español
-- por el fallback del endpoint hasta que se carguen: es preferible una pregunta
-- entendible en otro idioma que una pantalla vacía.
-- ------------------------------------------------------------
INSERT IGNORE INTO TriviaPregunta (Clave, Idioma, Texto, OpcionA, OpcionB, OpcionC, OpcionD, Correcta, Explicacion) VALUES
('vacuna_cachorro', 'es', '¿A partir de qué edad se puede dar la primera vacuna a un cachorro?', 'A las 6-8 semanas', 'Al nacer', 'Al año de vida', 'A los 6 meses', 'A', 'Antes de las 6 semanas todavía lo protegen los anticuerpos de la madre.'),
('chocolate', 'es', '¿Por qué el chocolate es peligroso para los perros?', 'Porque tiene teobromina, que no pueden metabolizar', 'Porque tiene mucha azúcar', 'Porque les mancha los dientes', 'Porque les da sueño', 'A', 'La teobromina les afecta el corazón y el sistema nervioso.'),
('castracion_edad', 'es', '¿Cuál es el principal beneficio de castrar a una mascota?', 'Evita camadas no deseadas y previene algunas enfermedades', 'La hace más obediente', 'Le cambia el color del pelo', 'Le alarga las patas', 'A', NULL),
('gato_leche', 'es', '¿Es buena idea darle leche de vaca a un gato adulto?', 'No, la mayoría es intolerante a la lactosa', 'Sí, todos los días', 'Sí, pero sólo tibia', 'Sí, reemplaza el agua', 'A', 'De adultos pierden la enzima que digiere la lactosa.'),
('paseo_calor', 'es', '¿Cuándo NO conviene pasear a un perro en verano?', 'Al mediodía, con el asfalto caliente', 'Temprano a la mañana', 'Al atardecer', 'De noche', 'A', 'El asfalto puede quemarle las almohadillas.'),
('microchip', 'es', '¿Para qué sirve el microchip en una mascota?', 'Para identificarla si se pierde', 'Para rastrearla por GPS en tiempo real', 'Para medirle la temperatura', 'Para abrirle la puerta', 'A', 'No tiene GPS: guarda un número que se lee con un lector.'),
('uvas', 'es', '¿Cuál de estos alimentos es tóxico para perros y gatos?', 'Las uvas y pasas de uva', 'La zanahoria', 'El arroz cocido', 'La manzana sin semillas', 'A', NULL),
('celo_gata', 'es', '¿Cada cuánto entra en celo una gata sin castrar?', 'Varias veces al año, sobre todo en primavera y verano', 'Una vez en la vida', 'Una vez cada 5 años', 'Nunca', 'A', NULL),
('perro_cola', 'es', 'Un perro moviendo la cola, ¿siempre está contento?', 'No, también puede estar nervioso o alerta', 'Sí, siempre', 'Sólo si es cachorro', 'Sólo si ladra al mismo tiempo', 'A', 'Hay que mirar todo el cuerpo, no sólo la cola.'),
('agua_fresca', 'es', '¿Con qué frecuencia hay que cambiarle el agua a una mascota?', 'Todos los días, al menos una vez', 'Una vez por semana', 'Una vez por mes', 'Sólo en verano', 'A', NULL),
('gato_arenero', 'es', '¿Cuántos areneros conviene tener con dos gatos en casa?', 'Tres: uno más que la cantidad de gatos', 'Uno solo alcanza', 'Ninguno, van afuera', 'Cinco como mínimo', 'A', 'La regla es un arenero por gato más uno.'),
('pulgas', 'es', '¿Las pulgas sólo aparecen en verano?', 'No, con calefacción pueden sobrevivir todo el año', 'Sí, sólo en verano', 'Sí, sólo en invierno', 'Sólo si el perro sale al campo', 'A', NULL),
('adopcion_edad', 'es', '¿A qué edad mínima conviene separar a un cachorro de su madre?', 'A las 8 semanas', 'A las 2 semanas', 'Al día siguiente de nacer', 'Al año', 'A', 'Antes de eso todavía aprende conductas sociales de la camada.'),
('huesos_cocidos', 'es', '¿Se le pueden dar huesos cocidos a un perro?', 'No, se astillan y pueden perforarle el intestino', 'Sí, son los mejores', 'Sí, si son de pollo', 'Sí, una vez por semana', 'A', NULL),
('gato_ronronea', 'es', 'Un gato que ronronea, ¿siempre está a gusto?', 'No, también ronronean cuando tienen dolor o miedo', 'Sí, siempre', 'Sólo cuando come', 'Sólo de noche', 'A', NULL),
('desparasitar', 'es', '¿Cada cuánto se suele desparasitar a un perro adulto sano?', 'Cada 3 a 6 meses, según indicación veterinaria', 'Una vez en la vida', 'Todos los días', 'Cada 5 años', 'A', NULL),
('auto_calor', 'es', '¿Qué pasa si dejo a mi perro en el auto cerrado en verano?', 'Puede sufrir un golpe de calor mortal en minutos', 'No pasa nada si hay sombra', 'Se duerme tranquilo', 'Sólo pasa si el auto es negro', 'A', NULL),
('correa_ciudad', 'es', '¿Por qué conviene llevar al perro con correa en la ciudad?', 'Por su seguridad y la de los demás', 'Porque es más lindo', 'Porque camina más rápido', 'Porque así no ladra', 'A', NULL),
('gato_ventana', 'es', '¿Qué es el "síndrome del gato paracaidista"?', 'Caídas desde ventanas o balcones sin red', 'Un juego con paracaídas', 'Una raza de gato', 'Una vacuna', 'A', 'Por eso se recomienda poner redes de protección.'),
('perro_viejo', 'es', 'Un perro mayor que duerme mucho más que antes, ¿qué conviene hacer?', 'Consultar al veterinario: puede haber algo detrás', 'Nada, es normal y listo', 'Despertarlo seguido', 'Darle más comida', 'A', NULL),
('cepillado', 'es', '¿Para qué sirve cepillar a un gato de pelo largo?', 'Evita nudos y reduce las bolas de pelo', 'Para que crezca más rápido', 'Para que cambie de color', 'No sirve para nada', 'A', NULL),
('collar_isabelino', 'es', '¿Para qué se usa el collar isabelino después de una cirugía?', 'Para que no se lama ni se muerda la herida', 'Para que no ladre', 'Para que no coma', 'Para abrigarlo', 'A', NULL),
('temperatura_perro', 'es', '¿Cuál es la temperatura corporal normal de un perro?', 'Entre 38 y 39 grados', 'Entre 33 y 34 grados', 'Entre 41 y 42 grados', 'La misma que la humana', 'A', 'Es más alta que la de las personas.'),
('socializacion', 'es', '¿Cuál es la mejor etapa para socializar a un cachorro?', 'Entre las 3 y las 12 semanas de vida', 'Después de los 3 años', 'Nunca, se socializa solo', 'Sólo cuando ya está castrado', 'A', NULL),
('gato_agua', 'es', '¿Por qué muchos gatos toman poca agua del bebedero?', 'Prefieren agua en movimiento y lejos de la comida', 'No necesitan agua', 'Sólo toman leche', 'Toman del aire', 'A', 'Por eso funcionan bien las fuentes de agua.'),
('perro_cebolla', 'es', '¿La cebolla y el ajo son seguros para los perros?', 'No, dañan sus glóbulos rojos', 'Sí, en cualquier cantidad', 'Sí, si están cocidos', 'Sí, una vez por semana', 'A', NULL),
('rescate_calle', 'es', 'Si encontrás un perro perdido en la calle, ¿qué es lo primero?', 'Ver si tiene chapita o microchip y avisar en la zona', 'Llevártelo directamente a tu casa para siempre', 'Ignorarlo', 'Soltarlo en otro barrio', 'A', NULL),
('gato_cajas', 'es', '¿Por qué a los gatos les gustan las cajas?', 'Les dan sensación de refugio y de seguridad', 'Porque son de cartón', 'Porque tienen olor a comida', 'Porque son cuadradas', 'A', NULL),
('vacuna_antirrabica', 'es', '¿La vacuna antirrábica es obligatoria en la mayoría de los lugares?', 'Sí, y se repite periódicamente', 'No, es opcional', 'Sólo para gatos', 'Sólo para perros de raza', 'A', NULL),
('ejercicio_diario', 'es', '¿Qué pasa si un perro activo no hace suficiente ejercicio?', 'Puede desarrollar ansiedad y conductas destructivas', 'Nada, se adapta', 'Se pone más obediente', 'Duerme mejor de noche', 'A', NULL),
('vacuna_cachorro', 'en', 'At what age can a puppy get its first vaccine?', 'At 6-8 weeks', 'At birth', 'At one year old', 'At 6 months', 'A', 'Before 6 weeks the mother\'s antibodies still protect them.'),
('chocolate', 'en', 'Why is chocolate dangerous for dogs?', 'It contains theobromine, which they cannot metabolise', 'It has too much sugar', 'It stains their teeth', 'It makes them sleepy', 'A', 'Theobromine affects their heart and nervous system.'),
('castracion_edad', 'en', 'What is the main benefit of neutering a pet?', 'It prevents unwanted litters and some diseases', 'It makes them more obedient', 'It changes their coat colour', 'It makes their legs longer', 'A', NULL),
('gato_leche', 'en', 'Is cow milk a good idea for an adult cat?', 'No, most of them are lactose intolerant', 'Yes, every day', 'Yes, but only warm', 'Yes, it replaces water', 'A', 'As adults they lose the enzyme that digests lactose.'),
('paseo_calor', 'en', 'When should you NOT walk a dog in summer?', 'At midday, when the asphalt is hot', 'Early in the morning', 'At sunset', 'At night', 'A', 'Hot asphalt can burn their paw pads.'),
('microchip', 'en', 'What is a pet microchip for?', 'To identify them if they get lost', 'To track them by GPS in real time', 'To measure their temperature', 'To open the door for them', 'A', 'It has no GPS: it stores a number read by a scanner.'),
('uvas', 'en', 'Which of these foods is toxic to dogs and cats?', 'Grapes and raisins', 'Carrot', 'Cooked rice', 'Apple without seeds', 'A', NULL),
('celo_gata', 'en', 'How often does an unspayed cat go into heat?', 'Several times a year, mostly in spring and summer', 'Once in a lifetime', 'Once every 5 years', 'Never', 'A', NULL),
('perro_cola', 'en', 'Is a dog wagging its tail always happy?', 'No, it can also be nervous or alert', 'Yes, always', 'Only if it is a puppy', 'Only if it barks at the same time', 'A', 'You have to read the whole body, not just the tail.'),
('agua_fresca', 'en', 'How often should you change a pet water bowl?', 'Every day, at least once', 'Once a week', 'Once a month', 'Only in summer', 'A', NULL),
('gato_arenero', 'en', 'How many litter boxes should you have for two cats?', 'Three: one more than the number of cats', 'One is enough', 'None, they go outside', 'At least five', 'A', 'The rule is one box per cat plus one.'),
('pulgas', 'en', 'Do fleas only appear in summer?', 'No, with indoor heating they survive all year', 'Yes, summer only', 'Yes, winter only', 'Only if the dog goes to the countryside', 'A', NULL),
('adopcion_edad', 'en', 'What is the minimum age to separate a puppy from its mother?', 'At 8 weeks', 'At 2 weeks', 'The day after birth', 'At one year', 'A', 'Before that they are still learning social behaviour from the litter.'),
('huesos_cocidos', 'en', 'Can you give cooked bones to a dog?', 'No, they splinter and can pierce the intestine', 'Yes, they are the best', 'Yes, if they are chicken bones', 'Yes, once a week', 'A', NULL),
('gato_ronronea', 'en', 'Is a purring cat always comfortable?', 'No, they also purr when in pain or scared', 'Yes, always', 'Only while eating', 'Only at night', 'A', NULL),
('desparasitar', 'en', 'How often is a healthy adult dog usually dewormed?', 'Every 3 to 6 months, as advised by a vet', 'Once in a lifetime', 'Every day', 'Every 5 years', 'A', NULL),
('auto_calor', 'en', 'What happens if you leave a dog in a closed car in summer?', 'It can suffer fatal heatstroke within minutes', 'Nothing if it is in the shade', 'It sleeps peacefully', 'It only matters if the car is black', 'A', NULL),
('correa_ciudad', 'en', 'Why should a dog be leashed in the city?', 'For its own safety and everyone else', 'Because it looks nicer', 'Because it walks faster', 'Because it stops barking', 'A', NULL),
('gato_ventana', 'en', 'What is "high-rise syndrome" in cats?', 'Falls from unscreened windows or balconies', 'A game with parachutes', 'A cat breed', 'A vaccine', 'A', 'That is why protective netting is recommended.'),
('perro_viejo', 'en', 'An older dog sleeping much more than before: what should you do?', 'See a vet: something may be behind it', 'Nothing, it is just normal', 'Wake it up often', 'Feed it more', 'A', NULL),
('cepillado', 'en', 'Why brush a long-haired cat?', 'It prevents knots and reduces hairballs', 'To make the fur grow faster', 'To change its colour', 'It is useless', 'A', NULL),
('collar_isabelino', 'en', 'What is a cone collar used for after surgery?', 'So they cannot lick or bite the wound', 'So they do not bark', 'So they do not eat', 'To keep them warm', 'A', NULL),
('temperatura_perro', 'en', 'What is a normal body temperature for a dog?', 'Between 38 and 39 degrees Celsius', 'Between 33 and 34', 'Between 41 and 42', 'The same as a human', 'A', 'It is higher than in people.'),
('socializacion', 'en', 'When is the best window to socialise a puppy?', 'Between 3 and 12 weeks of age', 'After 3 years old', 'Never, it happens on its own', 'Only after neutering', 'A', NULL),
('gato_agua', 'en', 'Why do many cats drink little from their bowl?', 'They prefer moving water, away from their food', 'They do not need water', 'They only drink milk', 'They absorb it from the air', 'A', 'That is why water fountains work well.'),
('perro_cebolla', 'en', 'Are onion and garlic safe for dogs?', 'No, they damage their red blood cells', 'Yes, in any amount', 'Yes, if cooked', 'Yes, once a week', 'A', NULL),
('rescate_calle', 'en', 'If you find a lost dog on the street, what comes first?', 'Check for a tag or microchip and ask around the area', 'Take it home for good right away', 'Ignore it', 'Release it in another neighbourhood', 'A', NULL),
('gato_cajas', 'en', 'Why do cats like boxes?', 'They feel sheltered and safe inside', 'Because they are cardboard', 'Because they smell like food', 'Because they are square', 'A', NULL),
('vacuna_antirrabica', 'en', 'Is the rabies vaccine mandatory in most places?', 'Yes, and it is repeated periodically', 'No, it is optional', 'Only for cats', 'Only for purebred dogs', 'A', NULL),
('ejercicio_diario', 'en', 'What happens if an active dog does not get enough exercise?', 'It can develop anxiety and destructive behaviour', 'Nothing, it adapts', 'It becomes more obedient', 'It sleeps better at night', 'A', NULL);


-- -----------------------------------------------------------------------------
-- 051_hueplay_diario.sql
-- -----------------------------------------------------------------------------

-- =====================================================================
-- 051 — El desafío diario de HuePlay
--
-- Un reto por día y por juego, igual para todo el mundo, con ranking
-- global. La pieza que lo hace posible es la SEMILLA compartida: los
-- juegos ya saben generar su tablero a partir de un número (es lo que
-- usan los duelos), así que si todos reciben la misma semilla juegan
-- exactamente el mismo tablero y los puntajes se pueden comparar de
-- verdad. Sin eso, un ranking sólo mediría quién tuvo mejor suerte.
--
-- Idempotente: se puede correr dos veces sin romper nada.
-- =====================================================================

-- ---------------------------------------------------------------------
-- El reto del día
--
-- `Semilla` es lo que comparten todos los jugadores de esa fecha.
-- `Datos` queda para los juegos que necesitan algo más que un número —el
-- puzzle diario de damas o de ajedrez guarda acá su posición inicial y
-- la solución—, y va NULL en los que se arman solos con la semilla.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS JuegoDiario (
    DiarioId        INT UNSIGNED NOT NULL AUTO_INCREMENT,
    Fecha           DATE NOT NULL,
    JuegoCodigo     VARCHAR(32) NOT NULL,
    Semilla         INT UNSIGNED NOT NULL,
    Datos           TEXT NULL,
    CreatedAt       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (DiarioId),
    -- Un solo reto por juego y por día: es lo que garantiza que el
    -- ranking compare partidas del mismo tablero.
    UNIQUE KEY uq_diario_fecha_juego (Fecha, JuegoCodigo),
    KEY idx_diario_fecha (Fecha)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- Lo que hizo cada usuario en el reto del día
--
-- La clave única `(DiarioId, UserId)` es el corazón del asunto: se juega
-- UNA vez por día. Sin ella el ranking premiaría al que más veces lo
-- intenta, que es justo lo contrario de lo que un reto diario propone.
-- El intento se registra al terminar, no al empezar, así que cerrar la
-- app a mitad de partida no quema el día.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS JuegoDiarioResultado (
    ResultadoId     INT UNSIGNED NOT NULL AUTO_INCREMENT,
    DiarioId        INT UNSIGNED NOT NULL,
    UserId          INT UNSIGNED NOT NULL,
    Puntos          INT UNSIGNED NOT NULL DEFAULT 0,
    DuracionSegundos SMALLINT UNSIGNED NULL,
    CreatedAt       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ResultadoId),
    UNIQUE KEY uq_diario_usuario (DiarioId, UserId),
    -- El índice del ranking: ordenar por puntos dentro de un día.
    -- `Puntos` descendente y `CreatedAt` ascendente porque ante empate
    -- va primero el que lo logró antes.
    KEY idx_ranking (DiarioId, Puntos DESC, CreatedAt ASC),
    KEY idx_usuario (UserId),
    CONSTRAINT fk_diarioresultado_diario FOREIGN KEY (DiarioId)
        REFERENCES JuegoDiario (DiarioId) ON DELETE CASCADE,
    CONSTRAINT fk_diarioresultado_usuario FOREIGN KEY (UserId)
        REFERENCES Usuario (UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- Racha de días seguidos
--
-- Va en el perfil de juego que ya existe y no en una tabla aparte: es un
-- dato por usuario, se lee siempre junto al resto del perfil, y contarlo
-- cada vez recorriendo los resultados sería caro para algo que se muestra
-- en cada pantalla.
--
-- El patrón de `information_schema` es el mismo de sql/025: `ADD COLUMN`
-- no admite `IF NOT EXISTS` en todas las versiones de MySQL/MariaDB, así
-- que se pregunta antes y se arma la sentencia sólo si falta.
-- ---------------------------------------------------------------------
SET @existe := (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'UsuarioJuegoPerfil'
      AND COLUMN_NAME = 'RachaDiaria'
);
SET @sql := IF(@existe = 0,
    'ALTER TABLE UsuarioJuegoPerfil ADD COLUMN RachaDiaria SMALLINT UNSIGNED NOT NULL DEFAULT 0',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @existe := (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'UsuarioJuegoPerfil'
      AND COLUMN_NAME = 'UltimoDiario'
);
SET @sql := IF(@existe = 0,
    'ALTER TABLE UsuarioJuegoPerfil ADD COLUMN UltimoDiario DATE NULL',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 052_hueplay_plazo_ia.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- HuePlay: plazo de turno configurable + cuenta de IA del sistema
-- Idempotente con el patrón information_schema + PREPARE de sql/049.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/052_hueplay_plazo_ia.sql
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- Hasta ahora un duelo por turnos (HueConecta) vencía a un plazo fijo global
-- (RH_DESAFIO_DIAS = 3 días, igual que en modo 'puntaje'). Se pidió que ese
-- plazo sea configurable por quien arma el duelo, con un tope obligatorio de
-- 24 horas, y que no responder a tiempo sea una DERROTA (no un vencimiento
-- neutro). Esto se agrega para todos los juegos por turnos, HueConecta
-- incluido, no sólo para los nuevos.
--
-- También se agrega la cuenta reservada que va a actuar de rival cuando
-- alguien juega en modo solitario contra la app.
-- ------------------------------------------------------------

-- `EsBot`: marca la cuenta de sistema que hace de rival en el modo solitario.
-- Se agrega en vez de reusar `Rol` (que ya significa "permiso de admin") o
-- `Estado` (que sólo distingue activo/inactivo) para no mezclar dos
-- significados distintos en la misma columna.
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'EsBot') = 0,
    'ALTER TABLE Usuario ADD COLUMN EsBot TINYINT(1) NOT NULL DEFAULT 0 AFTER Rol',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND INDEX_NAME = 'IX_Usuario_EsBot') = 0,
    'ALTER TABLE Usuario ADD INDEX IX_Usuario_EsBot (EsBot)',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- La cuenta bot en sí. `PasswordHash` queda NULL a propósito: `password_verify()`
-- da `false` ante un hash nulo, así que esta cuenta nunca puede loguearse por
-- más que alguien adivine el email. Es una sola cuenta compartida por todos
-- los juegos con modo IA — qué movimiento juega lo decide el endpoint de cada
-- juego según `JuegoCodigo`, no esta fila.
-- `INSERT IGNORE` es idempotente porque `Usuario.Email` tiene UNIQUE KEY.
INSERT IGNORE INTO Usuario
    (Email, PasswordHash, NombreCompleto, Username, Rol, Estado, EsBot, OnboardingCompleto)
VALUES
    ('ia@sistema.redhuellitas.local', NULL, 'IA de Red Huellitas', 'ia_huellitas', 'bot', 'A', 1, 'Y');

-- `PlazoTurnoHoras`: cuánto tiempo tiene el rival para responder cada
-- movimiento, elegido por quien arma el duelo (1-24, se valida en PHP — el
-- proyecto no usa CHECK en SQL en ningún lado). Default 24 = el tope máximo,
-- así que los duelos de HueConecta ya existentes quedan con el plazo más
-- permisivo posible al migrar (antes tenían de hecho 72h vía RH_DESAFIO_DIAS;
-- es un recorte intencional acorde al nuevo límite de producto, y se aplica
-- recién en la próxima jugada de cada uno, no retroactivo sobre `ExpiraEn`).
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'PlazoTurnoHoras') = 0,
    'ALTER TABLE JuegoDesafio ADD COLUMN PlazoTurnoHoras SMALLINT UNSIGNED NOT NULL DEFAULT 24 AFTER Modo',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 053_hueplay_salas.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- HuePlay: salas de hasta 4 jugadores + historial de a pares
-- Idempotente: son tablas nuevas, CREATE TABLE IF NOT EXISTS alcanza (no
-- hace falta el patrón information_schema+PREPARE que usan los ALTER).
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/053_hueplay_salas.sql
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- Una partida de hasta 4 jugadores (Ludo, y después Rummy). Es la hermana de
-- `JuegoDesafio` pero para N jugadores en vez de 2 — se separan en tablas
-- distintas en vez de forzar el 1v1 existente a un caso especial de N=2,
-- porque el modelo de "quién puede jugar contra quién" es distinto: acá hay
-- una invitación por asiento (`JuegoSalaJugador`) y un código para que
-- cualquiera se sume, no un retador/retado fijo.
--
-- `Tablero` guarda JSON, no un string de casillas como Damas/Ajedrez: Ludo no
-- es una grilla cuadrada (camino en cruz + corrales + tramos finales), así
-- que inventar una codificación de caracteres sería más complicado que
-- json_encode/json_decode de un array de fichas.
--
-- `TurnoDeSalaJugadorId` y `GanadorSalaJugadorId` apuntan a filas de
-- `JuegoSalaJugador` (no a `Usuario` directo) sin FK — igual criterio que
-- `JuegoDesafio.GanadorUserId`, que tampoco tiene FK — porque esa tabla se
-- define después acá abajo.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS JuegoSala (
    SalaId              INT UNSIGNED NOT NULL AUTO_INCREMENT,
    JuegoCodigo         VARCHAR(32) NOT NULL,
    CreadorUserId       INT UNSIGNED NOT NULL,
    MaxJugadores        TINYINT UNSIGNED NOT NULL DEFAULT 4,
    -- Si al iniciar sobran asientos sin humanos, se completan con la IA.
    CompletarConIA      TINYINT(1) NOT NULL DEFAULT 0,
    -- Qué pasa con un asiento cuyo turno venció: la IA lo toma el resto de la
    -- partida, se lo saltea sin sacarlo, o se lo expulsa (fichas fuera).
    PoliticaAbandono    ENUM('ia','espera','expulsa') NOT NULL DEFAULT 'espera',
    PlazoTurnoHoras     SMALLINT UNSIGNED NOT NULL DEFAULT 24,
    -- Código corto para compartir por fuera de la app (WhatsApp, etc.) y que
    -- cualquiera con el código se sume sin haber sido invitado puntualmente.
    CodigoInvitacion    CHAR(6) NOT NULL,
    Estado              ENUM('esperando','jugando','terminada','cancelada') NOT NULL DEFAULT 'esperando',
    Tablero             TEXT NULL,
    TurnoDeSalaJugadorId INT UNSIGNED NULL,
    TurnoVenceEn        DATETIME NULL,
    GanadorSalaJugadorId INT UNSIGNED NULL,
    CreatedAt           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    IniciadaEn          DATETIME NULL,
    TerminadaEn         DATETIME NULL,
    PRIMARY KEY (SalaId),
    UNIQUE KEY uq_js_codigo (CodigoInvitacion),
    KEY idx_js_creador (CreadorUserId, Estado),
    KEY idx_js_estado (Estado),
    CONSTRAINT fk_js_creador FOREIGN KEY (CreadorUserId) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Un asiento de una sala. `UserId` es la cuenta bot reservada en los
-- asientos que se completaron con IA — mismo criterio que en `JuegoDesafio`
-- contra la IA, no hace falta una columna aparte para distinguirlo.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS JuegoSalaJugador (
    SalaJugadorId   INT UNSIGNED NOT NULL AUTO_INCREMENT,
    SalaId          INT UNSIGNED NOT NULL,
    UserId          INT UNSIGNED NOT NULL,
    -- Orden de turno / qué color de ficha le toca (0-3). Se asigna recién al
    -- iniciar la partida, barajado con la semilla — no en el orden en que se
    -- fueron sumando, para que invitar no sea ventaja de jugar primero.
    Posicion        TINYINT UNSIGNED NOT NULL DEFAULT 0,
    Estado          ENUM('invitado','aceptado','rechazado','jugando','abandono','expulsado') NOT NULL DEFAULT 'invitado',
    UnidoPorCodigo  TINYINT(1) NOT NULL DEFAULT 0,
    -- Se prende cuando la política 'ia' le toma el asiento tras un
    -- vencimiento de turno. El UserId original se conserva (no se pisa) para
    -- que el historial de a pares y "quién jugó" sigan siendo ciertos.
    TomadoPorIA     TINYINT(1) NOT NULL DEFAULT 0,
    CreatedAt       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (SalaJugadorId),
    -- Sin UNIQUE(SalaId, UserId) a propósito: la cuenta bot puede ocupar
    -- varios asientos de la misma sala (hasta 3, si sólo hay 1 humano). Que
    -- una persona real no se sume dos veces a la misma sala se valida en
    -- PHP (`rh_sala_crear`/`rh_sala_unirse_codigo`), no acá.
    KEY idx_sj_sala_user (SalaId, UserId),
    KEY idx_sj_user (UserId, Estado),
    CONSTRAINT fk_sj_sala FOREIGN KEY (SalaId) REFERENCES JuegoSala(SalaId) ON DELETE CASCADE,
    CONSTRAINT fk_sj_user FOREIGN KEY (UserId) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Cuántas veces le ganó cada quién a cada quién, por juego. Es de a PARES
-- (no un ranking general): "le gané 3 a 1 en Damas" es el dato que se pidió,
-- no un acumulado que mezcle todos los juegos.
--
-- `UserIdA` siempre es el menor de los dos UserId, sin importar quién ganó
-- — así el par es único y no hace falta guardar la fila dos veces (una por
-- cada orden). `VictoriasA`/`VictoriasB` dicen cuántas le ganó cada uno AL
-- OTRO, siempre relativas a esa asignación fija.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS JuegoHistorialPar (
    UserIdA     INT UNSIGNED NOT NULL,
    UserIdB     INT UNSIGNED NOT NULL,
    JuegoCodigo VARCHAR(32) NOT NULL,
    VictoriasA  INT UNSIGNED NOT NULL DEFAULT 0,
    VictoriasB  INT UNSIGNED NOT NULL DEFAULT 0,
    -- HueConecta sí puede terminar en empate (tablero lleno sin línea) y
    -- Ajedrez en tablas (ahogado): cuenta aparte, no le suma a ninguno.
    Empates     INT UNSIGNED NOT NULL DEFAULT 0,
    UpdatedAt   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (UserIdA, UserIdB, JuegoCodigo),
    CONSTRAINT fk_jhp_a FOREIGN KEY (UserIdA) REFERENCES Usuario(UserId) ON DELETE CASCADE,
    CONSTRAINT fk_jhp_b FOREIGN KEY (UserIdB) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 054_hueplay_plazo_minutos.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- HuePlay: plazo de turno en minutos, no sólo en horas cerradas
-- Idempotente con el patrón information_schema + PREPARE de sql/049.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/054_hueplay_plazo_minutos.sql
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- `PlazoTurnoHoras` sólo admitía horas enteras (1/6/12/24): no había forma de
-- armar una partida rápida de "3 minutos" ni una lenta de varios días sin
-- desbordar el rango pensado para horas. Se pasa la unidad a MINUTOS
-- (`PlazoTurnoMinutos`) en las dos tablas que la usan — JuegoDesafio (duelos
-- 1 contra 1) y JuegoSala (salas de hasta 4) — así una sola columna cubre
-- desde "3 min" hasta "7 días" (10080 min, entra sobrado en SMALLINT
-- UNSIGNED, tope 65535 = ~45 días).
--
-- La conversión (`* 60`) es sólo sobre el VALOR DE CONFIGURACIÓN que se usa
-- para calcular el próximo vencimiento la próxima vez que alguien mueva —
-- no toca `ExpiraEn`/`TurnoVenceEn`, que ya están calculados y no dependen
-- de esta columna después de fijados. Ninguna partida en curso cambia de
-- plazo real por migrar esto.
-- ------------------------------------------------------------

-- --- JuegoDesafio ---------------------------------------------------------
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'PlazoTurnoMinutos') = 0,
    'ALTER TABLE JuegoDesafio ADD COLUMN PlazoTurnoMinutos SMALLINT UNSIGNED NULL AFTER PlazoTurnoHoras',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'PlazoTurnoHoras') > 0,
    'UPDATE JuegoDesafio SET PlazoTurnoMinutos = PlazoTurnoHoras * 60 WHERE PlazoTurnoMinutos IS NULL',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'PlazoTurnoMinutos'
        AND IS_NULLABLE = 'YES') > 0,
    'ALTER TABLE JuegoDesafio MODIFY COLUMN PlazoTurnoMinutos SMALLINT UNSIGNED NOT NULL DEFAULT 1440',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'PlazoTurnoHoras') > 0,
    'ALTER TABLE JuegoDesafio DROP COLUMN PlazoTurnoHoras',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- --- JuegoSala --------------------------------------------------------
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoSala' AND COLUMN_NAME = 'PlazoTurnoMinutos') = 0,
    'ALTER TABLE JuegoSala ADD COLUMN PlazoTurnoMinutos SMALLINT UNSIGNED NULL AFTER PlazoTurnoHoras',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoSala' AND COLUMN_NAME = 'PlazoTurnoHoras') > 0,
    'UPDATE JuegoSala SET PlazoTurnoMinutos = PlazoTurnoHoras * 60 WHERE PlazoTurnoMinutos IS NULL',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoSala' AND COLUMN_NAME = 'PlazoTurnoMinutos'
        AND IS_NULLABLE = 'YES') > 0,
    'ALTER TABLE JuegoSala MODIFY COLUMN PlazoTurnoMinutos SMALLINT UNSIGNED NOT NULL DEFAULT 1440',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoSala' AND COLUMN_NAME = 'PlazoTurnoHoras') > 0,
    'ALTER TABLE JuegoSala DROP COLUMN PlazoTurnoHoras',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 055_hueplay_soccer.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- HueSoccer: ensancha JuegoDesafio.Tablero para que entre el JSON del duelo.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/055_hueplay_soccer.sql
-- ============================================================

SET NAMES utf8mb4;

-- HueSoccer guarda 3 fichas por jugador + pelota + goles + dimensiones de
-- cancha como JSON en JuegoDesafio.Tablero, y ese JSON (~200-260 caracteres)
-- no entra en los 128 caracteres pensados para el string fijo de
-- Conecta4/Damas/Ajedrez (sql/049_hueplay_turnos.sql). Se ensancha a TEXT,
-- mismo tipo que ya usa JuegoSala.Tablero para Ludo/Rummy.
--
-- MODIFY COLUMN es seguro de re-correr (ensanchar un VARCHAR/TEXT ya TEXT no
-- rompe nada existente), así que no hace falta el guard de information_schema
-- que sí usan los ADD COLUMN de otras migraciones de esta carpeta.
ALTER TABLE JuegoDesafio MODIFY COLUMN Tablero TEXT NULL;


-- -----------------------------------------------------------------------------
-- 056_hueplay_soccer_skins.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- HueSoccer: preferencia fija de skin (fichas/pelota) por usuario.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/056_hueplay_soccer_skins.sql
-- ============================================================

SET NAMES utf8mb4;

-- Mismo precedente que WhatsappVisibilidad: una preferencia de cuenta fija,
-- no por partida (decisión de producto ya cerrada). Se resuelve en
-- Usuario, no en UsuarioJuegoPerfil (esa tabla es de estadísticas puras).
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'HueSoccerSkinFicha') = 0,
    "ALTER TABLE Usuario ADD COLUMN HueSoccerSkinFicha VARCHAR(30) NOT NULL DEFAULT 'clasica'",
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'HueSoccerSkinPelota') = 0,
    "ALTER TABLE Usuario ADD COLUMN HueSoccerSkinPelota VARCHAR(30) NOT NULL DEFAULT 'clasica'",
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 057_hueplay_soccer_color_ficha.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- HueSoccer: color de ficha elegible (antes era fijo por jugador, rosa el
-- retador y azul el retado, sin poder elegirlo). Mismo criterio que
-- 056_hueplay_soccer_skins.sql: preferencia de cuenta fija en Usuario, no
-- por partida.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/057_hueplay_soccer_color_ficha.sql
-- ============================================================

SET NAMES utf8mb4;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'HueSoccerColorFicha') = 0,
    "ALTER TABLE Usuario ADD COLUMN HueSoccerColorFicha VARCHAR(20) NOT NULL DEFAULT 'rojo'",
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 058_comentarios_publicaciones.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Comentarios en publicaciones (Post): hilo plano, público, con
-- soft-delete individual. Sin respuestas anidadas.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/058_comentarios_publicaciones.sql
-- ============================================================

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS Comentario (
    ComentarioId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    PostId       INT UNSIGNED NOT NULL,
    UserId       INT UNSIGNED NOT NULL,
    Texto        VARCHAR(500) NOT NULL,
    Estado       CHAR(1) NOT NULL DEFAULT 'A',
    CreatedAt    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ComentarioId),
    KEY idx_post (PostId, ComentarioId),
    KEY idx_user (UserId),
    CONSTRAINT fk_comentario_post FOREIGN KEY (PostId) REFERENCES Post(PostId) ON DELETE CASCADE,
    CONSTRAINT fk_comentario_user FOREIGN KEY (UserId) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Denuncia.ComentarioId: mismo patrón guardado que PostId/HistoriaId/.../
-- ProductoId, para poder denunciar un comentario individual. Sin AFTER
-- explícito (mismo criterio que EquipoId/CalificacionId en 045_equipos.sql,
-- las últimas 2 columnas *Id agregadas) -- evita depender del orden actual.
-- ------------------------------------------------------------
SET @col_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND COLUMN_NAME = 'ComentarioId'
);
SET @sql = IF(@col_exists = 0,
    'ALTER TABLE Denuncia ADD COLUMN ComentarioId INT UNSIGNED NULL',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @idx_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND INDEX_NAME = 'IX_Denuncia_Comentario'
);
SET @sql = IF(@idx_exists = 0,
    'ALTER TABLE Denuncia ADD INDEX IX_Denuncia_Comentario (ComentarioId)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @fk_exists = (
    SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Denuncia' AND CONSTRAINT_NAME = 'FK_Denuncia_Comentario'
);
SET @sql = IF(@fk_exists = 0,
    'ALTER TABLE Denuncia ADD CONSTRAINT FK_Denuncia_Comentario FOREIGN KEY (ComentarioId) REFERENCES Comentario(ComentarioId)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 059_interes_transito_donacion.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- "Me interesa" en Tránsito y Donaciones: levantar la mano, sin
-- cuestionario (a diferencia de AdopcionPostulacion). Dos tablas
-- gemelas, no polimórficas -- mismo criterio que Denuncia.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/059_interes_transito_donacion.sql
-- ============================================================

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS TransitoInteres (
    TransitoInteresId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    TransitoId         INT UNSIGNED NOT NULL,
    UserId             INT UNSIGNED NOT NULL,
    Mensaje            VARCHAR(300) NULL,
    CreatedAt          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (TransitoInteresId),
    UNIQUE KEY uq_transito_user (TransitoId, UserId),
    KEY idx_user (UserId),
    CONSTRAINT fk_transitointeres_transito FOREIGN KEY (TransitoId) REFERENCES Transito(TransitoId) ON DELETE CASCADE,
    CONSTRAINT fk_transitointeres_user FOREIGN KEY (UserId) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS DonacionInteres (
    DonacionInteresId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    DonacionId         INT UNSIGNED NOT NULL,
    UserId             INT UNSIGNED NOT NULL,
    Mensaje            VARCHAR(300) NULL,
    CreatedAt          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (DonacionInteresId),
    UNIQUE KEY uq_donacion_user (DonacionId, UserId),
    KEY idx_user (UserId),
    CONSTRAINT fk_donacioninteres_donacion FOREIGN KEY (DonacionId) REFERENCES Donacion(DonacionId) ON DELETE CASCADE,
    CONSTRAINT fk_donacioninteres_user FOREIGN KEY (UserId) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 060_veterinarias_caba_import.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Import de veterinarias reales de CABA (backup / referencia)
--
-- Fuente: "Habilitaciones Aprobadas" -- Agencia Gubernamental de
-- Control (AGC), Gobierno de la Ciudad de Buenos Aires, datos
-- abiertos (CC-BY 2.5 AR): https://data.buenosaires.gob.ar/dataset/habilitaciones-aprobadas
-- Filtrado a rubros de atención médica veterinaria real
-- (Consultorio veterinario / Centro y clínica veterinaria),
-- excluyendo comercios de venta de artículos para mascotas.
--
-- Coordenadas geocodificadas con Nominatim/OpenStreetMap a partir
-- de la dirección de habilitación (Calles).
--
-- Generado automáticamente -- NO editar a mano, regenerar desde
-- el CSV fuente si hace falta actualizar.
--
-- Dueño: el primer usuario con Rol='admin' (cuenta de la propia
-- plataforma) -- son listados curados de una fuente oficial, no
-- cargados por un usuario común. En una base recién creada (sin
-- ningún admin todavía) el INSERT no aplica ninguna fila -- no
-- rompe la instalación desde cero, se puede correr de nuevo
-- después de crear el primer admin.
--
-- Idempotente: cada fila sólo se inserta si no existe ya una
-- veterinaria con el mismo nombre y las mismas coordenadas.
-- ============================================================

SET NAMES utf8mb4;

INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Laura Judit Miranda', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'ACASSUSO 6680, Acassuso', -34.6503021, -58.515637, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Laura Judit Miranda' AND v.ZonaLat = -34.6503021 AND v.ZonaLng = -58.515637
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Daniela Pinchetti', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ALBERDI, JUAN BAUTISTA AV. 4808, Avenida Juan Bautista Alberdi', -34.6303529, -58.4585587, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Daniela Pinchetti' AND v.ZonaLat = -34.6303529 AND v.ZonaLng = -58.4585587
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Patrich Cohen', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ALVAREZ JONTE AV. 2600, Avenida Nazca', -34.6090356, -58.4831897, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Patrich Cohen' AND v.ZonaLat = -34.6090356 AND v.ZonaLng = -58.4831897
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Lecona', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ALVAREZ JONTE AV. 2874, Monte Castro', -34.6268057, -58.5144911, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Lecona' AND v.ZonaLat = -34.6268057 AND v.ZonaLng = -58.5144911
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Judith Rosana Groisman', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ALVAREZ, JULIAN 211, Julián Baltasar Álvarez', -34.5879555, -58.4168105, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Judith Rosana Groisman' AND v.ZonaLat = -34.5879555 AND v.ZonaLng = -58.4168105
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Flavia Fernanda Marquez', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'AMENABAR 1199, Amenábar', -34.5699335, -58.4504934, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Flavia Fernanda Marquez' AND v.ZonaLat = -34.5699335 AND v.ZonaLng = -58.4504934
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Coca', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Centro y clínica veterinaria con internación limitada al proceso pre y postoperatorio). Verificá horarios y disponibilidad antes de ir.', 'AMENABAR 2049, Amenábar', -34.5636069, -58.4580718, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Coca' AND v.ZonaLat = -34.5636069 AND v.ZonaLng = -58.4580718
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Nardelli', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ANDALGALA 1947, Andalgalá', -34.6589197, -58.510983, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Nardelli' AND v.ZonaLat = -34.6589197 AND v.ZonaLng = -58.510983
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Rosana Adriana Totino', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ARCE 470, Arce', -34.5702702, -58.4321458, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Rosana Adriana Totino' AND v.ZonaLat = -34.5702702 AND v.ZonaLng = -58.4321458
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Sergio Alejandro Amarelle', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ARENALES 3684, Arenales', -34.5853083, -58.4139433, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Sergio Alejandro Amarelle' AND v.ZonaLat = -34.5853083 AND v.ZonaLng = -58.4139433
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Diego Alejandro Londner', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ASUNCION 5318, Asunción', -34.6119778, -58.5283093, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Diego Alejandro Londner' AND v.ZonaLat = -34.6119778 AND v.ZonaLng = -58.5283093
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Julio Javier Gomez Y Luciano Enrique Cantello S.H.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'AVELLANEDA 925, Avellaneda', -34.6164075, -58.4436088, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Julio Javier Gomez Y Luciano Enrique Cantello S.H.' AND v.ZonaLat = -34.6164075 AND v.ZonaLng = -58.4436088
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Sergio Szulhacz', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'BEAZLEY 3925, Beazley', -34.6543445, -58.4152561, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Sergio Szulhacz' AND v.ZonaLat = -34.6543445 AND v.ZonaLng = -58.4152561
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Adalberto David Roth', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'BEIRO, FRANCISCO AV. 4029, 3522', -34.6001956, -58.5023534, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Adalberto David Roth' AND v.ZonaLat = -34.6001956 AND v.ZonaLng = -58.5023534
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Juan Gabriel Cortiñas', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'BEIRO, FRANCISCO AV. 4773, 3522', -34.6001956, -58.5023534, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Juan Gabriel Cortiñas' AND v.ZonaLat = -34.6001956 AND v.ZonaLng = -58.5023534
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Devoto Pet Mall S.A.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'BEIRO, FRANCISCO AV. 5047, 3522', -34.6001956, -58.5023534, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Devoto Pet Mall S.A.' AND v.ZonaLat = -34.6001956 AND v.ZonaLng = -58.5023534
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Paola Beatriz Pisano', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'BELAUSTEGUI, LUIS, Dr. 1109, Doctor Luis Beláustegui', -34.6165664, -58.4776041, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Paola Beatriz Pisano' AND v.ZonaLat = -34.6165664 AND v.ZonaLng = -58.4776041
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Bajo Zero S.A.S', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'BELGRANO AV. 1737, Avenida Belgrano', -34.6136367, -58.3908626, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Bajo Zero S.A.S' AND v.ZonaLat = -34.6136367 AND v.ZonaLng = -58.3908626
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Paula Soledad Rego', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'BERMUDEZ 2006, Bermúdez', -34.6199393, -58.5090184, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Paula Soledad Rego' AND v.ZonaLat = -34.6199393 AND v.ZonaLng = -58.5090184
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Victor Sebastian Rovey', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'BILLINGHURST 1464, 1464', -34.5931381, -58.4124182, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Victor Sebastian Rovey' AND v.ZonaLat = -34.5931381 AND v.ZonaLng = -58.4124182
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Luis Alfredo Visbal Mora', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'BLANCO ENCALADA 2538, Blanco Encalada', -34.5600587, -58.460394, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Luis Alfredo Visbal Mora' AND v.ZonaLat = -34.5600587 AND v.ZonaLng = -58.460394
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Anzelini', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'BLANCO ENCALADA 5226, Blanco Encalada', -34.5765821, -58.4879907, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Anzelini' AND v.ZonaLat = -34.5765821 AND v.ZonaLng = -58.4879907
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Agustin Hector Farias Garcia', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'BONIFACIO, JOSE 1681, 943', -34.6284792, -58.4407197, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Agustin Hector Farias Garcia' AND v.ZonaLat = -34.6284792 AND v.ZonaLng = -58.4407197
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Leocan Sas', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Centro y clínica veterinaria con internación limitada al proceso pre y postoperatorio). Verificá horarios y disponibilidad antes de ir.', 'BULNES 1286, Avenida Santa Fe', -34.588251, -58.4112129, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Leocan Sas' AND v.ZonaLat = -34.588251 AND v.ZonaLng = -58.4112129
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Graciela Beatriz Esteban', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CABEZON, JOSE LEON 3401, José León Cabezón', -34.5869789, -58.5120379, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Graciela Beatriz Esteban' AND v.ZonaLat = -34.5869789 AND v.ZonaLng = -58.5120379
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Marquez', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CABILDO AV. 1400, 381', -34.5723474, -58.4398802, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Marquez' AND v.ZonaLat = -34.5723474 AND v.ZonaLng = -58.4398802
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Diego Fidel Albertoni', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CABILDO AV. 2811, 4576', -34.5426136, -58.4732647, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Diego Fidel Albertoni' AND v.ZonaLat = -34.5426136 AND v.ZonaLng = -58.4732647
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Franco Lezica', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CAMARONES 2199, Camarones', -34.607761, -58.471989, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Franco Lezica' AND v.ZonaLat = -34.607761 AND v.ZonaLng = -58.471989
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Lucas Miguel De Graaff', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CAMPANA 3615, Campana', -34.5972769, -58.5003321, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Lucas Miguel De Graaff' AND v.ZonaLat = -34.5972769 AND v.ZonaLng = -58.5003321
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Bosch Hernan Y Schreiber Marcelo S.H.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CASTAÑARES AV. 4908, 4908', -34.6674474, -58.4732904, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Bosch Hernan Y Schreiber Marcelo S.H.' AND v.ZonaLat = -34.6674474 AND v.ZonaLng = -58.4732904
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Servicios Integrales Veterinarios S.R.L.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Centro y clínica veterinaria con internación limitada al proceso pre y postoperatorio (Según ley 6099)). Verificá horarios y disponibilidad antes de ir.', 'CHIVILCOY 2299, Chivilcoy', -34.6126176, -58.5003712, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Servicios Integrales Veterinarios S.R.L.' AND v.ZonaLat = -34.6126176 AND v.ZonaLng = -58.5003712
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Bibiana Magali Arrimondi Pieri', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CIUDAD DE LA PAZ 2020, 2020', -34.5633312, -58.4571713, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Bibiana Magali Arrimondi Pieri' AND v.ZonaLat = -34.5633312 AND v.ZonaLng = -58.4571713
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Martello', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'COMBATE DE LOS POZOS 334, Combate de los Pozos', -34.6131432, -58.393193, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Martello' AND v.ZonaLat = -34.6131432 AND v.ZonaLng = -58.393193
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Lo De Paco Srl', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'COMBATE DE LOS POZOS 709, Combate de los Pozos', -34.6171251, -58.3932665, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Lo De Paco Srl' AND v.ZonaLat = -34.6171251 AND v.ZonaLng = -58.3932665
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Pet Supplies Intl Sa', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'CONGRESO AV. 2756, Avenida Congreso', -34.5572462, -58.4657313, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Pet Supplies Intl Sa' AND v.ZonaLat = -34.5572462 AND v.ZonaLng = -58.4657313
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Diego Raul Aiello', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CORDOBA 6400, Córdoba', -34.5825143, -58.4497375, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Diego Raul Aiello' AND v.ZonaLat = -34.5825143 AND v.ZonaLng = -58.4497375
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Nora Jorgelina Casir', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CORDOBA AV. 3312, Avenida Córdoba', -34.5980804, -58.4135121, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Nora Jorgelina Casir' AND v.ZonaLat = -34.5980804 AND v.ZonaLng = -58.4135121
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Servicios Integrales Veterinarios Srl', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CORDOBA AV. 3541, Avenida Córdoba', -34.5977211, -58.4164843, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Servicios Integrales Veterinarios Srl' AND v.ZonaLat = -34.5977211 AND v.ZonaLng = -58.4164843
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Gallardo', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CORRIENTES AV. 5039, Avenida Corrientes', -34.6003921, -58.4368141, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Gallardo' AND v.ZonaLat = -34.6003921 AND v.ZonaLng = -58.4368141
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Lourido', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CORRO, MIGUEL C. DEL, CANONIGO AV. 274, Avenida Canónigo Miguel del Corro', -34.6323633, -58.4996411, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Lourido' AND v.ZonaLat = -34.6323633 AND v.ZonaLng = -58.4996411
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Alberto Eduardo Pinella', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'COSQUIN 60, Cosquín', -34.6396591, -58.5235613, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Alberto Eduardo Pinella' AND v.ZonaLat = -34.6396591 AND v.ZonaLng = -58.5235613
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Lsg Argentina Sa', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'CUENCA 2550, Cuenca', -34.6063279, -58.4913459, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Lsg Argentina Sa' AND v.ZonaLat = -34.6063279 AND v.ZonaLng = -58.4913459
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Roxana Kohler', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'DE LOS CONSTITUYENTES AV. 3145, Avenida de los Constituyentes', -34.5757546, -58.4999228, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Roxana Kohler' AND v.ZonaLat = -34.5757546 AND v.ZonaLng = -58.4999228
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Maria Cecilia ;Fernandez, Federico Luis Manuel Di Sarli', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'DE LOS CONSTITUYENTES AV. 3605, Avenida de los Constituyentes', -34.5757546, -58.4999228, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Maria Cecilia ;Fernandez, Federico Luis Manuel Di Sarli' AND v.ZonaLat = -34.5757546 AND v.ZonaLng = -58.4999228
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Josefina Maria Rubianes Torio', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'DEL CARMEN 757, Del Carmen', -34.6000881, -58.3900043, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Josefina Maria Rubianes Torio' AND v.ZonaLat = -34.6000881 AND v.ZonaLng = -58.3900043
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Samanta Lorena Cantera', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'DELGADO 1308, Delgado', -34.5768485, -58.4600823, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Samanta Lorena Cantera' AND v.ZonaLat = -34.5768485 AND v.ZonaLng = -58.4600823
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Constanza Ingrid Kruk', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'DIAZ COLODRERO 2356, Díaz Colodrero', -34.5742442, -58.4852634, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Constanza Ingrid Kruk' AND v.ZonaLat = -34.5742442 AND v.ZonaLng = -58.4852634
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Laham', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'DIAZ VELEZ AV. 4342, Villa Weigel', -34.6543579, -58.5291253, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Laham' AND v.ZonaLat = -34.6543579 AND v.ZonaLng = -58.5291253
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Cano Constanza Isabel Y Gonzalez Romina Beatriz S.H.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'DIAZ VELEZ AV. 5342, Liniers', -34.6543579, -58.5291253, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Cano Constanza Isabel Y Gonzalez Romina Beatriz S.H.' AND v.ZonaLat = -34.6543579 AND v.ZonaLng = -58.5291253
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Serkin', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'DIAZ VELEZ AV. 5548, Villa Weigel', -34.6543579, -58.5291253, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Serkin' AND v.ZonaLat = -34.6543579 AND v.ZonaLng = -58.5291253
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Francisco Patricio E Iglesias,Claudia Alejandra Sociedad De Hecho Scorza', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'DIRECTORIO AV. 1584, Avenida Directorio', -34.6379012, -58.4746653, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Francisco Patricio E Iglesias,Claudia Alejandra Sociedad De Hecho Scorza' AND v.ZonaLat = -34.6379012 AND v.ZonaLng = -58.4746653
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Eygbottino S.A.S.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'DIRECTORIO AV. 3439, Avenida Directorio', -34.6379012, -58.4746653, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Eygbottino S.A.S.' AND v.ZonaLat = -34.6379012 AND v.ZonaLng = -58.4746653
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Pet Kingdom Srl', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'DIRECTORIO AV. 680, Avenida Directorio', -34.6285595, -58.4367452, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Pet Kingdom Srl' AND v.ZonaLat = -34.6285595 AND v.ZonaLng = -58.4367452
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Gonzalez', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ECHEVERRIA 1642, Avenida Triunvirato', -34.5779686, -58.4807356, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Gonzalez' AND v.ZonaLat = -34.5779686 AND v.ZonaLng = -58.4807356
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Jose Manuel Rodriguez Menendez', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'EL TALA 1428, El Tala', -34.6468385, -58.4672059, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Jose Manuel Rodriguez Menendez' AND v.ZonaLat = -34.6468385 AND v.ZonaLng = -58.4672059
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Grupo Petba S.A.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ENTRE RIOS AV. 1093, 51', -34.6098236, -58.3927321, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Grupo Petba S.A.' AND v.ZonaLat = -34.6098236 AND v.ZonaLng = -58.3927321
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Fernández', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ENTRE RIOS AV. 643, Balvanera', -34.6162782, -58.3916704, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Fernández' AND v.ZonaLat = -34.6162782 AND v.ZonaLng = -58.3916704
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Marcelo Mariano Gotte', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ESCALADA DE SAN MARTIN, R. 3248, Villa Crespo', -34.6001292, -58.4498915, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Marcelo Mariano Gotte' AND v.ZonaLat = -34.6001292 AND v.ZonaLng = -58.4498915
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Isv S.R.L.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'FRENCH 2673, French', -34.5894794, -58.4014852, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Isv S.R.L.' AND v.ZonaLat = -34.5894794 AND v.ZonaLng = -58.4014852
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Alejandro Alberto Palomeque', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'FRENCH 3115, French', -34.5861019, -58.4067748, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Alejandro Alberto Palomeque' AND v.ZonaLat = -34.5861019 AND v.ZonaLng = -58.4067748
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Ventura', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'GALLO 1525, Gallo', -34.5924927, -58.4094552, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Ventura' AND v.ZonaLat = -34.5924927 AND v.ZonaLng = -58.4094552
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Gaona Av. 4687', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'GAONA AV. 4685, 1800', -34.6113822, -58.4532676, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Gaona Av. 4687' AND v.ZonaLat = -34.6113822 AND v.ZonaLng = -58.4532676
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Arguello Laura Flavia Y Garcia Jorge Gabriel', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'GASCON 1347, Gascón', -34.5947212, -58.4228485, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Arguello Laura Flavia Y Garcia Jorge Gabriel' AND v.ZonaLat = -34.5947212 AND v.ZonaLng = -58.4228485
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Adrian Ortiz', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'GASCON 573, Gascón', -34.604962, -58.4243471, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Adrian Ortiz' AND v.ZonaLat = -34.604962 AND v.ZonaLng = -58.4243471
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Mari', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'GONZALEZ, ELPIDIO 2802, 4090', -34.6173274, -58.4952128, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Mari' AND v.ZonaLat = -34.6173274 AND v.ZonaLng = -58.4952128
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Mariano Gabriel Diaz', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'GUATEMALA 4199, Guatemala', -34.5893268, -58.418791, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Mariano Gabriel Diaz' AND v.ZonaLat = -34.5893268 AND v.ZonaLng = -58.418791
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Paglilla', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'GUISE 1868, Guise', -34.5913117, -58.4135351, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Paglilla' AND v.ZonaLat = -34.5913117 AND v.ZonaLng = -58.4135351
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Vet Punto Vet Sas', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'GURRUCHAGA 994, Gurruchaga', -34.5936853, -58.4361901, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Vet Punto Vet Sas' AND v.ZonaLat = -34.5936853 AND v.ZonaLng = -58.4361901
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Perez', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'HUMBERTO 1° 690, San Telmo', -34.6207362, -58.3735413, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Perez' AND v.ZonaLat = -34.6207362 AND v.ZonaLng = -58.3735413
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Aranda', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'INDEPENDENCIA AV. 2666, Avenida Independencia', -34.6189043, -58.4029572, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Aranda' AND v.ZonaLat = -34.6189043 AND v.ZonaLng = -58.4029572
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Comercializadora Casper S.R.L.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'JUNIN 1142, Junín', -34.5950409, -58.397367, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Comercializadora Casper S.R.L.' AND v.ZonaLat = -34.5950409 AND v.ZonaLng = -58.397367
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Adriana Alejandra Zita', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'JUSTO, JUAN B. AV. 6176, Avenida Juan Bautista Justo', -34.6021651, -58.455357, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Adriana Alejandra Zita' AND v.ZonaLat = -34.6021651 AND v.ZonaLng = -58.455357
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Veterinaria Del Plata Srl', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'LA PLATA AV. 1099, Avenida San Juan', -34.626968, -58.426404, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Veterinaria Del Plata Srl' AND v.ZonaLat = -34.626968 AND v.ZonaLng = -58.426404
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Victoria Elizabeth Caia', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'LA PLATA AV. 1270, Avenida San Juan', -34.626968, -58.426404, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Victoria Elizabeth Caia' AND v.ZonaLat = -34.626968 AND v.ZonaLng = -58.426404
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Inti Pet Shop S.R.L', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'LA PLATA AV. 1368, Avenida La Plata', -34.631064, -58.4257062, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Inti Pet Shop S.R.L' AND v.ZonaLat = -34.631064 AND v.ZonaLng = -58.4257062
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Ocampo', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'LA RIOJA 1956, La Rioja', -34.6342219, -58.4058608, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Ocampo' AND v.ZonaLat = -34.6342219 AND v.ZonaLng = -58.4058608
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Mirra', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'LA RIOJA 2073, La Rioja', -34.6355579, -58.4058986, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Mirra' AND v.ZonaLat = -34.6355579 AND v.ZonaLng = -58.4058986
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Rmvet Buenos Aires S.A.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'LAMARCA, EMILIO 2115, 8001', -34.6323262, -58.4767095, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Rmvet Buenos Aires S.A.' AND v.ZonaLat = -34.6323262 AND v.ZonaLng = -58.4767095
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Laprida 1646', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'LAPRIDA 1642, Laprida', -34.5907466, -58.4039142, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Laprida 1646' AND v.ZonaLat = -34.5907466 AND v.ZonaLng = -58.4039142
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Comercializadora Casper S.R.L.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'LAS HERAS GENERAL AV. 3281, 2111', -34.5890136, -58.3949067, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Comercializadora Casper S.R.L.' AND v.ZonaLat = -34.5890136 AND v.ZonaLng = -58.3949067
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Faunatikos S.R.L.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CLINICA VETERINARIA CON INTERNACION LIMITADA AL PROCESO PRE Y POSTOPERATORIO). Verificá horarios y disponibilidad antes de ir.', 'LAS HERAS GENERAL AV. 3858, 2111', -34.5890136, -58.3949067, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Faunatikos S.R.L.' AND v.ZonaLat = -34.5890136 AND v.ZonaLng = -58.3949067
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Lavarden 15', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'LAVARDEN 13, Lavardén', -34.6367497, -58.4021388, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Lavarden 15' AND v.ZonaLat = -34.6367497 AND v.ZonaLng = -58.4021388
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Mariano Carlos Padin', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'LOPE DE VEGA AV. 1606, Villa Luro', -34.6369655, -58.4995651, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Mariano Carlos Padin' AND v.ZonaLat = -34.6369655 AND v.ZonaLng = -58.4995651
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Devoto Pet Mall S.A.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'LOPE DE VEGA AV. 2605, 1414', -34.6267812, -58.5086792, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Devoto Pet Mall S.A.' AND v.ZonaLat = -34.6267812 AND v.ZonaLng = -58.5086792
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Marcela Gladys Valenzuela', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'LOPE DE VEGA AV. 854, Avenida Juan Bautista Justo', -34.6324033, -58.5014551, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Marcela Gladys Valenzuela' AND v.ZonaLat = -34.6324033 AND v.ZonaLng = -58.5014551
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Intermascota Srl', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'MANZANARES 2911, Manzanares', -34.549795, -58.4743123, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Intermascota Srl' AND v.ZonaLat = -34.549795 AND v.ZonaLng = -58.4743123
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Multieventos Y Mascotas Pasco S.R.L.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'MEXICO 2208, México', -34.616229, -58.3979182, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Multieventos Y Mascotas Pasco S.R.L.' AND v.ZonaLat = -34.616229 AND v.ZonaLng = -58.3979182
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Del Vecchio', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'MIRANDA 3685, Miranda', -34.613558, -58.4932364, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Del Vecchio' AND v.ZonaLat = -34.613558 AND v.ZonaLng = -58.4932364
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Martin Fernando Caruso', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'MITRE, BARTOLOME 4140, Bartolomé Mitre', -34.6070009, -58.3766938, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Martin Fernando Caruso' AND v.ZonaLat = -34.6070009 AND v.ZonaLng = -58.3766938
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Thomas Leitner', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'MITRE, BARTOLOME 4140, Bartolomé Mitre', -34.6070009, -58.3766938, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Thomas Leitner' AND v.ZonaLat = -34.6070009 AND v.ZonaLng = -58.3766938
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Cavallero', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'MONROE 2885, Monroe', -34.5608087, -58.4643457, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Cavallero' AND v.ZonaLat = -34.5608087 AND v.ZonaLng = -58.4643457
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Candia', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'MONROE 5441, Monroe', -34.57651, -58.4903414, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Candia' AND v.ZonaLat = -34.57651 AND v.ZonaLng = -58.4903414
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Cristian Piñero Corral', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'MONROE AV. 4815, Coghlan', -34.5625705, -58.4670062, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Cristian Piñero Corral' AND v.ZonaLat = -34.5625705 AND v.ZonaLng = -58.4670062
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Vet Punto Vet Sas', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'MOSCONI GENERAL AV. 3200, Avenida General Paz', -34.6567264, -58.5261122, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Vet Punto Vet Sas' AND v.ZonaLat = -34.6567264 AND v.ZonaLng = -58.5261122
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Alan Facundo Krug', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'MOSCONI GENERAL AV. 3396, Avenida General Paz', -34.6567264, -58.5261122, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Alan Facundo Krug' AND v.ZonaLat = -34.6567264 AND v.ZonaLng = -58.5261122
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Mormino', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'MOSCONI GENERAL AV. 3425, Avenida General Paz', -34.6567264, -58.5261122, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Mormino' AND v.ZonaLat = -34.6567264 AND v.ZonaLng = -58.5261122
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Marrese', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'MURGUIONDO 552, Murguiondo', -34.6446814, -58.5171786, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Marrese' AND v.ZonaLat = -34.6446814 AND v.ZonaLng = -58.5171786
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Panda Pampa S.A.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'NAHUEL HUAPI 5185, Nahuel Huapi', -34.5718012, -58.4900627, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Panda Pampa S.A.' AND v.ZonaLat = -34.5718012 AND v.ZonaLng = -58.4900627
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Norberto Daniel Sabio', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'NAZCA 3529, Nazca', -34.5947057, -58.4944446, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Norberto Daniel Sabio' AND v.ZonaLat = -34.5947057 AND v.ZonaLng = -58.4944446
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Punto Vet Srl', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'NAZCA AV. 2193, 1233', -34.6190252, -58.4751547, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Punto Vet Srl' AND v.ZonaLat = -34.6190252 AND v.ZonaLng = -58.4751547
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Osvaldo Santiago De Martino', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'NAZCA AV. 3290, 1233', -34.6190252, -58.4751547, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Osvaldo Santiago De Martino' AND v.ZonaLat = -34.6190252 AND v.ZonaLng = -58.4751547
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Martinez', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'NEUQUEN 1402, Neuquén', -34.6157498, -58.4533484, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Martinez' AND v.ZonaLat = -34.6157498 AND v.ZonaLng = -58.4533484
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Yanina Paola Alice', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'NEUQUEN 1694, Neuquén', -34.6158955, -58.4571048, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Yanina Paola Alice' AND v.ZonaLat = -34.6158955 AND v.ZonaLng = -58.4571048
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Gustavo Martin Goncalves', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'NEWBERY, JORGE 1761, Avenida Jorge Newbery', -34.5945289, -58.4568947, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Gustavo Martin Goncalves' AND v.ZonaLat = -34.5945289 AND v.ZonaLng = -58.4568947
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Florencia Santiago', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'NUÑEZ 4999, Núñez', -34.5625342, -58.4909078, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Florencia Santiago' AND v.ZonaLat = -34.5625342 AND v.ZonaLng = -58.4909078
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Panda Pampa S.A.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'NUÑEZ 5960, Núñez', -34.5682026, -58.5024715, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Panda Pampa S.A.' AND v.ZonaLat = -34.5682026 AND v.ZonaLng = -58.5024715
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria La Isla Veterinaria S.R.L.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'O\'HIGGINS 2126, O\'Higgins', -34.559581, -58.4532713, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria La Isla Veterinaria S.R.L.' AND v.ZonaLat = -34.559581 AND v.ZonaLng = -58.4532713
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Multimascota S.R.L.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'OLAVARRIA 743, Olavarría', -34.637992, -58.363242, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Multimascota S.R.L.' AND v.ZonaLat = -34.637992 AND v.ZonaLng = -58.363242
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Maria Soledad Varela', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'OLAYA 1411, Olaya', -34.6039656, -58.4453901, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Maria Soledad Varela' AND v.ZonaLat = -34.6039656 AND v.ZonaLng = -58.4453901
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Vet Punto Vet Sas', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'OLAZABAL AV. 5607, Avenida Olazábal', -34.5766447, -58.4865672, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Vet Punto Vet Sas' AND v.ZonaLat = -34.5766447 AND v.ZonaLng = -58.4865672
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Rodiño', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'PARAGUAY 3514, Paraguay', -34.5923326, -58.4146629, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Rodiño' AND v.ZonaLat = -34.5923326 AND v.ZonaLng = -58.4146629
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Paraguay 4359', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'PARAGUAY 4357, Paraguay', -34.585665, -58.4227956, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Paraguay 4359' AND v.ZonaLat = -34.585665 AND v.ZonaLng = -58.4227956
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Petcity S.A.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'PARAGUAY 4357, Paraguay', -34.585665, -58.4227956, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Petcity S.A.' AND v.ZonaLat = -34.585665 AND v.ZonaLng = -58.4227956
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Busnelli', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'PAREJA 3088, Pareja', -34.5915085, -58.501173, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Busnelli' AND v.ZonaLat = -34.5915085 AND v.ZonaLng = -58.501173
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Multieventos Y Mascotas Pasco S.R.L.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'PASCO 611, Pasco', -34.6163375, -58.3977977, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Multieventos Y Mascotas Pasco S.R.L.' AND v.ZonaLat = -34.6163375 AND v.ZonaLng = -58.3977977
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Alejandro Ariel Etchegoyen', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Centro veterinario con internación limitada al proceso pre y postoperatorio (Según ley 6361)). Verificá horarios y disponibilidad antes de ir.', 'PERON, EVA AV. 2499, Avenida Eva Perón', -34.6308078, -58.441975, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Alejandro Ariel Etchegoyen' AND v.ZonaLat = -34.6308078 AND v.ZonaLng = -58.441975
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Roberto Claudio Adolfo Espeja', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'PICHEUTA 1413, Picheuta', -34.635626, -58.435517, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Roberto Claudio Adolfo Espeja' AND v.ZonaLat = -34.635626 AND v.ZonaLng = -58.435517
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Font', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'PIEDRAS 533, Piedras', -34.6143829, -58.3776063, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Font' AND v.ZonaLat = -34.6143829 AND v.ZonaLng = -58.3776063
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Eidelman, Efraim - Moretti, Julieta S.H.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'PIEDRAS 719, Piedras', -34.6165407, -58.3774768, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Eidelman, Efraim - Moretti, Julieta S.H.' AND v.ZonaLat = -34.6165407 AND v.ZonaLng = -58.3774768
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - D Almeida', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'PIERES 257, Pieres', -34.6428389, -58.5149439, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - D Almeida' AND v.ZonaLat = -34.6428389 AND v.ZonaLng = -58.5149439
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Daniela Vanessa Lopez Figueira', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'PINO, Virrey del 2566, Virrey Del Pino', -34.5729719, -58.4655368, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Daniela Vanessa Lopez Figueira' AND v.ZonaLat = -34.5729719 AND v.ZonaLng = -58.4655368
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Pinto 3699', 'Listado importado de datos abiertos del GCBA (habilitación comercial: CONSULTORIO VETERINARIO). Verificá horarios y disponibilidad antes de ir.', 'PINTO 3695, Pinto', -34.5518125, -58.4757374, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Pinto 3699' AND v.ZonaLat = -34.5518125 AND v.ZonaLng = -58.4757374
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Valeria Andrea Pandullo', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'POLA 192, Pola', -34.6408102, -58.511998, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Valeria Andrea Pandullo' AND v.ZonaLat = -34.6408102 AND v.ZonaLng = -58.511998
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Jorge Alberto Picos', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'QUESADA 2702, Quesada', -34.556017, -58.466197, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Jorge Alberto Picos' AND v.ZonaLat = -34.556017 AND v.ZonaLng = -58.466197
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Maria Alejandra Pelaez', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'QUESADA 3290, Quesada', -34.5592676, -58.4723889, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Maria Alejandra Pelaez' AND v.ZonaLat = -34.5592676 AND v.ZonaLng = -58.4723889
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria J.P.L. S.R.L.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'RIVADAVIA AV. 2226, Avenida Rivadavia', -34.6097129, -58.3980235, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria J.P.L. S.R.L.' AND v.ZonaLat = -34.6097129 AND v.ZonaLng = -58.3980235
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Grupo Petba S.A.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'RIVADAVIA AV. 2424, Avenida Rivadavia', -34.6099393, -58.4008302, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Grupo Petba S.A.' AND v.ZonaLat = -34.6099393 AND v.ZonaLng = -58.4008302
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Grupo Petba S.A.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'RIVADAVIA AV. 3207, Avenida Rivadavia', -34.6104331, -58.4118962, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Grupo Petba S.A.' AND v.ZonaLat = -34.6104331 AND v.ZonaLng = -58.4118962
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Martinez', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'RIVADAVIA AV. 9210, Avenida Rivadavia', -34.6367947, -58.4938462, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Martinez' AND v.ZonaLat = -34.6367947 AND v.ZonaLng = -58.4938462
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Menchacabaso', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'RODRIGUEZ PEÑA 660, Rodríguez Peña', -34.6012393, -58.391454, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Menchacabaso' AND v.ZonaLat = -34.6012393 AND v.ZonaLng = -58.391454
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Fauna Vets S.A.S.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SAN ISIDRO LABRADOR AV. 4319, Avenida San Isidro Labrador', -34.5418334, -58.4742358, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Fauna Vets S.A.S.' AND v.ZonaLat = -34.5418334 AND v.ZonaLng = -58.4742358
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Tiscornia', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SAN ISIDRO LABRADOR AV. 4641, Avenida San Isidro Labrador', -34.5418334, -58.4742358, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Tiscornia' AND v.ZonaLat = -34.5418334 AND v.ZonaLng = -58.4742358
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Rios', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SAN JOSE 344, San José', -34.6127271, -58.3860705, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Rios' AND v.ZonaLat = -34.6127271 AND v.ZonaLng = -58.3860705
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Grupo Petba S.A.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SAN JUAN AV. 1952, Avenida San Juan Bautista De La Salle', -34.6537472, -58.4802198, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Grupo Petba S.A.' AND v.ZonaLat = -34.6537472 AND v.ZonaLng = -58.4802198
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Grupo Petba S.A.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SAN JUAN AV. 1979, Avenida San Juan Bautista De La Salle', -34.6540547, -58.4800775, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Grupo Petba S.A.' AND v.ZonaLat = -34.6540547 AND v.ZonaLng = -58.4800775
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria J.P.L. S.R.L.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SAN JUAN AV. 2855, Avenida San Juan', -34.6239791, -58.405016, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria J.P.L. S.R.L.' AND v.ZonaLat = -34.6239791 AND v.ZonaLng = -58.405016
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Castañeyra', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SAN JUAN AV. 3335, Avenida San Juan', -34.6248831, -58.4126709, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Castañeyra' AND v.ZonaLat = -34.6248831 AND v.ZonaLng = -58.4126709
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Daniel Oscar Raggio', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SAN MARTIN AV. 1961, Avenida San Martín', -34.6050149, -58.4559526, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Daniel Oscar Raggio' AND v.ZonaLat = -34.6050149 AND v.ZonaLng = -58.4559526
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Laura Cristina Fernandez', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SANCHEZ DE BUSTAMANTE 2288, Sánchez de Bustamante', -34.5864797, -58.4047738, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Laura Cristina Fernandez' AND v.ZonaLat = -34.5864797 AND v.ZonaLng = -58.4047738
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - María Soledad Iramain', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SANCHEZ DE LORIA 962, Sánchez de Loria', -34.6213799, -58.4123875, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - María Soledad Iramain' AND v.ZonaLat = -34.6213799 AND v.ZonaLng = -58.4123875
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Comercializadora Casper S.R.L.', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SANTA FE AV. 4914, 4914', -34.5775155, -58.4290517, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Comercializadora Casper S.R.L.' AND v.ZonaLat = -34.5775155 AND v.ZonaLng = -58.4290517
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Oswaldo Luis Santos Benain', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SCALABRINI ORTIZ, RAUL AV. 1886, Avenida Raúl Scalabrini Ortiz', -34.5865691, -58.4180397, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Oswaldo Luis Santos Benain' AND v.ZonaLat = -34.5865691 AND v.ZonaLng = -58.4180397
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Verdun', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SERRANO 1189, Jorge Luis Borges', -34.5820018, -58.420877, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Verdun' AND v.ZonaLat = -34.5820018 AND v.ZonaLng = -58.420877
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Diaz Reynolds', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'SUPERI 2851, Superí', -34.5611189, -58.472279, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Diaz Reynolds' AND v.ZonaLat = -34.5611189 AND v.ZonaLng = -58.472279
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Marcelo Donato Petrone', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'TRIUNVIRATO AV. 3780, 4231', -34.5778925, -58.4802991, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Marcelo Donato Petrone' AND v.ZonaLat = -34.5778925 AND v.ZonaLng = -58.4802991
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Llopis Martin Gabriel Pano Pablo Martin S. Cap I Secc Iv', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'TRIUNVIRATO AV. 4083, 4231', -34.5778925, -58.4802991, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Llopis Martin Gabriel Pano Pablo Martin S. Cap I Secc Iv' AND v.ZonaLat = -34.5778925 AND v.ZonaLng = -58.4802991
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Veterinaria Leocan Sas', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'UGARTE, MANUEL 2226, Manuel Ugarte', -34.5550862, -58.4593576, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Veterinaria Leocan Sas' AND v.ZonaLat = -34.5550862 AND v.ZonaLng = -58.4593576
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Cecilia Lorena Gonzalez', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'URUGUAY 144, Uruguay', -34.6071112, -58.3864147, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Cecilia Lorena Gonzalez' AND v.ZonaLat = -34.6071112 AND v.ZonaLng = -58.3864147
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Losardo', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'VIDAL 2491, Vidal', -34.5605592, -58.4633794, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Losardo' AND v.ZonaLat = -34.5605592 AND v.ZonaLng = -58.4633794
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Ana Maria Aschkar', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'VIDT 1774, 1774', -34.5907983, -58.4157128, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Ana Maria Aschkar' AND v.ZonaLat = -34.5907983 AND v.ZonaLng = -58.4157128
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Maria Soledad Piccirilli', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'YERBAL 1074, Yerbal', -34.6210969, -58.4460629, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Maria Soledad Piccirilli' AND v.ZonaLat = -34.6210969 AND v.ZonaLng = -58.4460629
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Guillermo Ignacio Costa', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'YERBAL 1912, Yerbal', -34.6257556, -58.4576288, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Guillermo Ignacio Costa' AND v.ZonaLat = -34.6257556 AND v.ZonaLng = -58.4576288
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Consultorio Veterinario - Gabriela Soledad Coria', 'Listado importado de datos abiertos del GCBA (habilitación comercial: Consultorio veterinario). Verificá horarios y disponibilidad antes de ir.', 'ZARRAGA 3799, Zarraga', -34.5775002, -58.4650782, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Consultorio Veterinario - Gabriela Soledad Coria' AND v.ZonaLat = -34.5775002 AND v.ZonaLng = -58.4650782
);

-- ------------------------------------------------------------
-- Centros fijos de atención veterinaria y castración GRATUITA
-- del GCBA (Agencia de Protección Ambiental / "Animales BA").
-- Fuente: https://buenosaires.gob.ar/gcaba_historico/atencion-veterinaria-y-castraciones-gratuitas
-- (verificado 2026-08-31; confirmar vigencia antes de promocionarlo,
-- el turno se pide con cuenta MiBA). No incluye las 8 unidades
-- MÓVILES (rotan de plaza en plaza semana a semana, sin dirección fija).
-- ------------------------------------------------------------
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Centro de Atención Veterinaria y Castración Gratuita - Parque Indoamericano', 'Centro FIJO municipal de atención clínica y castración gratuita (GCBA / Animales BA). Turno previo online con cuenta MiBA.', 'Av. Escalada y Paseo Islas Malvinas, Villa Soldati', -34.6632531, -58.4653650, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Centro de Atención Veterinaria y Castración Gratuita - Parque Indoamericano' AND v.ZonaLat = -34.6632531 AND v.ZonaLng = -58.4653650
);
INSERT INTO Veterinaria (UserId, Nombre, Descripcion, ZonaDescripcion, ZonaLat, ZonaLng, Estado)
SELECT admin.UserId, 'Centro de Atención Veterinaria y Castración Gratuita - Costanera Sur', 'Centro FIJO municipal de atención clínica y castración gratuita (GCBA / Animales BA). Turno previo online con cuenta MiBA.', 'Costanera Sur, Puerto Madero', -34.6069493, -58.3527424, 'A'
FROM (SELECT UserId FROM Usuario WHERE Rol = 'admin' ORDER BY UserId ASC LIMIT 1) admin
WHERE NOT EXISTS (
    SELECT 1 FROM Veterinaria v
    WHERE v.Nombre = 'Centro de Atención Veterinaria y Castración Gratuita - Costanera Sur' AND v.ZonaLat = -34.6069493 AND v.ZonaLng = -58.3527424
);


-- -----------------------------------------------------------------------------
-- 061_hueplay_recordatorio_turno.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Recordatorio de "quedan 15 minutos para que venza tu turno".
-- Sin esto la única notificación de turno era al pasar el turno; el pedido
-- fue agregar exactamente UN recordatorio más, cerca del vencimiento, y no
-- ningún otro (nada de avisos repetidos mientras se espera).
--
-- La columna se resetea a 0 en cada `rh_juego_avanzar_turno` (turno nuevo =
-- cuenta regresiva nueva) y el cron `juego_turno_por_vencer.php` la pone en 1
-- apenas manda el aviso, así nunca se manda dos veces para el mismo turno.
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/061_hueplay_recordatorio_turno.sql
-- ============================================================

SET NAMES utf8mb4;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'RecordatorioTurnoEnviado') = 0,
    'ALTER TABLE JuegoDesafio ADD COLUMN RecordatorioTurnoEnviado TINYINT(1) NOT NULL DEFAULT 0 AFTER TurnoDeUserId',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 062_scrabble_diccionario.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- HueScrabble: diccionario de palabras válidas. Sólo la tabla — el
-- contenido se carga aparte con inc/cli/importar_diccionario_scrabble.php
-- (no tiene sentido meter 600 mil INSERT en una migración SQL).
-- ============================================================

CREATE TABLE IF NOT EXISTS ScrabbleDiccionario (
    Palabra VARCHAR(20) NOT NULL,
    PRIMARY KEY (Palabra)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 063_notificacion_juego_codigo.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Para poder mostrar el ícono del juego correspondiente en la campanita de
-- notificaciones (antes todas las de juego mostraban el mismo ícono
-- genérico de "control remoto", sin decir de qué juego se trataba).
-- mysql -u root --default-character-set=utf8mb4 huellitas < sql/063_notificacion_juego_codigo.sql
-- ============================================================

SET NAMES utf8mb4;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Notificacion' AND COLUMN_NAME = 'JuegoCodigo') = 0,
    'ALTER TABLE Notificacion ADD COLUMN JuegoCodigo VARCHAR(32) NULL AFTER MascotaId',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 064_hueplay_trivia_mas_preguntas.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Preguntas nuevas de HueTrivia: de 30 a 105 por idioma (es/en), para
-- que dejen de repetirse tan seguido (antes con sólo 30 se agotaban
-- en 3 partidas). Mismo formato e IDIOMA que sql/050_hueplay_trivia.sql.
-- ============================================================

INSERT IGNORE INTO TriviaPregunta (Clave, Idioma, Texto, OpcionA, OpcionB, OpcionC, OpcionD, Correcta, Explicacion) VALUES
('edad_cachorro_solido', 'es', '¿A qué edad suelen empezar a comer alimento sólido los cachorros?', 'Entre las 3 y 4 semanas', 'Al nacer', 'Recién a los 6 meses', 'Al año', 'A', 'Antes lloran por la teta, pero ya pueden ir probando papilla blanda.'),
('edad_cachorro_solido', 'en', 'At what age do puppies usually start eating solid food?', 'Around 3 to 4 weeks old', 'Right at birth', 'Not until 6 months', 'At one year old', 'A', 'Before that they still need their mother\'s milk, but they can start trying soft food.'),
('gato_ronroneo', 'es', '¿El ronroneo de un gato siempre significa que está contento?', 'No, también puede ronronear cuando está estresado o dolorido', 'Sí, siempre es de felicidad', 'No, sólo lo hacen los gatitos', 'Sí, y sólo cuando comen', 'A', 'Es un mecanismo de auto-calma que usan en varias situaciones, no sólo cuando están felices.'),
('gato_ronroneo', 'en', 'Does a cat\'s purr always mean it\'s happy?', 'No, cats can also purr when stressed or in pain', 'Yes, it always means happiness', 'No, only kittens purr', 'Yes, but only while eating', 'A', 'Purring is a self-soothing mechanism used in many situations, not only happiness.'),
('perro_uvas', 'es', '¿Qué fruta es tóxica para los perros y puede dañarles los riñones?', 'Las uvas y las pasas', 'La banana', 'La manzana sin semillas', 'La sandía', 'A', 'Incluso en poca cantidad pueden causar insuficiencia renal aguda.'),
('perro_uvas', 'en', 'Which fruit is toxic to dogs and can damage their kidneys?', 'Grapes and raisins', 'Bananas', 'Apples without seeds', 'Watermelon', 'A', 'Even a small amount can cause acute kidney failure.'),
('gato_cola_lenguaje', 'es', 'Si un gato mueve la cola rápido de lado a lado, ¿qué suele indicar?', 'Irritación o que está por atacar', 'Que quiere upa', 'Que tiene sueño', 'Que tiene hambre', 'A', 'A diferencia del perro, en el gato ese movimiento suele ser una señal de alerta.'),
('gato_cola_lenguaje', 'en', 'If a cat swishes its tail quickly side to side, what does it usually mean?', 'Irritation or that it\'s about to attack', 'That it wants to be picked up', 'That it\'s sleepy', 'That it\'s hungry', 'A', 'Unlike dogs, that motion in cats is usually a warning sign.'),
('perro_jadeo_calor', 'es', '¿Por qué jadean los perros cuando tienen calor?', 'Porque no transpiran por la piel como las personas', 'Porque están nerviosos siempre', 'Porque tienen sed exclusivamente', 'Porque están por vomitar', 'A', 'Regulan la temperatura sobre todo jadeando y transpirando por las almohadillas.'),
('perro_jadeo_calor', 'en', 'Why do dogs pant when they\'re hot?', 'Because they don\'t sweat through their skin like people do', 'Because they\'re always nervous', 'Only because they\'re thirsty', 'Because they\'re about to vomit', 'A', 'They regulate temperature mainly by panting and sweating through their paw pads.'),
('conejo_dientes', 'es', '¿Por qué los conejos necesitan roer todo el tiempo?', 'Sus dientes crecen sin parar durante toda la vida', 'Por aburrimiento nada más', 'Para afilar las uñas', 'Porque les pica la boca', 'A', 'Si no desgastan los dientes royendo, se les pueden crecer de más y lastimarlos.'),
('conejo_dientes', 'en', 'Why do rabbits need to gnaw all the time?', 'Their teeth grow continuously their whole life', 'Just out of boredom', 'To sharpen their claws', 'Because their mouth itches', 'A', 'If they don\'t wear their teeth down by gnawing, they can overgrow and hurt them.'),
('perro_lenguaje_bostezo', 'es', 'En perros, ¿qué puede significar un bostezo fuera de contexto (sin sueño)?', 'Una señal de estrés o incomodidad', 'Que tiene hambre', 'Que está por ladrar', 'Que quiere jugar a la pelota', 'A', 'Es una de las llamadas \"señales de calma\" que usan para autorregularse.'),
('perro_lenguaje_bostezo', 'en', 'In dogs, what can a yawn out of context (not sleepy) mean?', 'A sign of stress or discomfort', 'That it\'s hungry', 'That it\'s about to bark', 'That it wants to play fetch', 'A', 'It\'s one of the so-called \"calming signals\" dogs use to self-regulate.'),
('gato_arenero_cantidad', 'es', 'Si tenés 2 gatos, ¿cuántos areneros se recomiendan como mínimo?', 'Tres (uno por gato más uno extra)', 'Uno solo alcanza', 'Dos, uno por gato', 'Ninguno si salen al patio', 'A', 'La regla general es \"N+1\" areneros para evitar peleas por territorio.'),
('gato_arenero_cantidad', 'en', 'If you have 2 cats, how many litter boxes are recommended at minimum?', 'Three (one per cat plus one extra)', 'Just one is enough', 'Two, one per cat', 'None if they go outside', 'A', 'The general rule is \"N+1\" litter boxes to avoid territorial conflicts.'),
('perro_cebolla_ajo', 'es', '¿La cebolla y el ajo son seguros para los perros?', 'No, pueden dañarles los glóbulos rojos', 'Sí, en cualquier cantidad', 'Sólo la cebolla es peligrosa, el ajo no', 'Sí, si están bien cocidos', 'A', 'Contienen compuestos que pueden causar anemia hemolítica en perros y gatos.'),
('perro_cebolla_ajo', 'en', 'Are onion and garlic safe for dogs?', 'No, they can damage their red blood cells', 'Yes, in any amount', 'Only onion is dangerous, not garlic', 'Yes, if well cooked', 'A', 'They contain compounds that can cause hemolytic anemia in dogs and cats.'),
('gato_esterilizacion_edad', 'es', '¿A qué edad suele recomendarse esterilizar a un gato?', 'Alrededor de los 4-6 meses', 'Recién pasado el año', 'A las 2 semanas de vida', 'Nunca, es innecesario', 'A', 'Cuanto antes, menor el riesgo de ciertos tumores y de camadas no deseadas.'),
('gato_esterilizacion_edad', 'en', 'At what age is it usually recommended to spay/neuter a cat?', 'Around 4-6 months old', 'Only after turning one year old', 'At 2 weeks of age', 'Never, it\'s unnecessary', 'A', 'The earlier it\'s done, the lower the risk of certain tumors and unwanted litters.'),
('perro_agresion_dolor', 'es', 'Un perro dócil que de repente se pone agresivo al tocarlo, ¿qué puede indicar?', 'Que puede estar sintiendo dolor', 'Que se volvió malo de golpe', 'Que quiere jugar más fuerte', 'Que reconoció a un extraño', 'A', 'Un cambio de comportamiento brusco es motivo para consultar al veterinario.'),
('perro_agresion_dolor', 'en', 'A gentle dog that suddenly becomes aggressive when touched — what might that indicate?', 'That it may be in pain', 'That it suddenly turned mean', 'That it wants to play rougher', 'That it recognized a stranger', 'A', 'A sudden behavior change is a reason to see a veterinarian.'),
('gato_agua_fuente', 'es', '¿Por qué muchos gatos prefieren tomar agua corriente (de una canilla o fuente)?', 'Por instinto: en la naturaleza el agua quieta puede estar contaminada', 'Porque no les gusta el agua en general', 'Porque el agua quieta tiene mal sabor siempre', 'Es sólo una moda sin motivo', 'A', 'Es un instinto heredado de sus ancestros salvajes.'),
('gato_agua_fuente', 'en', 'Why do many cats prefer running water (from a tap or fountain)?', 'Instinct: in the wild, still water can be contaminated', 'Because they dislike water in general', 'Because still water always tastes bad', 'It\'s just a random preference', 'A', 'It\'s an instinct inherited from their wild ancestors.'),
('perro_paseo_diario', 'es', '¿Por qué es importante pasear a un perro todos los días, más allá de hacer sus necesidades?', 'Por estimulación mental y desgaste de energía', 'Sólo para que tome sol', 'Para que socialice con autos', 'No es realmente necesario si tiene patio', 'A', 'Un perro sin estímulo mental puede desarrollar ansiedad o comportamientos destructivos.'),
('perro_paseo_diario', 'en', 'Why is it important to walk a dog every day, beyond bathroom breaks?', 'For mental stimulation and burning energy', 'Just to get some sun', 'To socialize with cars', 'It\'s not really necessary if it has a yard', 'A', 'A dog without mental stimulation can develop anxiety or destructive behaviors.'),
('gato_vomito_bola_pelo', 'es', '¿Qué son las \"bolas de pelo\" que a veces vomitan los gatos?', 'Pelo acumulado del acicalado que no pudo digerir', 'Un signo de que están envenenados', 'Comida que no les gustó', 'Parásitos intestinales', 'A', 'Se forman por el pelo que tragan al lamerse; en exceso pueden necesitar ayuda veterinaria.'),
('gato_vomito_bola_pelo', 'en', 'What are the \"hairballs\" cats sometimes vomit up?', 'Hair from grooming that they couldn\'t digest', 'A sign they\'ve been poisoned', 'Food they didn\'t like', 'Intestinal parasites', 'A', 'They form from hair swallowed while grooming; in excess they may need veterinary help.'),
('perro_temperatura_normal', 'es', '¿Cuál es, aproximadamente, la temperatura corporal normal de un perro?', 'Entre 38 y 39 °C', 'Igual que la de una persona, 36.5 °C', 'Entre 42 y 44 °C', 'Entre 30 y 33 °C', 'A', 'Es más alta que la de los humanos; por eso lo que a nosotros nos da fiebre a ellos no.'),
('perro_temperatura_normal', 'en', 'What is a dog\'s approximate normal body temperature?', 'Between 38 and 39 °C (about 101-102°F)', 'The same as a human, 36.5 °C', 'Between 42 and 44 °C', 'Between 30 and 33 °C', 'A', 'It\'s higher than a human\'s, which is why what gives us a fever doesn\'t affect them the same way.'),
('gato_juego_caza', 'es', '¿Por qué es bueno simular \"cacería\" con juguetes para un gato de interior?', 'Satisface su instinto natural de cazador', 'Sólo sirve para gastar el juguete', 'Los gatos de interior no necesitan jugar', 'Es sólo para gatitos, no adultos', 'A', 'Aunque coman de un plato, mantienen intacto el instinto de caza toda la vida.'),
('gato_juego_caza', 'en', 'Why is it good to simulate \"hunting\" with toys for an indoor cat?', 'It satisfies their natural hunting instinct', 'It\'s just to wear out the toy', 'Indoor cats don\'t need to play', 'It\'s only for kittens, not adults', 'A', 'Even though they eat from a bowl, their hunting instinct stays with them for life.'),
('perro_castigos_fisicos', 'es', '¿Por qué se recomienda no usar castigos físicos para educar a un perro?', 'Puede generar miedo y agresividad, sin enseñar realmente', 'Porque es ilegal en todos los países', 'Porque no sienten dolor', 'Porque prefieren el silencio', 'A', 'El refuerzo positivo es más efectivo y no rompe el vínculo de confianza.'),
('perro_castigos_fisicos', 'en', 'Why is it recommended not to use physical punishment to train a dog?', 'It can cause fear and aggression without really teaching anything', 'Because it\'s illegal in every country', 'Because dogs don\'t feel pain', 'Because dogs prefer silence', 'A', 'Positive reinforcement is more effective and doesn\'t break the bond of trust.'),
('gato_esconderse_enfermo', 'es', '¿Por qué un gato enfermo tiende a esconderse?', 'Es un instinto de supervivencia: en la naturaleza, mostrar debilidad los hace presa fácil', 'Porque se avergüenza', 'Porque no le gusta la casa', 'Porque busca más comida', 'A', 'Por eso hay que prestar atención a cambios de comportamiento, no sólo síntomas visibles.'),
('gato_esconderse_enfermo', 'en', 'Why does a sick cat tend to hide?', 'It\'s a survival instinct: in the wild, showing weakness makes them easy prey', 'Because it\'s embarrassed', 'Because it doesn\'t like the house', 'Because it\'s looking for more food', 'A', 'That\'s why it\'s important to notice behavior changes, not just visible symptoms.'),
('perro_edad_humana_mito', 'es', '¿Es correcto que \"1 año de perro equivale a 7 años humanos\" siempre?', 'No, depende de la raza y el tamaño, y no es lineal', 'Sí, es una regla exacta', 'Sí, pero sólo en perros grandes', 'No, en realidad es al revés', 'A', 'Los perros maduran mucho más rápido los primeros años y luego se estabiliza distinto según el tamaño.'),
('perro_edad_humana_mito', 'en', 'Is it correct that \"1 dog year equals 7 human years\" always?', 'No, it depends on breed and size, and it\'s not linear', 'Yes, it\'s an exact rule', 'Yes, but only for large dogs', 'No, it\'s actually the reverse', 'A', 'Dogs mature much faster in their first years, then the rate changes differently by size.'),
('gato_uñas_rascador', 'es', '¿Por qué los gatos necesitan rascar superficies?', 'Para marcar territorio y desgastar las uñas', 'Sólo para molestar', 'Porque les pican las patas', 'Para afilar los dientes', 'A', 'Las glándulas de las patas dejan feromonas al rascar, es una forma de comunicación.'),
('gato_uñas_rascador', 'en', 'Why do cats need to scratch surfaces?', 'To mark territory and wear down their claws', 'Just to be annoying', 'Because their paws itch', 'To sharpen their teeth', 'A', 'Glands in their paws leave pheromones when scratching — it\'s a form of communication.'),
('perro_lengua_termorregulacion', 'es', 'Además de jadear, ¿qué otra zona usan los perros para liberar calor?', 'Las almohadillas de las patas', 'Las orejas exclusivamente', 'La cola', 'El hocico seco', 'A', 'Transpiran levemente por las almohadillas, aunque el jadeo es el mecanismo principal.'),
('perro_lengua_termorregulacion', 'en', 'Besides panting, what other area do dogs use to release heat?', 'The paw pads', 'Only the ears', 'The tail', 'The dry nose', 'A', 'They sweat lightly through their paw pads, though panting is the main mechanism.'),
('gato_leche_cachorro', 'es', '¿Pueden los gatitos recién nacidos tomar leche de vaca en vez de la de su madre?', 'No, necesitan leche maternizada específica para gatos', 'Sí, sin ningún problema', 'Sí, pero diluida con agua', 'Sí, si es leche descremada', 'A', 'La leche de vaca no tiene los nutrientes que necesitan y puede darles diarrea.'),
('gato_leche_cachorro', 'en', 'Can newborn kittens drink cow\'s milk instead of their mother\'s?', 'No, they need special kitten milk replacer formula', 'Yes, with no problem at all', 'Yes, but diluted with water', 'Yes, if it\'s skim milk', 'A', 'Cow\'s milk lacks the nutrients they need and can cause diarrhea.'),
('perro_socializacion_cachorro', 'es', '¿Cuál es el período más importante para socializar a un cachorro?', 'Entre las 3 y las 14 semanas de vida', 'Después del año de edad', 'Recién nacido, en la primera semana', 'No hay un período especial', 'A', 'Es la ventana en la que aprende, con menos miedo, a relacionarse con el mundo.'),
('perro_socializacion_cachorro', 'en', 'What is the most important period to socialize a puppy?', 'Between 3 and 14 weeks of age', 'After turning one year old', 'Right at birth, in the first week', 'There is no special period', 'A', 'It\'s the window where they learn to relate to the world with less fear.'),
('gato_comportamiento_amasar', 'es', '¿Por qué los gatos \"amasan\" con las patas delanteras sobre mantas o personas?', 'Es un comportamiento heredado de cuando mamaban de chicos', 'Es un signo de agresividad', 'Buscan comida escondida', 'Sólo lo hacen los gatos machos', 'A', 'De gatitos amasaban a la madre para estimular la producción de leche.'),
('gato_comportamiento_amasar', 'en', 'Why do cats \"knead\" with their front paws on blankets or people?', 'It\'s a behavior inherited from nursing as kittens', 'It\'s a sign of aggression', 'They\'re looking for hidden food', 'Only male cats do it', 'A', 'As kittens they kneaded their mother to stimulate milk production.'),
('perro_alimentos_prohibidos_xilitol', 'es', '¿Qué edulcorante, presente en chicles y golosinas sin azúcar, es muy tóxico para perros?', 'El xilitol', 'El azúcar común', 'La miel', 'La sacarina', 'A', 'Puede provocarles una baja brusca de azúcar en sangre y daño hepático.'),
('perro_alimentos_prohibidos_xilitol', 'en', 'What sweetener, found in sugar-free gum and candy, is highly toxic to dogs?', 'Xylitol', 'Regular sugar', 'Honey', 'Saccharin', 'A', 'It can cause a sudden drop in blood sugar and liver damage.'),
('gato_ojo_tercer_parpado', 'es', '¿Qué puede indicar que se vea el \"tercer párpado\" (membrana blanca) en el ojo de un gato?', 'Puede ser señal de enfermedad o malestar general', 'Es completamente normal y no significa nada', 'Que está por dormir la siesta', 'Que tiene mucha luz en los ojos', 'A', 'En un gato sano casi no se ve; si queda visible conviene consultar al veterinario.'),
('gato_ojo_tercer_parpado', 'en', 'What can it mean if a cat\'s \"third eyelid\" (white membrane) is visible?', 'It can be a sign of illness or general discomfort', 'It\'s completely normal and means nothing', 'That it\'s about to take a nap', 'That there\'s too much light in its eyes', 'A', 'In a healthy cat it\'s barely visible; if it stays visible, see a veterinarian.'),
('perro_comida_huesos_cocidos', 'es', '¿Por qué no se les debe dar huesos cocidos a los perros?', 'Se astillan fácil y pueden perforar el intestino', 'Porque no les gusta el sabor', 'Porque engordan mucho', 'Porque manchan los dientes', 'A', 'Los huesos crudos son distintos, pero los cocidos pierden flexibilidad y se rompen en esquirlas.'),
('perro_comida_huesos_cocidos', 'en', 'Why shouldn\'t dogs be given cooked bones?', 'They splinter easily and can puncture the intestine', 'Because they don\'t like the taste', 'Because they cause a lot of weight gain', 'Because they stain the teeth', 'A', 'Raw bones are different, but cooked ones lose flexibility and break into sharp shards.'),
('gato_arenero_ubicacion', 'es', '¿Dónde NO conviene ubicar el arenero de un gato?', 'Al lado de su plato de comida', 'En un lugar tranquilo de la casa', 'Lejos del paso de gente', 'En un ambiente ventilado', 'A', 'Los gatos evitan por instinto hacer sus necesidades cerca de donde comen.'),
('gato_arenero_ubicacion', 'en', 'Where should a cat\'s litter box NOT be placed?', 'Right next to its food bowl', 'In a quiet spot in the house', 'Away from foot traffic', 'In a well-ventilated area', 'A', 'Cats instinctively avoid eliminating near where they eat.'),
('perro_ansiedad_separacion', 'es', '¿Qué es la \"ansiedad por separación\" en perros?', 'Estrés y comportamientos destructivos cuando se quedan solos', 'Miedo a los truenos únicamente', 'Rechazo a comer alimento nuevo', 'Ladrar sólo de noche', 'A', 'Puede incluir destrozos, ladridos excesivos o hacer sus necesidades dentro de la casa.'),
('perro_ansiedad_separacion', 'en', 'What is \"separation anxiety\" in dogs?', 'Stress and destructive behaviors when left alone', 'Fear of thunder only', 'Refusing to eat new food', 'Barking only at night', 'A', 'It can include destruction, excessive barking, or accidents indoors.'),
('gato_esterilizacion_mitos', 'es', '¿Es cierto que esterilizar a una gata la hace \"más gorda y vaga\" para siempre?', 'No necesariamente: depende de la alimentación y el ejercicio, no de la cirugía en sí', 'Sí, es un efecto inevitable', 'Sí, pero sólo en gatos machos', 'No, en realidad las hace hiperactivas', 'A', 'El aumento de peso se controla ajustando porciones y manteniendo el juego diario.'),
('gato_esterilizacion_mitos', 'en', 'Is it true that spaying a cat makes her \"fat and lazy\" forever?', 'Not necessarily: it depends on diet and exercise, not the surgery itself', 'Yes, it\'s an unavoidable effect', 'Yes, but only in male cats', 'No, it actually makes them hyperactive', 'A', 'Weight gain is managed by adjusting portions and keeping up daily play.'),
('perro_señales_calma_lamerse', 'es', 'Cuando un perro se lame el hocico repetidamente sin comida cerca, ¿qué puede indicar?', 'Es una señal de calma: está algo incómodo o nervioso', 'Que tiene mucha sed', 'Que está por vomitar siempre', 'Que quiere comer', 'A', 'Es una de las llamadas \"señales de calma\" que usan para bajar tensión.'),
('perro_señales_calma_lamerse', 'en', 'When a dog repeatedly licks its lips with no food nearby, what can that mean?', 'It\'s a calming signal: it feels somewhat uncomfortable or nervous', 'That it\'s very thirsty', 'That it\'s always about to vomit', 'That it wants to eat', 'A', 'It\'s one of the \"calming signals\" dogs use to reduce tension.'),
('gato_vacunas_esenciales', 'es', '¿Qué enfermedad viral grave previene la vacuna triple felina?', 'Entre otras, la panleucopenia felina', 'El resfrío común', 'La rabia únicamente', 'Los parásitos intestinales', 'A', 'La panleucopenia es muy contagiosa y puede ser mortal, sobre todo en gatitos.'),
('gato_vacunas_esenciales', 'en', 'What serious viral disease does the feline triple vaccine help prevent?', 'Among others, feline panleukopenia', 'The common cold', 'Rabies only', 'Intestinal parasites', 'A', 'Panleukopenia is highly contagious and can be fatal, especially in kittens.'),
('perro_alimentacion_porciones', 'es', '¿Qué factor NO debería determinar cuánto alimento darle a un perro por día?', 'Lo que \"sobró\" de la comida familiar', 'Su peso y nivel de actividad', 'La recomendación del veterinario', 'El tipo de alimento balanceado', 'A', 'Las sobras humanas suelen desbalancear la dieta y favorecer el sobrepeso.'),
('perro_alimentacion_porciones', 'en', 'Which factor should NOT determine how much food to give a dog per day?', 'Leftovers from the family meal', 'Its weight and activity level', 'The veterinarian\'s recommendation', 'The type of kibble/balanced food', 'A', 'Human leftovers tend to unbalance the diet and encourage overweight.'),
('gato_estres_cambios', 'es', '¿Por qué los gatos suelen estresarse tanto con cambios en la casa (mudanza, muebles nuevos)?', 'Son animales muy territoriales y dependen de rutinas y olores conocidos', 'No les afecta en absoluto', 'Sólo les molesta el ruido de la mudanza', 'Prefieren siempre lo nuevo', 'A', 'Reconstruir su \"mapa\" de territorio y olores les lleva tiempo y genera ansiedad.'),
('gato_estres_cambios', 'en', 'Why do cats often get so stressed by changes at home (moving, new furniture)?', 'They are very territorial and rely on routines and familiar scents', 'It doesn\'t affect them at all', 'Only the noise of moving bothers them', 'They always prefer new things', 'A', 'Rebuilding their \"map\" of territory and scents takes time and causes anxiety.'),
('perro_juguetes_seguros', 'es', '¿Qué riesgo hay al darle a un perro un juguete demasiado chico para su tamaño?', 'Puede tragárselo y asfixiarse', 'Ninguno, cuanto más chico mejor', 'Se le puede caer un diente', 'Le da menos ganas de jugar', 'A', 'El juguete debe ser proporcional a la boca del perro para evitar atragantamientos.'),
('perro_juguetes_seguros', 'en', 'What\'s the risk of giving a dog a toy that\'s too small for its size?', 'It could swallow it and choke', 'None, smaller is always better', 'It could lose a tooth', 'It makes them less interested in playing', 'A', 'The toy should be sized to the dog\'s mouth to avoid choking hazards.'),
('gato_comunicacion_maullido_adulto', 'es', '¿Es cierto que los gatos adultos maúllan principalmente para comunicarse entre ellos?', 'No, entre gatos adultos usan más el lenguaje corporal; el maullido es sobre todo para comunicarse con humanos', 'Sí, es su única forma de comunicación', 'No, los gatos adultos no maúllan nunca', 'Sí, y dejan de hacerlo con las personas', 'A', 'Los gatitos maúllan a la madre, pero de adultos \"aprenden\" a maullarle a las personas.'),
('gato_comunicacion_maullido_adulto', 'en', 'Is it true that adult cats meow mainly to communicate with each other?', 'No, adult cats mostly use body language with each other; meowing is mainly to communicate with humans', 'Yes, it\'s their only form of communication', 'No, adult cats never meow', 'Yes, and they stop doing it with people', 'A', 'Kittens meow to their mother, but as adults they \"learn\" to meow at people.'),
('perro_paseo_correa_arnes', 'es', '¿Por qué muchos veterinarios recomiendan arnés en vez de collar para pasear perros que tiran?', 'Reparte la presión en el pecho y evita dañar la tráquea', 'Porque es más barato', 'Porque así corren más rápido', 'No hay ninguna diferencia real', 'A', 'Un tirón fuerte con collar puede lastimar la garganta, sobre todo en razas pequeñas.'),
('perro_paseo_correa_arnes', 'en', 'Why do many vets recommend a harness instead of a collar for dogs that pull on walks?', 'It spreads pressure across the chest and avoids damaging the trachea', 'Because it\'s cheaper', 'Because it makes them run faster', 'There\'s no real difference', 'A', 'A hard collar pull can injure the throat, especially in small breeds.'),
('gato_temperatura_fiebre', 'es', '¿A partir de qué temperatura aproximada se considera que un gato tiene fiebre?', 'Más de 39.5 °C', 'Más de 37 °C', 'Más de 35 °C', 'No tienen fiebre nunca', 'A', 'La temperatura normal de un gato ronda los 38-39 °C.'),
('gato_temperatura_fiebre', 'en', 'At approximately what temperature is a cat considered to have a fever?', 'Above 39.5 °C (about 103°F)', 'Above 37 °C', 'Above 35 °C', 'Cats never get fever', 'A', 'A cat\'s normal temperature is around 38-39 °C.'),
('perro_mordida_inhibicion', 'es', '¿Qué es la \"inhibición de la mordida\" que aprenden los cachorros jugando entre hermanos?', 'A controlar la fuerza de su mordida para no lastimar', 'A morder más fuerte cuanto más grandes son', 'A no morder absolutamente nada', 'Es un mito, no existe tal cosa', 'A', 'Cuando un cachorro muerde muy fuerte a un hermano, éste chilla y para el juego — así aprenden límites.'),
('perro_mordida_inhibicion', 'en', 'What is \"bite inhibition\" that puppies learn while playing with littermates?', 'Learning to control the force of their bite to avoid hurting others', 'Learning to bite harder as they grow', 'Learning to never bite at all', 'It\'s a myth, it doesn\'t exist', 'A', 'When a puppy bites too hard, its littermate yelps and stops playing — that\'s how they learn limits.'),
('gato_plantas_toxicas', 'es', '¿Qué planta muy común en las casas es altamente tóxica para los gatos?', 'El lirio (lily)', 'La lavanda', 'El romero', 'La menta', 'A', 'Puede causar insuficiencia renal grave incluso con muy poca ingesta, incluido el agua del florero.'),
('gato_plantas_toxicas', 'en', 'What very common houseplant is highly toxic to cats?', 'Lily', 'Lavender', 'Rosemary', 'Mint', 'A', 'It can cause severe kidney failure even with very small ingestion, including the vase water.'),
('perro_ejercicio_razas', 'es', '¿Por qué es importante investigar el nivel de energía de una raza antes de adoptar?', 'Un perro con mucha energía sin suficiente ejercicio puede desarrollar problemas de conducta', 'Todas las razas necesitan exactamente lo mismo', 'Sólo importa el tamaño de la casa', 'No influye en nada el comportamiento', 'A', 'Frustración por falta de estímulo suele traducirse en destrozos, ladridos o ansiedad.'),
('perro_ejercicio_razas', 'en', 'Why is it important to research a breed\'s energy level before adopting?', 'A high-energy dog without enough exercise can develop behavior problems', 'All breeds need exactly the same amount', 'Only the size of the house matters', 'It has no effect on behavior at all', 'A', 'Frustration from lack of stimulation often shows up as destruction, barking, or anxiety.'),
('gato_convivencia_presentacion', 'es', '¿Cuál es una buena práctica al presentar un gato nuevo a uno que ya vive en la casa?', 'Hacerlo de a poco, con espacios separados al principio', 'Ponerlos juntos de una sola vez, apenas llega', 'Encerrarlos en la misma habitación chica', 'No hace falta ninguna estrategia', 'A', 'Los gatos son territoriales; una introducción gradual reduce peleas y estrés.'),
('gato_convivencia_presentacion', 'en', 'What\'s good practice when introducing a new cat to one already living at home?', 'Do it gradually, with separate spaces at first', 'Put them together all at once as soon as it arrives', 'Lock them in the same small room', 'No strategy is needed at all', 'A', 'Cats are territorial; a gradual introduction reduces fights and stress.'),
('perro_dientes_higiene', 'es', '¿Por qué es importante cuidar la higiene dental de un perro?', 'La placa acumulada puede derivar en enfermedad periodontal y afectar otros órganos', 'Sólo por estética', 'Los perros no tienen problemas dentales nunca', 'Únicamente afecta el mal aliento', 'A', 'Una infección dental severa puede incluso llegar al torrente sanguíneo.'),
('perro_dientes_higiene', 'en', 'Why is it important to care for a dog\'s dental hygiene?', 'Built-up plaque can lead to periodontal disease and affect other organs', 'Only for cosmetic reasons', 'Dogs never have dental problems', 'It only affects bad breath', 'A', 'A severe dental infection can even reach the bloodstream.'),
('gato_movimiento_caza_nocturna', 'es', '¿Por qué muchos gatos están más activos al amanecer y al atardecer?', 'Son animales crepusculares por naturaleza, herencia de sus ancestros cazadores', 'Porque duermen mal de noche', 'Porque tienen miedo de día', 'Es sólo en gatos de la calle', 'A', 'Ese horario coincide con la mayor actividad de sus presas naturales en la naturaleza.'),
('gato_movimiento_caza_nocturna', 'en', 'Why are many cats more active at dawn and dusk?', 'They are naturally crepuscular animals, inherited from their hunting ancestors', 'Because they sleep poorly at night', 'Because they\'re afraid during the day', 'It only happens in stray cats', 'A', 'That timing matches when their natural prey is most active in the wild.'),
('perro_vacunacion_rabia', 'es', '¿Por qué la vacuna antirrábica es obligatoria en la mayoría de los países?', 'La rabia es mortal y transmisible a humanos', 'Sólo previene resfríos', 'Es simplemente una tradición', 'Porque mejora el pelaje', 'A', 'Es una enfermedad zoonótica grave, de ahí la obligatoriedad legal en muchos lugares.'),
('perro_vacunacion_rabia', 'en', 'Why is the rabies vaccine mandatory in most countries?', 'Rabies is fatal and transmissible to humans', 'It only prevents colds', 'It\'s simply a tradition', 'Because it improves the coat', 'A', 'It\'s a serious zoonotic disease, hence the legal requirement in many places.'),
('gato_comportamiento_amistad_frotarse', 'es', '¿Qué significa que un gato se frote contra tus piernas?', 'Está marcando con su olor y mostrando afecto o confianza', 'Está pidiendo que lo dejes solo', 'Tiene comezón en el cuerpo', 'Está enojado con vos', 'A', 'Las glándulas de las mejillas dejan feromonas \"amistosas\" al frotarse.'),
('gato_comportamiento_amistad_frotarse', 'en', 'What does it mean when a cat rubs against your legs?', 'It\'s marking with its scent and showing affection or trust', 'It\'s asking to be left alone', 'It has an itch on its body', 'It\'s angry at you', 'A', 'Cheek glands leave \"friendly\" pheromones when rubbing.'),
('perro_comida_aguacate', 'es', '¿Es seguro darle palta (aguacate) a un perro?', 'No es recomendable: contiene persina, que puede afectarlos, y el carozo es riesgo de atragantamiento', 'Sí, es una fruta ideal para ellos', 'Sí, pero sólo la cáscara', 'Es su fruta favorita según los veterinarios', 'A', 'Además de la persina, el hueso grande puede causar una obstrucción intestinal grave.'),
('perro_comida_aguacate', 'en', 'Is it safe to give avocado to a dog?', 'Not recommended: it contains persin, which can affect them, and the pit is a choking hazard', 'Yes, it\'s an ideal fruit for them', 'Yes, but only the skin', 'It\'s their favorite fruit according to vets', 'A', 'Besides the persin, the large pit can cause a serious intestinal obstruction.'),
('gato_esconder_dolor_instinto', 'es', '¿Por qué a veces es difícil notar cuándo un gato tiene dolor crónico (como artrosis)?', 'Ocultan el dolor por instinto de supervivencia, mostrando pocos signos evidentes', 'Porque los gatos no sienten dolor', 'Porque siempre se quejan de todo', 'Sólo les duele cuando son cachorros', 'A', 'Cambios sutiles como saltar menos o asearse menos pueden ser la única pista.'),
('gato_esconder_dolor_instinto', 'en', 'Why is it sometimes hard to notice when a cat has chronic pain (like arthritis)?', 'They hide pain by survival instinct, showing few obvious signs', 'Because cats don\'t feel pain', 'Because they always complain about everything', 'They only feel pain as kittens', 'A', 'Subtle changes like jumping less or grooming less may be the only clue.'),
('perro_esterilizacion_comportamiento', 'es', '¿Qué comportamiento puede reducirse en un perro macho al castrarlo?', 'Marcar territorio con orina y algunas conductas de dominancia', 'Ladrar completamente', 'Comer', 'Dormir', 'A', 'No elimina la personalidad del perro, pero puede moderar ciertas conductas hormonales.'),
('perro_esterilizacion_comportamiento', 'en', 'What behavior can be reduced in a male dog by neutering?', 'Marking territory with urine and some dominance behaviors', 'Barking completely', 'Eating', 'Sleeping', 'A', 'It doesn\'t erase the dog\'s personality, but can moderate certain hormone-driven behaviors.'),
('gato_arenero_limpieza_frecuencia', 'es', '¿Con qué frecuencia se recomienda limpiar (quitar lo sólido) del arenero de un gato?', 'Al menos una vez al día', 'Una vez por semana alcanza', 'Sólo cuando huele mucho', 'Una vez al mes', 'A', 'Los gatos son muy sensibles a la limpieza; un arenero sucio puede hacer que dejen de usarlo.'),
('gato_arenero_limpieza_frecuencia', 'en', 'How often is it recommended to clean (scoop) a cat\'s litter box?', 'At least once a day', 'Once a week is enough', 'Only when it smells a lot', 'Once a month', 'A', 'Cats are very sensitive to cleanliness; a dirty box can make them stop using it.'),
('perro_comida_uvas_pasas_cantidad', 'es', '¿Existe una cantidad \"segura\" de uvas o pasas para darle a un perro?', 'No, se recomienda evitarlas por completo, no hay dosis segura conocida', 'Sí, hasta 5 unidades', 'Sí, si es un perro grande', 'Sí, una vez por semana', 'A', 'La toxicidad varía mucho entre individuos, así que ninguna cantidad se considera segura.'),
('perro_comida_uvas_pasas_cantidad', 'en', 'Is there a \"safe\" amount of grapes or raisins to give a dog?', 'No, it\'s recommended to avoid them completely — no known safe dose exists', 'Yes, up to 5 pieces', 'Yes, if it\'s a large dog', 'Yes, once a week', 'A', 'Toxicity varies a lot between individual dogs, so no amount is considered safe.'),
('gato_juego_horario_energia', 'es', '¿Por qué muchos gatos tienen \"ratos de locura\" corriendo por la casa de noche?', 'Liberan energía acumulada durante el día, coincidiendo con su instinto crepuscular', 'Están enfermos', 'Vieron un fantasma', 'Es siempre por hambre', 'A', 'Jugar activamente con ellos antes de dormir puede ayudar a canalizar esa energía.'),
('gato_juego_horario_energia', 'en', 'Why do many cats have \"zoomies\" running around the house at night?', 'They release energy built up during the day, matching their crepuscular instinct', 'They are sick', 'They saw a ghost', 'It\'s always because of hunger', 'A', 'Actively playing with them before bedtime can help channel that energy.'),
('perro_lenguaje_cola_baja', 'es', 'Si un perro tiene la cola baja y pegada al cuerpo, ¿qué suele indicar?', 'Miedo o sumisión', 'Que está muy feliz', 'Que quiere jugar a la pelota', 'Que tiene mucho calor', 'A', 'Es distinto de una cola relajada; hay que leer el contexto completo del cuerpo.'),
('perro_lenguaje_cola_baja', 'en', 'If a dog holds its tail low and tucked against its body, what does that usually mean?', 'Fear or submission', 'That it\'s very happy', 'That it wants to play fetch', 'That it\'s very hot', 'A', 'It\'s different from a relaxed tail; you need to read the whole body context.'),
('gato_comida_atun_exceso', 'es', '¿Por qué no conviene darle atún en lata (para consumo humano) como alimento habitual a un gato?', 'No tiene todos los nutrientes que necesita y puede tener mucho mercurio', 'Porque no les gusta el sabor', 'Porque es carísimo', 'No hay ningún problema en darlo todos los días', 'A', 'Como golosina ocasional no es grave, pero como dieta base es incompleto.'),
('gato_comida_atun_exceso', 'en', 'Why shouldn\'t canned tuna (for human consumption) be a cat\'s regular diet?', 'It lacks all the nutrients they need and can be high in mercury', 'Because they dislike the taste', 'Because it\'s very expensive', 'There\'s no problem giving it every day', 'A', 'As an occasional treat it\'s not serious, but as a base diet it\'s incomplete.'),
('perro_comportamiento_ladrido_tipos', 'es', '¿Los perros usan siempre el mismo tipo de ladrido para todo?', 'No, varían el tono y ritmo según si alertan, piden algo o juegan', 'Sí, siempre ladran igual', 'No, sólo ladran cuando tienen miedo', 'Sólo ladran de noche', 'A', 'Estudios muestran que hay patrones distintos de ladrido según el contexto emocional.'),
('perro_comportamiento_ladrido_tipos', 'en', 'Do dogs always use the same type of bark for everything?', 'No, pitch and rhythm vary depending on alerting, requesting, or playing', 'Yes, they always bark the same way', 'No, they only bark when scared', 'They only bark at night', 'A', 'Studies show there are different bark patterns depending on the emotional context.'),
('gato_estres_cambio_comida', 'es', '¿Por qué se recomienda cambiar el alimento de un gato de forma gradual, mezclando con el anterior?', 'Evita problemas digestivos y rechazo por parte del gato', 'Porque así se gasta menos comida', 'No hace falta, se puede cambiar de golpe', 'Sólo importa para perros, no gatos', 'A', 'Un cambio brusco puede causarles diarrea o directamente hacer que dejen de comer.'),
('gato_estres_cambio_comida', 'en', 'Why is it recommended to change a cat\'s food gradually, mixing it with the old one?', 'It avoids digestive issues and food refusal by the cat', 'Because it uses less food overall', 'It\'s not necessary, it can be changed all at once', 'It only matters for dogs, not cats', 'A', 'A sudden change can cause diarrhea or even make them stop eating.'),
('perro_calor_epoca_hembra', 'es', '¿Qué es el \"celo\" en una perra?', 'El período fértil en el que puede quedar preñada', 'Una enfermedad de la piel', 'Un tipo de alergia', 'Un comportamiento agresivo permanente', 'A', 'Suele darse cada 6 meses aproximadamente, y la esterilización lo elimina.'),
('perro_calor_epoca_hembra', 'en', 'What is \"heat\" (estrus) in a female dog?', 'The fertile period during which she can become pregnant', 'A skin disease', 'A type of allergy', 'A permanent aggressive behavior', 'A', 'It usually occurs roughly every 6 months, and spaying eliminates it.'),
('gato_arañazos_desensibilizar', 'es', 'Si un gatito juega mordiendo o arañando fuerte las manos, ¿qué es recomendable hacer?', 'Dejar de jugar y ofrecer un juguete en su lugar', 'Pegarle para que aprenda', 'Seguir jugando igual, no importa', 'Gritarle fuerte', 'A', 'Así aprende que morder manos termina el juego, y a canalizar esa energía en juguetes.'),
('gato_arañazos_desensibilizar', 'en', 'If a kitten plays by biting or scratching hands hard, what\'s recommended?', 'Stop playing and offer a toy instead', 'Hit it so it learns', 'Keep playing anyway, it doesn\'t matter', 'Yell loudly at it', 'A', 'This way it learns that biting hands ends the game, and to channel that energy into toys.'),
('perro_obesidad_riesgos', 'es', '¿Qué problemas de salud puede traer el sobrepeso en perros?', 'Problemas articulares, cardíacos y menor expectativa de vida', 'Ningún problema real', 'Sólo un pelaje más brillante', 'Mejora su resistencia física', 'A', 'Es una de las condiciones prevenibles más comunes en mascotas domésticas.'),
('perro_obesidad_riesgos', 'en', 'What health problems can overweight cause in dogs?', 'Joint problems, heart issues, and shorter life expectancy', 'No real problems at all', 'Just a shinier coat', 'It improves their physical stamina', 'A', 'It\'s one of the most common preventable conditions in pet animals.'),
('gato_comportamiento_cabezazo', 'es', '¿Qué significa cuando un gato te da un \"cabezazo\" suave (bunting)?', 'Es una muestra de cariño y de marcado con feromonas faciales', 'Te está atacando', 'Busca comida escondida en tu ropa', 'Es un tic nervioso sin significado', 'A', 'Las feromonas faciales son de las \"amistosas\", a diferencia de las de las patas.'),
('gato_comportamiento_cabezazo', 'en', 'What does it mean when a cat gives you a gentle \"head bump\" (bunting)?', 'It\'s a sign of affection and marking with facial pheromones', 'It\'s attacking you', 'It\'s looking for food hidden in your clothes', 'It\'s a meaningless nervous tic', 'A', 'Facial pheromones are the \"friendly\" kind, unlike those from the paws.'),
('perro_edad_senior_cuidados', 'es', '¿Qué cambio es común tener en cuenta en la dieta de un perro senior?', 'Suele necesitar menos calorías y más cuidado articular', 'Necesita comer el doble que de joven', 'No hay que cambiar nada nunca', 'Debe dejar de comer alimento balanceado', 'A', 'El metabolismo se hace más lento, y son más propensos a problemas de articulaciones.'),
('perro_edad_senior_cuidados', 'en', 'What change is commonly considered in a senior dog\'s diet?', 'They usually need fewer calories and more joint support', 'They need to eat twice as much as when young', 'Nothing should ever be changed', 'They should stop eating kibble/balanced food entirely', 'A', 'Metabolism slows down, and they become more prone to joint problems.'),
('gato_comportamiento_lamerte', 'es', '¿Por qué un gato a veces te lame la piel o el pelo?', 'Es una muestra de afecto, similar al acicalado social entre gatos', 'Porque tenés sabor a comida siempre', 'Es un signo de que quiere atacarte', 'Sólo lo hacen los gatos callejeros', 'A', 'Entre gatos, el acicalado mutuo fortalece el vínculo social del grupo.'),
('gato_comportamiento_lamerte', 'en', 'Why does a cat sometimes lick your skin or hair?', 'It\'s a display of affection, similar to social grooming between cats', 'Because you always taste like food', 'It\'s a sign it wants to attack you', 'Only stray cats do this', 'A', 'Between cats, mutual grooming strengthens the social bond of the group.'),
('perro_comida_huevos_crudos', 'es', '¿Es buena idea darle huevo crudo a un perro de forma habitual?', 'No es lo ideal: hay riesgo de salmonela y una proteína que afecta la absorción de biotina', 'Sí, es lo más sano posible', 'Sólo si es de gallina orgánica', 'No tiene ningún riesgo', 'A', 'Cocido, en cambio, es una buena fuente de proteína en porciones moderadas.'),
('perro_comida_huevos_crudos', 'en', 'Is it a good idea to regularly give a dog raw egg?', 'Not ideal: there\'s salmonella risk and a protein that affects biotin absorption', 'Yes, it\'s as healthy as it gets', 'Only if it\'s from organic chickens', 'There\'s no risk at all', 'A', 'Cooked, on the other hand, is a good protein source in moderate portions.'),
('gato_ansiedad_indicadores', 'es', '¿Cuál de estos puede ser un signo de ansiedad o estrés en un gato?', 'Orinar fuera del arenero de forma repentina', 'Dormir la siesta al sol', 'Comer con apetito normal', 'Jugar con normalidad', 'A', 'Un cambio repentino de hábitos suele ser la forma en que un gato \"avisa\" que algo anda mal.'),
('gato_ansiedad_indicadores', 'en', 'Which of these can be a sign of anxiety or stress in a cat?', 'Suddenly urinating outside the litter box', 'Napping in the sun', 'Eating with a normal appetite', 'Playing normally', 'A', 'A sudden change in habits is usually how a cat \"signals\" that something is wrong.'),
('perro_paseo_bozal_ley', 'es', '¿Por qué algunas ciudades exigen bozal a ciertas razas en la vía pública?', 'Por regulaciones locales sobre razas consideradas potencialmente peligrosas', 'Porque todos los perros muerden igual', 'Es sólo una costumbre sin base legal', 'Porque así comen menos en la calle', 'A', 'Estas normas varían mucho según el país o la ciudad.'),
('perro_paseo_bozal_ley', 'en', 'Why do some cities require a muzzle for certain breeds in public?', 'Due to local regulations on breeds considered potentially dangerous', 'Because all dogs bite equally', 'It\'s just a custom with no legal basis', 'So they eat less while outside', 'A', 'These rules vary a lot depending on the country or city.'),
('gato_comportamiento_cola_temblor', 'es', 'Si un gato tiene la cola erguida y con la punta temblando levemente al verte, ¿qué suele significar?', 'Es un saludo amistoso y de buen ánimo', 'Está a punto de atacar', 'Tiene mucho frío', 'Está muy asustado', 'A', 'Es de las señales corporales más claras de un saludo positivo entre gatos y hacia personas.'),
('gato_comportamiento_cola_temblor', 'en', 'If a cat holds its tail up with the tip slightly trembling when it sees you, what does that usually mean?', 'It\'s a friendly, good-mood greeting', 'It\'s about to attack', 'It\'s very cold', 'It\'s very scared', 'A', 'It\'s one of the clearest positive greeting signals cats give to each other and to people.'),
('perro_comida_sal_exceso', 'es', '¿Por qué no conviene darle a un perro comida salada como snacks (papas fritas, etc.)?', 'El exceso de sodio puede causarles problemas renales y de presión', 'Les da más energía', 'Mejora el sabor de todo lo que comen', 'No tiene ningún efecto en ellos', 'A', 'Su tolerancia a la sal es mucho menor que la de una persona adulta.'),
('perro_comida_sal_exceso', 'en', 'Why shouldn\'t dogs be given salty human snacks (like chips)?', 'Excess sodium can cause kidney and blood pressure problems', 'It gives them more energy', 'It improves the taste of everything they eat', 'It has no effect on them at all', 'A', 'Their salt tolerance is much lower than that of an adult human.'),
('gato_esterilizacion_cancer', 'es', '¿Qué tipo de riesgo se reduce notablemente al esterilizar a una gata antes de su primer celo?', 'El riesgo de tumores mamarios', 'El riesgo de resfríos', 'El riesgo de tener pelo largo', 'El riesgo de ser alérgica', 'A', 'Cuanto antes se opere, mayor la reducción de ese riesgo según estudios veterinarios.'),
('gato_esterilizacion_cancer', 'en', 'What type of risk is notably reduced by spaying a cat before her first heat?', 'The risk of mammary tumors', 'The risk of catching colds', 'The risk of having long fur', 'The risk of having allergies', 'A', 'The earlier the surgery, the greater the risk reduction according to veterinary studies.'),
('perro_juego_tirar_cuerda', 'es', '¿Jugar a \"tirar de la soga\" (tug of war) con un perro fomenta la agresividad?', 'No, si se juega con reglas claras, es un juego normal y sano', 'Sí, siempre los vuelve agresivos', 'Sólo es seguro con cachorros', 'Está prohibido en todos los países', 'A', 'El mito de que genera dominancia agresiva no está respaldado por la conducta canina moderna.'),
('perro_juego_tirar_cuerda', 'en', 'Does playing tug of war with a dog encourage aggression?', 'No, if played with clear rules, it\'s a normal and healthy game', 'Yes, it always makes them aggressive', 'It\'s only safe with puppies', 'It\'s banned in every country', 'A', 'The myth that it creates aggressive dominance isn\'t supported by modern canine behavior science.'),
('gato_comportamiento_amasar_ronronear', 'es', '¿Es normal que un gato ronronee mientras amasa una manta?', 'Sí, suele ser una combinación de comportamientos de bienestar y nostalgia de cachorro', 'No, es signo de enfermedad grave', 'Sólo pasa en gatos muy viejos', 'Es señal de que quiere pelear', 'A', 'Ambos comportamientos suelen combinarse cuando el gato está muy relajado.'),
('gato_comportamiento_amasar_ronronear', 'en', 'Is it normal for a cat to purr while kneading a blanket?', 'Yes, it\'s usually a combination of comfort behaviors and kitten-like nostalgia', 'No, it\'s a sign of serious illness', 'It only happens in very old cats', 'It\'s a sign it wants to fight', 'A', 'Both behaviors often combine when the cat is very relaxed.'),
('perro_deteccion_olfato', 'es', '¿Aproximadamente cuántas veces más sensible es el olfato de un perro comparado con el humano?', 'Entre 10.000 y 100.000 veces más sensible', 'El doble nada más', 'Es prácticamente igual', 'Depende sólo del tamaño de la nariz', 'A', 'Por eso se los entrena para detectar drogas, explosivos e incluso ciertas enfermedades.'),
('perro_deteccion_olfato', 'en', 'Approximately how many times more sensitive is a dog\'s sense of smell compared to a human\'s?', 'Between 10,000 and 100,000 times more sensitive', 'Just double', 'It\'s practically the same', 'It only depends on nose size', 'A', 'That\'s why they\'re trained to detect drugs, explosives, and even certain diseases.'),
('gato_comportamiento_ignorar', 'es', '¿Por qué a veces parece que un gato \"ignora\" cuando lo llamás?', 'Puede escuchar perfectamente, pero elige no responder de inmediato como haría un perro', 'Porque son sordos por naturaleza', 'Porque no reconocen su nombre nunca', 'Porque están enojados siempre', 'A', 'Estudios muestran que sí reconocen su nombre, aunque su respuesta es distinta a la de un perro.'),
('gato_comportamiento_ignorar', 'en', 'Why does it sometimes seem like a cat \"ignores\" you when you call it?', 'It can hear perfectly, but chooses not to respond immediately like a dog would', 'Because cats are naturally deaf', 'Because they never recognize their name', 'Because they are always angry', 'A', 'Studies show they do recognize their name, though their response differs from a dog\'s.'),
('perro_temperatura_frio_extremo', 'es', '¿Todas las razas de perro toleran igual el frío extremo?', 'No, depende del tamaño, tipo de pelaje y grasa corporal', 'Sí, todos lo toleran igual de bien', 'Ninguna raza tolera el frío', 'Sólo importa la edad, nada más', 'A', 'Razas nórdicas de pelo doble aguantan mucho más que razas de pelo corto y cuerpo pequeño.'),
('perro_temperatura_frio_extremo', 'en', 'Do all dog breeds tolerate extreme cold equally?', 'No, it depends on size, coat type, and body fat', 'Yes, they all tolerate it equally well', 'No breed tolerates cold at all', 'Only age matters, nothing else', 'A', 'Nordic double-coated breeds handle it much better than short-haired, small-bodied breeds.'),
('gato_juego_laser_frustracion', 'es', '¿Por qué se recomienda terminar el juego con puntero láser dejando que el gato \"atrape\" algo real?', 'Porque nunca poder atrapar la luz puede generarle frustración', 'No hace falta, el láser no les afecta en nada', 'Porque el láser les daña la vista siempre', 'Es sólo una superstición sin base', 'A', 'Terminar con un juguete real o un premio cierra el \"ciclo de caza\" de forma satisfactoria.'),
('gato_juego_laser_frustracion', 'en', 'Why is it recommended to end laser pointer play by letting the cat \"catch\" something real?', 'Because never being able to catch the light can cause frustration', 'It\'s not necessary, lasers don\'t affect them at all', 'Because lasers always damage their eyesight', 'It\'s just a superstition with no basis', 'A', 'Ending with a real toy or treat satisfyingly closes the \"hunting cycle.\"'),
('perro_comida_frecuencia_comidas', 'es', '¿Por qué se recomienda dividir la comida diaria de un perro en 2 raciones en vez de una sola?', 'Ayuda a la digestión y puede reducir el riesgo de torsión gástrica en razas grandes', 'No hay ninguna razón real', 'Sólo para que coma más en total', 'Porque así se aburre menos', 'A', 'La torsión gástrica es una emergencia grave, más común en razas grandes que comen rápido y de una sola vez.'),
('perro_comida_frecuencia_comidas', 'en', 'Why is it recommended to split a dog\'s daily food into 2 portions instead of one?', 'It helps digestion and can reduce the risk of bloat/GDV in large breeds', 'There\'s no real reason', 'Just so it eats more overall', 'So it gets less bored', 'A', 'Bloat/GDV is a serious emergency, more common in large breeds that eat fast in one sitting.');


-- -----------------------------------------------------------------------------
-- 065_hueplay_favoritos.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- HuePlayFavorito (mismo molde que AdopcionFavorito/ProductoFavorito)
--
-- No se navega como listado aparte en ningún lado de la app: sólo sirve
-- para ordenar "mis juegos" con los favoritos primero (home de HuePlay y
-- el selector de juego de la bandeja de duelos), así que no hace falta un
-- endpoint "mis_favoritos.php" — viaja embebido en perfil.php.
-- ============================================================
CREATE TABLE IF NOT EXISTS HuePlayFavorito (
    HuePlayFavoritoId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    UserId            INT UNSIGNED NOT NULL,
    JuegoCodigo       VARCHAR(30) NOT NULL,
    CreatedAt         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY UQ_HuePlayFavorito (UserId, JuegoCodigo),
    CONSTRAINT FK_HuePlayFavorito_Usuario FOREIGN KEY (UserId) REFERENCES Usuario(UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 066_sala_antinagging.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Corta el loop infinito de notificaciones en salas con política "espera"
-- (Saltear su turno): sin esto, una sala de 2 donde nadie juega se pasa el
-- turno cada 15 minutos para siempre, avisándole a cada uno "¡Te toca
-- jugar!" cada ~30 minutos sin parar (confirmado en producción: dos
-- usuarios turnándose el aviso desde hace 2 días en una sala de HueLudo).
--
-- `SaltosSeguidos`: cuántos saltos-por-timeout consecutivos lleva la sala
-- SIN que nadie juegue una jugada real. Se resetea a 0 en cada jugada real
-- (`rh_sala_avanzar_turno`); si llega a "una vuelta completa" (todos los
-- activos saltados sin jugar), la sala se cierra sola en vez de seguir
-- saltando.
--
-- `RecordatorioTurnoEnviado`: mismo mecanismo que `JuegoDesafio` (columna
-- ya existente ahí) para el aviso de "10% del tiempo restante" — hace
-- falta la propia porque las salas nunca tuvieron ese recordatorio.
-- ============================================================

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoSala' AND COLUMN_NAME = 'SaltosSeguidos') = 0,
    'ALTER TABLE JuegoSala ADD COLUMN SaltosSeguidos SMALLINT UNSIGNED NOT NULL DEFAULT 0 AFTER TurnoVenceEn',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoSala' AND COLUMN_NAME = 'RecordatorioTurnoEnviado') = 0,
    'ALTER TABLE JuegoSala ADD COLUMN RecordatorioTurnoEnviado TINYINT(1) NOT NULL DEFAULT 0 AFTER SaltosSeguidos',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 067_sala_publica.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Salas abiertas: una sala puede ser PÚBLICA (aparece en el visualizador de
-- salas y cualquiera con cupo libre se suma sin código) o privada (sólo por
-- invitación puntual o con el código compartible, como venía siendo).
--
-- `EsPublica` default 1: crear una sala la hace visible salvo que quien la
-- arma la marque como privada.
-- ============================================================

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoSala' AND COLUMN_NAME = 'EsPublica') = 0,
    'ALTER TABLE JuegoSala ADD COLUMN EsPublica TINYINT(1) NOT NULL DEFAULT 1 AFTER CodigoInvitacion',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- Índice para el listado de salas abiertas (estado + pública), que corre en
-- cada apertura del visualizador.
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoSala' AND INDEX_NAME = 'idx_sala_abiertas') = 0,
    'ALTER TABLE JuegoSala ADD INDEX idx_sala_abiertas (Estado, EsPublica)',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 068_sala_desafio.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Salas (lobby) para los juegos de duelo 1v1.
--
-- Un `JuegoSala` de 2 asientos también sirve de lobby para HueConecta,
-- HueDamas, HueAjedrez, HueReversi, HueTaTeTi, HuePool, HueSoccer y los
-- duelos por puntaje. Al iniciar, la sala genera un `JuegoDesafio` entre
-- los 2 jugadores y `DesafioId` lo linkea: el cliente entra a ese duelo
-- por el flujo normal (`*_ver.php` / `turno_jugar.php` / etc.).
--
-- Queda NULL para las salas de los 4 juegos de sala (HueLudo, etc.).
-- ============================================================

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoSala' AND COLUMN_NAME = 'DesafioId') = 0,
    'ALTER TABLE JuegoSala ADD COLUMN DesafioId INT NULL AFTER EsPublica',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 069_plazo_partida.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Plazo de partida: además del plazo POR TURNO (cuánto tiene el rival para
-- responder cada jugada, ya existente en PlazoTurnoMinutos), un plazo TOTAL
-- para toda la partida. Si nadie ganó cuando llega, el duelo queda en
-- tablas. NULL = sin límite (comportamiento actual).
--
-- En torneos este mismo campo lleva el "plazo por ronda".
-- ============================================================

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'PartidaVenceEn') = 0,
    'ALTER TABLE JuegoDesafio ADD COLUMN PartidaVenceEn DATETIME NULL AFTER ExpiraEn',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND INDEX_NAME = 'idx_partida_vence') = 0,
    'ALTER TABLE JuegoDesafio ADD INDEX idx_partida_vence (Estado, PartidaVenceEn)',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- Las salas de duelo 1v1 llevan el plazo de partida elegido al armarlas,
-- para pasárselo al JuegoDesafio que generan al iniciar. 0 = sin límite.
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoSala' AND COLUMN_NAME = 'PlazoPartidaMinutos') = 0,
    'ALTER TABLE JuegoSala ADD COLUMN PlazoPartidaMinutos INT NOT NULL DEFAULT 0 AFTER PlazoTurnoMinutos',
    'SELECT 1'));
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 070_torneos.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Torneos de HuePlay para los juegos de duelo 1v1.
--
-- Dos formatos:
--  - 'eliminacion': llave de eliminación directa (4/8/16). Si al iniciar
--    hay menos inscriptos que el tamaño, los seeds de arriba pasan de ronda
--    con 'bye'.
--  - 'liga': todos contra todos, tabla de puntos (3 por ganar / 1 empate).
--
-- Cada `TorneoPartida` con los dos jugadores definidos genera un
-- `JuegoDesafio` real (mismo motor que "salas de duelo"); al cerrarse ese
-- duelo, `rh_torneo_al_cerrar_desafio()` avanza el torneo.
-- ============================================================

CREATE TABLE IF NOT EXISTS Torneo (
    TorneoId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    JuegoCodigo VARCHAR(32) NOT NULL,
    CreadorUserId INT UNSIGNED NOT NULL,
    Nombre VARCHAR(80) NOT NULL,
    Formato ENUM('eliminacion','liga') NOT NULL DEFAULT 'eliminacion',
    Tamano TINYINT UNSIGNED NOT NULL DEFAULT 8,
    Estado ENUM('inscripcion','en_curso','terminado','cancelado') NOT NULL DEFAULT 'inscripcion',
    CodigoInvitacion CHAR(6) NOT NULL,
    EsPublico TINYINT(1) NOT NULL DEFAULT 1,
    PlazoTurnoMinutos SMALLINT UNSIGNED NOT NULL DEFAULT 1440,
    PlazoRondaMinutos INT NOT NULL DEFAULT 0,
    RondaActual TINYINT UNSIGNED NOT NULL DEFAULT 0,
    GanadorUserId INT UNSIGNED NULL,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    IniciadoEn DATETIME NULL,
    TerminadoEn DATETIME NULL,
    PRIMARY KEY (TorneoId),
    UNIQUE KEY uq_torneo_codigo (CodigoInvitacion),
    KEY idx_torneo_abiertos (Estado, EsPublico),
    CONSTRAINT fk_torneo_creador FOREIGN KEY (CreadorUserId) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS TorneoParticipante (
    TorneoId INT UNSIGNED NOT NULL,
    UserId INT UNSIGNED NOT NULL,
    Estado ENUM('inscripto','jugando','eliminado','campeon') NOT NULL DEFAULT 'inscripto',
    Seed SMALLINT UNSIGNED NULL,
    PuntosLiga INT NOT NULL DEFAULT 0,
    PartidasGanadas SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    PartidasPerdidas SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    UnidoPorCodigo TINYINT(1) NOT NULL DEFAULT 0,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (TorneoId, UserId),
    KEY idx_torneopart_user (UserId),
    CONSTRAINT fk_torneopart_torneo FOREIGN KEY (TorneoId) REFERENCES Torneo(TorneoId) ON DELETE CASCADE,
    CONSTRAINT fk_torneopart_user FOREIGN KEY (UserId) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS TorneoPartida (
    PartidaId INT UNSIGNED NOT NULL AUTO_INCREMENT,
    TorneoId INT UNSIGNED NOT NULL,
    Ronda TINYINT UNSIGNED NOT NULL,
    Slot SMALLINT UNSIGNED NOT NULL,
    UserIdA INT UNSIGNED NULL,
    UserIdB INT UNSIGNED NULL,
    DesafioId INT UNSIGNED NULL,
    GanadorUserId INT UNSIGNED NULL,
    Estado ENUM('pendiente','jugando','terminada','bye') NOT NULL DEFAULT 'pendiente',
    VenceEn DATETIME NULL,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (PartidaId),
    KEY idx_torneopartida_torneo (TorneoId, Ronda),
    KEY idx_torneopartida_desafio (DesafioId),
    CONSTRAINT fk_torneopartida_torneo FOREIGN KEY (TorneoId) REFERENCES Torneo(TorneoId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 071_plazo_turno_segundos.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Plazo por turno en SEGUNDOS (antes minutos).
--
-- Para poder ofrecer partidas casi en tiempo real (30 seg / 1 min por
-- jugada) el plazo por turno pasa de minutos enteros a segundos. Se renombra
-- la columna en las tres tablas que lo usan y se multiplican ×60 los valores
-- existentes. La columna se ensancha a INT: 7 días = 604800 seg no entra en
-- SMALLINT.
--
-- `Torneo.PlazoRondaMinutos` y `JuegoSala.PlazoPartidaMinutos` siguen en
-- minutos (granularidad de decenas de minutos, no hace falta segundos).
--
-- Idempotente: cada bloque migra sólo si todavía existe la columna vieja y
-- no la nueva. Si la tabla no existe (Torneo antes de 070), los dos COUNT
-- dan 0 y no hace nada.
-- ============================================================

-- ---- JuegoDesafio ----
SET @mig := (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'PlazoTurnoMinutos') = 1
    AND (SELECT COUNT(*) FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoDesafio' AND COLUMN_NAME = 'PlazoTurnoSegundos') = 0,
    1, 0));
SET @sql := IF(@mig = 1,
    'ALTER TABLE JuegoDesafio CHANGE COLUMN PlazoTurnoMinutos PlazoTurnoSegundos INT UNSIGNED NOT NULL DEFAULT 86400',
    'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;
SET @sql := IF(@mig = 1, 'UPDATE JuegoDesafio SET PlazoTurnoSegundos = PlazoTurnoSegundos * 60', 'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- ---- JuegoSala ----
SET @mig := (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoSala' AND COLUMN_NAME = 'PlazoTurnoMinutos') = 1
    AND (SELECT COUNT(*) FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'JuegoSala' AND COLUMN_NAME = 'PlazoTurnoSegundos') = 0,
    1, 0));
SET @sql := IF(@mig = 1,
    'ALTER TABLE JuegoSala CHANGE COLUMN PlazoTurnoMinutos PlazoTurnoSegundos INT UNSIGNED NOT NULL DEFAULT 86400',
    'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;
SET @sql := IF(@mig = 1, 'UPDATE JuegoSala SET PlazoTurnoSegundos = PlazoTurnoSegundos * 60', 'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- ---- Torneo ----
SET @mig := (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Torneo' AND COLUMN_NAME = 'PlazoTurnoMinutos') = 1
    AND (SELECT COUNT(*) FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Torneo' AND COLUMN_NAME = 'PlazoTurnoSegundos') = 0,
    1, 0));
SET @sql := IF(@mig = 1,
    'ALTER TABLE Torneo CHANGE COLUMN PlazoTurnoMinutos PlazoTurnoSegundos INT UNSIGNED NOT NULL DEFAULT 86400',
    'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;
SET @sql := IF(@mig = 1, 'UPDATE Torneo SET PlazoTurnoSegundos = PlazoTurnoSegundos * 60', 'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 072_ver_jugada_rival_vivo.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Preferencia de usuario: ver el tiro real del rival en HuePool/HueSoccer
-- (replay de física con el `impulso` que mandó quien tiró) en vez de sólo
-- el tablero final una vez que ya jugó. Default OFF: mantiene el
-- comportamiento actual salvo que el usuario lo prenda a propósito.
--
-- No hace falta columna nueva en JuegoDesafio: el último `impulso` de cada
-- tiro se guarda DENTRO del JSON de `Tablero` (mismo patrón que ya usan
-- `bolaEnMano`/`turnoEmpezoEn` en HuePool) — ver `pool_mover.php` y
-- `soccer_mover.php`.
--
-- Idempotente: sólo agrega la columna si todavía no existe.
-- ============================================================

SET @mig := (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Usuario' AND COLUMN_NAME = 'VerJugadaRivalEnVivo');
SET @sql := IF(@mig = 0,
    'ALTER TABLE Usuario ADD COLUMN VerJugadaRivalEnVivo TINYINT(1) NOT NULL DEFAULT 0 AFTER NotificarProximidad',
    'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;


-- -----------------------------------------------------------------------------
-- 073_ubicacion_exacta.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Publicaciones: elegir si el mapa muestra la ubicación EXACTA o APROXIMADA
-- Idempotente: se puede correr más de una vez sin error.
--
-- Correr con cliente UTF-8:
--   mysql --default-character-set=utf8mb4 -u root huellitas < sql/073_ubicacion_exacta.sql
-- ============================================================

-- ------------------------------------------------------------
-- Hasta ahora todas las publicaciones de personas salían en el mapa
-- corridas hasta ~500 m (rh_geo_difuminar), sin opción. Ahora quien
-- publica elige: 0 = aproximada (lo de siempre, y el default para
-- lo ya cargado), 1 = exacta (el pin va en el punto exacto).
-- ------------------------------------------------------------
SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Adopcion' AND COLUMN_NAME = 'UbicacionExacta');
SET @sql = IF(@c = 0,
    'ALTER TABLE Adopcion ADD COLUMN UbicacionExacta TINYINT(1) NOT NULL DEFAULT 0',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Transito' AND COLUMN_NAME = 'UbicacionExacta');
SET @sql = IF(@c = 0,
    'ALTER TABLE Transito ADD COLUMN UbicacionExacta TINYINT(1) NOT NULL DEFAULT 0',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Perdido' AND COLUMN_NAME = 'UbicacionExacta');
SET @sql = IF(@c = 0,
    'ALTER TABLE Perdido ADD COLUMN UbicacionExacta TINYINT(1) NOT NULL DEFAULT 0',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Donacion' AND COLUMN_NAME = 'UbicacionExacta');
SET @sql = IF(@c = 0,
    'ALTER TABLE Donacion ADD COLUMN UbicacionExacta TINYINT(1) NOT NULL DEFAULT 0',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Producto' AND COLUMN_NAME = 'UbicacionExacta');
SET @sql = IF(@c = 0,
    'ALTER TABLE Producto ADD COLUMN UbicacionExacta TINYINT(1) NOT NULL DEFAULT 0',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 074_chat_historias.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- Chat: respuestas y reacciones a una historia, dentro de la conversación
-- Idempotente: se puede correr más de una vez sin error.
--
-- Correr con cliente UTF-8:
--   mysql --default-character-set=utf8mb4 -u root huellitas < sql/074_chat_historias.sql
-- ============================================================

-- ------------------------------------------------------------
-- Cuando alguien responde o reacciona a una historia, el mensaje entra a la
-- charla con el autor mostrando la miniatura de esa historia, para que la
-- interacción se pueda seguir desde el chat.
--
--   Tipo 'historia'           -> respuesta de texto (Texto = lo que escribió)
--   Tipo 'historia_reaccion'  -> reacción        (Texto = clave de la reacción)
--   HistoriaId / HistoriaMediaPath -> a qué historia se refiere, y su miniatura
--     (se guarda la ruta: la historia vence a las 24 hs pero el mensaje queda).
-- ------------------------------------------------------------
SET @tiene = (SELECT LOCATE('historia_reaccion', COLUMN_TYPE) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Mensaje' AND COLUMN_NAME = 'Tipo');
SET @sql = IF(@tiene = 0,
    'ALTER TABLE Mensaje MODIFY Tipo ENUM(''texto'',''zumbido'',''sticker'',''historia'',''historia_reaccion'') NOT NULL DEFAULT ''texto''',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Mensaje' AND COLUMN_NAME = 'HistoriaId');
SET @sql = IF(@c = 0,
    'ALTER TABLE Mensaje ADD COLUMN HistoriaId INT UNSIGNED NULL AFTER Tipo',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'Mensaje' AND COLUMN_NAME = 'HistoriaMediaPath');
SET @sql = IF(@c = 0,
    'ALTER TABLE Mensaje ADD COLUMN HistoriaMediaPath VARCHAR(255) NULL AFTER HistoriaId',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;


-- -----------------------------------------------------------------------------
-- 075_hueplay_objetivos.sql
-- -----------------------------------------------------------------------------

-- ============================================================
-- HuePlay: el nivel de la cuenta pasa a subir por OBJETIVOS cumplidos (XP),
-- no por puntos sueltos de cada partida.
-- Idempotente: se puede correr más de una vez sin error.
--
-- Correr con cliente UTF-8:
--   mysql --default-character-set=utf8mb4 -u root huellitas < sql/075_hueplay_objetivos.sql
-- ============================================================

-- XP de cuenta: la suma de lo que dieron los objetivos cumplidos.
SET @c = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'UsuarioJuegoPerfil' AND COLUMN_NAME = 'Xp');
SET @sql = IF(@c = 0,
    'ALTER TABLE UsuarioJuegoPerfil ADD COLUMN Xp INT UNSIGNED NOT NULL DEFAULT 0 AFTER PuntosTotales, ADD KEY idx_xp (Xp)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Un objetivo cumplido por fila. Los permanentes ("Jugá 10 partidas") llevan
-- Periodo = '2000-01-01'; los diarios llevan la fecha del día en que se
-- cumplieron, así se vuelven a poder cumplir mañana.
CREATE TABLE IF NOT EXISTS UsuarioJuegoObjetivo (
    UserId INT UNSIGNED NOT NULL,
    Codigo VARCHAR(48) NOT NULL,
    Periodo DATE NOT NULL DEFAULT '2000-01-01',
    Xp INT UNSIGNED NOT NULL DEFAULT 0,
    CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (UserId, Codigo, Periodo),
    CONSTRAINT fk_ujo_user FOREIGN KEY (UserId) REFERENCES Usuario(UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 076_intentos_acceso.sql
-- -----------------------------------------------------------------------------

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


-- -----------------------------------------------------------------------------
-- 077_bloqueo_baja_tutela.sql
-- -----------------------------------------------------------------------------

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


-- -----------------------------------------------------------------------------
-- 078_scrabble_enie.sql
-- -----------------------------------------------------------------------------

-- La Ñ y la N son letras distintas en Scrabble. Con utf8mb4_unicode_ci la base
-- las trataba como iguales: ANO y AÑO chocaban en la clave y una de las dos
-- quedaba afuera del diccionario.
-- Después de correrla hay que volver a pasar
--   php inc/cli/importar_diccionario_scrabble.php
-- que agrega sólo las palabras que faltan.
ALTER TABLE ScrabbleDiccionario
  MODIFY Palabra VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL;


-- -----------------------------------------------------------------------------
-- 079_trivia_jugada.sql
-- -----------------------------------------------------------------------------

-- Qué tandas de HueTrivia ya corrigió cada usuario. Corregir muestra las
-- respuestas, así que la misma tanda no puede volver a sumar puntos.
-- Idempotente. Correr ANTES de desplegar los PHP que la usan.
-- TriviaPregunta ya no se usa: las preguntas se generan (inc/funciones/huetrivia.php).
CREATE TABLE IF NOT EXISTS TriviaJugada (
  UserId    INT UNSIGNED NOT NULL,
  Semilla   INT UNSIGNED NOT NULL,
  CreatedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (UserId, Semilla),
  CONSTRAINT FK_TriviaJugada_Usuario FOREIGN KEY (UserId) REFERENCES Usuario (UserId) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 080_huegotchi_3d.sql
-- -----------------------------------------------------------------------------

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


-- -----------------------------------------------------------------------------
-- 081_huesociety.sql
-- -----------------------------------------------------------------------------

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


