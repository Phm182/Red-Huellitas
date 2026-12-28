import i18next from 'i18next';
import { Ionicons } from '@expo/vector-icons';
import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { fonts } from '../../theme/typography';
import { Baldosa } from '../comun/volumen';
import { useTheme } from '../../theme/ThemeProvider';

type Props = {
  n: number;
  onDigito: (d: number) => void;
  onBorrar: () => void;
  deshabilitado: boolean;
};

/** Fila de dígitos 1..n debajo del tablero, más un botón de borrar. */
export function TecladoDoku({ n, onDigito, onBorrar, deshabilitado }: Props) {
  const { colors } = useTheme();
  const digitos = Array.from({ length: n }, (_, i) => i + 1);

  return (
    <View style={styles.fila}>
      {digitos.map((d) => (
        <Pressable
          key={d}
          disabled={deshabilitado}
          onPress={() => onDigito(d)}
          style={{ opacity: deshabilitado ? 0.45 : 1 }}
        >
          {({ pressed }) => (
            <Baldosa color={colors.primary} radio={10} grosor={5} hundida={pressed} style={styles.tecla}>
              <Text style={styles.numero}>{d}</Text>
            </Baldosa>
          )}
        </Pressable>
      ))}
      <Pressable accessibilityRole="button" accessibilityLabel={i18next.t('a11y.borrar')}
        disabled={deshabilitado}
        onPress={onBorrar}
        style={{ opacity: deshabilitado ? 0.45 : 1 }}
      >
        {({ pressed }) => (
          <Baldosa color="#8C96A3" radio={10} grosor={5} hundida={pressed} style={styles.tecla}>
            <Ionicons name="backspace-outline" size={18} color="#FFFFFF" />
          </Baldosa>
        )}
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  fila: { flexDirection: 'row', flexWrap: 'wrap', gap: 8, justifyContent: 'center', paddingHorizontal: 16 },
  tecla: { width: 42, height: 46 },
  numero: { fontSize: 19, fontFamily: fonts.bodyBold, color: '#FFFFFF' },
});
