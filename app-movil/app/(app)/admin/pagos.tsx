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
import { AdminPagoManual } from '../../../src/types';
import { confirmar } from '../../../src/utils/confirmModal';
import { formatoPesos } from '../../../src/utils/precio';

export default function AdminPagosScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const [items, setItems] = useState<AdminPagoManual[]>([]);
  const [loading, setLoading] = useState(true);
  const [busyId, setBusyId] = useState<number | null>(null);
  const [mensaje, setMensaje] = useState<{ texto: string; error: boolean } | null>(null);

  useFocusEffect(
    useCallback(() => {
      adminApi.pagosManualesListar().then((res) => {
        if (res.success && res.data) setItems(res.data.items);
        else setMensaje({ texto: res.message, error: true });
        setLoading(false);
      });
    }, [])
  );

  const resolver = async (id: number, accion: 'aprobar' | 'rechazar', textoConfirmar: string) => {
    const seguro = await confirmar({
      titulo: textoConfirmar,
      mensaje: t('admin.pagosConfirmar'),
      textoConfirmar,
      textoCancelar: t('common.cancel'),
      destructivo: accion === 'rechazar',
    });
    if (!seguro) return;
    setBusyId(id);
    const res = await adminApi.pagoManualResolver(id, accion);
    setBusyId(null);
    setMensaje({ texto: res.message, error: !res.success });
    if (res.success) setItems((prev) => prev.filter((x) => x.solicitudId !== id));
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
            key={item.solicitudId}
            style={[styles.tarjeta, { borderColor: colors.border, backgroundColor: colors.surface }]}
          >
            <Text style={{ color: colors.text, fontWeight: '700' }}>{item.usuario.nombre}</Text>
            <Text style={[styles.dato, { color: colors.textMuted }]}>
              {item.usuario.username ? `@${item.usuario.username} · ` : ''}
              {item.usuario.email}
            </Text>
            {item.usuario.whatsapp ? (
              <Text style={[styles.dato, { color: colors.textMuted }]}>WhatsApp: {item.usuario.whatsapp}</Text>
            ) : null}
            <Text style={{ color: colors.text, marginTop: 8 }}>
              {item.planNombre} · {formatoPesos(item.monto)}
            </Text>
            <Text style={[styles.dato, { color: colors.textMuted }]}>{item.creadaEn}</Text>
            <View style={styles.acciones}>
              <AppButton
                label={t('admin.pagosAprobar')}
                loading={busyId === item.solicitudId}
                onPress={() => void resolver(item.solicitudId, 'aprobar', t('admin.pagosAprobar'))}
                style={{ flex: 1 }}
              />
              <AppButton
                label={t('familia.rechazar')}
                variant="secondary"
                disabled={busyId !== null}
                onPress={() => void resolver(item.solicitudId, 'rechazar', t('familia.rechazar'))}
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
