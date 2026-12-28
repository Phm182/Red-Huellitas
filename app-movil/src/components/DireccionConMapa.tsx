import { Ionicons } from '@expo/vector-icons';
import React, { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { Alert, Modal, Pressable, StyleSheet, Text, View } from 'react-native';
import { elevation } from '../theme/elevation';
import { useTheme } from '../theme/ThemeProvider';
import { abrirMapaExterno, appsDeMapa, type AppMapa } from '../utils/abrirMapaExterno';
import { hapticLeve } from '../utils/haptics';

type Props = {
  /** Calle y número. Si falta se muestra sólo el barrio. */
  direccion?: string | null;
  /** Barrio o zona; el dato que siempre está. */
  zonaDescripcion?: string | null;
  lat: number;
  lng: number;
};

/**
 * Dirección de un lugar público, con un botón para abrirla en la app de mapas
 * que elija la persona (Google Maps, Waze…) y ver ahí a qué distancia le queda.
 *
 * Va en un componente y no repetido en cada pantalla porque son tres módulos
 * (veterinarias, refugios y campañas) que muestran exactamente lo mismo, y el
 * día que cambie el formato de la dirección conviene tocarlo una vez.
 *
 * **Sólo para lugares públicos.** Las publicaciones de personas no llevan
 * dirección — su punto en el mapa va difuminado a propósito (ver
 * rh_geo_difuminar en el backend), así que mostrar un botón de "ver en mapa"
 * ahí sugeriría una precisión que no existe.
 */
export function DireccionConMapa({ direccion, zonaDescripcion, lat, lng }: Props) {
  const { t } = useTranslation();
  const { colors } = useTheme();

  const [eligiendo, setEligiendo] = useState(false);

  const nombres: Record<AppMapa, string> = {
    google: 'Google Maps',
    waze: 'Waze',
    apple: 'Apple Maps',
    otra: t('mapa.otraApp'),
  };
  const iconos: Record<AppMapa, keyof typeof Ionicons.glyphMap> = {
    google: 'location-outline',
    waze: 'car-outline',
    apple: 'map-outline',
    otra: 'apps-outline',
  };

  const abrir = async (app: AppMapa) => {
    hapticLeve();
    setEligiendo(false);
    // Hay pantallas que le agregan la distancia a la zona ("Palermo · 3 km").
    const zona = zonaDescripcion?.split(' · ')[0];
    const ok = await abrirMapaExterno(app, { direccion, zona, lat, lng });
    if (!ok) Alert.alert(t('mapa.noSePudoAbrir'));
  };

  return (
    <View style={[styles.caja, { backgroundColor: colors.surface, borderColor: colors.border }]}>
      <Ionicons name="location" size={18} color={colors.primary} style={{ marginTop: 1 }} />

      <View style={{ flex: 1 }}>
        {direccion ? <Text style={[styles.direccion, { color: colors.text }]}>{direccion}</Text> : null}
        {zonaDescripcion ? (
          <Text style={[styles.zona, { color: colors.textMuted }]}>{zonaDescripcion}</Text>
        ) : null}
      </View>

      <Pressable
        onPress={() => {
          hapticLeve();
          setEligiendo(true);
        }}
        style={[styles.boton, { borderColor: colors.primary }]}
        accessibilityRole="button"
        accessibilityLabel={t('mapa.verEnMapa')}
      >
        <Ionicons name="map" size={15} color={colors.primary} />
        <Text style={{ color: colors.primary, fontWeight: '700', fontSize: 12 }}>
          {t('mapa.verEnMapa')}
        </Text>
      </Pressable>

      <Modal visible={eligiendo} transparent animationType="fade" onRequestClose={() => setEligiendo(false)}>
        <View style={styles.fondo}>
          <Pressable
            style={StyleSheet.absoluteFill}
            onPress={() => setEligiendo(false)}
            accessibilityRole="button"
            accessibilityLabel={t('common.close')}
          />
          <View style={[styles.dialogo, elevation.md, { backgroundColor: colors.surface, borderColor: colors.border }]}>
            <Text style={[styles.titulo, { color: colors.text }]}>{t('mapa.abrirCon')}</Text>
            {appsDeMapa().map((app) => (
              <Pressable
                key={app}
                onPress={() => void abrir(app)}
                accessibilityRole="button"
                style={[styles.opcion, { borderColor: colors.border }]}
              >
                <Ionicons name={iconos[app]} size={20} color={colors.primary} />
                <Text style={[styles.opcionTexto, { color: colors.text }]}>{nombres[app]}</Text>
                <Ionicons name="open-outline" size={16} color={colors.textMuted} />
              </Pressable>
            ))}
          </View>
        </View>
      </Modal>
    </View>
  );
}

const styles = StyleSheet.create({
  caja: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: 10,
    borderWidth: StyleSheet.hairlineWidth,
    borderRadius: 12,
    padding: 12,
    marginBottom: 12,
  },
  direccion: { fontSize: 15, fontWeight: '600' },
  zona: { fontSize: 13, marginTop: 1 },
  boton: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 5,
    borderWidth: 1,
    borderRadius: 16,
    paddingHorizontal: 10,
    paddingVertical: 6,
  },
  fondo: { flex: 1, alignItems: 'center', justifyContent: 'center', padding: 24, backgroundColor: 'rgba(0,0,0,.55)' },
  dialogo: { width: '100%', maxWidth: 340, borderWidth: 1, borderRadius: 16, padding: 16, gap: 10 },
  titulo: { fontSize: 17, fontWeight: '700', marginBottom: 2 },
  opcion: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    minHeight: 48,
    borderWidth: 1,
    borderRadius: 12,
    paddingHorizontal: 14,
  },
  opcionTexto: { flex: 1, fontSize: 15, fontWeight: '600' },
});
