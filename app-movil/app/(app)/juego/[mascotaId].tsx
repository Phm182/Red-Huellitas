import { useLocalSearchParams } from 'expo-router';
import React from 'react';
import { HueGotchi3D } from '../../../src/juego/huegotchi3d/HueGotchi3D';

/** HueGotchi de una mascota puntual (notificaciones, perfil de la mascota). */
export default function JuegoScreen() {
  const { mascotaId } = useLocalSearchParams<{ mascotaId: string }>();

  return <HueGotchi3D mascotaId={Number(mascotaId)} />;
}
