import React from 'react';
import { ScrollView, Text } from 'react-native';
import { POLITICA_DE_PRIVACIDAD } from '../src/legal/privacidad';
import { centeredContent } from '../src/theme/layout';
import { useTheme } from '../src/theme/ThemeProvider';

/** Pública a propósito (sin sesión): es la dirección que piden las tiendas. */
export default function PrivacidadScreen() {
  const { colors } = useTheme();
  return (
    <ScrollView
      style={{ backgroundColor: colors.background }}
      contentContainerStyle={[{ padding: 20, paddingBottom: 60 }, centeredContent]}
    >
      <Text style={{ color: colors.text, lineHeight: 22 }} selectable>
        {POLITICA_DE_PRIVACIDAD}
      </Text>
    </ScrollView>
  );
}
