import { LinearGradient } from 'expo-linear-gradient';
import React from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import { CasillaDamas } from '../../types/hueplay';
import { GROSOR_MARCO, MarcaDestino, Marco } from '../comun/volumen';
import { useTheme } from '../../theme/ThemeProvider';
import { PiezaComida } from './PiezaComida';
import { PiezaDamas } from './PiezaDamas';

/** Una pieza con identidad estable (`id`), para que animar "mover" no la reemplace. */
export interface PiezaActivaDamas {
  id: string;
  fila: number;
  col: number;
  lado: 1 | 2;
  esDama: boolean;
}

export interface PiezaComiendoseDamas extends PiezaActivaDamas {
  onTerminada: () => void;
}

type Props = {
  piezas: PiezaActivaDamas[];
  piezasComiendose: PiezaComiendoseDamas[];
  seleccion: CasillaDamas | null;
  destinosLegales: CasillaDamas[];
  onTocarCasilla: (fila: number, col: number) => void;
  tamano: number;
  /** Da vuelta el tablero, para que cada jugador tenga sus piezas abajo. */
  girado?: boolean;
};

/**
 * El tablero en sí: 64 casillas tocables de fondo + las piezas encima,
 * animadas por separado (`PiezaDamas` se anima solo cuando cambia su
 * fila/col, así que este componente sólo necesita decir DÓNDE está cada una
 * ahora — el deslizamiento sale gratis).
 */
export function TableroDamas({
  piezas,
  piezasComiendose,
  seleccion,
  destinosLegales,
  onTocarCasilla,
  tamano,
  girado = false,
}: Props) {
  const { colors } = useTheme();
  const interior = tamano - GROSOR_MARCO * 2;
  const celda = interior / 8;
  // Sólo cambia dónde se dibuja: tocar y validar sigue usando la casilla real.
  const ver = (n: number) => (girado ? 7 - n : n);

  const esDestino = (f: number, c: number) => destinosLegales.some((d) => d.fila === f && d.col === c);
  const esSeleccion = (f: number, c: number) => seleccion?.fila === f && seleccion?.col === c;

  return (
    <Marco tamano={tamano} color="#5B3520">
      <View style={[styles.tablero, { width: interior, height: interior }]}>
      {Array.from({ length: 8 }, (_, f) =>
        Array.from({ length: 8 }, (_, c) => {
          const oscura = (f + c) % 2 === 1;
          return (
            <Pressable
              key={`${f}-${c}`}
              onPress={() => onTocarCasilla(f, c)}
              style={[
                styles.casilla,
                {
                  width: celda,
                  height: celda,
                  left: ver(c) * celda,
                  top: ver(f) * celda,
                  backgroundColor: oscura ? '#8A5636' : '#F0DDBB',
                },
                esSeleccion(f, c) && { borderWidth: 3, borderColor: colors.primary },
              ]}
            >
              {esDestino(f, c) ? <MarcaDestino color={colors.primary} tamano={celda * 0.34} /> : null}
            </Pressable>
          );
        })
      )}

      {/* La luz entra por arriba a la izquierda, igual que en las piezas. */}
      <LinearGradient
        colors={['rgba(255,255,255,0.22)', 'rgba(255,255,255,0)', 'rgba(0,0,0,0.20)']}
        start={{ x: 0, y: 0 }}
        end={{ x: 1, y: 1 }}
        style={StyleSheet.absoluteFill}
        pointerEvents="none"
      />

      {piezas.map((p) => (
        <PiezaDamas
          key={p.id}
          fila={ver(p.fila)}
          col={ver(p.col)}
          lado={p.lado}
          esDama={p.esDama}
          tamano={celda}
          resaltada={esSeleccion(p.fila, p.col)}
        />
      ))}
      {piezasComiendose.map((p) => (
        <PiezaComida
          key={p.id}
          fila={ver(p.fila)}
          col={ver(p.col)}
          lado={p.lado}
          tamano={celda}
          onTerminada={p.onTerminada}
        />
      ))}
      </View>
    </Marco>
  );
}

const styles = StyleSheet.create({
  tablero: { position: 'relative' },
  casilla: { position: 'absolute', alignItems: 'center', justifyContent: 'center' },
});
