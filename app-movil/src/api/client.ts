import { Platform } from 'react-native';
import { avisarObjetivos, ObjetivoNuevo } from '../utils/avisoObjetivos';
import { ApiResponse } from '../types';

/**
 * Backend PHP.
 * - Navegador en localhost → siempre XAMPP local (ignora bitflow del .env.production).
 * - Sitio hosteado → mismo origen /inc.
 * - Nativo → EXPO_PUBLIC_API_URL del .env.
 */
function getApiUrl(): string {
  if (Platform.OS === 'web' && typeof window !== 'undefined' && window.location?.hostname) {
    const host = window.location.hostname;
    if (host === 'localhost' || host === '127.0.0.1') {
      return 'http://localhost/Red%20Huellitas/inc';
    }
    // Web export en el hosting: PHP vive en /inc del mismo dominio.
    if (host.includes('bitflow.com.ar') || host.includes('redhuellitas')) {
      return `${window.location.origin}/inc`;
    }
  }

  const fromEnv = process.env.EXPO_PUBLIC_API_URL?.replace(/\/$/, '');
  if (fromEnv) {
    // Se puede poner la raíz del sitio; el backend PHP vive en /inc.
    return fromEnv.endsWith('/inc') ? fromEnv : `${fromEnv}/inc`;
  }
  return 'http://localhost/Red%20Huellitas/inc';
}

/**
 * Reintenta una sola vez si `fetch` nunca recibió respuesta (status 0: sin
 * red, DNS, o el socket se cortó a mitad de camino).
 *
 * Pensado sobre todo para subidas de foto/video de historias/HueTube/
 * publicaciones: son las más largas y las más expuestas a un corte
 * momentáneo de wifi/datos a mitad de la transferencia. En nativo, RN arma
 * el archivo como `{uri, name, type}` — el bridge lo relee del disco por su
 * URI en cada `fetch()`, no lo consume una sola vez, así que reintentar con
 * el mismo FormData es seguro. Si el segundo intento también falla, ahí sí
 * es un problema real (sin conexión de verdad, o el servidor caído) y se
 * deja subir el error.
 */
async function fetchConReintento(url: string, init: RequestInit): Promise<Response> {
  // Se reintentan las lecturas y las subidas de archivos (el caso de arriba).
  // Los demás POST no: uno que falló pudo haber llegado igual (se cortó la
  // respuesta, no el envío) y repetirlo duplicaba mensajes y compras.
  const esLectura = (init.method ?? 'GET') === 'GET';
  const esSubida = init.body instanceof FormData;
  // Subir fotos o videos puede tardar minutos (la moderación automática corre en
  // el mismo pedido); el resto no tiene por qué dejar la pantalla colgada.
  const limiteMs = esSubida ? 300_000 : esLectura ? 30_000 : 90_000;

  let vencio = false;
  const intentar = async () => {
    const corte = new AbortController();
    const reloj = setTimeout(() => {
      vencio = true;
      corte.abort();
    }, limiteMs);
    try {
      return await fetch(url, { ...init, signal: corte.signal });
    } finally {
      clearTimeout(reloj);
    }
  };

  try {
    return await intentar();
  } catch (e) {
    if (!(esLectura || esSubida) || vencio) throw e;
    await new Promise((resolve) => setTimeout(resolve, 1500));
    return await intentar();
  }
}

let currentToken: string | null = null;

export function setApiToken(token: string | null) {
  currentToken = token;
}

interface RequestOptions {
  method?: 'GET' | 'POST';
  body?: Record<string, unknown> | FormData;
  auth?: boolean;
}

async function request<T>(path: string, options: RequestOptions = {}): Promise<ApiResponse<T>> {
  const { method = 'GET', body, auth = false } = options;
  const API_URL = getApiUrl();

  const headers: Record<string, string> = {};
  if (auth && currentToken) {
    headers.Authorization = `Bearer ${currentToken}`;
  }

  let url = `${API_URL}/${path}`;
  let requestBody: BodyInit | undefined;

  if (method === 'GET') {
    if (body && !(body instanceof FormData)) {
      url += `?${new URLSearchParams(body as Record<string, string>).toString()}`;
    }
  } else if (body instanceof FormData) {
    requestBody = body;
  } else if (body) {
    headers['Content-Type'] = 'application/x-www-form-urlencoded';
    requestBody = new URLSearchParams(body as Record<string, string>).toString();
  }

  let response: Response;
  try {
    response = await fetchConReintento(url, { method, headers, body: requestBody });
  } catch (e) {
    // La pista de XAMPP/Expo sólo le sirve a quien desarrolla en esta PC. A
    // cualquier otra persona (web publicada o app instalada) le llegaba ese
    // texto técnico, con la URL interna de la API, cada vez que se quedaba
    // sin conexión.
    const enDesarrolloLocal = API_URL.includes('//localhost') || API_URL.includes('//127.0.0.1');
    const hint = enDesarrolloLocal
      ? `No se pudo conectar con ${API_URL}. Si estás en la PC abrí http://localhost:8081 (Expo), no el sitio de bitflow. ¿XAMPP/Apache encendido?`
      : 'No pudimos conectarnos. Revisá tu conexión a internet y probá de nuevo.';
    // status: 0 = nunca hubo respuesta del servidor (sin red, timeout, DNS).
    // Importante distinguirlo de un 401 real: quien llama (ej. AuthProvider al
    // reabrir la app) no debe borrar una sesión válida sólo porque no hubo wifi.
    return { success: false, message: hint, data: null, status: 0 };
  }

  let json: ApiResponse<T>;
  try {
    // Hostinger/Windows a veces manda UTF-8 BOM (EF BB BF) delante del JSON.
    const raw = await response.text();
    const cleaned = raw.replace(/^\uFEFF/, '').trim();
    if (!cleaned) {
      return {
        success: false,
        message: 'El servidor no respondió bien. Probá de nuevo en un rato.',
        data: null,
        status: response.status,
      };
    }
    json = JSON.parse(cleaned) as ApiResponse<T>;
  } catch (e) {
    const hint =
      response.status === 413
        ? 'El archivo es demasiado grande para el servidor.'
        : response.status >= 500
          ? 'Tuvimos un problema en el servidor. Probá de nuevo en un rato.'
          : 'El servidor no respondió bien. Probá de nuevo en un rato.';
    // Igual que arriba: acá sí hubo respuesta del servidor (tenemos response.status
    // real), sólo que el body no se pudo parsear. Tampoco es un 401 de verdad.
    return { success: false, message: hint, data: null, status: response.status };
  }

  // HuePlay: si la respuesta trae objetivos recién cumplidos (partida, duelo,
  // reto del día…), se avisa desde acá y el cartel global los muestra.
  try {
    const d = json.data as { objetivosNuevos?: unknown; progreso?: { objetivosNuevos?: unknown } } | null;
    const nuevos = d?.objetivosNuevos ?? d?.progreso?.objetivosNuevos;
    if (Array.isArray(nuevos) && nuevos.length > 0) avisarObjetivos(nuevos as ObjetivoNuevo[]);
  } catch {
    // el aviso es un extra: nunca rompe la respuesta
  }

  return { ...json, status: response.status };
}

export const apiGet = <T>(path: string, params?: Record<string, unknown>, auth = false) =>
  request<T>(path, { method: 'GET', body: params, auth });

export const apiPost = <T>(path: string, body?: Record<string, unknown> | FormData, auth = false) =>
  request<T>(path, { method: 'POST', body, auth });

export function apiBaseUrl() {
  return getApiUrl();
}
