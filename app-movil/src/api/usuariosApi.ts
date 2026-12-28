import { apiGet, apiPost } from './client';
import { BusquedaResultado, PerfilPublico, UsuarioResumen } from '../types';

export const usuariosApi = {
  buscar: (q: string, limit = 20) =>
    apiGet<BusquedaResultado>('ajax/usuarios/buscar.php', { q, limit }, true),

  perfilPorUsername: (username: string) =>
    apiGet<PerfilPublico>('ajax/usuarios/perfil.php', { username }, true),

  perfilPorId: (userId: number) => apiGet<PerfilPublico>('ajax/usuarios/perfil.php', { userId }, true),

  bloquear: (userId: number) => apiPost<{ bloqueado: boolean }>('ajax/usuarios/bloquear.php', { userId }, true),

  desbloquear: (userId: number) =>
    apiPost<{ bloqueado: boolean }>('ajax/usuarios/desbloquear.php', { userId }, true),

  bloqueados: () => apiGet<{ usuarios: UsuarioResumen[] }>('ajax/usuarios/bloqueados_listar.php', undefined, true),
};
