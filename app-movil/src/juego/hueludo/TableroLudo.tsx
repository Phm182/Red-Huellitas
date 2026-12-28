import React from 'react';
import { View } from 'react-native';
import Svg, { Circle, Defs, LinearGradient, Path, RadialGradient, Rect, Stop } from 'react-native-svg';
import { matiz } from '../comun/volumen';

/**
 * Geometría del tablero de HueLudo: una grilla de 15x15 casillas. Cada
 * función acá espeja EXACTAMENTE la numeración del backend
 * (`inc/funciones/ludo.php`) — jugador 0 entra en la absoluta 0, cada
 * jugador siguiente 13 casillas después, y el camino da (casi) toda la
 * vuelta al anillo de 52 antes de doblar hacia el tramo final propio.
 */

export const COLOR_JUGADOR: [string, string, string, string] = [
  '#E8577E', // jugador 0 (rojo) — arranca abajo a la izquierda
  '#4CC3A5', // jugador 1 (verde) — arriba a la izquierda
  '#5B9AD6', // jugador 2 (azul) — arriba a la derecha
  '#E8A54C', // jugador 3 (amarillo) — abajo a la derecha
];

const ENTRADA_POR_JUGADOR = 13;

/** Las 52 casillas del camino compartido, en orden, arrancando en la entrada del jugador 0. */
const PATH: [number, number][] = [
  [6, 1], [6, 2], [6, 3], [6, 4], [6, 5],
  [5, 6], [4, 6], [3, 6], [2, 6], [1, 6], [0, 6],
  [0, 7],
  [0, 8],
  [1, 8], [2, 8], [3, 8], [4, 8], [5, 8],
  [6, 9], [6, 10], [6, 11], [6, 12], [6, 13], [6, 14],
  [7, 14],
  [8, 14],
  [8, 13], [8, 12], [8, 11], [8, 10], [8, 9],
  [9, 8], [10, 8], [11, 8], [12, 8], [13, 8], [14, 8],
  [14, 7],
  [14, 6],
  [13, 6], [12, 6], [11, 6], [10, 6], [9, 6],
  [8, 5], [8, 4], [8, 3], [8, 2], [8, 1], [8, 0],
  [7, 0],
];

/** El tramo final privado de cada jugador (6 casillas, relativa 51-56), camino al centro. */
const TRAMO_FINAL: [number, number][][] = [
  [[7, 1], [7, 2], [7, 3], [7, 4], [7, 5], [7, 6]],
  [[1, 7], [2, 7], [3, 7], [4, 7], [5, 7], [6, 7]],
  [[7, 13], [7, 12], [7, 11], [7, 10], [7, 9], [7, 8]],
  [[13, 7], [12, 7], [11, 7], [10, 7], [9, 7], [8, 7]],
];

/** 4 lugares por jugador dentro de su corral, para cuando la ficha está en pos=-1. */
const CORRAL: [number, number][][] = [
  [[1, 1], [1, 4], [4, 1], [4, 4]],
  [[1, 10], [1, 13], [4, 10], [4, 13]],
  [[10, 10], [10, 13], [13, 10], [13, 13]],
  [[10, 1], [10, 4], [13, 1], [13, 4]],
];

const CENTRO: [number, number] = [7, 7];

/** Casilla (fila, col en la grilla de 15) de una ficha, según su posición relativa a SU jugador. */
export function celdaDeFicha(jugador: number, posRelativa: number, num: number): [number, number] {
  if (posRelativa === -1) {
    return CORRAL[jugador][num];
  }
  if (posRelativa <= 50) {
    const abs = (jugador * ENTRADA_POR_JUGADOR + posRelativa) % 52;
    return PATH[abs];
  }
  if (posRelativa <= 56) {
    return TRAMO_FINAL[jugador][posRelativa - 51];
  }
  return CENTRO;
}

/** Si una posición absoluta del camino compartido es casilla segura (no se puede capturar ahí). */
export function esCasillaSeguraAbs(absoluta: number): boolean {
  for (let j = 0; j < 4; j++) {
    const entrada = j * ENTRADA_POR_JUGADOR;
    if (absoluta === entrada || absoluta === (entrada + 8) % 52) return true;
  }
  return false;
}

const SAFE_ABS = new Set(Array.from({ length: 52 }, (_, i) => i).filter(esCasillaSeguraAbs));
const SAFE_CELLS = new Set(Array.from(SAFE_ABS).map((abs) => PATH[abs].join(',')));

/** De las 8 casillas seguras, las de offset 0 (entrada de cada jugador) son
 * "Corona" en HueLudo Real y las de offset 8 son "Pluma" — mismo par que ya
 * usa `ludoroyal.php::RH_LUDOROYAL_CORONAS_REL` para el salto de checkpoint,
 * alternando Corona/Pluma alrededor del anillo. */
const CORONA_ABS = new Set([0, 13, 26, 39]);
const PLUMA_ABS = new Set([8, 21, 34, 47]);

/** Corona: silueta simple de 3 puntas sobre una base. */
const CROWN_PATH = 'M-6,4 L-6,-2 L-2.4,1.4 L0,-4 L2.4,1.4 L6,-2 L6,4 Z';
/** Pluma: óvalo alargado con el nervio central, inclinado como una pluma real. */
const FEATHER_PATH = 'M0,-6 C3.4,-4 3.4,4 0,7 C-3.4,4 -3.4,-4 0,-6 Z M0,-6 L0,7';

type Props = { tamano: number; variante?: 'clasico' | 'royal' };

