import React, { useEffect } from 'react';
import { StyleSheet, View } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withDelay, withRepeat, withSequence, withTiming } from 'react-native-reanimated';

/** Aros dorados que se encienden de a uno sobre las cuatro fichas que ganaron. */
export function LineaGanadora({ linea, celda }: { linea: { fila: number; col: number }[]; celda: number }) {
  return (
    <View style={StyleSheet.absoluteFill} pointerEvents="none">
      {linea.map((l, i) => (
        <Aro key={`${l.fila}-${l.col}`} orden={i} celda={celda} fila={l.fila} col={l.col} />
      ))}
    </View>
  );
}

function Aro({ orden, celda, fila, col }: { orden: number; celda: number; fila: number; col: number }) {
  const luz = useSharedValue(0);
  useEffect(() => {
    luz.value = withDelay(
      450 + orden * 120,
      withRepeat(withSequence(withTiming(1, { duration: 320 }), withTiming(0.55, { duration: 420 })), -1)
    );
  }, [luz, orden]);
  const estilo = useAnimatedStyle(() => ({ opacity: luz.value, transform: [{ scale: 0.9 + luz.value * 0.14 }] }));
  return (
    <Animated.View
      style={[
        styles.aro,
        { width: celda * 0.86, height: celda * 0.86, left: col * celda + celda * 0.07, top: fila * celda + celda * 0.07 },
        estilo,
      ]}
    />
  );
}

const styles = StyleSheet.create({
  aro: {
    position: 'absolute',
    borderRadius: 999,
    borderWidth: 4,
    borderColor: '#FFD84D',
    backgroundColor: 'rgba(255,230,120,0.22)',
  },
});
