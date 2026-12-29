// Versión de cada archivo de datos, para que el teléfono los guarde y solo baje de nuevo los que cambian. La completa armar.mjs.
const VER={};
export const con=u=>VER[u]?`${u}?v=${VER[u]}`:u;
