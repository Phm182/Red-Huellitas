# HueGotchi 3D

El juego vive en `/huegotchi/` del sitio y la app lo muestra en pantalla completa: en el
teléfono dentro de un WebView y en la web dentro de un iframe (`src/juego/huegotchi3d/`).
No conoce la sesión: le pide todo a la app con mensajes (ver `juego/arranque.js`, `src/juego/marco3d/` y `puente.ts`).

## Qué hay acá

- `juego/`: el código del juego. `juego.js` es la pantalla y los cuidados, `mundo.js` la escena,
  `animal.js` y `mover*.js` los animales, `lugares.js` los lugares, `estado.js` las reglas,
  `catalogo.js` los tipos, razas y colores, `idiomas/` los textos en 9 idiomas (el español es la clave).
- `taller/`: scripts de Python que modelan y pintan los animales y arman sus retratos.
- `casa/`: scripts de Python (con Blender, paquete `bpy`) que modelan los lugares y calculan la luz.
- `armar.mjs`: une y achica el código y deja todo listo en `/huegotchi/`.

Las reglas (cuánto baja cada barra, esperas, puntos) están dos veces: `inc/funciones/juego.php`,
que es la que vale, y `juego/estado.js`, que solo las muestra. Si cambia una, cambiar la otra.

## Cambiar el juego

1. Editar en `juego/`.
2. `node app-movil/huegotchi3d/armar.mjs`

No hace falta compilar un APK nuevo: la app abre el juego desde el sitio.

## Sumar una raza, un color o un lugar

Los scripts esperan estar en `/home/claude/g3d/taller` y `/home/claude/g3d/casa`, y dejan el
resultado en `/home/claude/g3d/demo`. Necesitan `numpy scipy scikit-image scikit-learn pillow
xatlas bpy pyoidn playwright` y un Chrome.

1. Raza: medidas en `taller/formas.py` y colores en `taller/colores.py`; después
   `todos.py P <raza>` (P perros, G gatos, B el resto), `minis.py <raza>`, `catalogo.py` y `traducir.py`.
2. Lugar: `casa/<lugar>.py`, `hornea2.py <lugar> 1536 32`, `empaca2.py <lugar>`, `lugmini.py`, `catalogo.py`.
   Sumarlo también a `LUGARES` en `juego/lugares.js` y a `RH_JUEGO_LUGARES` en `inc/funciones/juego.php`.
3. `node app-movil/huegotchi3d/armar.mjs /home/claude/g3d/demo`

## Sonidos

Los ladridos y maullidos son grabaciones con licencia CC0. El resto se genera en el momento.
