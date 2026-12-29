import type { Ionicons } from '@expo/vector-icons';
import { HUBS } from './hubs';

/** Altura del header de app (sin safe area). */
export const APP_HEADER_HEIGHT = 64;

/** Altura del menú inferior (sin safe area). */
export const APP_TAB_BAR_HEIGHT = 64;

export type TabIconName = keyof typeof Ionicons.glyphMap;

export type Chrome = {
  header: boolean;
  tabBar: boolean;
  /** Los 3 flotantes (chat, animales, notificaciones). */
  dock: boolean;
  /**
   * ¿La pantalla tiene una barra de escribir pegada abajo?
   *
   * El dock se apoya en el borde inferior, así que en el chat le quedaba
   * justo encima del campo de texto y tapaba el botón de enviar. Con esto sube
   * lo suficiente para despejarlo.
   */
  composer: boolean;
};

/** Alto aproximado de una barra de escribir, para correr el dock por encima. */
export const APP_COMPOSER_HEIGHT = 62;

/** Rutas inmersivas: la Huellita, HueGotchi y HueSociety a pantalla completa se comen todo el chrome. */
function esInmersiva(pathname: string): boolean {
  if (pathname.includes('/historias/nueva') || pathname.includes('/historias/ver')) return true;
  // Los juegos 3D ocupan toda la pantalla y traen sus propios botones.
  if (/\/juego\/[^/]+\/?$/.test(pathname)) return true;
  // Ruta vieja historias/[userId] (sin /ver/)
  return (
    /\/historias\/[^/]+$/.test(pathname.replace(/\/$/, '')) && !pathname.includes('/historias/nueva')
  );
}

/**
 * Qué chrome corresponde a cada ruta.
 *
 * El dock se apaga en más lugares que el header: cuando estás mirando una
 * foto, un video o una Huellita, tres burbujas flotantes encima del contenido
 * molestan aunque la barra de abajo tenga sentido.
 */
/** Pantallas de juego (no las de elegir rival, salas o torneos). */
const JUEGO_EN_CURSO =
  /\/hueplay\/(ajedrez|burako|damas|huecolumns|hueconecta|huedoku|huematch|huememo|huepacman|huepool|huescrabble|huesoccer|huetetris|huetrivia|huezip|ludo|ludoroyal|reversi|rummy|tateti)\/?$/;

export function chromeForPath(pathname: string): Chrome {
  if (esInmersiva(pathname)) {
    return { header: false, tabBar: false, dock: false, composer: false };
  }

  // El mapa se dibuja a pantalla completa y trae sus propios controles arriba
  // (volver, filtros, radio), así que el header duplicaría la fila. La barra de
  // abajo sí queda: es desde donde se entra y salta a otro hub sin volver.
  if (pathname.includes('/mapa')) {
    return { header: false, tabBar: true, dock: false, composer: false };
  }

  // Pantallas con campo de texto pegado abajo. El dock tiene que subir por
  // encima o queda tapando el botón de enviar.
  const conComposer = pathname.includes('/chat/') || pathname.includes('/match/matches/');

  // En una partida, los flotantes tapaban fichas y botones, y el planeta de la
  // barra se comía la parte de abajo del tablero. Se sale con el volver de arriba.
  if (JUEGO_EN_CURSO.test(pathname)) {
    return { header: true, tabBar: false, dock: false, composer: false };
  }

  const sinDock =
    pathname.includes('/publicaciones/nueva') ||
    pathname.includes('/nueva_video') ||
    pathname.includes('/publicaciones/') ||
    pathname.includes('/mascota/') ||
    pathname.includes('/historia-vistas') ||
    // Formularios y pantallas con acciones abajo: las burbujas quedaban encima
    // de "Guardar", "Pagar" o "Aprobar".
    /\/(nueva|nuevo|editar|postular|suscripcion)$/.test(pathname) ||
    /\/(ajustes|admin|carrito|pedidos)(\/|$)/.test(pathname);

  return { header: true, tabBar: true, dock: !sinDock, composer: conComposer };
}

/** ¿Estamos en la raíz de un hub? (sin flecha de volver en el header) */
export function isAppTabRoot(pathname: string): boolean {
  const p = pathname.replace(/\/$/, '') || '/';
  return HUBS.some((hub) => {
    const ruta = hub.route.replace('/(app)', '');
    if (ruta === '/(tabs)') return hub.match(p);
    return p === ruta || p.endsWith(ruta);
  });
}

/** Ícono del hub actual, para el header. Null si la ruta no pertenece a ningún hub. */
export function tabIconForPath(pathname: string): TabIconName | null {
  const hub = HUBS.find((h) => h.match(pathname));
  return hub ? hub.iconActive : null;
}
