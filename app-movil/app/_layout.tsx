import { Stack } from 'expo-router';
import React, { useEffect } from 'react';
import { useTranslation } from 'react-i18next';
import { GestureHandlerRootView } from 'react-native-gesture-handler';
import 'react-native-gesture-handler';
import '../src/i18n/i18n';
import { AuthProvider } from '../src/auth/AuthProvider';
import { AvisoObjetivos } from '../src/components/AvisoObjetivos';
import { ConfirmModalHost } from '../src/components/ConfirmModalHost';
import { ErrorBoundary } from '../src/components/ErrorBoundary';
import { FontBootstrap } from '../src/theme/FontBootstrap';
import { ocultarBarrasDeScroll } from '../src/theme/hideScrollbars';
import { fonts } from '../src/theme/typography';
import { ThemeProvider, useTheme } from '../src/theme/ThemeProvider';

function StackWithTheme() {
  const { colors } = useTheme();
  const { t } = useTranslation();
  return (
    <Stack
      screenOptions={{
        headerStyle: { backgroundColor: colors.surface },
        headerTintColor: colors.text,
        headerTitleStyle: { fontFamily: fonts.displaySemi, fontSize: 17 },
        headerShadowVisible: false,
        contentStyle: { backgroundColor: colors.background },
      }}
    >
      <Stack.Screen name="index" options={{ headerShown: false }} />
      <Stack.Screen name="(setup)" options={{ headerShown: false }} />
      <Stack.Screen name="(auth)" options={{ headerShown: false }} />
      <Stack.Screen name="(onboarding)" options={{ headerShown: false }} />
      <Stack.Screen name="(app)" options={{ headerShown: false }} />
      <Stack.Screen name="privacidad" options={{ title: t('legal.privacidad') }} />
      <Stack.Screen name="eliminar-cuenta" options={{ title: t('baja.titulo') }} />
      <Stack.Screen name="oauthredirect" options={{ headerShown: false }} />
      <Stack.Screen
        name="modal-reporte"
        options={{ presentation: 'modal', title: t('report.title') }}
      />
    </Stack>
  );
}

export default function RootLayout() {
  useEffect(() => {
    ocultarBarrasDeScroll();
  }, []);

  return (
    <GestureHandlerRootView style={{ flex: 1 }}>
      <ErrorBoundary>
        <ThemeProvider>
          <FontBootstrap>
            <AuthProvider>
              <StackWithTheme />
              <AvisoObjetivos />
              <ConfirmModalHost />
            </AuthProvider>
          </FontBootstrap>
        </ThemeProvider>
      </ErrorBoundary>
    </GestureHandlerRootView>
  );
}
