import * as Linking from 'expo-linking';
import { Platform } from 'react-native';

export type DestinoMapa = {
  direccion?: string | null;
  zona?: string | null;
  lat: number;
  lng: number;
};

export type AppMapa = 'google' | 'waze' | 'apple' | 'otra';

/** Apps que se ofrecen en cada plataforma. Google y Waze abren su web si no están instaladas. */
export function appsDeMapa(): AppMapa[] {
  if (Platform.OS === 'ios') return ['apple', 'google', 'waze'];
  if (Platform.OS === 'android') return ['google', 'waze', 'otra'];
  return ['google', 'waze'];
}

/**
 * La dirección escrita, si alcanza para encontrar el lugar.
 *
 * Tiene prioridad sobre las coordenadas porque éstas salen del GPS de quien
 * publicó (o del centro del barrio), no de la dirección: alguien puede cargar
 * la veterinaria desde su casa. Sin número no identifica un punto, y ahí sí
 * conviene el lugar guardado.
 */
function direccionBuscable({ direccion, zona }: DestinoMapa): string | null {
  const calle = direccion?.trim();
  if (!calle || !/\d/.test(calle)) return null;
  return [calle, zona?.trim()].filter(Boolean).join(', ');
}

export function urlMapaExterno(app: AppMapa, destino: DestinoMapa): string {
  const punto = `${destino.lat},${destino.lng}`;
  const texto = direccionBuscable(destino);
  const lugar = encodeURIComponent(texto ?? punto);

  switch (app) {
    case 'google':
      // "dir" sin origen: arranca en tu ubicación y muestra distancia y tiempo.
      return `https://www.google.com/maps/dir/?api=1&destination=${lugar}`;
    case 'waze':
      return texto
        ? `https://waze.com/ul?q=${lugar}&ll=${encodeURIComponent(punto)}`
        : `https://waze.com/ul?ll=${lugar}&navigate=yes`;
    case 'apple':
      return `https://maps.apple.com/?daddr=${lugar}`;
    case 'otra':
      // Android muestra acá su propio selector con las apps instaladas.
      return `geo:${punto}?q=${lugar}`;
  }
}

/** Devuelve false si no hay nada que pueda abrirlo. */
export async function abrirMapaExterno(app: AppMapa, destino: DestinoMapa): Promise<boolean> {
  const url = urlMapaExterno(app, destino);
  if (Platform.OS === 'web') {
    window.open(url, '_blank', 'noopener,noreferrer');
    return true;
  }
  try {
    // Sin `canOpenURL`: en Android 11+ da false para `geo:` si no se declara en el manifiesto.
    await Linking.openURL(url);
    return true;
  } catch {
    if (app !== 'otra') return false;
    return abrirMapaExterno('google', destino);
  }
}
