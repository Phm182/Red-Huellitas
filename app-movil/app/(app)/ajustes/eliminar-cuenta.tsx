import { router, useFocusEffect } from 'expo-router';
import React, { useCallback, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { perfilApi } from '../../../src/api/perfilApi';
import { useAuth } from '../../../src/auth/AuthProvider';
import { AppButton } from '../../../src/components/AppButton';
import { AppInput } from '../../../src/components/AppInput';
import { SkeletonList } from '../../../src/components/ui/Skeleton';
import { centeredContent } from '../../../src/theme/layout';
import { useTheme } from '../../../src/theme/ThemeProvider';
import { confirmar } from '../../../src/utils/confirmModal';

export default function EliminarCuentaScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const { logout, accounts } = useAuth();
  const [info, setInfo] = useState<{ pideClave: boolean; pedidosAbiertos: number } | null>(null);
  const [valor, setValor] = useState('');
  const [enviando, setEnviando] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useFocusEffect(
    useCallback(() => {
      perfilApi.bajaInfo().then((res) => {
        if (res.success && res.data) setInfo(res.data);
        else setError(res.message);
      });
    }, [])
  );

  if (!info && !error) return <SkeletonList cantidad={2} />;

  const bloqueada = (info?.pedidosAbiertos ?? 0) > 0;

  const onEliminar = async () => {
    if (!info) return;
    const seguro = await confirmar({
      titulo: t('baja.confirmarTitulo'),
      mensaje: t('baja.confirmarTexto'),
      textoConfirmar: t('baja.boton'),
      textoCancelar: t('common.cancel'),
      destructivo: true,
    });
    if (!seguro) return;
    setError(null);
    setEnviando(true);
    const res = await perfilApi.eliminarCuenta(info.pideClave ? { password: valor } : { confirmacion: valor });
    setEnviando(false);
    if (!res.success) {
      setError(res.message);
      return;
    }
    const quedanOtras = accounts.length > 1;
    await logout();
    router.replace((quedanOtras ? '/(app)/(tabs)' : '/(auth)/login') as never);
  };

  return (
    <ScrollView
      keyboardShouldPersistTaps="handled"
      contentContainerStyle={[styles.contenedor, centeredContent, { backgroundColor: colors.background }]}
    >
      <Text style={[styles.titulo, { color: colors.text }]}>{t('baja.intro')}</Text>
      <View style={[styles.tarjeta, { borderColor: colors.border, backgroundColor: colors.surface }]}>
        {(['punto1', 'punto2', 'punto3', 'punto4'] as const).map((k) => (
          <Text key={k} style={{ color: colors.text, lineHeight: 21, marginBottom: 8 }}>
            • {t(`baja.${k}`)}
          </Text>
        ))}
      </View>

      {bloqueada ? (
        <>
          <Text style={{ color: colors.danger, marginBottom: 14 }}>
            {t('baja.pedidosAbiertos', { cantidad: info!.pedidosAbiertos })}
          </Text>
          <AppButton
            label={t('pedidos.misCompras')}
            variant="secondary"
            onPress={() => router.push('/(app)/pedidos/mis-compras')}
            style={{ marginBottom: 10 }}
          />
          <AppButton
            label={t('pedidos.misVentas')}
            variant="secondary"
            onPress={() => router.push('/(app)/pedidos/mis-ventas')}
          />
        </>
      ) : info ? (
        <>
          <Text style={{ color: colors.text, marginBottom: 8 }}>
            {info.pideClave ? t('baja.pideClave') : t('baja.pidePalabra')}
          </Text>
          <AppInput
            value={valor}
            onChangeText={setValor}
            secureTextEntry={info.pideClave}
            autoCapitalize={info.pideClave ? 'none' : 'characters'}
            autoCorrect={false}
            placeholder={info.pideClave ? t('auth.password') : 'ELIMINAR'}
          />
          <AppButton
            label={t('baja.boton')}
            variant="danger"
            loading={enviando}
            disabled={valor.trim() === ''}
            onPress={() => void onEliminar()}
            style={{ marginTop: 12 }}
          />
        </>
      ) : null}
      {error ? <Text style={{ color: colors.danger, marginTop: 12 }}>{error}</Text> : null}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  contenedor: { flexGrow: 1, padding: 20 },
  titulo: { fontSize: 17, fontWeight: '700', marginBottom: 14 },
  tarjeta: { borderWidth: 1, borderRadius: 12, padding: 16, paddingBottom: 8, marginBottom: 20 },
});
