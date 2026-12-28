import { apiGet, apiPost } from './client';
import { SuscripcionEstado, SuscripcionPlan } from '../types';

export const suscripcionApi = {
  estado: () => apiGet<{ suscripcion: SuscripcionEstado }>('ajax/suscripcion/estado.php', undefined, true),

  planes: () => apiGet<{ planes: SuscripcionPlan[] }>('ajax/suscripcion/planes.php', undefined, true),

  solicitarManual: (planId?: number) =>
    apiPost<{ solicitudId: number; whatsappUrl: string | null }>(
      'ajax/suscripcion/manual_solicitar.php',
      { ...(planId ? { planId } : {}) },
      true
    ),

  crearPreapprovalMp: (planId?: number, payerEmail?: string) =>
    apiPost<{ initPoint: string | null; mpEstado: string | null }>(
      'ajax/suscripcion/mp_preapproval_crear.php',
      { ...(planId ? { planId } : {}), ...(payerEmail ? { payerEmail } : {}) },
      true
    ),

  /** Corta el débito automático; el plan sigue hasta la fecha ya paga. */
  cancelarMp: () => apiPost<{ suscripcion: SuscripcionEstado }>('ajax/suscripcion/mp_cancelar.php', {}, true),

  resyncMp: () => apiPost<{ suscripcion: SuscripcionEstado }>('ajax/suscripcion/mp_resync.php', {}, true),
};
