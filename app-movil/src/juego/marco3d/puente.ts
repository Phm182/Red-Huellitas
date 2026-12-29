import { router } from 'expo-router';
import i18n from '../../i18n/i18n';

/**
 * Lo que tienen en común los juegos 3D que viven en una carpeta del sitio
 * (HueGotchi, HueSociety) con la pantalla de la app que los contiene.
 *
 * El juego corre en un WebView o en un iframe y no conoce ni la sesión ni la
 * dirección del servidor: manda un pedido marcado con el nombre de su carpeta,
 * la app lo resuelve con su propio cliente y le devuelve la respuesta.
 */
export type Juego3D = 'huegotchi' | 'huesociety';

export type PedidoMarco = { id?: number; que: string; [dato: string]: unknown };

export type MarcoProps = {
  juego: Juego3D;
  titulo: string;
  /** Para entrar directo a una mascota. */
  mascotaId?: number;
  /** Resuelve los pedidos propios de cada juego. Lo que devuelve vuelve al juego. */
  atender: (m: PedidoMarco) => Promise<unknown>;
};

export type ContextoMarco = {
  mascotaId?: number;
  /** Alto de la barra de estado y de la de gestos: el juego ocupa toda la pantalla. */
  arriba: number;
  abajo: number;
  volver: () => void;
  /** El juego no pudo arrancar (sin red a mitad de la carga, archivo que falta). */
  falla: () => void;
  /** El cielo del juego está oscuro: la hora y la batería van en claro. */
  barra?: (claro: boolean) => void;
};

/** Pantallas de la app que un juego puede abrir. */
const RUTAS = /^\/\(app\)\/(mascotas\/nueva|ajustes\/verificacion-estado|buscar)$/;

export function esPedido(juego: Juego3D, m: unknown): m is PedidoMarco {
  return typeof m === 'object' && m !== null && (m as Record<string, unknown>)[juego] === 1 && typeof (m as { que?: unknown }).que === 'string';
}

/** Resuelve un pedido. Devuelve el mensaje de respuesta, o null si no lleva. */
export async function resolver(props: MarcoProps, m: PedidoMarco, ctx: ContextoMarco) {
  if (m.que === 'volver') return ctx.volver(), null;
  if (m.que === 'falla') return ctx.falla(), null;
  if (m.que === 'barra') return ctx.barra?.(m.claro === true), null;
  if (m.que === 'abrir') {
    if (typeof m.ruta === 'string' && RUTAS.test(m.ruta)) router.push(m.ruta as never);
    return null;
  }
  const r =
    m.que === 'hola'
      ? { idioma: i18n.language, mascotaId: ctx.mascotaId ?? null, arriba: ctx.arriba, abajo: ctx.abajo }
      : await props.atender(m);
  return m.id ? { [props.juego]: 1, id: m.id, r } : null;
}
