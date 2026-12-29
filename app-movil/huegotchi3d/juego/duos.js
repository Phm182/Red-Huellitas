// Lo que hacen dos animales juntos. Cada cuadro dice la postura de cada uno (A = el tuyo, B = la visita), cuanto se
// da vuelta cada uno hacia el otro (0 = al frente, 1.57 = de frente al otro), que tan cerca se ponen y que pasa en cada momento.
const pi2=Math.PI/2, sm=(a,b,x)=>{x=Math.min(1,Math.max(0,(x-a)/(b-a)));return x*x*(3-2*x)};
export const DUOS={
  oler:{largo:1,n:'Olerse',i:'nariz',d:8.6,pts:2,ev:[[.9,'oler'],[2.2,'oler'],[4.6,'oler'],[6.2,'oler'],[7.3,'alegria']],f:t=>t<4.1?{A:'oler',B:'oler',ya:pi2,yb:pi2,junto:'nariz'}:t<7.2?{A:'oler',B:'quieto',yb:.15,junto:'cachete'}:{A:'saltar',B:'saltar',ya:.8,yb:.8}},
  perseguir:{n:'Perseguirse',i:'correr',d:9.5,pts:3,ev:[[.2,'hablaA'],[.5,'pasos'],[2.1,'pasos'],[3.7,'pasos'],[4.2,'hablaB'],[7.8,'alegria']],f:t=>t<7.6?{A:'trotar',B:'trotar',ya:0,yb:Math.PI,vuelta:1}:{A:'jugar',B:'jugar',ya:.9,yb:.9}},
  soga:{largo:1,n:'Tirar de la soga',i:'soga',d:10.2,pts:3,ev:[[.8,'gruñe'],[2.6,'gruñe'],[4.4,'gruñe'],[6.2,'gruñe'],[7.9,'gana']],f:(t,g)=>t<7.8?{A:'tirar',B:'tirar',ya:pi2,yb:pi2,junto:'soga',soga:1,dx:.075*Math.sin(t*1.35)*sm(.6,2,t)+(g?-1:1)*.16*sm(6.4,7.8,t)}:{A:g?'saltar':'sentado',B:g?'sentado':'saltar',ya:.9,yb:.9}},
  pelota:{n:'Pasarse la pelota',i:'jugar',d:11,pts:3,ev:[[.4,'hablaA'],[1.4,'rebote'],[5,'hablaB']],f:()=>({A:'jugar',B:'jugar',ya:.75,yb:.95})},
  mimos:{n:'Darse mimos',i:'salud',d:9,pts:2,ev:[[1,'lame'],[1.9,'lame'],[2.8,'lame'],[5.4,'lame'],[6.3,'lame'],[7.2,'lame']],f:t=>t<4.4?{A:'lamer',B:'sentado',yb:.25,junto:'cachete',mimoB:1}:{A:'sentado',B:'lamer',ya:.25,junto:'cacheteB',mimoA:1}},
  choque:{largo:1,n:'Chocar la pata',i:'amigos',d:7.4,pts:2,ev:[[1.95,'choque'],[4.45,'choque'],[5.7,'alegria']],f:t=>t<1.2||(t>2.7&&t<3.7)?{A:'sentado',B:'sentado',ya:pi2,yb:pi2,junto:'pata'}:t<5.5?{A:'chocar',B:'chocar',ya:pi2,yb:pi2,junto:'pata'}:{A:'saltar',B:'saltar',ya:.8,yb:.8}},
  bailar:{n:'Bailar',i:'musica',d:11,pts:3,ev:[[0,'musica'],[9.4,'alegria']],f:t=>({A:'saltar',B:'saltar',ya:.55+.35*Math.sin(t*2.5),yb:.55-.35*Math.sin(t*2.5),ga:2*Math.PI*(sm(3.2,4.9,t)+sm(7.2,8.9,t)),gb:-2*Math.PI*(sm(3.2,4.9,t)+sm(7.2,8.9,t))})},
  comer:{n:'Comer juntos',i:'hambre',d:11,pts:2,ev:[[1,'mastica'],[2.2,'mastica'],[3.6,'mastica'],[5,'mastica'],[6.4,'mastica'],[7.8,'mastica'],[9.2,'mastica']],f:()=>({A:'comer',B:'comer',ya:.18,yb:.18,junto:'platos'})},
  siesta:{n:'Dormir la siesta',i:'dormir',d:16,pts:2,ev:[[1.5,'zeta'],[3,'zeta'],[4.5,'zeta'],[6,'zeta'],[7.5,'zeta'],[9,'zeta'],[10.5,'zeta'],[12,'zeta'],[13.5,'zeta']],f:()=>({A:'dormido',B:'dormido',ya:.12,yb:.12,junto:'lado'})},
};
export const BASE={ya:.55,yb:.95};
