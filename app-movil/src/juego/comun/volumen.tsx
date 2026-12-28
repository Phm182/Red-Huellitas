import { LinearGradient } from 'expo-linear-gradient';
import React, { useEffect, useRef } from 'react';
import { StyleProp, StyleSheet, View, ViewStyle } from 'react-native';
import Animated, {
  Easing,
  runOnJS,
  useAnimatedStyle,
  useSharedValue,
  withSequence,
  withSpring,
  withTiming,
} from 'react-native-reanimated';
import Svg, { Circle, Defs, Ellipse, RadialGradient, Stop } from 'react-native-svg';

/**
 * Las piezas con cuerpo de HuePlay: todo lo que se apoya en un tablero sale de
 * acá, para que la luz venga siempre del mismo lado (arriba a la izquierda).
 */

/** Mezcla `hex` con blanco (f > 0) o negro (f < 0). */
export function matiz(hex: string, f: number): string {
  const n = parseInt(hex.slice(1), 16);
  const meta = f > 0 ? 255 : 0;
  const k = Math.abs(f);
  const canal = (v: number) => Math.round(v + (meta - v) * k);
  const r = canal((n >> 16) & 255);
  const g = canal((n >> 8) & 255);
  const b = canal(n & 255);
  return `#${((1 << 24) + (r << 16) + (g << 8) + b).toString(16).slice(1)}`;
}

/** Un disco macizo visto apenas desde arriba: canto, cara con luz y ranura. `children` va sobre la cara (viewBox 100). */
export function Disco({
  color,
  tamano,
  ranura = true,
  children,
}: {
  color: string;
  tamano: number;
  ranura?: boolean;
  children?: React.ReactNode;
}) {
  const id = `disco${color.slice(1)}`;
  return (
    <Svg width={tamano} height={tamano} viewBox="0 0 100 100">
      <Defs>
        <RadialGradient id={id} cx="36%" cy="26%" r="80%">
          <Stop offset="0" stopColor={matiz(color, 0.5)} />
          <Stop offset="0.45" stopColor={color} />
          <Stop offset="1" stopColor={matiz(color, -0.28)} />
        </RadialGradient>
      </Defs>
      <Circle cx="50" cy="55" r="39" fill={matiz(color, -0.55)} />
      <Circle cx="50" cy="47" r="39" fill={`url(#${id})`} />
      {ranura ? (
        <>
          <Circle cx="50" cy="48" r="28" fill="none" stroke={matiz(color, 0.45)} strokeWidth="2" opacity={0.6} />
          <Circle cx="50" cy="46.5" r="28" fill="none" stroke={matiz(color, -0.5)} strokeWidth="2.4" opacity={0.75} />
        </>
      ) : null}
      {children}
      <Ellipse cx="37" cy="24" rx="15" ry="6" fill="#FFFFFF" opacity={0.38} transform="rotate(-28 37 24)" />
    </Svg>
  );
}

/** Marco de madera alrededor de un tablero cuadrado. Los hijos ocupan `interior`. */
export const GROSOR_MARCO = 9;
export function Marco({
  tamano,
  alto,
  color = '#6E4327',
  children,
}: {
  tamano: number;
  alto?: number;
  color?: string;
  children: React.ReactNode;
}) {
  return (
    <View style={[styles.marcoSombra, { width: tamano, height: alto ?? tamano }]}>
      <LinearGradient
        colors={[matiz(color, 0.35), color, matiz(color, -0.4)]}
        locations={[0, 0.4, 1]}
        start={{ x: 0, y: 0 }}
        end={{ x: 1, y: 1 }}
        style={[StyleSheet.absoluteFill, styles.marco]}
      />
      <View style={[styles.marcoHueco, { borderColor: matiz(color, -0.55) }]}>{children}</View>
      {/* Sombra que el marco tira sobre el tablero. */}
      <View style={styles.marcoLuz} pointerEvents="none">
        <LinearGradient colors={['rgba(0,0,0,0.30)', 'rgba(0,0,0,0)']} style={styles.sombraArriba} />
        <LinearGradient
          colors={['rgba(0,0,0,0.22)', 'rgba(0,0,0,0)']}
          start={{ x: 0, y: 0 }}
          end={{ x: 1, y: 0 }}
          style={styles.sombraIzquierda}
        />
      </View>
    </View>
  );
}

/** Una pieza rectangular con canto: fichas de Rummy y Scrabble, cartas, teclas, casillas en relieve. */
export function Baldosa({
  color,
  canto,
  radio = 8,
  grosor = 3,
  hundida = false,
  borde,
  style,
  children,
}: {
  color: string;
  /** Color del costado; si no se pasa, el mismo más oscuro. */
  canto?: string;
  radio?: number;
  grosor?: number;
  /** Apretada: la cara baja hasta casi tapar el canto. */
  hundida?: boolean;
  borde?: string;
  style?: StyleProp<ViewStyle>;
  children?: React.ReactNode;
}) {
  const alto = hundida ? 1 : grosor;
  return (
    <View
      style={[
        { borderRadius: radio, backgroundColor: canto ?? matiz(color, -0.38), paddingBottom: alto, paddingTop: grosor - alto },
        style,
      ]}
    >
      <LinearGradient
        colors={[matiz(color, 0.28), color, matiz(color, -0.08)]}
        locations={[0, 0.45, 1]}
        style={[styles.cara, { borderRadius: radio, borderColor: borde ?? matiz(color, 0.35), borderWidth: borde ? 2 : 1 }]}
      >
        {children}
      </LinearGradient>
    </View>
  );
}

/**
 * Mueve una pieza por un tablero de casillas cuadradas: se levanta, viaja y se
 * apoya, mientras su sombra queda en el piso y se separa. Elegida, queda en el
 * aire.
 */
