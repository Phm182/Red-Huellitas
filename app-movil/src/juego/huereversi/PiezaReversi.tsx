import React, { useEffect, useRef, useState } from 'react';
import { StyleSheet, View } from 'react-native';
import Animated, {
  Easing,
  runOnJS,
  useAnimatedStyle,
  useSharedValue,
  withSequence,
  withSpring,
  withTiming,
} from 'react-native-reanimated';
import { Disco } from '../comun/volumen';

/** Negras para el retador, marfil para el retado. */
export const COLOR_FICHA_REVERSI: Record<1 | 2, string> = {
  1: '#2E2B28',
  2: '#F1ECDC',
};

type Props = {
  lado: 1 | 2;
  tamano: number;
};

/**
 * Una ficha de HueReversi. Al colocarla cae sobre la casilla; al ser
 * flanqueada se levanta y se da vuelta en perspectiva, y cambia de color justo
 * cuando está de canto.
 */
export function PiezaReversi({ lado, tamano }: Props) {
  const giro = useSharedValue(0);
  const alto = useSharedValue(1);
  const [colorLado, setColorLado] = useState(lado);
  const primeraVez = useRef(true);

  useEffect(() => {
    if (primeraVez.current) {
      primeraVez.current = false;
      alto.value = withSpring(0, { damping: 11, stiffness: 210 });
      return;
    }
    alto.value = withSequence(
      withTiming(0.8, { duration: 170, easing: Easing.out(Easing.quad) }),
      withSpring(0, { damping: 11, stiffness: 210 })
    );
    giro.value = withSequence(
      withTiming(90, { duration: 170, easing: Easing.in(Easing.quad) }, (terminado) => {
        if (terminado) runOnJS(setColorLado)(lado);
      }),
      withTiming(-90, { duration: 0 }),
      withTiming(0, { duration: 190, easing: Easing.out(Easing.quad) })
    );
  }, [lado, giro, alto]);

  const estilo = useAnimatedStyle(() => ({
    transform: [
      { perspective: 500 },
      { translateY: -alto.value * tamano * 0.28 },
      { scale: 1 + alto.value * 0.2 },
      { rotateY: `${giro.value}deg` },
    ],
  }));
  const estiloSombra = useAnimatedStyle(() => ({
    opacity: 0.34 - Math.max(0, alto.value) * 0.18,
    transform: [{ scale: 1 + alto.value * 0.15 }],
  }));

  return (
    <View style={{ width: tamano, height: tamano }} pointerEvents="none">
      <Animated.View
        style={[
          styles.sombra,
          { width: tamano * 0.76, height: tamano * 0.42, left: tamano * 0.15, top: tamano * 0.56, borderRadius: tamano },
          estiloSombra,
        ]}
      />
      <Animated.View style={estilo}>
        <Disco color={COLOR_FICHA_REVERSI[colorLado]} tamano={tamano} ranura={false} />
      </Animated.View>
    </View>
  );
}

const styles = StyleSheet.create({
  sombra: { position: 'absolute', backgroundColor: '#000' },
});
