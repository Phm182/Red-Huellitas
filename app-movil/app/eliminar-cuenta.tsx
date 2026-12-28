import { router } from 'expo-router';
import React from 'react';
import { useTranslation } from 'react-i18next';
import { ScrollView, Text } from 'react-native';
import { useAuth } from '../src/auth/AuthProvider';
import { AppButton } from '../src/components/AppButton';
import { centeredContent } from '../src/theme/layout';
import { useTheme } from '../src/theme/ThemeProvider';

/**
 * Pública a propósito (sin sesión): Google Play pide una página web donde se
 * explique cómo eliminar la cuenta sin tener la app instalada.
 */
export default function EliminarCuentaPublicaScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const { token } = useAuth();
  return (
    <ScrollView
      style={{ backgroundColor: colors.background }}
      contentContainerStyle={[{ padding: 20, paddingBottom: 60 }, centeredContent]}
    >
      <Text style={{ color: colors.text, fontSize: 18, fontWeight: '700', marginBottom: 12 }}>
        Red Huellitas · {t('baja.titulo')}
      </Text>
      <Text style={{ color: colors.text, lineHeight: 22, marginBottom: 14 }}>{t('baja.comoWeb')}</Text>
      {(['punto1', 'punto2', 'punto3', 'punto4'] as const).map((k) => (
        <Text key={k} style={{ color: colors.text, lineHeight: 22, marginBottom: 8 }}>
          • {t(`baja.${k}`)}
        </Text>
      ))}
      <AppButton
        label={token ? t('baja.continuar') : t('auth.loginButton')}
        onPress={() => router.push((token ? '/(app)/ajustes/eliminar-cuenta' : '/(auth)/login') as never)}
        style={{ marginTop: 16 }}
      />
    </ScrollView>
  );
}
