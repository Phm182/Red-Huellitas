-- La Ñ y la N son letras distintas en Scrabble. Con utf8mb4_unicode_ci la base
-- las trataba como iguales: ANO y AÑO chocaban en la clave y una de las dos
-- quedaba afuera del diccionario.
-- Después de correrla hay que volver a pasar
--   php inc/cli/importar_diccionario_scrabble.php
-- que agrega sólo las palabras que faltan.
ALTER TABLE ScrabbleDiccionario
  MODIFY Palabra VARCHAR(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL;
