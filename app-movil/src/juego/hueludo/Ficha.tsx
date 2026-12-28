import React, { useEffect, useRef } from 'react';
import { Pressable, StyleSheet } from 'react-native';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withRepeat, withSequence, withSpring, withTiming } from 'react-native-reanimated';
import { Peon } from './Peon';
import { celdaDeFicha, COLOR_JUGADOR } from './TableroLudo';

const AnimatedPressable = Animated.createAnimatedComponent(Pressable);

type Props = {
  jugador: number;
  num: number;
  /** -1 corral, 0-50 camino, 51-56 tramo final, 57 meta. Cambiarlo anima el deslizamiento a la nueva casilla. */
  pos: number;
  tamano: number;
  resaltada?: boolean;
  onPress?: () => void;
};

/**
 * Una ficha de HueLudo. Se posiciona sola a partir de `pos` (igual criterio
 * que `PiezaDamas` con fila/col): quien la mueve un tramo largo (varias
 * casillas de una tirada) tiene que ir actualizando `pos` casilla por
 * casilla con una pequeña espera entre medio para que se vea "caminar" —
 * ver `reproducirJugada` en `ludo.tsx`.
 */
export function Ficha({ jugador, num, pos, tamano, resaltada, onPress }: Props) {
  const cell = tamano / 15;
  const [fila, col] = celdaDeFicha(jugador, pos, num);
  // Los 4 corrales tienen 4 fichas fijas por slot, así que ahí nunca se
  // pisan. En el resto del tablero, varias fichas (propias o de otro color)
  // pueden compartir casilla: un offset chico por número de ficha evita que
  // se tapen del todo entre sí.
  const jitterX = pos === -1 ? 0 : (num % 2 === 0 ? -1 : 1) * cell * 0.14;
  const jitterY = pos === -1 ? 0 : (num < 2 ? -1 : 1) * cell * 0.14;

  const x = useSharedValue(col * cell + jitterX);
  const y = useSharedValue(fila * cell + jitterY);
  const escala = useSharedValue(1);
  const salto = useSharedValue(0);
  const llama = useSharedValue(0);
  const primera = useRef(true);

  useEffect(() => {
    x.value = withTiming(col * cell + jitterX, { duration: 260, easing: Easing.out(Easing.quad) });
    y.value = withTiming(fila * cell + jitterY, { duration: 260, easing: Easing.out(Easing.quad) });
    if (primera.current) {
      primera.current = false;
      return;
    }
    // Cada casilla es un saltito.
    salto.value = withSequence(
      withTiming(1, { duration: 110, easing: Easing.out(Easing.quad) }),
      withTiming(0, { duration: 130, easing: Easing.in(Easing.quad) })
    );
  }, [fila, col, cell, jitterX, jitterY, x, y, salto]);

  useEffect(() => {
    // Las que se pueden mover se hacen notar.
    llama.value = resaltada
      ? withRepeat(withSequence(withTiming(1, { duration: 380 }), withTiming(0, { duration: 380 })), -1)
      : withTiming(0, { duration: 160 });
  }, [resaltada, llama]);

  useEffect(() => {
    if (pos === 57) {
      escala.value = withSequence(
        withTiming(1.6, { duration: 200 }),
        withSpring(1.15, { damping: 8, stiffness: 180 })
      );
    }
  }, [pos, escala]);

  const estilo = useAnimatedStyle(() => ({
    transform: [{ translateX: x.value }, { translateY: y.value }, { scale: escala.value }],
    // El que está más abajo tapa al de atrás, como en un tablero de verdad.
    zIndex: Math.round(y.value) + 1,
  }));
  const estiloSalto = useAnimatedStyle(() => ({
    transform: [{ translateY: -(salto.value * 0.55 + llama.value * 0.2) * cell }],
  }));
  const estiloAro = useAnimatedStyle(() => ({
    opacity: resaltada ? 0.5 + llama.value * 0.5 : 0,
    transform: [{ scale: 0.9 + llama.value * 0.2 }],
  }));

  return (
    <AnimatedPressable
      onPress={onPress}
      disabled={!onPress}
      style={[styles.wrap, { width: cell, height: cell }, estilo]}
      pointerEvents={onPress ? 'auto' : 'none'}
    >
      <Animated.View style={[styles.aro, { width: cell * 1.15, height: cell * 0.62, borderRadius: cell, top: cell * 0.5 }, estiloAro]} />
      <Animated.View style={[styles.peon, { top: -cell * 0.62, left: -cell * 0.18 }, estiloSalto]}>
        <Peon color={COLOR_JUGADOR[jugador]} tamano={cell * 1.36} />
      </Animated.View>
    </AnimatedPressable>
  );
}

const styles = StyleSheet.create({
  wrap: { position: 'absolute', top: 0, left: 0, alignItems: 'center' },
  peon: { position: 'absolute' },
  aro: { position: 'absolute', backgroundColor: 'rgba(255,255,255,0.75)', borderWidth: 2, borderColor: '#FFFFFF' },
});
