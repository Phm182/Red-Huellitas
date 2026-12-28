import React, { useEffect } from 'react';
import Animated, { useAnimatedStyle, useSharedValue, withDelay, withRepeat, withSequence, withSpring, withTiming } from 'react-native-reanimated';
import Svg, { Circle, Defs, G, LinearGradient, Path, Stop } from 'react-native-svg';
import { matiz } from '../comun/volumen';

/** X para el retador, O para el retado. */
export const COLOR_FICHA_TATETI: Record<1 | 2, string> = {
  1: '#E8577E',
  2: '#5B9AD6',
};

const CRUZ = 'M26 26 L74 74 M74 26 L26 74';

/** Una X o una O maciza, con canto y brillo. */
export function SimboloTaTeTi({ lado, tamano }: { lado: 1 | 2; tamano: number }) {
  const color = COLOR_FICHA_TATETI[lado];
  const id = `tateti${lado}`;
  const trazo = { fill: 'none', strokeWidth: 19, strokeLinecap: 'round' as const };
  return (
    <Svg width={tamano} height={tamano} viewBox="0 0 100 100">
      <Defs>
        <LinearGradient id={id} x1="0" y1="0" x2="1" y2="1" gradientUnits="objectBoundingBox">
          <Stop offset="0" stopColor={matiz(color, 0.4)} />
          <Stop offset="0.5" stopColor={color} />
          <Stop offset="1" stopColor={matiz(color, -0.22)} />
        </LinearGradient>
      </Defs>
      {lado === 1 ? (
        <G>
          <Path d={CRUZ} transform="translate(3 12)" stroke="#000" opacity={0.16} {...trazo} />
          <Path d={CRUZ} transform="translate(0 6)" stroke={matiz(color, -0.5)} {...trazo} />
          <Path d={CRUZ} stroke={`url(#${id})`} {...trazo} />
          <Path d="M25 23 L45 43 M71 25 L58 38" stroke="#FFF" strokeWidth="4.5" strokeLinecap="round" opacity={0.6} />
        </G>
      ) : (
        <G>
          <Circle cx="53" cy="60" r="27" stroke="#000" opacity={0.16} {...trazo} />
          <Circle cx="50" cy="55" r="27" stroke={matiz(color, -0.5)} {...trazo} />
          <Circle cx="50" cy="49" r="27" stroke={`url(#${id})`} {...trazo} />
          <Path d="M27 40 C32 27 44 21 55 23" fill="none" stroke="#FFF" strokeWidth="4.5" strokeLinecap="round" opacity={0.6} />
        </G>
      )}
    </Svg>
  );
}

/** El símbolo recién puesto: cae girando y rebota. Los tres de la línea que gana laten. */
export function SimboloQueCae({ lado, tamano, gana, orden }: { lado: 1 | 2; tamano: number; gana: boolean; orden: number }) {
  const entra = useSharedValue(0);
  const late = useSharedValue(0);

  useEffect(() => {
    entra.value = withSpring(1, { damping: 10, stiffness: 190 });
  }, [entra]);

  useEffect(() => {
    if (!gana) return;
    late.value = withDelay(
      250 + orden * 130,
      withRepeat(withSequence(withTiming(1, { duration: 260 }), withTiming(0, { duration: 340 })), 3)
    );
  }, [gana, orden, late]);

  const estilo = useAnimatedStyle(() => ({
    opacity: Math.min(1, entra.value * 2),
    transform: [
      { translateY: (entra.value - 1) * tamano * 0.6 - late.value * tamano * 0.1 },
      { rotate: `${(1 - entra.value) * -70}deg` },
      { scale: 2 - entra.value + late.value * 0.12 },
    ],
  }));
  return (
    <Animated.View style={estilo} pointerEvents="none">
      <SimboloTaTeTi lado={lado} tamano={tamano} />
    </Animated.View>
  );
}
