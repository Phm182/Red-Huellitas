import { useFocusEffect } from 'expo-router';
import React, { useCallback, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { usuariosApi } from '../../../src/api/usuariosApi';
import { AppButton } from '../../../src/components/AppButton';
import { EmptyState } from '../../../src/components/ui/EmptyState';
import { SkeletonList } from '../../../src/components/ui/Skeleton';
import { centeredContent } from '../../../src/theme/layout';
import { useTheme } from '../../../src/theme/ThemeProvider';
import { UsuarioResumen } from '../../../src/types';

export default function BloqueadosScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const [usuarios, setUsuarios] = useState<UsuarioResumen[]>([]);
  const [loading, setLoading] = useState(true);
  const [busyId, setBusyId] = useState<number | null>(null);
  const [error, setError] = useState<string | null>(null);

  useFocusEffect(
    useCallback(() => {
      let activo = true;
      usuariosApi.bloqueados().then((res) => {
        if (!activo) return;
        if (res.success && res.data) setUsuarios(res.data.usuarios);
        setError(res.success ? null : res.message);
        setLoading(false);
      });
      return () => {
        activo = false;
      };
    }, [])
  );

  const desbloquear = async (userId: number) => {
    setBusyId(userId);
    const res = await usuariosApi.desbloquear(userId);
    setBusyId(null);
    if (res.success) setUsuarios((prev) => prev.filter((u) => u.userId !== userId));
    else setError(res.message);
  };

  if (loading) return <SkeletonList cantidad={3} />;

  return (
    <ScrollView contentContainerStyle={[styles.contenedor, centeredContent, { backgroundColor: colors.background }]}>
      <Text style={{ color: colors.textMuted, marginBottom: 16 }}>{t('bloqueo.ayuda')}</Text>
      {error ? <Text style={{ color: colors.danger, marginBottom: 12 }}>{error}</Text> : null}
      {usuarios.length === 0 && !error ? (
        <EmptyState icon="ban-outline" titulo={t('bloqueo.vacio')} fillScreen={false} />
      ) : (
        usuarios.map((u) => (
          <View key={u.userId} style={[styles.fila, { borderColor: colors.border, backgroundColor: colors.surface }]}>
            <View style={{ flex: 1 }}>
              <Text style={{ color: colors.text, fontWeight: '700' }}>{u.nombreCompleto}</Text>
              {u.username ? <Text style={{ color: colors.textMuted, fontSize: 13 }}>@{u.username}</Text> : null}
            </View>
            <AppButton
              label={t('bloqueo.desbloquear')}
              variant="secondary"
              loading={busyId === u.userId}
              onPress={() => void desbloquear(u.userId)}
            />
          </View>
        ))
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  contenedor: { flexGrow: 1, padding: 16 },
  fila: { flexDirection: 'row', alignItems: 'center', gap: 12, borderWidth: 1, borderRadius: 12, padding: 14, marginBottom: 10 },
});
