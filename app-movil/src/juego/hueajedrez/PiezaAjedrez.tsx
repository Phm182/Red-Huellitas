import React, { useEffect, useRef } from 'react';
import Animated, { useAnimatedStyle, useSharedValue, withSequence, withSpring, withTiming } from 'react-native-reanimated';
import { PiezaMovil } from '../comun/volumen';
import { FiguraAjedrez, TipoPieza } from './FiguraAjedrez';

export type { TipoPieza } from './FiguraAjedrez';

type Props = {
  fila: number;
  col: number;
  lado: 1 | 2;
  tipo: TipoPieza;
  tamano: number;
  resaltada?: boolean;
};

/** Una pieza de ajedrez en el tablero. Al coronar, pega un salto y queda dama. */
export function PiezaAjedrez({ fila, col, lado, tipo, tamano, resaltada }: Props) {
  const escala = useSharedValue(1);
  const tipoAnterior = useRef(tipo);

  useEffect(() => {
    if (tipoAnterior.current === 'P' && tipo === 'Q') {
      escala.value = withSequence(withTiming(1.5, { duration: 180 }), withSpring(1, { damping: 9, stiffness: 180 }));
    }
    tipoAnterior.current = tipo;
  }, [tipo, escala]);

  const estilo = useAnimatedStyle(() => ({ transform: [{ scale: escala.value }] }));
  const figura = tamano * 0.94;

  return (
    <PiezaMovil fila={fila} col={col} tamano={tamano} elegida={resaltada}>
      <Animated.View style={[{ width: tamano, height: tamano, alignItems: 'center' }, estilo]}>
        <FiguraAjedrez tipo={tipo} lado={lado} tamano={figura} />
      </Animated.View>
    </PiezaMovil>
  );
}
