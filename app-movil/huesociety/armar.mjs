// Arma la carpeta huesociety/ del sitio: une y achica el código del juego y le pone
// una versión a cada archivo, para que el teléfono los guarde y solo baje los que cambian.
// Los animales, sus retratos y los sonidos son los de huegotchi/: no se repiten.
//
//   node app-movil/huesociety/armar.mjs [carpeta con muebles/, fotos/ y musica/ nuevos]
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { cpSync, existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const aca = dirname(fileURLToPath(import.meta.url));
const raiz = join(aca, '..', '..');
const sitio = join(raiz, 'huesociety');
const PROPIOS = ['fotos', 'muebles', 'musica'];
// carpeta que nombra el código → dónde está de verdad
const PRESTADOS = { animales: 'huegotchi/animales', minis_animales: 'huegotchi/minis', sonidos: 'huegotchi/sonidos' };
const firma = (f) => createHash('md5').update(readFileSync(f)).digest('hex').slice(0, 8);

if (process.argv[2]) {
  for (const d of PROPIOS) {
    if (!existsSync(join(process.argv[2], d))) continue;
    rmSync(join(sitio, d), { recursive: true, force: true });
    cpSync(join(process.argv[2], d), join(sitio, d), { recursive: true });
  }
}

const versiones = {};
const anotar = (nombre, carpeta) => {
  for (const f of readdirSync(carpeta).sort()) versiones[`${nombre}/${f}`] = firma(join(carpeta, f));
};
for (const d of PROPIOS) anotar(d, join(sitio, d));
for (const [d, c] of Object.entries(PRESTADOS)) anotar(d, join(raiz, c));
const carpetas = Object.fromEntries(Object.entries(PRESTADOS).map(([d, c]) => [d, `../${c}`]));

// La copia temporal va acá adentro para que encuentre three en app-movil/node_modules.
const tmp = join(aca, '.tmp');
rmSync(tmp, { recursive: true, force: true });
cpSync(join(aca, 'juego'), tmp, { recursive: true });
const v = join(tmp, 'versiones.js');
writeFileSync(
  v,
  readFileSync(v, 'utf8').replace('const VER={}, RAIZ={};', `const VER=${JSON.stringify(versiones)}, RAIZ=${JSON.stringify(carpetas)};`)
);

rmSync(join(sitio, 'js'), { recursive: true, force: true });
mkdirSync(join(sitio, 'js'), { recursive: true });
execFileSync(
  'npx',
  ['--yes', 'esbuild@0.25', join(tmp, 'arranque.js'), join(tmp, 'estilos.css'), '--bundle', '--splitting', '--format=esm', '--minify',
    '--target=es2022', `--outdir=${join(sitio, 'js')}`, '--entry-names=[name]-[hash]', '--chunk-names=[name]-[hash]', '--asset-names=[name]-[hash]',
    '--loader:.woff2=file', '--legal-comments=none', '--charset=utf8'],
  { stdio: 'inherit', shell: process.platform === 'win32' }
);

const js = readdirSync(join(sitio, 'js'));
// todo lo que juego.js va a pedir, para que se baje junto y no en cadena
const pide = (f, ya = new Set([f])) => {
  for (const [, otro] of readFileSync(join(sitio, 'js', f), 'utf8').matchAll(/(?:from|import)"\.\/([^"]+\.js)"/g)) {
    if (!ya.has(otro)) pide(otro, ya.add(otro));
  }
  return [...ya];
};
const uno = (n) => `js/${js.find((f) => f.startsWith(`${n}-`))}`;
const html = readFileSync(join(aca, 'juego', 'index.html'), 'utf8')
  .replace(/<meta name="claude:search"[^>]*>\n?/, '')
  .replace('<claude-share></claude-share>', '')
  .replace(/<script type="importmap">.*?<\/script>\n?/s, '')
  .replace('href="estilos.css"', `href="${uno('estilos')}"`)
  .replace(
    /<script type="module" src="juego.js"><\/script>/,
    `${pide(uno('juego').slice(3)).map((f) => `<link rel="modulepreload" href="js/${f}">`).join('\n')}\n<script type="module" src="${uno('arranque')}" onerror="var m={huesociety:1,que:'falla'},r=window.ReactNativeWebView;r?r.postMessage(JSON.stringify(m)):parent.postMessage(m,'*')"></script>`
  );
writeFileSync(join(sitio, 'index.html'), html);
rmSync(tmp, { recursive: true, force: true });
console.log('huesociety/', js.length, 'archivos de código,', Object.keys(versiones).length, 'de datos');
