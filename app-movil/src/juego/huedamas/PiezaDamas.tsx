import React, { useEffect, useRef } from 'react';
import { StyleSheet } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withSequence, withSpring, withTiming } from 'react-native-reanimated';
import Svg, { Path } from 'react-native-svg';
import { Disco, matiz, PiezaMovil } from '../comun/volumen';

/** Madera oscura para el retador, madera clara para el retado. */
export const COLOR_FICHA_DAMAS: Record<1 | 2, string> = {
  1: '#7A4526',
  2: '#EDD29A',
};

type Props = {
  fila: number;
  col: number;
  lado: 1 | 2;
  esDama: boolean;
  tamano: number;
  resaltada?: boolean;
};

const CORONA = 'M22 66 L16 34 L35 49 L50 26 L65 49 L84 34 L78 66 Z';

/** Una ficha de Damas. Al coronar se le apoya la corona dorada encima. */
export function PiezaDamas({ fila, col, lado, esDama, tamano, resaltada }: Props) {
  const corona = useSharedValue(esDama ? 1 : 0);
  const eraDama = useRef(esDama);

  useEffect(() => {
    if (!eraDama.current && esDama) {
      corona.value = withSequence(withTiming(1.7, { duration: 220 }), withSpring(1, { damping: 8, stiffness: 190 }));
    } else {
      corona.value = esDama ? 1 : 0;
    }
    eraDama.current = esDama;
  }, [esDama, corona]);

  const estiloCorona = useAnimatedStyle(() => ({
    opacity: Math.min(1, corona.value),
    transform: [{ translateY: -tamano * 0.05 - Math.max(0, corona.value - 1) * tamano * 0.5 }, { scale: corona.value }],
  }));

  const lc = tamano * 0.5;
  return (
    <PiezaMovil fila={fila} col={col} tamano={tamano} elegida={resaltada}>
      <Disco color={COLOR_FICHA_DAMAS[lado]} tamano={tamano} />
      <Animated.View style={[styles.corona, estiloCorona]}>
        <Svg width={lc} height={lc} viewBox="0 0 100 100">
          <Path d={CORONA} transform="translate(0 7)" fill={matiz('#D9A32B', -0.55)} />
          <Path d={CORONA} fill="#F3C64B" stroke="#FFF0B8" strokeWidth="3" strokeLinejoin="round" />
        </Svg>
      </Animated.View>
    </PiezaMovil>
  );
}

const styles = StyleSheet.create({
  corona: { position: 'absolute', top: 0, left: 0, right: 0, bottom: 0, alignItems: 'center', justifyContent: 'center' },
});
