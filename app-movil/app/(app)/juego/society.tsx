import { useLocalSearchParams } from 'expo-router';
import React from 'react';
import { HueSociety3D } from '../../../src/juego/huesociety/HueSociety3D';

/** HueSociety: la casa de tu mascota y las de la gente que seguís. */
export default function HueSocietyScreen() {
  const { mascotaId } = useLocalSearchParams<{ mascotaId?: string }>();

  return <HueSociety3D mascotaId={mascotaId ? Number(mascotaId) : undefined} />;
}
