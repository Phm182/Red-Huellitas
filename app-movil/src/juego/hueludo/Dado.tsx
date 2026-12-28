import React from 'react';
import { StyleSheet, View } from 'react-native';
import { DadoQueRueda } from '../comun/DadoQueRueda';

/** Las 7 disposiciones de puntos de un dado (índice = valor, 0 sin usar). */
const PUNTOS: Record<number, [number, number][]> = {
  1: [[1, 1]],
  2: [[0, 0], [2, 2]],
  3: [[0, 0], [1, 1], [2, 2]],
  4: [[0, 0], [0, 2], [2, 0], [2, 2]],
  5: [[0, 0], [0, 2], [1, 1], [2, 0], [2, 2]],
  6: [[0, 0], [0, 2], [1, 0], [1, 2], [2, 0], [2, 2]],
};

type Props = {
  valor: number | null;
  tirando: boolean;
  tamano?: number;
  color: string;
};

/** El dado de HueLudo, con los puntos hundidos en la cara. */
export function Dado({ valor, tirando, tamano = 56, color }: Props) {
  const lado = tamano * 0.84;
  const celda = lado / 3;
  return (
    <DadoQueRueda
      tirando={tirando}
      tamano={tamano}
      color={color}
      cara={(rueda) => {
        const n = rueda ?? valor;
        return (
          <View style={{ width: lado, height: lado }}>
            {(n ? PUNTOS[n] ?? [] : []).map(([f, c]) => (
              <View
                key={`${f}-${c}`}
                style={[
                  styles.punto,
                  {
                    backgroundColor: color,
                    width: celda * 0.62,
                    height: celda * 0.62,
                    borderRadius: celda,
                    top: f * celda + celda * 0.19,
                    left: c * celda + celda * 0.19,
                  },
                ]}
              />
            ))}
          </View>
        );
      }}
    />
  );
}

const styles = StyleSheet.create({
  punto: {
    position: 'absolute',
    borderTopWidth: 2,
    borderTopColor: 'rgba(0,0,0,0.42)',
    borderBottomWidth: 1,
    borderBottomColor: 'rgba(255,255,255,0.7)',
  },
});
