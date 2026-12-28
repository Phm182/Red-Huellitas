import { useFocusEffect } from 'expo-router';
import React, { useCallback, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { adminApi } from '../../../src/api/adminApi';
import { AppButton } from '../../../src/components/AppButton';
import { EmptyState } from '../../../src/components/ui/EmptyState';
import { SkeletonList } from '../../../src/components/ui/Skeleton';
import { centeredContent } from '../../../src/theme/layout';
import { useTheme } from '../../../src/theme/ThemeProvider';
import { AdminTutela } from '../../../src/types';
import { confirmar } from '../../../src/utils/confirmModal';

export default function AdminTutelasScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const [items, setItems] = useState<AdminTutela[]>([]);
  const [loading, setLoading] = useState(true);
  const [busyId, setBusyId] = useState<number | null>(null);
  const [mensaje, setMensaje] = useState<{ texto: string; error: boolean } | null>(null);

  useFocusEffect(
    useCallback(() => {
      adminApi.tutelasListar().then((res) => {
        if (res.success && res.data) setItems(res.data.items);
        else setMensaje({ texto: res.message, error: true });
        setLoading(false);
      });
    }, [])
  );

  const resolver = async (id: number, accion: 'aprobar' | 'rechazar', textoConfirmar: string) => {
    const seguro = await confirmar({
      titulo: textoConfirmar,
      mensaje: t('admin.tutelasConfirmar'),
      textoConfirmar,
      textoCancelar: t('common.cancel'),
      destructivo: accion === 'rechazar',
    });
    if (!seguro) return;
    setBusyId(id);
    const res = await adminApi.tutelaResolver(id, accion);
    setBusyId(null);
    setMensaje({ texto: res.message, error: !res.success });
    if (res.success) setItems((prev) => prev.filter((x) => x.tutelaId !== id));
  };

  if (loading) return <SkeletonList cantidad={3} />;

  return (
    <ScrollView contentContainerStyle={[styles.contenedor, centeredContent, { backgroundColor: colors.background }]}>
      {mensaje ? (
        <Text style={{ color: mensaje.error ? colors.danger : colors.success, marginBottom: 12 }}>{mensaje.texto}</Text>
      ) : null}
      {items.length === 0 ? (
        <EmptyState icon="checkmark-done-outline" titulo={t('admin.sinPendientes')} fillScreen={false} />
      ) : (
        items.map((item) => (
          <View
            key={item.tutelaId}
            style={[styles.tarjeta, { borderColor: colors.border, backgroundColor: colors.surface }]}
          >
            {(
              [
                [t('familia.adulto'), item.tutor],
                [t('familia.menor'), item.menor],
              ] as const
            ).map(([rol, p]) => (
              <View key={rol} style={{ marginBottom: 10 }}>
                <Text style={{ color: colors.textMuted, fontSize: 12 }}>{rol}</Text>
                <Text style={{ color: colors.text, fontWeight: '700' }}>
                  {p.nombre}
                  {p.usuario ? ` (@${p.usuario})` : ''}
                </Text>
                <Text style={[styles.dato, { color: colors.textMuted }]}>
                  {p.email} · {p.edad === null ? '—' : t('admin.tutelasEdad', { edad: p.edad })}
                </Text>
                <Text style={[styles.dato, { color: colors.textMuted }]}>
                  {t('admin.tutelasAlta', { fecha: p.altaEn.slice(0, 10) })}
                </Text>
              </View>
            ))}
            <Text style={{ color: item.tutor.verificado ? colors.success : colors.danger }}>
              {item.tutor.verificado ? t('admin.tutelasVerificado') : t('admin.tutelasSinVerificar')}
              {item.tutor.nombreDni ? ` · DNI: ${item.tutor.nombreDni}` : ''}
            </Text>
            <View style={styles.acciones}>
              <AppButton
                label={t('admin.tutelasAprobar')}
                loading={busyId === item.tutelaId}
                onPress={() => void resolver(item.tutelaId, 'aprobar', t('admin.tutelasAprobar'))}
                style={{ flex: 1 }}
              />
              <AppButton
                label={t('familia.rechazar')}
                variant="secondary"
                disabled={busyId !== null}
                onPress={() => void resolver(item.tutelaId, 'rechazar', t('familia.rechazar'))}
                style={{ flex: 1 }}
              />
            </View>
          </View>
        ))
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  contenedor: { flexGrow: 1, padding: 16 },
  tarjeta: { borderWidth: 1, borderRadius: 12, padding: 16, marginBottom: 14 },
  acciones: { flexDirection: 'row', gap: 10, marginTop: 14 },
  dato: { fontSize: 13, marginTop: 3 },
});
