// Puente entre el juego y la pantalla de Red Huellitas que lo contiene (WebView en el teléfono, iframe en la web).
// El juego pide las cosas con un mensaje y espera la respuesta: así no maneja la sesión ni la dirección del servidor.
const nativo=self.ReactNativeWebView, espera={}; let n=0;
const enviar=m=>{ m={huesociety:1,...m}; nativo?nativo.postMessage(JSON.stringify(m)):parent.postMessage(m,'*') };
const pedir=(que,x={},seg=60)=>new Promise((ok,mal)=>{ const id=++n, r=setTimeout(()=>{delete espera[id]; mal(Error('sin respuesta'))},seg*1000); espera[id]=v=>{clearTimeout(r); delete espera[id]; ok(v)}; enviar({id,que,...x}) });
// la app también avisa: botón de atrás del teléfono, la pantalla quedó tapada (pausa) o volvió (foco)
const recibir=m=>{ if(!m||m.huesociety!==1) return; if(m.id) return espera[m.id]?.(m.r); const f=['atras','pausa','foco'].includes(m.que)&&self.SOC_APP?.[m.que]; if(f) f(); else if(m.que==='atras') enviar({que:'volver'}) };
self.huesocietyRecibir=recibir; if(!nativo) addEventListener('message',e=>{if(e.source===parent) recibir(e.data)});
if(!nativo&&parent===self) location.replace('../');   // el juego vive adentro de la app
else {
  const h=await pedir('hola',{},20).catch(()=>null)||{}, s=document.documentElement.style; s.setProperty('--sa-arriba',(h.arriba||0)+'px'); s.setProperty('--sa-abajo',(h.abajo||0)+'px');
  const nada={success:false,status:0,message:'',data:null};
  self.SOC_APP={nativo:!!nativo,idioma:h.idioma,mascotaId:h.mascotaId||null,
    api:(ruta,datos={},metodo='GET')=>pedir('api',{ruta,datos,metodo},100).then(r=>r||nada).catch(()=>nada),
    compartir:(foto,nombre)=>pedir('compartir',{foto,nombre},600).catch(()=>null), abrir:ruta=>enviar({que:'abrir',ruta}), barra:claro=>enviar({que:'barra',claro}), volver:()=>enviar({que:'volver'})};
  try{ await import('./juego.js') }catch(e){ console.error(e); enviar({que:'falla'}) }
}
