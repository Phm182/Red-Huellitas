import { Ionicons } from '@expo/vector-icons';
import { Stack, useRouter } from 'expo-router';
import React from 'react';
import { useTranslation } from 'react-i18next';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { fonts } from '../src/theme/typography';
import { useTheme } from '../src/theme/ThemeProvider';

/** Enlace viejo o mal escrito: sin esto sale la pantalla negra en inglés de Expo Router. */
export default function NoEncontrada() {
  const { colors } = useTheme();
  const { t } = useTranslation();
  const router = useRouter();
  return (
    <View style={[styles.centro, { backgroundColor: colors.background }]}>
      <Stack.Screen options={{ headerShown: false }} />
      <View style={[styles.circulo, { backgroundColor: colors.primarySoft }]}>
        <Ionicons name="paw" size={44} color={colors.primary} />
      </View>
      <Text style={[styles.titulo, { color: colors.text }]}>{t('common.noEncontradaTitulo')}</Text>
      <Text style={[styles.texto, { color: colors.textMuted }]}>{t('common.noEncontradaTexto')}</Text>
      <Pressable
        accessibilityRole="button"
        onPress={() => router.replace('/')}
        style={[styles.boton, { backgroundColor: colors.primary }]}
      >
        <Text style={{ color: colors.primaryText, fontFamily: fonts.bodyBold, fontSize: 15 }}>{t('common.irAlInicio')}</Text>
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  centro: { flex: 1, alignItems: 'center', justifyContent: 'center', padding: 24, gap: 10 },
  circulo: { width: 96, height: 96, borderRadius: 48, alignItems: 'center', justifyContent: 'center', marginBottom: 8 },
  titulo: { fontFamily: fonts.bodyBold, fontSize: 20, textAlign: 'center' },
  texto: { fontSize: 14, textAlign: 'center' },
  boton: { marginTop: 12, paddingHorizontal: 26, paddingVertical: 13, borderRadius: 999 },
});
