import React from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import { useTheme } from '../../theme/ThemeProvider';
import { Baldosa, GROSOR_MARCO, Marco } from '../comun/volumen';
import { SimboloQueCae } from './SimboloTaTeTi';

export interface CasillaTaTeTi {
  fila: number;
  col: number;
}

export interface PiezaActivaTaTeTi extends CasillaTaTeTi {
  lado: 1 | 2;
}

type Props = {
  piezas: PiezaActivaTaTeTi[];
  destinosLegales: CasillaTaTeTi[];
  lineaGanadora: CasillaTaTeTi[];
  onTocarCasilla: (fila: number, col: number) => void;
  tamano: number;
};

export { COLOR_FICHA_TATETI } from './SimboloTaTeTi';

/** El tablero de HueTaTeTi: nueve casillas de madera clara sobre un marco. */
export function TableroTaTeTi({ piezas, destinosLegales, lineaGanadora, onTocarCasilla, tamano }: Props) {
  const { colors } = useTheme();
  const interior = tamano - GROSOR_MARCO * 2;
  const celda = interior / 3;

  const piezaEn = (f: number, c: number) => piezas.find((p) => p.fila === f && p.col === c);
  const esDestino = (f: number, c: number) => destinosLegales.some((d) => d.fila === f && d.col === c);

  return (
    <Marco tamano={tamano} color="#6E4327">
      <View style={[styles.tablero, { width: interior, height: interior }]}>
        {Array.from({ length: 3 }, (_, f) =>
          Array.from({ length: 3 }, (_, c) => {
            const pieza = piezaEn(f, c);
            const orden = lineaGanadora.findIndex((d) => d.fila === f && d.col === c);
            return (
              <Pressable
                key={`${f}-${c}`}
                onPress={() => onTocarCasilla(f, c)}
                style={[styles.casilla, { width: celda, height: celda, left: c * celda, top: f * celda }]}
              >
                {({ pressed }) => (
                  <Baldosa
                    color={orden >= 0 ? '#FFE08A' : '#F3E3C3'}
                    canto={orden >= 0 ? '#C08A1E' : '#B08B57'}
                    radio={12}
                    grosor={6}
                    hundida={pressed && !pieza && esDestino(f, c)}
                    style={styles.baldosa}
                  >
                    {pieza ? (
                      <SimboloQueCae lado={pieza.lado} tamano={celda * 0.74} gana={orden >= 0} orden={orden} />
                    ) : esDestino(f, c) ? (
                      <View style={[styles.destino, { backgroundColor: colors.primary }]} />
                    ) : null}
                  </Baldosa>
                )}
              </Pressable>
            );
          })
        )}
      </View>
    </Marco>
  );
}

const styles = StyleSheet.create({
  tablero: { position: 'relative', backgroundColor: '#4A2C1A' },
  casilla: { position: 'absolute', padding: 3 },
  baldosa: { flex: 1 },
  destino: { width: '16%', height: '16%', borderRadius: 999, opacity: 0.3 },
});
