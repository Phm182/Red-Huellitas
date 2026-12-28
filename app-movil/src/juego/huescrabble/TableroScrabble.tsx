import React, { useEffect } from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { TableroScrabbleGrid } from '../../types/hueplay';
import { fonts } from '../../theme/typography';
import Animated, { useAnimatedStyle, useSharedValue, withSpring } from 'react-native-reanimated';
import { Baldosa, GROSOR_MARCO, Marco } from '../comun/volumen';
import { useTheme } from '../../theme/ThemeProvider';
import { RH_SCRABBLE_COLOR_PREMIO, RH_SCRABBLE_LAYOUT, RH_SCRABBLE_VALORES } from './constantes';

/** Una ficha puesta este mismo turno, todavía sin confirmar (`Jugar`). */
export interface FichaPendiente {
  fila: number;
  col: number;
  letra: string;
  esComodin: boolean;
  /** Índice en el atril de donde salió — para poder devolverla si se destoca. */
  indiceAtril: number;
}

type Props = {
  tablero: TableroScrabbleGrid;
  pendientes: FichaPendiente[];
  /** Si hay una ficha del atril armada, lista para colocarse en el próximo toque. */
  hayFichaArmada: boolean;
  onTocarCasilla: (fila: number, col: number) => void;
  tamano: number;
};

/**
 * El tablero de HueScrabble: 15x15, celdas con color de premio (o vacías) y
 * las fichas ya confirmadas + las pendientes de este turno (con un borde
 * distinto para diferenciarlas) encima.
 */
export function TableroScrabble({ tablero, pendientes, hayFichaArmada, onTocarCasilla, tamano }: Props) {
  const { colors } = useTheme();
  const interior = tamano - GROSOR_MARCO * 2;
  const celda = interior / 15;

  const pendienteEn = (f: number, c: number) => pendientes.find((p) => p.fila === f && p.col === c);

  return (
    <Marco tamano={tamano} color="#5B3520">
    <View style={[styles.tablero, { width: interior, height: interior }]}>
      {Array.from({ length: 15 }, (_, f) =>
        Array.from({ length: 15 }, (_, c) => {
          const confirmada = tablero[f][c];
          const pendiente = pendienteEn(f, c);
          const premio = RH_SCRABBLE_LAYOUT[f][c];
          const colorPremio = RH_SCRABBLE_COLOR_PREMIO[premio];
          const vacia = !confirmada && !pendiente;

          return (
            <Pressable
              key={`${f}-${c}`}
              onPress={() => onTocarCasilla(f, c)}
              disabled={!!confirmada}
              style={[
                styles.casilla,
                {
                  width: celda,
                  height: celda,
                  left: c * celda,
                  top: f * celda,
                  backgroundColor: colorPremio.fondo,
                  // Hundidas: sombra arriba y a la izquierda, luz abajo y a la derecha.
                  borderTopColor: 'rgba(0,0,0,0.28)',
                  borderLeftColor: 'rgba(0,0,0,0.20)',
                  borderBottomColor: 'rgba(255,255,255,0.5)',
                  borderRightColor: 'rgba(255,255,255,0.4)',
                  borderWidth: 1,
                  opacity: hayFichaArmada && vacia ? 0.82 : 1,
                },
              ]}
            >
              {vacia && colorPremio.label ? (
                <Text style={[styles.labelPremio, { color: colorPremio.texto, fontSize: Math.max(7, celda * 0.28) }]}>
                  {colorPremio.label}
                </Text>
              ) : null}
              {confirmada ? (
                <FichaTablero
                  letra={confirmada.letra}
                  valor={confirmada.comodin ? null : confirmada.valor}
                  celda={celda}
                />
              ) : pendiente ? (
                <FichaTablero
                  letra={pendiente.letra}
                  valor={pendiente.esComodin ? null : RH_SCRABBLE_VALORES[pendiente.letra] ?? 0}
                  celda={celda}
                  borde={colors.primary}
                />
              ) : null}
            </Pressable>
          );
        })
      )}
    </View>
    </Marco>
  );
}

/** Una ficha apoyada en el tablero. Entra cayendo. */
const FichaTablero = React.memo(function FichaTablero({
  letra,
  valor,
  celda,
  borde,
}: {
  letra: string;
  valor: number | null;
  celda: number;
  borde?: string;
}) {
  const entra = useSharedValue(1);
  useEffect(() => {
    entra.value = withSpring(0, { damping: 12, stiffness: 240 });
  }, [entra]);
  const estilo = useAnimatedStyle(() => ({
    transform: [{ translateY: -entra.value * celda * 0.7 }, { scale: 1 + entra.value * 0.5 }],
  }));
  return (
    <Animated.View style={estilo}>
      <Baldosa
        color="#F3DFB4"
        canto="#A97F45"
        radio={celda * 0.16}
        grosor={celda * 0.11}
        borde={borde}
        style={{ width: celda - 1, height: celda - 1 }}
      >
        <Text style={[styles.letra, { fontSize: celda * 0.54, lineHeight: celda * 0.66 }]}>{letra}</Text>
        {valor !== null ? <Text style={[styles.valor, { fontSize: Math.max(6, celda * 0.24) }]}>{valor}</Text> : null}
      </Baldosa>
    </Animated.View>
  );
});

const styles = StyleSheet.create({
  tablero: { position: 'relative', backgroundColor: '#DCCFAE' },
  casilla: { position: 'absolute', alignItems: 'center', justifyContent: 'center' },
  labelPremio: { fontFamily: fonts.bodySemi },
  letra: { fontFamily: fonts.displaySemi, color: '#3A2E1F' },
  valor: { position: 'absolute', bottom: 1, right: 2, fontFamily: fonts.bodySemi, color: '#6B5A3E' },
});
