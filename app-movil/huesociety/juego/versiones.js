// Versión de cada archivo de datos, para que el teléfono los guarde y solo baje de nuevo los que cambian, y en qué
// carpeta está cada cosa: los animales, sus retratos y los sonidos son los mismos de HueGotchi. Lo completa armar.mjs.
const VER={}, RAIZ={};
export const con=u=>{const i=u.indexOf('/'), c=u.slice(0,i), p=(RAIZ[c]||c)+u.slice(i); return VER[u]?`${p}?v=${VER[u]}`:p};
