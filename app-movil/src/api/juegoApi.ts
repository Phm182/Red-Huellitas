import { apiGet, apiPost } from './client';
import type { HuePlayProgreso } from '../types/hueplay';
import { JuegoAccion, JuegoAvatarEstado, MascotaJuego, MascotaJuegoResumen, MascotaVisita } from '../types';

export const juegoApi = {
  misMascotas: () =>
    apiGet<{ mascotas: MascotaJuegoResumen[] }>('ajax/juego/mis_mascotas.php', undefined, true),

  /** Mascotas de la gente que seguís: pueden venir de visita. */
  amigos: () => apiGet<{ mascotas: MascotaVisita[] }>('ajax/juego/amigos.php', undefined, true),

  /** Dos mascotas hicieron algo juntas: suma amistad. Con tipo 'llegar' sólo consulta. */
  juntos: (mascotaId: number, otraId: number, tipo: string) =>
    apiPost<{ puntos: number }>('ajax/juego/juntos.php', { mascotaId, otraId, tipo }, true),

  estado: (mascotaId: number) =>
    apiGet<{ juego: MascotaJuego; progresoJuego: HuePlayProgreso }>('ajax/juego/estado.php', { mascotaId }, true),

  /** Devuelve 429 con `esperarSegundos` si la acción todavía está en cooldown. */
  accion: (mascotaId: number, tipo: JuegoAccion) =>
    apiPost<{
      juego: MascotaJuego;
      subioNivel: boolean;
      /** Nivel de la CUENTA: la XP de cuidar también suma a HuePlay. */
      progresoCuenta: HuePlayProgreso;
      /** Nivel dentro de HueGotchi. */
      progresoJuego: HuePlayProgreso;
    }>(
      'ajax/juego/accion.php',
      { mascotaId, tipo },
      true
    ),

  /** Cómo se ve la mascota en el juego 3D (JSON con raza, color, edad y collar) y en qué lugar está. */
  apariencia: (mascotaId: number, cambios: { apariencia?: string; lugar?: string }) =>
    apiPost<{ juego: MascotaJuego }>(
      'ajax/juego/apariencia.php',
      {
        mascotaId,
        ...(cambios.apariencia ? { apariencia: cambios.apariencia } : {}),
        ...(cambios.lugar ? { lugar: cambios.lugar } : {}),
      },
      true
    ),

  avatarEstado: (mascotaId: number) =>
    apiGet<{ avatar: JuegoAvatarEstado }>('ajax/juego/avatar_estado.php', { mascotaId }, true),

  /** Tarda 10-20s: el llamador tiene que mostrar un estado de espera claro. */
  avatarGenerar: (mascotaId: number) =>
    apiPost<{ juego: MascotaJuego }>('ajax/juego/avatar_generar.php', { mascotaId }, true),

  avatarQuitar: (mascotaId: number) =>
    apiPost<{ juego: MascotaJuego }>('ajax/juego/avatar_quitar.php', { mascotaId }, true),
};
