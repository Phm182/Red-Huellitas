// HueSociety adentro de Red Huellitas: quién juega, la partida en el servidor y las casas de la gente que seguís.
// La demo suelta no usa este archivo. Los pedidos pasan por la app (arranque.js): acá no hay sesión ni direcciones.
import {TIPOS} from './catalogo.js';
import {TRUCOS} from './trucos.js';
import {PAREDES,NOM_PISO} from './texturas.js';
import {adivinar} from '../../huegotchi3d/juego/estado.js';
import {CATA,HUERTA,CUARTOS,guardarCon,ponerPartida,livingNuevo,ropaSana,nivelDe,nivAmigo,NOMAMIGO,VECINOS} from './datos.js';

const acota=(x,a,b,si=0)=>typeof x==='number'&&isFinite(x)?Math.max(a,Math.min(b,x)):si, entero=(x,a,b)=>Math.round(acota(x,a,b,a));
const JUEGA=q=>q.t!=='pez'; // los peces no caminan por la casa

// ---- lo que llega de otra casa se armó en otro teléfono: solo pasa lo que existe en este juego y con medidas posibles
function casaDe(c){
  const n=entero(c?.tam,0,3), w=+(CUARTOS.living.w+.9*n).toFixed(2), d=+(CUARTOS.living.d+.9*n).toFixed(2), base=livingNuevo(), de=Array.isArray(c?.items)?c.items:base.items;
  const items=de.filter(i=>i&&CATA[i.id]&&!CATA[i.id].af).map(i=>{ const q=CATA[i.id], o={id:i.id,var:entero(i.var,0,q.col?.length||0),on:i.on!==false}; return q.pared?{...o,lado:['N','E','O','S'].includes(i.lado)?i.lado:'N',u:acota(i.u,-w/2,w/2),v:acota(i.v,0,2.4,1.1)}:{...o,x:acota(i.x,-w/2,w/2),z:acota(i.z,-d/2,d/2),r:entero(i.r,0,3)} });
  return {w,d,piso:NOM_PISO[c?.piso]?c.piso:base.piso,pared:PAREDES[c?.pared]?c.pared:base.pared,puerta:CUARTOS.living.puerta,items} }
const FRASES=['¡Viniste! Pasá, pasá.','Qué bueno verte por acá.','Justo estaba por salir a la villa.','¿Jugamos a algo?','Mirá cómo me quedó la casa.','Ponete cómodo, que hay lugar.'];

// ---- la partida de una mascota: se guarda sola unos segundos después de cada cambio, y queda una copia acá por si se corta la red
function crearNube(APP,D,{choque,afuera}){
  let id=0,version=0,sucio=false,reloj=0,desde=0,yendo=null,fallas=0,marcas=[];
  const clave=()=>`huesociety-m${id}`, texto=()=>{const{yo,...x}=D; void yo; return JSON.stringify(x)};
  const copia=()=>{ if(id) try{localStorage.setItem(clave(),`{"version":${version},"sucio":${sucio},"d":${texto()}}`)}catch{} };
  const programar=(s=8,tope=30)=>{ if(yendo) return; clearTimeout(reloj); const t=performance.now(); desde=desde||t; reloj=setTimeout(mandar,Math.max(0,Math.min(s*1000,tope*1000-(t-desde)))) };
  function cambio(){ if(!id) return; sucio=true; copia(); programar() }
  function mandar(){ clearTimeout(reloj); if(yendo||!id||!sucio) return yendo; const de=id, g=Math.random().toString(36).slice(2,10); desde=0; sucio=false; D.g=g; marcas=[...marcas.slice(-5),g];
    return yendo=APP.api('guardar.php',{mascotaId:de,version,datos:texto()},'POST').then(r=>{ yendo=null; if(id!==de) return;
      if(r.success){ version=r.data.version; fallas=0; marcas=[]; copia(); if(sucio) programar(); return }
      if(r.status===409&&r.data?.datos){ version=r.data.version; if(marcas.includes(r.data.datos.g)){ sucio=true; copia(); programar(1); return } marcas=[]; sucio=false; choque(r.data.datos); copia(); return } // o era nuestro y se perdió la respuesta, o se jugó en otro teléfono
      sucio=true; copia(); if(r.status===403){ id=0; afuera(); return } const s=Math.min(60,6*2**fallas++); programar(s,s) }) }
  return {cambio,copia, vaciar:async()=>{ if(yendo) await yendo; if(sucio) await mandar() }, soltar:()=>{clearTimeout(reloj); id=0; sucio=false}, get pendiente(){return sucio||!!yendo}, get version(){return version},
    async abrir(m){ const r=await APP.api('casa.php',{mascotaId:m.mascotaId}); if(!r.success) return r; id=m.mascotaId; fallas=0; marcas=[]; desde=0; version=r.data.version; let L=null; try{L=JSON.parse(localStorage.getItem(clave()))}catch{}
      const sirve=!!(L?.sucio&&L.version===version&&L.d?.v===1); sucio=sirve; if(sirve) programar(2); return {...r,datos:sirve?L.d:r.data.datos} } } }

