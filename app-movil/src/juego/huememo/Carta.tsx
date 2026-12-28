import React, { useEffect, useRef } from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import Animated, {
  interpolate,
  useAnimatedStyle,
  useSharedValue,
  withDelay,
  withSequence,
  withSpring,
  withTiming,
} from 'react-native-reanimated';
import { Baldosa } from '../comun/volumen';
import { useTheme } from '../../theme/ThemeProvider';
import { Ficha } from '../huematch/Ficha';

type Props = {
  tipo: number;
  lado: number;
  /** Boca arriba: porque la tocaste, o porque ya la resolviste. */
  abierta: boolean;
  hecha: boolean;
  onPress: () => void;
  accessibilityLabel: string;
};

/**
 * Una carta de HueMemo, con el giro real.
 *
 * El giro es una rotación en Y de 180°, no un fundido: la cara de atrás y la de
 * adelante son dos capas que ocupan el mismo lugar y cada una se esconde cuando
 * le toca estar de espaldas. Sin `backfaceVisibility` se verían las dos
 * superpuestas a mitad de camino.
 *
 * El valor animado sigue a `abierta`, así que el "volver a girar" cuando no
 * coinciden sale gratis: la pantalla vuelve a poner `abierta` en false y la
 * carta gira sola para el otro lado.
 */
export function CartaMemo({ tipo, lado, abierta, hecha, onPress, accessibilityLabel }: Props) {
  const { colors } = useTheme();

  const giro = useSharedValue(abierta ? 1 : 0);
  const alto = useSharedValue(0);
  const acierto = useSharedValue(0);
  const monto = useRef(false);

  useEffect(() => {
    // Spring y no timing: el rebote al final es lo que da la sensación de
    // carta física, y es barato.
    giro.value = withSpring(abierta ? 1 : 0, { damping: 14, stiffness: 140 });
    // Se despega de la mesa mientras se da vuelta.
    if (monto.current) alto.value = withSequence(withTiming(1, { duration: 150 }), withSpring(0, { damping: 13, stiffness: 170 }));
    monto.current = true;
  }, [abierta, giro, alto]);

  useEffect(() => {
    if (!hecha) {
      acierto.value = 0;
      return;
    }
    // Al acertar: un golpe de escala y después se aquieta apagada. El delay
    // deja ver la segunda carta dada vuelta antes de celebrar.
    acierto.value = withDelay(
      120,
      withSequence(
        withTiming(1, { duration: 180 }),
        withTiming(0.5, { duration: 260 })
      )
    );
  }, [hecha, acierto]);

  const estiloFrente = useAnimatedStyle(() => ({
    transform: [
      { perspective: 700 },
      { rotateY: `${interpolate(giro.value, [0, 1], [180, 360])}deg` },
      { scale: 1 + acierto.value * 0.14 },
    ],
    opacity: giro.value >= 0.5 ? 1 : 0,
  }));

  const estiloDorso = useAnimatedStyle(() => ({
    transform: [
      { perspective: 700 },
      { rotateY: `${interpolate(giro.value, [0, 1], [0, 180])}deg` },
    ],
    opacity: giro.value < 0.5 ? 1 : 0,
  }));

  const estiloCaja = useAnimatedStyle(() => ({
    // Las resueltas se apagan: dejan de ser tocables y no tienen que seguir
    // compitiendo por la atención con las que faltan.
    opacity: hecha ? 0.6 : 1,
    transform: [{ translateY: -alto.value * lado * 0.12 }, { scale: 1 + alto.value * 0.1 }],
    zIndex: alto.value > 0.05 ? 3 : 1,
  }));

  return (
    <Pressable onPress={onPress} style={styles.toque} accessibilityLabel={accessibilityLabel}>
      <Animated.View style={[styles.caja, estiloCaja]}>
        <Animated.View style={[styles.cara, estiloDorso]}>
          <Baldosa color={colors.primary} radio={12} grosor={5} style={styles.llena}>
            <View style={styles.rombo}>
              <Ionicons name="paw" size={lado * 0.34} color="rgba(255,255,255,0.92)" />
            </View>
          </Baldosa>
        </Animated.View>

        <Animated.View style={[styles.cara, estiloFrente]}>
          <Baldosa color="#FFFDF8" canto="#C9BFAA" radio={12} grosor={5} borde={hecha ? colors.success : undefined} style={styles.llena}>
            <Ficha tipo={tipo} size={lado * 0.62} />
          </Baldosa>
        </Animated.View>
      </Animated.View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  toque: { width: '100%', height: '100%', alignItems: 'center', justifyContent: 'center' },
  caja: { width: '92%', height: '92%' },
  cara: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    // Sin esto se ven las dos caras encimadas a mitad del giro.
    backfaceVisibility: 'hidden',
  },
  llena: { flex: 1, width: '100%' },
  rombo: {
    padding: 8,
    borderRadius: 999,
    backgroundColor: 'rgba(0,0,0,0.12)',
    borderWidth: 1.5,
    borderColor: 'rgba(255,255,255,0.3)',
  },
});
