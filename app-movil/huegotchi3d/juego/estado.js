// Reglas del juego. Son las mismas que las del servidor (inc/funciones/juego.php): si cambian alla, cambian aca.
export const BAJA={hambre:4,felicidad:3,energia:2.5,higiene:1.5};            // puntos por hora
export const CUIDADOS={alimentar:{e:{hambre:40,higiene:-5},xp:10,min:180},jugar:{e:{felicidad:30,energia:-15,hambre:-10},xp:15,min:60},banar:{e:{higiene:50,felicidad:-5},xp:10,min:720},dormir:{e:{energia:50},xp:5,min:480},tomar:{e:{energia:10,hambre:5},xp:5,min:60},acariciar:{e:{felicidad:10},xp:3,min:30}};
export const AMISTAD=[0,4,12,28,55]; // puntos para cada corazon
export const XP_NIVEL=100, STATS=['hambre','felicidad','energia','higiene'];
export const salud=s=>Math.round(STATS.reduce((a,k)=>a+s[k],0)/4);
export const animo=s=>{const p=STATS.reduce((a,k)=>a+s[k],0)/4; return p>=75?'feliz':p>=50?'bien':p>=25?'aburrido':'decaido'};
const acota=x=>Math.max(0,Math.min(100,x)), H=3600e3;

// En la demo todo se guarda en este navegador. En la app lo guarda el servidor.
export function datosDemo(){
  const K='huegotchi-2'; let D; const ya=()=>Date.now()+(D?.corrido||0)*H, hoy=()=>new Date(ya()).toDateString();
  const guardarTodo=()=>{try{localStorage.setItem(K,JSON.stringify(D))}catch{}};
  const nueva=(id,nombre,especie,raza,s,x={})=>({id,nombre,especie,raza,ap:null,lugar:'living',s,al:Date.now(),ult:{},xp:0,racha:0,dia:null,...x});
  try{D=JSON.parse(localStorage.getItem(K))}catch{}
  if(!D?.m?.length) D={corrido:0,m:[nueva(1,'Toto','perro','Labrador Retriever',{hambre:42,felicidad:63,energia:78,higiene:57},{xp:240,racha:2}),nueva(2,'Mishi','gato','Mestizo / Común Europeo',{hambre:71,felicidad:38,energia:55,higiene:84},{xp:130,racha:1,lugar:'habitacion'}),nueva(3,'Manuelita','tortuga','',{hambre:88,felicidad:74,energia:91,higiene:69},{xp:60,racha:1,lugar:'patio'})]};
  const ahora=m=>{const h=Math.max(0,ya()-m.al)/H; return Object.fromEntries(STATS.map(k=>[k,Math.round(acota(m.s[k]-BAJA[k]*h))]))};
  const espera=m=>Object.fromEntries(Object.entries(CUIDADOS).map(([k,c])=>[k,m.ult[k]?Math.max(0,Math.round(c.min*60-(ya()-m.ult[k])/1000)):0]));
  const ver=m=>({id:m.id,nombre:m.nombre,especie:m.especie,raza:m.raza,ap:m.ap,lugar:m.lugar,stats:ahora(m),nivel:1+Math.floor(m.xp/XP_NIVEL),xp:m.xp%XP_NIVEL,racha:m.racha,espera:espera(m),hace:Math.max(0,(ya()-(m.visto||m.al))/1000),nueva:!m.ap});
  const busca=id=>D.m.find(m=>m.id===id);
  return {demo:true,
    lista:async()=>D.m.map(ver),
    estado:async id=>{const m=busca(id),v=ver(m); m.visto=ya(); guardarTodo(); return v},
    accion:async(id,tipo)=>{const m=busca(id),e=espera(m)[tipo]; if(e>0) return {ok:false,espera:e}; const s=ahora(m),c=CUIDADOS[tipo],n0=Math.floor(m.xp/XP_NIVEL); for(const k in c.e) s[k]=acota(s[k]+c.e[k]); m.s=s; m.al=ya(); m.ult[tipo]=ya(); m.xp+=c.xp; const h=hoy(); if(m.dia!==h){const ayer=new Date(ya()-24*H).toDateString(); m.racha=m.dia===ayer||!m.dia?m.racha+1:1; m.dia=h} guardarTodo(); return {ok:true,xp:c.xp,subio:Math.floor(m.xp/XP_NIVEL)>n0,mascota:ver(m)}},
    guardar:async(id,x)=>{Object.assign(busca(id),x); guardarTodo(); return ver(busca(id))},
    agregar:async(nombre,especie)=>{const m=nueva(Math.max(0,...D.m.map(x=>x.id))+1,nombre,especie,'',{hambre:80,felicidad:80,energia:80,higiene:80}); D.m.push(m); guardarTodo(); return ver(m)},
    amigos:async()=>[{id:-1,nombre:'Luna',de:'de Caro',ap:{t:'perro',r:'border_collie',c:'tricolor',e:'adulto',k:'violeta'}},{id:-2,nombre:'Simón',de:'de Fede',ap:{t:'gato',r:'siames',c:'seal',e:'adulto',k:null}},{id:-3,nombre:'Coco',de:'de Juli',ap:{t:'conejo',r:'conejo_belier',c:'canela',e:'adulto',k:null}},{id:-4,nombre:'Frida',de:'de Nico',ap:{t:'perro',r:'salchicha',c:'rojo',e:'adulto',k:'amarillo'}}],
    juntos:async(id,otra,tipo)=>{const k=[id,otra].sort((a,b)=>a-b).join('|'); D.am=D.am||{}; if(tipo!=='llegar') D.am[k]=(D.am[k]||0)+1; guardarTodo(); return {puntos:D.am[k]||0}},
    quitar:async id=>{D.m=D.m.filter(m=>m.id!==id); guardarTodo()},
    adelantar:async h=>{D.corrido=(D.corrido||0)+h; guardarTodo()}};
}

