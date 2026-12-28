import React from 'react';
import Svg, { Circle, Defs, Ellipse, LinearGradient, Path, RadialGradient, Stop } from 'react-native-svg';
import { matiz } from '../comun/volumen';

/** Un peón de ludo parado: base, cuerpo torneado y cabeza redonda. */
export function Peon({ color, tamano }: { color: string; tamano: number }) {
  const id = color.slice(1);
  const linea = matiz(color, -0.55);
  return (
    <Svg width={tamano} height={tamano} viewBox="0 0 100 100">
      <Defs>
        <LinearGradient id={`cuerpo${id}`} x1="0" y1="0" x2="1" y2="0">
          <Stop offset="0" stopColor={matiz(color, 0.12)} />
          <Stop offset="0.3" stopColor={matiz(color, 0.5)} />
          <Stop offset="0.6" stopColor={color} />
          <Stop offset="1" stopColor={matiz(color, -0.4)} />
        </LinearGradient>
        <RadialGradient id={`cabeza${id}`} cx="35%" cy="28%" r="78%">
          <Stop offset="0" stopColor={matiz(color, 0.75)} />
          <Stop offset="0.45" stopColor={color} />
          <Stop offset="1" stopColor={matiz(color, -0.42)} />
        </RadialGradient>
      </Defs>
      <Ellipse cx="56" cy="89" rx="29" ry="8" fill="#000" opacity={0.26} />
      <Path d="M22 80 L22 86 C28 95 72 95 78 86 L78 80 Z" fill={linea} />
      <Ellipse cx="50" cy="80" rx="28" ry="9" fill={`url(#cuerpo${id})`} stroke={linea} strokeWidth="2" />
      <Path d="M43 40 C43 58 36 68 28 79 C38 85 62 85 72 79 C64 68 57 58 57 40 Z" fill={`url(#cuerpo${id})`} stroke={linea} strokeWidth="2" />
      <Circle cx="50" cy="28" r="18" fill={`url(#cabeza${id})`} stroke={linea} strokeWidth="2" />
      <Ellipse cx="43" cy="20" rx="6" ry="4" fill="#FFF" opacity={0.75} transform="rotate(-28 43 20)" />
    </Svg>
  );
}
