/**
 * Estilo base del mapa libre (Carto) con los edificios en 3D ya incluidos.
 *
 * Los nombres de la fuente y de la capa de edificios se BUSCAN en el estilo y
 * no se escriben a mano: en 2026 Carto pasó de `carto`/`building` a
 * `protomaps`/`buildings` y el 3D desapareció sin ningún error, incluso en las
 * apps ya instaladas.
 */
const URL_CLARO = 'https://basemaps.cartocdn.com/gl/positron-gl-style/style.json';
const URL_OSCURO = 'https://basemaps.cartocdn.com/gl/dark-matter-gl-style/style.json';
const ESPERA_MS = 5000;

/** Los edificios se ven desde este zoom; el mapa abre más cerca, así el 3D aparece de entrada. */
export const EDIFICIOS_DESDE_ZOOM = 13;

export function urlEstiloMapa(oscuro: boolean): string {
  return oscuro ? URL_OSCURO : URL_CLARO;
}

/** La capa 3D para este estilo, y delante de qué capa va (debajo de los textos). */
export function capaEdificios(estilo: any, oscuro: boolean): { capa: any; antesDe?: string } | null {
  const capas: any[] = estilo?.layers ?? [];
  const plana = capas.find((c) => /^buildings?$/.test(c?.['source-layer'] ?? ''));
  if (!plana) return null;
  const etiqueta = capas.find((c, i) => i > capas.indexOf(plana) && c.type === 'symbol');
  return {
    antesDe: etiqueta?.id,
    capa: {
      id: 'rh-edificios',
      type: 'fill-extrusion',
      source: plana.source,
      'source-layer': plana['source-layer'],
      minzoom: EDIFICIOS_DESDE_ZOOM,
      paint: {
        'fill-extrusion-color': oscuro ? '#1b2540' : '#c9d4e8',
        // Las casas sin altura cargada se dibujan de 6 m para que no queden planas.
        'fill-extrusion-height': ['coalesce', ['get', 'render_height'], ['get', 'height'], 6],
        'fill-extrusion-base': ['coalesce', ['get', 'render_min_height'], ['get', 'min_height'], 0],
        'fill-extrusion-opacity': 0.6,
      },
    },
  };
}

export function conEdificios(estilo: any, oscuro: boolean): any {
  const r = capaEdificios(estilo, oscuro);
  if (!r) return estilo;
  const capas = [...estilo.layers];
  const i = r.antesDe ? capas.findIndex((c) => c.id === r.antesDe) : capas.length;
  capas.splice(i, 0, r.capa);
  return { ...estilo, layers: capas };
}

const cache = new Map<boolean, any>();

export function estiloMapaEnCache(oscuro: boolean): any | null {
  return cache.get(oscuro) ?? null;
}

/** Nunca falla: sin red o si tarda, devuelve la URL y el mapa abre sin relieve. */
export async function cargarEstiloMapa(oscuro: boolean): Promise<any> {
  const guardado = cache.get(oscuro);
  if (guardado) return guardado;
  const url = urlEstiloMapa(oscuro);
  const corte = new AbortController();
  const reloj = setTimeout(() => corte.abort(), ESPERA_MS);
  try {
    const res = await fetch(url, { signal: corte.signal });
    const estilo = await res.json();
    if (!Array.isArray(estilo?.layers)) return url;
    const listo = conEdificios(estilo, oscuro);
    cache.set(oscuro, listo);
    return listo;
  } catch {
    return url;
  } finally {
    clearTimeout(reloj);
  }
}
