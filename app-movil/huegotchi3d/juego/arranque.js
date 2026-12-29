// Puente entre el juego y la pantalla de Red Huellitas que lo contiene (WebView en el teléfono, iframe en la web).
// El juego pide las cosas con un mensaje y espera la respuesta: así no maneja la sesión ni la dirección del servidor.
import {datosApp} from './estado.js';
const nativo=self.ReactNativeWebView, espera={}; let n=0;
const enviar=m=>{ m={huegotchi:1,...m}; nativo?nativo.postMessage(JSON.stringify(m)):parent.postMessage(m,'*') };
const pedir=(que,x={},seg=60)=>new Promise((ok,mal)=>{ const id=++n, r=setTimeout(()=>{delete espera[id]; mal(Error('sin respuesta'))},seg*1000); espera[id]=v=>{clearTimeout(r); delete espera[id]; ok(v)}; enviar({id,que,...x}) });
const recibir=m=>{ if(!m||m.huegotchi!==1) return; if(m.id) espera[m.id]?.(m.r); else if(m.que==='atras') self.HUE?.atras?self.HUE.atras():enviar({que:'volver'}) };
self.huegotchiRecibir=recibir; if(!nativo) addEventListener('message',e=>{if(e.source===parent) recibir(e.data)});
if(!nativo&&parent===self) location.replace('../');   // el juego vive adentro de la app
else {
  const h=await pedir('hola',{},20).catch(()=>({})); const s=document.documentElement.style; s.setProperty('--sa-arriba',(h.arriba||0)+'px'); s.setProperty('--sa-abajo',(h.abajo||0)+'px');
  self.HUE={idioma:h.idioma,mascotaId:h.mascotaId||null,datos:datosApp(pedir),volver:()=>enviar({que:'volver'})};
  try{ await import('./juego.js') }catch(e){ console.error(e); enviar({que:'falla'}) }
}
