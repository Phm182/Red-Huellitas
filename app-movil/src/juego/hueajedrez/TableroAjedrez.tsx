import { LinearGradient } from 'expo-linear-gradient';
import React from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import { Casilla } from '../../types/hueplay';
import { GROSOR_MARCO, MarcaDestino, Marco } from '../comun/volumen';
import { useTheme } from '../../theme/ThemeProvider';
import { PiezaAjedrez, TipoPieza } from './PiezaAjedrez';
import { PiezaComida } from './PiezaComida';

/** Una pieza con identidad estable (`id`), para que animar "mover" no la reemplace. */
export interface PiezaActivaAjedrez {
  id: string;
  fila: number;
  col: number;
  lado: 1 | 2;
  tipo: TipoPieza;
}

export interface PiezaComiendoseAjedrez extends PiezaActivaAjedrez {
  onTerminada: () => void;
}

type Props = {
  piezas: PiezaActivaAjedrez[];
  piezasComiendose: PiezaComiendoseAjedrez[];
  seleccion: Casilla | null;
  destinosLegales: Casilla[];
  enJaque: Casilla | null;
  onTocarCasilla: (fila: number, col: number) => void;
  tamano: number;
  /** Da vuelta el tablero, para que cada jugador tenga sus piezas abajo. */
  girado?: boolean;
  /** Qué lado juega con blancas: el que empezó la partida. */
  blancas?: 1 | 2;
};

/**
 * El tablero en sí: 64 casillas tocables de fondo + las piezas encima,
 * animadas por separado — mismo patrón que `TableroDamas`.
 */
export function TableroAjedrez({
  piezas,
  piezasComiendose,
  seleccion,
  destinosLegales,
  enJaque,
  onTocarCasilla,
  tamano,
  girado = false,
  blancas = 1,
}: Props) {
  const { colors } = useTheme();
  const interior = tamano - GROSOR_MARCO * 2;
  const celda = interior / 8;
  // Sólo cambia dónde se dibuja: tocar y validar sigue usando la casilla real.
  const ver = (n: number) => (girado ? 7 - n : n);
  // Vistas desde las blancas, las columnas van de la "a" a la "h" (dama a la
  // izquierda del rey); desde las negras, al revés.
  const soyBlancas = (girado ? 1 : 2) === blancas;
  const verCol = (n: number) => (soyBlancas ? n : 7 - n);
  const color = (lado: 1 | 2): 1 | 2 => (lado === blancas ? 1 : 2);

  const esDestino = (f: number, c: number) => destinosLegales.some((d) => d.fila === f && d.col === c);
  const esSeleccion = (f: number, c: number) => seleccion?.fila === f && seleccion?.col === c;
  const esJaque = (f: number, c: number) => enJaque?.fila === f && enJaque?.col === c;

  return (
    <Marco tamano={tamano} color="#5B3520">
      <View style={[styles.tablero, { width: interior, height: interior }]}>
      {Array.from({ length: 8 }, (_, f) =>
        Array.from({ length: 8 }, (_, c) => {
          // La esquina de abajo a la izquierda es siempre oscura.
          const oscura = (ver(f) + verCol(c)) % 2 === 1;
          return (
            <Pressable
              key={`${f}-${c}`}
              onPress={() => onTocarCasilla(f, c)}
              style={[
                styles.casilla,
                {
                  width: celda,
                  height: celda,
                  left: verCol(c) * celda,
                  top: ver(f) * celda,
                  backgroundColor: oscura ? '#6F8B57' : '#EEEFD6',
                },
                esSeleccion(f, c) && { borderWidth: 3, borderColor: colors.primary },
                esJaque(f, c) && { borderWidth: 3, borderColor: colors.danger },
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
        <PiezaAjedrez
          key={p.id}
          fila={ver(p.fila)}
          col={verCol(p.col)}
          lado={color(p.lado)}
          tipo={p.tipo}
          tamano={celda}
          resaltada={esSeleccion(p.fila, p.col)}
        />
      ))}
      {piezasComiendose.map((p) => (
        <PiezaComida
          key={p.id}
          fila={ver(p.fila)}
          col={verCol(p.col)}
          lado={color(p.lado)}
          tipo={p.tipo}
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
