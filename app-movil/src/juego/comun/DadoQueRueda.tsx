import React, { useEffect, useRef, useState } from 'react';
import { StyleSheet, View } from 'react-native';
import Animated, {
  cancelAnimation,
  Easing,
  useAnimatedStyle,
  useSharedValue,
  withRepeat,
  withSequence,
  withSpring,
  withTiming,
} from 'react-native-reanimated';
import { Baldosa } from './volumen';

type Props = {
  tirando: boolean;
  tamano: number;
  color: string;
  /** Qué dibujar en la cara: `null` mientras no hay resultado; `rueda` cambia en cada vuelta. */
  cara: (rueda: number | null) => React.ReactNode;
};

/**
 * Un dado que rueda de verdad: salta, gira sobre dos ejes en perspectiva y va
 * mostrando caras distintas hasta que se conoce el resultado; ahí cae y rebota.
 */
export function DadoQueRueda({ tirando, tamano, color, cara }: Props) {
  const giro = useSharedValue(0);
  const alto = useSharedValue(0);
  const [rueda, setRueda] = useState<number | null>(null);
  const rodaba = useRef(false);

  useEffect(() => {
    if (tirando) {
      rodaba.current = true;
      giro.value = 0;
      giro.value = withRepeat(withTiming(360, { duration: 420, easing: Easing.linear }), -1);
      alto.value = withRepeat(
        withSequence(
          withTiming(1, { duration: 190, easing: Easing.out(Easing.quad) }),
          withTiming(0.25, { duration: 190, easing: Easing.in(Easing.quad) })
        ),
        -1
      );
      setRueda(1);
      const reloj = setInterval(() => setRueda(1 + Math.floor(Math.random() * 6)), 105);
      return () => clearInterval(reloj);
    }
    setRueda(null);
    if (rodaba.current) {
      rodaba.current = false;
      cancelAnimation(giro);
      cancelAnimation(alto);
      giro.value = withTiming(360, { duration: 240, easing: Easing.out(Easing.cubic) });
      alto.value = withSequence(
        withTiming(0, { duration: 170, easing: Easing.in(Easing.quad) }),
        withTiming(0.28, { duration: 110, easing: Easing.out(Easing.quad) }),
        withSpring(0, { damping: 9, stiffness: 260 })
      );
    }
    return undefined;
  }, [tirando, giro, alto]);

  const estilo = useAnimatedStyle(() => ({
    transform: [
      { perspective: 420 },
      { translateY: -alto.value * tamano * 0.5 },
      { rotateX: `${giro.value}deg` },
      { rotateY: `${Math.sin((giro.value * Math.PI) / 180) * 38}deg` },
      { rotateZ: `${Math.sin((giro.value * Math.PI) / 180) * 24}deg` },
      { scale: 1 + alto.value * 0.12 },
    ],
  }));
  const estiloSombra = useAnimatedStyle(() => ({
    opacity: 0.32 - alto.value * 0.18,
    transform: [{ scale: 1 - alto.value * 0.25 }],
  }));

  return (
    <View style={{ width: tamano, height: tamano }}>
      <Animated.View
        style={[styles.sombra, { width: tamano * 0.96, height: tamano * 0.34, borderRadius: tamano, top: tamano * 0.82, left: tamano * 0.06 }, estiloSombra]}
      />
      <Animated.View style={estilo}>
        <Baldosa color="#FBF6E9" canto="#C2B48F" radio={tamano * 0.22} grosor={tamano * 0.1} borde={color} style={{ width: tamano, height: tamano }}>
          {cara(rueda)}
        </Baldosa>
      </Animated.View>
    </View>
  );
}

const styles = StyleSheet.create({
  sombra: { position: 'absolute', backgroundColor: '#000' },
});
