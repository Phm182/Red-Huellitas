import React from 'react';
import { apiGet, apiPost } from '../../api/client';
import { Marco3D } from '../marco3d/Marco3D';
import type { PedidoMarco } from '../marco3d/puente';
import { compartirFoto } from './compartirFoto';

/**
 * Lo que HueSociety le pide a la app. Los endpoints los elige el juego, siempre
 * dentro de ajax/society: así una versión nueva del juego puede usar uno nuevo
 * sin tener que instalar otra app.
 */
async function atender(m: PedidoMarco): Promise<unknown> {
  if (m.que === 'api') {
    if (typeof m.ruta !== 'string' || !/^[a-z_]+\.php$/.test(m.ruta)) return null;
    const datos = (m.datos ?? {}) as Record<string, unknown>;
    return m.metodo === 'POST'
      ? apiPost(`ajax/society/${m.ruta}`, datos, true)
      : apiGet(`ajax/society/${m.ruta}`, datos, true);
  }
  if (m.que === 'compartir') return compartirFoto(String(m.foto ?? ''), String(m.nombre ?? ''));
  return null;
}

/** HueSociety a pantalla completa. Sin `mascotaId` empieza eligiendo quién juega. */
export function HueSociety3D({ mascotaId }: { mascotaId?: number }) {
  return <Marco3D juego="huesociety" titulo="HueSociety" mascotaId={mascotaId} atender={atender} />;
}
