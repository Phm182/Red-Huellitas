// Textos del juego. El español es la clave; si falta una traduccion se muestra en español.
let T={}, R={}, C={}, P={}; export let idioma=(self.HUE?.idioma||'es').slice(0,2);
if(idioma!=='es'){ try{ const m=await import(`./idiomas/${idioma}.js`); ({T,R,C,P}=m.default) }catch{ idioma='es' } }
export const t=(s,v)=>{let x=T[s]||s; if(v) for(const k in v) x=x.replace('{'+k+'}',v[k]); return x.replace(/\.\.$/,'.')};
export const nomTipo=x=>P[x.id]||x.n, nomColor=n=>C[n]||n;
const LARGO={conejo_casero:'Conejo casero',conejo_belier:'Conejo de orejas caídas',conejo_enano:'Conejo cabeza de león',conejo_gigante:'Conejo gigante',hamster_sirio:'Hámster sirio',hamster_ruso:'Hámster ruso',cobayo_corto:'Cobayo de pelo corto',cobayo_peruano:'Cobayo peruano',cobayo_abisinio:'Cobayo abisinio',tortuga_tierra:'Tortuga de tierra',tortuga_agua:'Tortuga de agua',pez_dorado:'Pez dorado',pez_payaso:'Pez payaso'};
export const nomRaza=(r,corto)=>R[r.id]||(corto?r.n:LARGO[r.id]||r.n);
const U={es:[' h',' min'],en:[' h',' min'],pt:[' h',' min'],fr:[' h',' min'],it:[' h',' min'],de:[' Std.',' Min.'],ru:[' ч',' мин'],zh:['小时','分钟'],ja:['時間','分'],ko:['시간','분']}[idioma];
export const horas=m=>{const h=Math.floor(m/60),q=m%60; return h?h+U[0]+(q?' '+q+U[1]:''):q+U[1]};