// ---- de la ficha de la mascota a un animal del juego
const limpio=s=>(s||'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase().trim();
const RAZAS=[[/labrador/,'labrador'],[/golden/,'golden'],[/caniche|poodle/,'caniche'],[/bulldog.*(fran|french)|franc.*bulldog/,'bulldog_frances'],[/bulldog/,'bulldog_ingles'],[/chihuahua/,'chihuahua'],[/(pastor|ovejero).*aleman/,'pastor_aleman'],[/boxer/,'boxer'],[/beagle/,'beagle'],[/dalmata/,'dalmata'],[/dogo/,'dogo'],[/cocker/,'cocker'],[/salchicha|dachshund|teckel/,'salchicha'],[/husky|siberiano/,'husky'],[/pug|carlino/,'pug'],[/rottweiler/,'rottweiler'],[/shih/,'shih_tzu'],[/york/,'yorkshire'],[/border/,'border_collie'],[/pit ?bull|staff/,'pitbull'],[/galgo|greyhound/,'galgo'],[/maltes/,'maltes'],[/schnauzer/,'schnauzer'],[/jack|russell/,'jack_russell'],[/doberman/,'doberman'],[/pomerania|spitz/,'pomerania'],
  [/siames/,'siames'],[/persa/,'persa'],[/himalay/,'himalayo'],[/maine/,'maine_coon'],[/angora/,'angora'],[/bengal/,'bengali'],[/ragdoll/,'ragdoll'],[/sphynx|esfinge/,'sphynx'],[/britanico|british/,'britanico'],[/azul ruso/,'azul_ruso'],[/noruega/,'bosque_noruega'],[/atigrado marron/,'comun','atigrado_marron'],[/atigrado gris/,'comun','atigrado_gris'],
  [/belier|caida/,'conejo_belier'],[/leon|enano/,'conejo_enano'],[/gigante/,'conejo_gigante'],[/ruso/,'hamster_ruso'],[/peruano/,'cobayo_peruano'],[/abisinio/,'cobayo_abisinio'],[/agua|acuatica/,'tortuga_agua'],[/canario/,'canario'],[/periquito|australiano/,'periquito'],[/cotorra|loro/,'cotorra'],[/ninfa|cocotilla|carolina/,'ninfa'],[/agapornis|inseparable/,'agapornis'],[/gorrion/,'gorrion'],[/paloma/,'paloma'],[/gallina|gallo|pollo/,'gallina'],[/pato/,'pato'],[/betta/,'betta'],[/payaso/,'pez_payaso'],[/guppy/,'guppy'],[/erizo/,'erizo'],[/chancho|cerdo|pig/,'chanchito']];
export function adivinar(TIPOS,m){ // tipo, raza y color con los que arranca una mascota que todavia no se configuro
  const t=limpio(m.raza), T=TIPOS.find(x=>x.id===m.especie)||(/erizo/.test(t)?TIPOS.find(x=>x.id==='erizo'):/chanch|cerd|pig/.test(t)?TIPOS.find(x=>x.id==='chancho'):null)||TIPOS[0];
  const h=RAZAS.find(([r,id])=>r.test(t)&&T.r.some(x=>x.id===id)), R=T.r.find(x=>x.id===h?.[1])||T.r[0], C=R.c.find(c=>c[0]===h?.[2])||R.c.find(c=>m.color&&limpio(c[1]).includes(limpio(m.color)))||R.c[0]; return {t:T.id,r:R.id,c:C[0],e:m.cachorro?'cachorro':'adulto',k:T.id==='perro'?'coral':null,...(T.id===m.especie||/erizo|chanch|cerd|pig/.test(t)?{}:{duda:true})};
}

// En la app los datos los pide la pantalla que contiene al juego (ver arranque.js): la sesión nunca entra acá.
export function datosApp(pedir){
  const ver=(j,h)=>({id:j.mascotaId,nombre:j.nombre,especie:j.especie,raza:j.raza,cachorro:j.cachorro,ap:j.apariencia,lugar:j.lugar||'living',stats:j.stats,nivel:j.nivel,xp:j.experienciaNivel||0,racha:j.rachaDias,espera:j.cooldowns||{},hace:j.empezado===false?0:j.segundosSinCuidados||0,nueva:!j.apariencia,hueplay:h||null});
  const bien=r=>{if(!r?.success) throw Object.assign(Error(r?.message||'error'),{estado:r?.status}); return r.data};
  return {demo:false,
    lista:async()=>bien(await pedir('lista')).mascotas.map(m=>ver(m)),
    estado:async id=>{const d=bien(await pedir('estado',{mascotaId:id})); return ver(d.juego,d.hueplay)},
    accion:async(id,tipo)=>{const r=await pedir('accion',{mascotaId:id,tipo}); if(r?.status===429&&r.data?.esperarSegundos>0) return {ok:false,espera:r.data.esperarSegundos}; const d=bien(r); return {ok:true,xp:CUIDADOS[tipo].xp,subio:!!d.subioNivel,mascota:ver(d.juego,d.hueplay)}},
    amigos:async()=>bien(await pedir('amigos')).mascotas.map(m=>({id:m.mascotaId,nombre:m.nombre,especie:m.especie,raza:m.raza,cachorro:m.cachorro,ap:m.apariencia,de:m.duenio})),
    juntos:async(id,otra,tipo)=>bien(await pedir('juntos',{mascotaId:id,otraId:otra,tipo})),
    guardar:async(id,x)=>ver(bien(await pedir('guardar',{mascotaId:id,...(x.ap?{apariencia:JSON.stringify(x.ap)}:{}),...(x.lugar?{lugar:x.lugar}:{})})).juego)};
}
