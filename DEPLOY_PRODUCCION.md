# Pasar Red Huellitas a producción

> `redhuellitas.bitflow.com.ar` es **preproducción**. Cuando exista el dominio definitivo se repiten estos pasos ahí; además hay que cambiar la dirección en `app-movil/.env`, `app-movil/eas.json`, `mercadopago.local.php`, el panel de Mercado Pago y los orígenes autorizados de Google, y regenerar el build web y las apps.

El orden importa: primero la base, después los archivos.

## 1. Backup
En el panel de Hostinger, descargá una copia de la base y anotá el commit que está publicado hoy. Si algo sale mal, volvés a los dos.

## 2. Base de datos
En phpMyAdmin, elegí la base → Importar → `sql/pasaje_prod_076_a_077.sql` (juego de caracteres utf-8).

- Al final muestra un número: tiene que ser **4**.
- Da por hecho que producción ya tiene hasta la migración 075. Si no estás seguro, fijate que exista la tabla `UsuarioJuegoObjetivo`.
- Se puede correr de nuevo sin problema si se corta.

Después importá `sql/079_trivia_jugada.sql` (HueTrivia) y `sql/078_scrabble_enie.sql` (la Ñ y la N pasan a ser letras distintas en HueScrabble) y, desde la carpeta del proyecto en el servidor, corré una vez:

```
php inc/cli/importar_diccionario_scrabble.php
```

Por último, `sql/080_huegotchi_3d.sql` (HueGotchi en 3D) y `sql/081_huesociety.sql` (HueSociety). Las dos se pueden repetir sin problema.

## 3. Subir el código
El servidor de preproducción baja solo cada push a `main` (tiene git). Por eso, si el cambio trae una migración, corré primero el paso 2 y recién después hacé el push.

En un hosting nuevo hay que configurar lo mismo en Hostinger → Git, o copiar los archivos a mano: `inc/`, `sql/`, `vendor/`, `_expo/`, `assets/`, `huegotchi/`, `huesociety/`, `index.html`, `favicon.ico`, `metadata.json`, `maplibre-gl-*.mjs`, `.htaccess` y `uploads/.htaccess`.

- **Nunca** se pisan los `*.local.php`, `bd.php` ni lo que haya en `uploads/` e `inc/storage/`.
- El hosting guarda PHP compilado en disco: si un archivo parece no cambiar, hay que borrarlo y volver a crearlo.

## 4. Configuración del servidor
Estos archivos no viajan por git; se editan en Hostinger.

**`inc/config/mercadopago.local.php`** — los valores de `mercadopago.local.php.example`, con tus credenciales. Ninguna dirección puede quedar con `ngrok` ni `localhost`.

**`inc/config/google.local.php`** — tiene que tener los Client IDs. Sin ellos el botón de Google rechaza a todos.

**`inc/funciones/bd.php`** — comparalo con `bd.php.example` y dejalo igual, con tus datos.

## 5. Cron
En Hostinger → Cron Jobs, agregá uno cada 15 minutos con el mismo formato que los que ya tenés:

```
php inc/cli/pedidos_vencidos.php
```

## 6. Chequeo rápido
1. `https://redhuellitas.bitflow.com.ar/ESTADO_Y_PLAN_PROYECTO.md` tiene que dar **403**.
2. `/privacidad` y `/eliminar-cuenta` abren sin iniciar sesión.
3. Entrás con tu cuenta y seguís con la sesión abierta.
4. Publicás algo con foto, mandás un mensaje, bloqueás y desbloqueás a alguien.
5. En Configuración → Panel de moderación aparecen Vínculos familiares y Pagos por transferencia.
6. En HuePlay abren HueGotchi y HueSociety. En el dominio definitivo, Ajustes de HueSociety **no** tiene que mostrar "Activar modo prueba".

## 7. App de Android
La app instalada no se actualiza sola: hay que compilar otra. Ya quedó en `versionCode` 16.

```
cd app-movil
npx eas-cli build -p android --profile apk
```

Para Google Play es `--profile production`. En la ficha de la tienda cargá:
- Política de privacidad: `https://redhuellitas.bitflow.com.ar/privacidad`
- Eliminación de cuenta: `https://redhuellitas.bitflow.com.ar/eliminar-cuenta`

**Antes de publicar en las tiendas, revisá la suscripción HuePlus.** Google y Apple exigen en general su propio sistema de cobro para funciones digitales. Cobrarla con Mercado Pago dentro de la app puede ser motivo de rechazo. En la web no hay problema. Las ventas de productos físicos entre personas no están alcanzadas.

## Volver atrás
Volvé el código al commit anterior. La base puede quedar como está: el código viejo funciona con las tablas nuevas. La única diferencia es que todos tienen que iniciar sesión de nuevo, porque el código viejo no reconoce los tokens con hash.