export function crearApp(J,APP){
  const {D,dt,$,el,ico,bot,mini,avisar,cargar,espera,son}=J; let lista=[],prueba=false,actual=null,entro=false,volvio=false;
  const nube=crearNube(APP,D,{ choque:x=>{ if(J.obra) J.terminarObra(); J.cerrarHoja(); ponerPartida(x,D.yo); J.pintar(); avisar('Seguiste jugando en otro teléfono. Queda la casa como la dejaste ahí.'); if(J.donde==='casa') J.aCasa(D.abiertos.includes(J.cuarto)?J.cuarto:'living') }, afuera:()=>empezar() });
  guardarCon(()=>nube.cambio());
  // ---- ¿quién juega hoy?
  const portada=(titulo,...h)=>{ $('inicio').hidden=false; $('juego').hidden=true; $('titulo').textContent=titulo; $('espera').hidden=h.length>0; $('elegir').replaceChildren(...h); $('inicio').scrollTop=0 };
  const cartel=(t,x,...b)=>portada(t,el('p',{class:'cartel'},x),...b);
  async function empezar({elegir=false}={}){
    await nube.vaciar(); nube.soltar(); actual=null; volvio=false; J.nuevoTurno(); if(J.E){ J.salirDe(); J.E.pausa(true) } J.musicaDe(null); portada('¿Quién juega hoy?');
    const r=await APP.api('mascotas.php');
    if(r.status===403){ volvio=true; return cartel('Falta un paso','Para jugar necesitás tener tu cuenta verificada.',bot('fuerte ancho',()=>APP.abrir('/(app)/ajustes/verificacion-estado'),'Verificar mi cuenta')) }
    if(!r.success) return cartel('No se pudo entrar',r.status===0?'Puede ser la conexión.':'El servidor no contestó bien.',bot('fuerte ancho',()=>empezar({elegir}),'Probar de nuevo'));
    lista=r.data.mascotas.sort((a,b)=>JUEGA(como(b))-JUEGA(como(a))); prueba=!!r.data.prueba; const sirven=lista.filter(m=>JUEGA(como(m)));
    if(!lista.length||!sirven.length){ volvio=true; return cartel(lista.length?'Falta una mascota':'Todavía no cargaste una mascota',lista.length?'Los peces juegan en HueGotchi. Para armar una casa hace falta otra mascota.':'La casa la arma tu mascota: cargala y volvé.',bot('fuerte ancho',()=>APP.abrir('/(app)/mascotas/nueva'),'Cargar una mascota')) }
    const pedida=!elegir&&!entro&&APP.mascotaId?sirven.find(m=>m.mascotaId===APP.mascotaId):null, una=pedida||(!elegir&&sirven.length===1?sirven[0]:null); if(una) return entrar(una);
    portada('¿Quién juega hoy?',el('div',{class:'grilla mias'},...lista.map(m=>{ const a=como(m), si=JUEGA(a); return el('button',{type:'button',disabled:!si,on:{click:()=>entrar(m)}},mini(a.r,a.c),el('b',{},m.nombre),el('span',{},!si?'Juega en HueGotchi':m.nivel?`Nivel ${m.nivel}`:'Estrena casa')) }))) }
  const como=m=>m.apariencia||adivinar(TIPOS,m);
  async function entrar(m){ son.despertar(); portada(`La casa de ${m.nombre}`); const r=await nube.abrir(m);
    if(!r.success) return cartel('No se pudo abrir la casa',r.status===0?'Puede ser la conexión.':'Probá de nuevo en un momento.',bot('fuerte ancho',()=>entrar(m),'Probar de nuevo'),bot('flojo ancho',()=>empezar({elegir:true}),'Elegir otra mascota'));
    entro=true; actual=m; const a=como(m); ponerPartida(r.datos,{id:m.mascotaId,nombre:m.nombre,ap:{t:a.t,r:a.r,c:a.c,e:a.e}}); son.silencio(D.audio===2); son.sinMusica(D.audio>0); J.pintarMusica(); APP.pasaron=r.data.visitas||[];
    if(!m.apariencia) return J.mudanza({...D.yo.ap,nombre:m.nombre,fijo:true}); return aLaCasa(!r.datos) }
  async function aLaCasa(nueva){ $('inicio').hidden=true; J.E?.pausa(false); await J.aCasa('living'); if(nueva) dt.guardar(); J.bienvenida(); const v=APP.pasaron; APP.pasaron=null; if(v?.length) setTimeout(()=>pasaron(v),1400) }
  // eligió cómo se ve: vale también para HueGotchi
  async function vestida(ap){ const r=await cargar(()=>APP.api('apariencia.php',{mascotaId:actual.mascotaId,apariencia:JSON.stringify(ap)},'POST'),'Guardando'); if(!r?.success){ son.ruidos.no(); avisar('No se pudo guardar. Probá de nuevo.'); return } actual.apariencia=r.data.apariencia; const antes=!D.visto.hola; D.yo={...D.yo,ap}; await aLaCasa(antes); son.voz(ap.t,ap.r,J.yo?.P.datos.escala) }
  const cambiar=()=>{ J.cerrarHoja(); J.mudanza({...D.yo.ap,nombre:D.yo.nombre,fijo:true}) };
  // ---- mientras no estabas
  function pasaron(v){ if(J.donde!=='casa'||J.obra||J.hoja) return; const c=D.cesta=D.cesta||{}; let hay=false; const F=v.map(x=>{ const re=(x.regalos||[]).filter(k=>HUERTA[k]); for(const k of re){c[k]=(c[k]||0)+1; hay=true} const a=x.apariencia, j=x.cosas>1?`Hicieron ${x.cosas} cosas juntas.`:x.cosas===1?'Se quedó un rato.':'Pasó a saludar.'; return el('div',{class:'vecino quieto'},a?mini(a.r,a.c):ico('amigos'),el('span',{class:'tx'},el('b',{},x.nombre),el('span',{},`de ${x.duenio}`),el('span',{},j+(re.length?` Te dejó: ${re.map(k=>HUERTA[k].n.toLowerCase()).join(', ')}.`:'')))) });
    if(hay) dt.guardar(); son.ruidos.bien(); J.abrirHoja('pasaron','Mientras no estabas',F,{pie:[bot('fuerte',()=>{J.cerrarHoja(); J.aVilla()},'Devolver la visita')]}); $('hoja').style.maxHeight='' }
  // ---- las casas de la villa
  let vec=[],cuando=0;
  async function barrio(n=6){ const p=APP.api('vecinos.php',{mascotaId:actual.mascotaId}).then(r=>{ if(r.success){cuando=Date.now(); vec=r.data.vecinos.map(vecinoDe).filter(Boolean)} return vec }); await Promise.race([p,espera(vec.length?.6:4)]); const con=vec.filter(v=>v.nivel!=null); return [...con,...vec.filter(v=>v.nivel==null)].slice(0,n) }
  function vecinoDe(m){ const a=como(m), n=m.nivel||1, id=m.mascotaId; if(!JUEGA(a)) return null; D.amistad['m'+id]=m.amistad; return {id:'m'+id,m:id,nombre:m.nombre,de:m.propia?'También es tuya':`de ${m.duenio}`,propia:m.propia,nivel:m.nivel,casa:n>=12?'v_casa3':n>=5?'v_casa2':'v_casa1',var:id%2,ap:{t:a.t,r:a.r,c:a.c,e:a.e},quiere:Object.keys(HUERTA)[id%5]} }
  async function visitar(v){ const r=await cargar(()=>APP.api('visitar.php',{mascotaId:actual.mascotaId,otraId:v.m},'POST'),`La casa de ${v.nombre}`); if(!r?.success){ son.ruidos.no(); avisar(r?.status===403?'Esa casa ya no se puede visitar.':'No se pudo entrar. Probá de nuevo.'); return null }
    const c=r.data.casa, t=(c?.trucos||[]).filter(k=>TRUCOS[k]&&k!=='pata'); D.amistad[v.id]=r.data.amistad; const a=vecinoDe({...r.data.vecino,amistad:r.data.amistad})||v; return {...a,ropa:ropaSana(c?.ropa),casaD:casaDe(c),trucos:t.length?t:['reverencia','girar','cola'],dice:c?[FRASES[v.m%6],FRASES[(v.m+2)%6]]:['Todavía me estoy mudando. ¡Pasá igual!']} }
  const juntos=async(otra,tipo)=>{ const r=await APP.api('juntos.php',{mascotaId:actual.mascotaId,otraId:otra,tipo},'POST'); return r.success?r.data.amistad:null };
  const regalar=(otra,regalo)=>APP.api('regalar.php',{mascotaId:actual.mascotaId,otraId:otra,regalo},'POST');
  function todos(ir){ const fila=v=>{ const n=nivAmigo(D.amistad[v.id]||0); return el('button',{type:'button',class:'vecino',on:{click:()=>{J.cerrarHoja(); ir(v)}}},mini(v.ap.r,v.ap.c),el('span',{class:'tx'},el('b',{},v.nombre),el('span',{},v.de),el('span',{},[v.m?(v.nivel?`Nivel ${v.nivel}`:'Se está mudando'):null,D.amistad[v.id]?NOMAMIGO[n-1]:null].filter(Boolean).join(' · '))),ico('casa')) }, G=vec.filter(v=>!v.propia), M=vec.filter(v=>v.propia);
    J.abrirHoja('vecinos','Vecinos',[el('h4',{},'De la gente que seguís'),...(G.length?G.map(fila):[el('p',{class:'nota'},'Cuando sigas a alguien que tenga mascotas, su casa aparece acá.'),bot('flojo ancho',()=>APP.abrir('/(app)/buscar'),'Buscar gente')]),...(M.length?[el('h4',{},'También son tuyas'),...M.map(fila)]:[]),el('h4',{},'Los de siempre'),...VECINOS.map(fila)]); $('hoja').style.maxHeight='' }
  // ---- salir, atrás, pausa
  let saliendo=false; async function salir(){ if(saliendo) return; saliendo=true; if(J.obra) J.terminarObra(); J.musicaDe(null); if(nube.pendiente) await cargar(()=>Promise.race([nube.vaciar(),espera(3)]),'Guardando'); saliendo=false; APP.volver() }
  APP.atras=()=>{ if(J.hoja) return J.cerrarHoja(); if(!$('inicio').hidden) return J.mudando&&D.visto.hola?aLaCasa(false):salir(); if(J.cargando) return; if(J.obra) return J.terminarObra(); if(['visita','carrera','pesca'].includes(J.donde)) return J.aVilla(); if(J.donde==='villa'||J.cuarto!=='living') return J.aCasa('living'); salir() };
  let tapada=false; APP.pausa=()=>{ tapada=true; J.E?.pausa(true); son.pausar(true); nube.vaciar() };
  APP.foco=()=>{ tapada=false; if($('inicio').hidden) J.E?.pausa(false); son.pausar(false); if(volvio) empezar() };
  document.addEventListener('visibilitychange',()=>{ if(document.hidden) nube.vaciar() }); addEventListener('pagehide',()=>nube.copia());
  $('salir').addEventListener('click',salir); $('afuera').addEventListener('click',()=>APP.atras());
  // la hora y la batería del teléfono, claras cuando el cielo está oscuro
  let claro=null; const barra=()=>{ const c=$('inicio').hidden&&document.documentElement.dataset.hora==='noche'; if(c!==claro){claro=c; APP.barra(c)} }; for(const[n,f]of[[document.documentElement,'data-hora'],[$('inicio'),'hidden']]) new MutationObserver(barra).observe(n,{attributes:true,attributeFilter:[f]});
  void nivelDe;
  return {empezar,vestida,cambiar,barrio,visitar,juntos,regalar,todos,salir,nube,get tapada(){return tapada},get prueba(){return prueba},get varias(){return lista.filter(m=>JUEGA(como(m))).length>1},get cuando(){return cuando}} }
