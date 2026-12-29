// Arma la carpeta huegotchi/ del sitio: une y achica el código del juego y le pone
// una versión a cada archivo, para que el teléfono los guarde y solo baje los que cambian.
//
//   node app-movil/huegotchi3d/armar.mjs [carpeta con animales/, lugares/, minis/ y sonidos/ nuevos]
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { cpSync, existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const aca = dirname(fileURLToPath(import.meta.url));
const sitio = join(aca, '..', '..', 'huegotchi');
const DATOS = ['animales', 'lugares', 'minis', 'sonidos'];
const firma = (f) => createHash('md5').update(readFileSync(f)).digest('hex').slice(0, 8);

if (process.argv[2]) {
  for (const d of DATOS) {
    if (!existsSync(join(process.argv[2], d))) continue;
    rmSync(join(sitio, d), { recursive: true, force: true });
    cpSync(join(process.argv[2], d), join(sitio, d), { recursive: true });
  }
}

const versiones = {};
for (const d of DATOS) for (const f of readdirSync(join(sitio, d)).sort()) versiones[`${d}/${f}`] = firma(join(sitio, d, f));

// La copia temporal va acá adentro para que encuentre three en app-movil/node_modules.
const tmp = join(aca, '.tmp');
rmSync(tmp, { recursive: true, force: true });
cpSync(join(aca, 'juego'), tmp, { recursive: true });
const v = join(tmp, 'versiones.js');
writeFileSync(v, readFileSync(v, 'utf8').replace('const VER={};', `const VER=${JSON.stringify(versiones)};`));

rmSync(join(sitio, 'js'), { recursive: true, force: true });
mkdirSync(join(sitio, 'js'), { recursive: true });
execFileSync(
  'npx',
  ['--yes', 'esbuild@0.25', join(tmp, 'arranque.js'), join(tmp, 'estilos.css'), '--bundle', '--splitting', '--format=esm', '--minify',
    '--target=es2022', `--outdir=${join(sitio, 'js')}`, '--entry-names=[name]-[hash]', '--chunk-names=[name]-[hash]', '--legal-comments=none', '--charset=utf8'],
  { stdio: 'inherit', shell: process.platform === 'win32' }
);

const js = readdirSync(join(sitio, 'js'));
const uno = (n) => `js/${js.find((f) => f.startsWith(`${n}-`))}`;
let html = readFileSync(join(aca, 'juego', 'index.html'), 'utf8')
  .replace(/<title>.*?<\/title>/, '<title>HueGotchi</title>')
  .replace(/<meta name="claude:search"[^>]*>\n?/, '')
  .replace('<claude-share></claude-share>', '')
  .replace(/<script type="importmap">.*?<\/script>\n?/s, '')
  .replace('href="estilos.css"', `href="${uno('estilos')}"`)
  .replace(
    /<script type="module" src="juego.js"><\/script>/,
    `<link rel="modulepreload" href="${uno('juego')}">\n<script type="module" src="${uno('arranque')}" onerror="var m={huegotchi:1,que:'falla'},r=window.ReactNativeWebView;r?r.postMessage(JSON.stringify(m)):parent.postMessage(m,'*')"></script>`
  );
writeFileSync(join(sitio, 'index.html'), html);
rmSync(tmp, { recursive: true, force: true });
console.log('huegotchi/', js.length, 'archivos de código,', Object.keys(versiones).length, 'de datos');
