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
