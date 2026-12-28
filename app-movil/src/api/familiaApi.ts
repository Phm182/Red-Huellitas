import { apiGet, apiPost } from './client';
import { ChatAutorizacion, TutelaListado } from '../types';

/** Vínculo entre un menor de 13 y su adulto responsable, y los chats que autoriza. */
export const familiaApi = {
  listar: () => apiGet<TutelaListado>('ajax/tutela/listar.php', undefined, true),

  solicitar: (usuario: string, rol: 'menor' | 'tutor') =>
    apiPost<{ tutelaId: number }>('ajax/tutela/solicitar.php', { usuario, rol }, true),

  resolver: (tutelaId: number, accion: 'aceptar' | 'rechazar') =>
    apiPost<{ tutelaId: number }>('ajax/tutela/resolver.php', { tutelaId, accion }, true),

  revocar: (tutelaId: number) => apiPost<{ tutelaId: number }>('ajax/tutela/revocar.php', { tutelaId }, true),

  chats: () =>
    apiGet<{ items: ChatAutorizacion[] }>('ajax/chat/autorizacion_listar.php', { estado: 'todas' }, true),

  resolverChat: (conversacionId: number, accion: 'autorizar' | 'bloquear') =>
    apiPost<{ conversacionId: number }>('ajax/chat/autorizacion_resolver.php', { conversacionId, accion }, true),
};
