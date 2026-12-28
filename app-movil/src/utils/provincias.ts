/**
 * Punto aproximado (capital) de cada provincia. Es la salida para quien no
 * puede o no quiere dar el GPS al registrarse: sin esto no había forma de
 * terminar el registro.
 */
export const PROVINCIAS: { nombre: string; lat: number; lng: number }[] = [
  { nombre: 'Ciudad de Buenos Aires', lat: -34.6037, lng: -58.3816 },
  { nombre: 'Buenos Aires', lat: -34.9205, lng: -57.9536 },
  { nombre: 'Catamarca', lat: -28.4696, lng: -65.7852 },
  { nombre: 'Chaco', lat: -27.4606, lng: -58.9839 },
  { nombre: 'Chubut', lat: -43.3002, lng: -65.1023 },
  { nombre: 'Córdoba', lat: -31.4201, lng: -64.1888 },
  { nombre: 'Corrientes', lat: -27.4692, lng: -58.8306 },
  { nombre: 'Entre Ríos', lat: -31.7319, lng: -60.5238 },
  { nombre: 'Formosa', lat: -26.1849, lng: -58.1731 },
  { nombre: 'Jujuy', lat: -24.1858, lng: -65.2995 },
  { nombre: 'La Pampa', lat: -36.6202, lng: -64.2906 },
  { nombre: 'La Rioja', lat: -29.4131, lng: -66.8558 },
  { nombre: 'Mendoza', lat: -32.8895, lng: -68.8458 },
  { nombre: 'Misiones', lat: -27.3671, lng: -55.8961 },
  { nombre: 'Neuquén', lat: -38.9516, lng: -68.0591 },
  { nombre: 'Río Negro', lat: -40.8135, lng: -62.9967 },
  { nombre: 'Salta', lat: -24.7829, lng: -65.4232 },
  { nombre: 'San Juan', lat: -31.5375, lng: -68.5364 },
  { nombre: 'San Luis', lat: -33.3017, lng: -66.3378 },
  { nombre: 'Santa Cruz', lat: -51.6226, lng: -69.2181 },
  { nombre: 'Santa Fe', lat: -31.6333, lng: -60.7 },
  { nombre: 'Santiago del Estero', lat: -27.7834, lng: -64.2642 },
  { nombre: 'Tierra del Fuego', lat: -54.8019, lng: -68.303 },
  { nombre: 'Tucumán', lat: -26.8083, lng: -65.2176 },
];
