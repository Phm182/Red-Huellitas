import React, { useEffect } from 'react';
import { Pressable, StyleSheet, Text } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withSpring } from 'react-native-reanimated';
import { Baldosa } from '../comun/volumen';
import { useTheme } from '../../theme/ThemeProvider';
import { fonts } from '../../theme/typography';
import { RH_SCRABBLE_VALORES } from './constantes';

type Props = {
  letra: string;
  /** Modo "colocar en el tablero": resaltada = es la que está armada para el próximo toque. */
  resaltada?: boolean;
  /** Modo "cambiar fichas": marcada = elegida para el intercambio. */
  marcada?: boolean;
  onPress: () => void;
};

/**
 * Una ficha del atril: letra grande + su valor en punta chica, igual al
 * diseño real de las fichas de Scrabble. `'*'` es un comodín sin letra
 * asignada todavía — se muestra en blanco.
 */
export function FichaAtril({ letra, resaltada, marcada, onPress }: Props) {
  const { colors } = useTheme();
  const esComodin = letra === '*';
  const alto = useSharedValue(0);

  useEffect(() => {
    // La elegida se asoma del atril.
    alto.value = withSpring(resaltada || marcada ? 1 : 0, { damping: 12, stiffness: 260 });
  }, [resaltada, marcada, alto]);

  const estilo = useAnimatedStyle(() => ({ transform: [{ translateY: -alto.value * 9 }, { scale: 1 + alto.value * 0.08 }] }));

  const activa = resaltada || marcada;

  return (
    <Pressable onPress={onPress}>
      {({ pressed }) => (
        <Animated.View style={estilo}>
          <Baldosa
            color="#F3DFB4"
            canto="#A97F45"
            radio={7}
            grosor={5}
            hundida={pressed}
            borde={activa ? colors.primary : undefined}
            style={styles.ficha}
          >
            <Text style={styles.letra}>{esComodin ? '' : letra}</Text>
            {!esComodin ? <Text style={styles.valor}>{RH_SCRABBLE_VALORES[letra] ?? 0}</Text> : null}
          </Baldosa>
        </Animated.View>
      )}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  ficha: { width: 41, height: 46 },
  letra: { fontFamily: fonts.displaySemi, fontSize: 18, color: '#3A2E1F' },
  valor: { position: 'absolute', bottom: 2, right: 4, fontSize: 9, color: '#6B5A3E', fontFamily: fonts.bodySemi },
});
