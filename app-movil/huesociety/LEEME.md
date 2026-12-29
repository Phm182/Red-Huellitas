# HueSociety

La casa de tu mascota: se decora, se agranda, se viste a la mascota, se le enseñan trucos y se
visita a los vecinos. Vive en `/huesociety/` del sitio y la app lo muestra a pantalla completa
(`src/juego/huesociety/`), con el mismo marco que HueGotchi (`src/juego/marco3d/`).

Los animales, sus retratos y los sonidos son los de `/huegotchi/`: no se repiten.

## Qué hay acá

- `juego/`: el código.
  - `arranque.js` es el puente con la app; `app.js`, todo lo que pasa solo adentro de la app: quién
    juega, la partida en el servidor, las casas de la gente que seguís y las visitas.
  - `juego.js` (pantallas y casa), `pantallas.js` (ropa, trucos, obras, foto, música), `villa.js`
    (villa, visitas, carrera, pesca), `datos.js` (reglas, precios, tareas, vecinos inventados).
  - `escena.js` (cuarto, luz, cámara), `mueble.js`, `animal.js`, `mover*.js`, `vida.js` (lo que hace
    con cada mueble), `duos.js` (de a dos), `trucos.js`, `trajes.js` + `disfraces.js` + `poderes.js`
    (disfraces y su acción), `telas.js` (capas), `efectos.js`, `ropa.js`, `texturas.js`, `sonido.js`.
  - `catalogo_m.js` son los muebles, la ropa y la huerta; `fotos.js`, la posición de cada foto.
- `taller/`: scripts de Python (con Blender, paquete `bpy`) que modelan los muebles y sacan las fotos.
- `armar.mjs`: une y achica el código y deja todo listo en `/huesociety/`.

Sin la app (abriendo `juego/index.html` con un servidor) el juego funciona igual, como demo: la
partida queda en ese navegador y los vecinos son los inventados.

## Cambiar el juego

1. Editar en `juego/`.
2. `node app-movil/huesociety/armar.mjs`

No hace falta compilar un APK nuevo: la app abre el juego desde el sitio. Si el juego necesita un
endpoint nuevo, alcanza con ponerlo en `inc/ajax/society/`: la app deja pasar cualquiera de esa
carpeta.

## La partida

`SocietyCasa` guarda un JSON por mascota (`inc/funciones/society.php` lo limpia, no conoce las
reglas) y una versión que sube en cada guardado. Si se jugó en dos teléfonos, el segundo recibe un
409 con lo último y sigue desde ahí. El juego guarda 8 segundos después del último cambio y al salir;
por las dudas deja una copia en el teléfono.

De otra casa solo se ven el living, la ropa y los trucos. Lo que llega se controla en `casaDe()` de
`app.js` y en `ropaSana()` de `datos.js`: solo pasa lo que existe en este juego.

`rh_society_modo_prueba()` decide dónde aparece "Activar modo prueba" (huesitos y nivel para ver
todo). En el sitio definitivo no aparece.

## Sumar muebles o ropa

Los scripts esperan estar en `/home/claude/g3d/soc_taller` y dejan el resultado en `/home/claude/g3d/soc`.

1. Mueble: modelo en `taller/muebles.py`, exportarlo con `exporta_m.py <id>` y sumarlo a `CATA` en
   `juego/catalogo_m.js` (precio, nivel, medidas y para qué sirve).
2. Foto para la tienda: `soc_fotos.py`, y después `soc_hojas.py` arma las láminas y `fotos.js`.
3. `node app-movil/huesociety/armar.mjs /home/claude/g3d/soc`

Los disfraces y personajes son propios: nada que se reconozca como un personaje que ya existe.
