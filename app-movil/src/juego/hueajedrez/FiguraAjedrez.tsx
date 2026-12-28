import React from 'react';
import Svg, { Circle, Defs, Ellipse, G, LinearGradient, Path, Rect, Stop } from 'react-native-svg';

export type TipoPieza = 'P' | 'N' | 'B' | 'R' | 'Q' | 'K';

/** Marfil y ébano: luz, medio, sombra y contorno. */
const MADERA: Record<1 | 2, { luz: string; medio: string; sombra: string; linea: string; brillo: string }> = {
  1: { luz: '#FFFDF6', medio: '#F0E2C2', sombra: '#B8995F', linea: '#5E4724', brillo: '#FFFFFF' },
  2: { luz: '#7D6D64', medio: '#3B302B', sombra: '#120D0B', linea: '#080505', brillo: '#C9B8AE' },
};

/** Silueta torneada de cada pieza, sin la base (que es la misma para todas). */
const CUERPO: Record<TipoPieza, string> = {
  P: 'M43 45 C44 58 39 66 33 74 L67 74 C61 66 56 58 57 45 Z',
  R: 'M38 38 L62 38 C61 54 64 64 69 74 L31 74 C36 64 39 54 38 38 Z',
  N: 'M32 74 C32 60 44 55 47 45 C41 47 37 52 30 53 C24 53 21 47 25 42 C31 33 34 21 49 17 L51 9 L59 17 C73 24 77 46 70 74 Z',
  B: 'M43 47 C45 58 40 66 32 74 L68 74 C60 66 55 58 57 47 Z',
  Q: 'M40 44 C44 58 38 66 30 74 L70 74 C62 66 56 58 60 44 Z',
  K: 'M40 44 C43 58 38 66 30 74 L70 74 C62 66 57 58 60 44 Z',
};

function Remate({ tipo, relleno, linea }: { tipo: TipoPieza; relleno: string; linea: string }) {
  const comun = { fill: relleno, stroke: linea, strokeWidth: 2.2, strokeLinejoin: 'round' as const };
  switch (tipo) {
    case 'P':
      return (
        <G>
          <Ellipse cx="50" cy="46" rx="14" ry="4.5" {...comun} />
          <Circle cx="50" cy="31" r="13" {...comun} />
        </G>
      );
    case 'R':
      return (
        <G>
          <Path d="M29 18 L38 18 L38 25 L45 25 L45 18 L55 18 L55 25 L62 25 L62 18 L71 18 L71 34 L66 40 L34 40 L29 34 Z" {...comun} />
        </G>
      );
    case 'N':
      return (
        <G>
          <Path d="M59 20 C67 32 68 50 62 70" fill="none" stroke={linea} strokeWidth="2.2" opacity={0.6} />
          <Circle cx="43" cy="30" r="2.6" fill={linea} />
        </G>
      );
    case 'B':
      return (
        <G>
          <Path d="M50 14 C64 25 65 38 57 46 L43 46 C35 38 36 25 50 14 Z" {...comun} />
          <Path d="M54 23 L47 34" stroke={linea} strokeWidth="3" strokeLinecap="round" />
          <Ellipse cx="50" cy="48" rx="13" ry="4" {...comun} />
          <Circle cx="50" cy="11" r="4.5" {...comun} />
        </G>
      );
    case 'Q':
      return (
        <G>
          <Path d="M26 20 L38 32 L41 14 L50 30 L59 14 L62 32 L74 20 L63 46 L37 46 Z" {...comun} />
          {[[26, 18], [41, 12], [59, 12], [74, 18]].map(([x, y]) => (
            <Circle key={x} cx={x} cy={y} r="4" {...comun} />
          ))}
          <Ellipse cx="50" cy="47" rx="15" ry="4" {...comun} />
        </G>
      );
    case 'K':
      return (
        <G>
          <Path d="M46.5 4 L53.5 4 L53.5 9 L59 9 L59 15 L53.5 15 L53.5 23 L46.5 23 L46.5 15 L41 15 L41 9 L46.5 9 Z" {...comun} />
          <Path d="M33 28 C40 20 60 20 67 28 L62 45 L38 45 Z" {...comun} />
          <Ellipse cx="50" cy="46" rx="15" ry="4" {...comun} />
        </G>
      );
  }
}

/**
 * Una pieza de ajedrez torneada.
 *
 * Es un dibujo propio y no el símbolo de texto (♟): en muchos Android ese
 * carácter se reemplaza por un emoji y quedaba distinto del resto.
 */
export function FiguraAjedrez({ tipo, lado, tamano }: { tipo: TipoPieza; lado: 1 | 2; tamano: number }) {
  const c = MADERA[lado];
  const id = `ajedrez${lado}`;
  const relleno = `url(#${id})`;
  const comun = { fill: relleno, stroke: c.linea, strokeWidth: 2.2, strokeLinejoin: 'round' as const };
  return (
    <Svg width={tamano} height={tamano} viewBox="0 0 100 100">
      <Defs>
        <LinearGradient id={id} x1="0" y1="0" x2="1" y2="0.25">
          <Stop offset="0" stopColor={c.medio} />
          <Stop offset="0.3" stopColor={c.luz} />
          <Stop offset="0.6" stopColor={c.medio} />
          <Stop offset="1" stopColor={c.sombra} />
        </LinearGradient>
      </Defs>
      <Path d="M22 84 L22 90 C28 97 72 97 78 90 L78 84 Z" fill={c.sombra} stroke={c.linea} strokeWidth="2.2" />
      <Ellipse cx="50" cy="84" rx="28" ry="7" {...comun} />
      <Path d={CUERPO[tipo]} {...comun} />
      <Rect x="27" y="72" width="46" height="8" rx="4" {...comun} />
      <Remate tipo={tipo} relleno={relleno} linea={c.linea} />
      <Path d="M41 71 C44 64 46 58 46 52" fill="none" stroke={c.brillo} strokeWidth="3" strokeLinecap="round" opacity={0.6} />
    </Svg>
  );
}
