import { Ionicons } from '@expo/vector-icons';
import { router, useFocusEffect } from 'expo-router';
import React, { useCallback, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { Pressable, StyleSheet, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { EmptyState } from '../../../src/components/ui/EmptyState';
import { HueGotchi3D } from '../../../src/juego/huegotchi3d/HueGotchi3D';
import { useTheme } from '../../../src/theme/ThemeProvider';
import type { ApiResponse, MascotaJuegoResumen } from '../../../src/types';

type SinJuego = 'sin-mascotas' | { error: string; verificar: boolean };

/** Entrada a HueGotchi: el juego muestra las mascotas propias y se elige una. */
export default function HueGotchiMascotasScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();
  const [sinJuego, setSinJuego] = useState<SinJuego | null>(null);

  // Al volver de cargar una mascota o de verificar la cuenta se prueba de nuevo.
  useFocusEffect(useCallback(() => setSinJuego(null), []));

  const onLista = useCallback((res: ApiResponse<{ mascotas: MascotaJuegoResumen[] }>) => {
    if (!res.success || !res.data) setSinJuego({ error: res.message, verificar: res.status === 403 });
    else if (!res.data.mascotas.length) setSinJuego('sin-mascotas');
  }, []);

  if (!sinJuego) return <HueGotchi3D onLista={onLista} />;

  // Esta pantalla no lleva la barra de la app: el volver va acá.
  return (
    <View style={[styles.pantalla, { backgroundColor: colors.background, paddingTop: insets.top }]}>
      <Pressable accessibilityRole="button" accessibilityLabel={t('common.back')} onPress={() => router.back()} style={styles.volver}>
        <Ionicons name="chevron-back" size={26} color={colors.text} />
      </Pressable>
      {sinJuego === 'sin-mascotas' ? (
        <EmptyState
          icon="game-controller-outline"
          titulo={t('juego.sinMascotas')}
          accionLabel={t('mascotas.addPet')}
          onAccion={() => router.push('/(app)/mascotas/nueva')}
        />
      ) : sinJuego.verificar ? (
        <EmptyState
          icon="shield-checkmark-outline"
          titulo={sinJuego.error}
          accionLabel={t('feed.goToVerification')}
          onAccion={() => router.push('/(app)/ajustes/verificacion-estado')}
        />
      ) : (
        <EmptyState
          icon="cloud-offline-outline"
          titulo={sinJuego.error}
          accionLabel={t('common.retry')}
          onAccion={() => setSinJuego(null)}
        />
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  pantalla: { flex: 1 },
  volver: { width: 48, height: 48, alignItems: 'center', justifyContent: 'center', marginLeft: 6 },
});
