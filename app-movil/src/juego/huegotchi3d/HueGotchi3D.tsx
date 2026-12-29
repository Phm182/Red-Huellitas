import React, { useCallback } from 'react';
import { Marco3D } from '../marco3d/Marco3D';
import type { PedidoMarco } from '../marco3d/puente';
import { type AlListar, atenderHueGotchi } from './puente';

/**
 * HueGotchi en 3D a pantalla completa. Sin `mascotaId` arranca por la lista de
 * mascotas propias; con él entra directo a esa.
 */
export function HueGotchi3D({ mascotaId, onLista }: { mascotaId?: number; onLista?: AlListar }) {
  const atender = useCallback((m: PedidoMarco) => atenderHueGotchi(m, onLista), [onLista]);

  return <Marco3D juego="huegotchi" titulo="HueGotchi" mascotaId={mascotaId} atender={atender} />;
}