/** El fondo estático del tablero: corrales, camino, tramos finales y centro. Las fichas se dibujan aparte, encima. */
export function TableroLudo({ tamano, variante = 'clasico' }: Props) {
  const cell = tamano / 15;

  return (
    <View
      style={{
        width: tamano,
        height: tamano,
        borderRadius: 14,
        overflow: 'hidden',
        boxShadow: '0px 6px 14px rgba(0,0,0,0.3)',
      }}
    >
      <Svg width={tamano} height={tamano} viewBox="0 0 300 300">
        <Defs>
          {COLOR_JUGADOR.map((c, i) => (
            <React.Fragment key={c}>
              <LinearGradient id={`corral${i}`} x1="0" y1="0" x2="1" y2="1">
                <Stop offset="0" stopColor={matiz(c, 0.35)} />
                <Stop offset="1" stopColor={matiz(c, -0.18)} />
              </LinearGradient>
              <RadialGradient id={`hoyo${i}`} cx="50%" cy="65%" r="60%">
                <Stop offset="0" stopColor={matiz(c, 0.35)} />
                <Stop offset="1" stopColor={matiz(c, -0.45)} />
              </RadialGradient>
            </React.Fragment>
          ))}
          <LinearGradient id="maderaLudo" x1="0" y1="0" x2="1" y2="1">
            <Stop offset="0" stopColor="#F9EED6" />
            <Stop offset="1" stopColor="#E2CDA2" />
          </LinearGradient>
        </Defs>
        <Rect x={0} y={0} width={300} height={300} fill="url(#maderaLudo)" />

        {/* Corrales de salida, uno por jugador, en cada esquina. */}
        {[
          [0, 0],
          [0, 9],
          [9, 9],
          [9, 0],
        ].map(([r, c], jugador) => (
          <React.Fragment key={`corral-${jugador}`}>
            <Rect
              x={c * 20}
              y={r * 20}
              width={120}
              height={120}
              rx={12}
              fill={`url(#corral${jugador})`}
            />
            {/* Escalón hacia la zona de fichas. */}
            <Rect x={c * 20 + 14} y={r * 20 + 11} width={92} height={92} rx={10} fill={matiz(COLOR_JUGADOR[jugador], -0.45)} />
            <Rect
              x={c * 20 + 14}
              y={r * 20 + 14}
              width={92}
              height={92}
              rx={10}
              fill="#FDF7E8"
            />
            {CORRAL[jugador].map(([cr, cc], i) => (
              <Circle
                key={`corral-slot-${jugador}-${i}`}
                cx={cc * 20 + 10}
                cy={cr * 20 + 10}
                r={9}
                fill={`url(#hoyo${jugador})`}
              />
            ))}
          </React.Fragment>
        ))}

        {/* Camino compartido: una casilla por índice del anillo de 52. */}
        {PATH.map(([r, c], i) => (
          <Rect key={`canto-${i}`} x={c * 20 + 1} y={r * 20 + 3} width={18} height={18} rx={3} fill="#A98A56" />
        ))}
        {PATH.map(([r, c], i) => (
          <Rect
            rx={3}
            key={`path-${i}`}
            x={c * 20 + 1}
            y={r * 20 + 1}
            width={18}
            height={18}
            fill={SAFE_CELLS.has(`${r},${c}`) ? '#FFDF8E' : '#FFFBF0'}
            stroke="#CDB88D"
            strokeWidth={1}
          />
        ))}
        {Array.from(SAFE_ABS).map((abs) => {
          const [r, c] = PATH[abs];
          const cx = c * 20 + 10;
          const cy = r * 20 + 10;
          if (variante !== 'royal') {
            return <Circle key={`safe-${abs}`} cx={cx} cy={cy} r={3.5} fill="#D9A32B" opacity={0.6} />;
          }
          const esCorona = CORONA_ABS.has(abs);
          const esPluma = PLUMA_ABS.has(abs);
          return (
            <React.Fragment key={`safe-${abs}`}>
              <Circle
                cx={cx}
                cy={cy}
                r={7.5}
                fill={esCorona ? '#FFE9A8' : '#CDEDF6'}
                stroke={esCorona ? '#D9A32B' : '#2E7D9A'}
                strokeWidth={0.8}
              />
              {esCorona ? (
                <Path d={CROWN_PATH} transform={`translate(${cx}, ${cy + 1})`} fill="#B8860B" />
              ) : esPluma ? (
                <Path
                  d={FEATHER_PATH}
                  transform={`translate(${cx}, ${cy})`}
                  fill="#CDEDF6"
                  stroke="#2E7D9A"
                  strokeWidth={0.9}
                />
              ) : null}
            </React.Fragment>
          );
        })}

        {/* Tramos finales, un carril de color por jugador. */}
        {TRAMO_FINAL.map((celdas, jugador) =>
          celdas.map(([r, c], i) => (
            <Rect
              key={`tramo-${jugador}-${i}`}
              x={c * 20 + 1}
              y={r * 20 + 1}
              width={18}
              height={18}
              rx={3}
              fill={`url(#corral${jugador})`}
              stroke={matiz(COLOR_JUGADOR[jugador], -0.35)}
              strokeWidth={0.8}
            />
          ))
        )}

        {/* Centro: 4 triángulos de color apuntando al medio, la meta. */}
        {['M120 120 L120 180 L150 150 Z', 'M120 120 L180 120 L150 150 Z', 'M180 120 L180 180 L150 150 Z', 'M120 180 L180 180 L150 150 Z'].map(
          (d, jugador) => (
            <Path key={d} d={d} fill={`url(#corral${jugador})`} stroke="#FDF7E8" strokeWidth={1.5} />
          )
        )}
        <Circle cx={150} cy={152} r={13} fill="#9A6A12" />
        <Circle cx={150} cy={149} r={13} fill="#FFD166" stroke="#FFF1C2" strokeWidth={1.5} />
      </Svg>
    </View>
  );
}

export { CENTRO, CORRAL, PATH, TRAMO_FINAL };
