import { juegoApi } from '../../api/juegoApi';
import i18n from '../../i18n/i18n';
import type { ApiResponse, JuegoAccion, MascotaJuegoResumen } from '../../types';
import type { HuePlayProgreso } from '../../types/hueplay';
import type { PedidoMarco } from '../marco3d/puente';

export type AlListar = (res: ApiResponse<{ mascotas: MascotaJuegoResumen[] }>) => void;

/** Barra de HueGotchi dentro de HuePlay, ya con el texto en el idioma de la app. */
function barraHuePlay(p?: HuePlayProgreso | null) {
  if (!p) return null;
  const tramo = Math.max(1, p.nivelHasta - p.nivelDesde);
  return {
    nombre: i18n.t('hueplay.nivelEnJuego', { juego: 'HuePlay', n: p.nivel }),
    avance: Math.min(100, Math.max(0, ((p.puntos - p.nivelDesde) / tramo) * 100)),
    detalle: `${p.puntos - p.nivelDesde} / ${tramo}`,
  };
}

/** Le agrega la barra de HuePlay a las respuestas que traen ese progreso. */
function conHuePlay<T extends { progresoJuego?: HuePlayProgreso }>(r: ApiResponse<T>) {
  return r.data ? { ...r, data: { ...r.data, hueplay: barraHuePlay(r.data.progresoJuego) } } : r;
}

const texto = (v: unknown) => (typeof v === 'string' && v ? v : undefined);

/**
 * Lo que HueGotchi le pide a la app. `alListar` se entera de la lista de
 * mascotas (o de que no se puede ver).
 */
export async function atenderHueGotchi(m: PedidoMarco, alListar?: AlListar): Promise<unknown> {
  const mascotaId = Number(m.mascotaId);
  // Un cuidado (con 'accion') o lo que hacen de a dos (con 'juntos').
  const tipo = texto(m.tipo);
  if (m.que === 'lista') {
    const lista = await juegoApi.misMascotas();
    alListar?.(lista);
    return lista;
  }
  if (m.que === 'amigos') return juegoApi.amigos();
  if (m.que === 'estado') return conHuePlay(await juegoApi.estado(mascotaId));
  if (m.que === 'accion' && tipo) return conHuePlay(await juegoApi.accion(mascotaId, tipo as JuegoAccion));
  if (m.que === 'juntos' && tipo) return juegoApi.juntos(mascotaId, Number(m.otraId), tipo);
  if (m.que === 'guardar') return juegoApi.apariencia(mascotaId, { apariencia: texto(m.apariencia), lugar: texto(m.lugar) });
  return null;
}