export function PiezaMovil({
  fila,
  col,
  tamano,
  elegida = false,
  children,
}: {
  fila: number;
  col: number;
  tamano: number;
  elegida?: boolean;
  children: React.ReactNode;
}) {
  const x = useSharedValue(col * tamano);
  const y = useSharedValue(fila * tamano);
  const alto = useSharedValue(0);
  const lugar = useRef({ fila, col });

  useEffect(() => {
    const seMovio = lugar.current.fila !== fila || lugar.current.col !== col;
    lugar.current = { fila, col };
    const viaje = { duration: seMovio ? 300 : 0, easing: Easing.inOut(Easing.cubic) };
    x.value = withTiming(col * tamano, viaje);
    y.value = withTiming(fila * tamano, viaje);
    if (seMovio) {
      alto.value = withSequence(
        withTiming(1, { duration: 150, easing: Easing.out(Easing.quad) }),
        withTiming(0, { duration: 170, easing: Easing.in(Easing.quad) })
      );
    }
  }, [fila, col, tamano, x, y, alto]);

  useEffect(() => {
    alto.value = withSpring(elegida ? 0.7 : 0, { damping: 13, stiffness: 240 });
  }, [elegida, alto]);

  const estiloLugar = useAnimatedStyle(() => ({
    transform: [{ translateX: x.value }, { translateY: y.value }],
    zIndex: alto.value > 0.05 ? 5 : 1,
  }));
  const estiloPieza = useAnimatedStyle(() => ({
    transform: [{ translateY: -alto.value * tamano * 0.2 }, { scale: 1 + alto.value * 0.14 }],
  }));
  const estiloSombra = useAnimatedStyle(() => ({
    opacity: 0.34 - alto.value * 0.14,
    transform: [
      { translateX: alto.value * tamano * 0.1 },
      { translateY: alto.value * tamano * 0.08 },
      { scale: 1 + alto.value * 0.12 },
    ],
  }));

  return (
    <Animated.View style={[styles.pieza, { width: tamano, height: tamano }, estiloLugar]} pointerEvents="none">
      <Animated.View
        style={[
          styles.sombra,
          { width: tamano * 0.74, height: tamano * 0.4, borderRadius: tamano, left: tamano * 0.17, top: tamano * 0.56 },
          estiloSombra,
        ]}
      />
      <Animated.View style={estiloPieza}>{children}</Animated.View>
    </Animated.View>
  );
}

/** Una pieza que se come: salta, gira y se achica hasta desaparecer. Avisa al terminar. */
export function PiezaQueSale({
  fila,
  col,
  tamano,
  onTerminada,
  children,
}: {
  fila: number;
  col: number;
  tamano: number;
  onTerminada: () => void;
  children: React.ReactNode;
}) {
  const p = useSharedValue(0);

  useEffect(() => {
    p.value = withTiming(1, { duration: 380, easing: Easing.in(Easing.quad) }, (terminado) => {
      if (terminado) runOnJS(onTerminada)();
    });
    // Una sola vez, al montar: vive sólo mientras dura la animación.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const estilo = useAnimatedStyle(() => ({
    opacity: 1 - p.value * p.value,
    transform: [
      { translateY: -Math.sin(p.value * Math.PI) * tamano * 0.5 },
      { rotate: `${p.value * 80}deg` },
      { scale: 1 - p.value * 0.7 },
    ],
  }));

  return (
    <Animated.View
      style={[styles.pieza, { width: tamano, height: tamano, left: col * tamano, top: fila * tamano, zIndex: 6 }, estilo]}
      pointerEvents="none"
    >
      {children}
    </Animated.View>
  );
}

/** Dónde se puede jugar: un hoyito con luz, en vez de un punto pintado. */
export function MarcaDestino({ color, tamano }: { color: string; tamano: number }) {
  const latido = useSharedValue(0.85);
  useEffect(() => {
    latido.value = withSpring(1, { damping: 6, stiffness: 120 });
  }, [latido]);
  const estilo = useAnimatedStyle(() => ({ transform: [{ scale: latido.value }] }));
  return (
    <Animated.View
      style={[
        { width: tamano, height: tamano, borderRadius: tamano, backgroundColor: color, borderColor: 'rgba(255,255,255,0.75)', borderWidth: 2 },
        styles.marca,
        estilo,
      ]}
    />
  );
}

const styles = StyleSheet.create({
  marcoSombra: {
    borderRadius: 14,
    backgroundColor: '#3A2212',
    shadowColor: '#000',
    shadowOpacity: 0.3,
    shadowRadius: 10,
    shadowOffset: { width: 0, height: 6 },
    elevation: 8,
  },
  marco: { borderRadius: 14 },
  marcoHueco: {
    position: 'absolute',
    top: GROSOR_MARCO - 2,
    left: GROSOR_MARCO - 2,
    right: GROSOR_MARCO - 2,
    bottom: GROSOR_MARCO - 2,
    borderWidth: 2,
    borderRadius: 5,
  },
  marcoLuz: {
    position: 'absolute',
    top: GROSOR_MARCO,
    left: GROSOR_MARCO,
    right: GROSOR_MARCO,
    bottom: GROSOR_MARCO,
  },
  sombraArriba: { position: 'absolute', top: 0, left: 0, right: 0, height: 9 },
  sombraIzquierda: { position: 'absolute', top: 0, left: 0, bottom: 0, width: 7 },
  cara: { flex: 1, alignItems: 'center', justifyContent: 'center', overflow: 'hidden' },
  pieza: { position: 'absolute', top: 0, left: 0 },
  sombra: { position: 'absolute', backgroundColor: '#000' },
  marca: { opacity: 0.9 },
});
