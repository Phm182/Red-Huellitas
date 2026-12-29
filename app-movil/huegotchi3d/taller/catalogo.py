# Arma demo/catalogo.js con lo que hay en demo/animales (tipos, razas y colores).
import json,os,formas
D='/home/claude/g3d/demo/animales/'
CALLE='Callejeros'; RAZA='De raza'
T=[('perro','Perro',[('calle_mediano','Mediano',CALLE),('calle_grande','Grande',CALLE),('calle_petiso','Petiso',CALLE),('calle_flaco','Flaco',CALLE),('calle_barbudo','Barbudo',CALLE),('calle_lanudo','Lanudo',CALLE),('calle_ovejero','Ovejero',CALLE),
 ('labrador','Labrador',RAZA),('golden','Golden',RAZA),('caniche','Caniche',RAZA),('bulldog_frances','Bulldog francés',RAZA),('bulldog_ingles','Bulldog inglés',RAZA),('chihuahua','Chihuahua',RAZA),('pastor_aleman','Ovejero alemán',RAZA),('border_collie','Border collie',RAZA),('beagle','Beagle',RAZA),('boxer','Bóxer',RAZA),('cocker','Cocker',RAZA),('dalmata','Dálmata',RAZA),('doberman','Dóberman',RAZA),('dogo','Dogo argentino',RAZA),('galgo','Galgo',RAZA),('husky','Husky',RAZA),('jack_russell','Jack Russell',RAZA),('maltes','Maltés',RAZA),('pitbull','Pitbull',RAZA),('pomerania','Pomerania',RAZA),('pug','Pug',RAZA),('rottweiler','Rottweiler',RAZA),('salchicha','Salchicha',RAZA),('schnauzer','Schnauzer',RAZA),('shih_tzu','Shih tzu',RAZA),('yorkshire','Yorkshire',RAZA)]),
('gato','Gato',[('comun','Común',CALLE),('comun_peludo','Peludo',CALLE),('comun_flaco','Flaco',CALLE),('comun_cabezon','Cabezón',CALLE),('siames','Siamés',RAZA),('persa','Persa',RAZA),('himalayo','Himalayo',RAZA),('angora','Angora',RAZA),('azul_ruso','Azul ruso',RAZA),('bengali','Bengalí',RAZA),('bosque_noruega','Bosque de Noruega',RAZA),('britanico','Británico',RAZA),('sphynx','Esfinge',RAZA),('maine_coon','Maine coon',RAZA),('ragdoll','Ragdoll',RAZA)]),
('conejo','Conejo',[('conejo_casero','Casero',''),('conejo_belier','Orejas caídas',''),('conejo_enano','Cabeza de león',''),('conejo_gigante','Gigante','')]),
('hamster','Hámster',[('hamster_sirio','Sirio',''),('hamster_ruso','Ruso','')]),
('cobayo','Cobayo',[('cobayo_corto','Pelo corto',''),('cobayo_peruano','Peruano',''),('cobayo_abisinio','Abisinio','')]),
('tortuga','Tortuga',[('tortuga_tierra','De tierra',''),('tortuga_agua','De agua','')]),
('ave','Ave',[('canario','Canario',''),('periquito','Periquito',''),('cotorra','Cotorra',''),('ninfa','Ninfa',''),('agapornis','Agapornis',''),('gorrion','Gorrión',''),('paloma','Paloma',''),('gallina','Gallina',''),('pato','Pato','')]),
('pez','Pez',[('pez_dorado','Dorado',''),('betta','Betta',''),('pez_payaso','Payaso',''),('guppy','Guppy','')]),
('huron','Hurón',[('huron','Hurón','')]),('erizo','Erizo',[('erizo','Erizo','')]),('chancho','Chanchito',[('chanchito','Mini pig','')])]
out=[]; falta=[]
for t,n,rs in T:
    R=[]
    for k,nom,gr in rs:
        f=D+k+'.json'
        if not os.path.exists(f): falta.append(k); continue
        d=json.load(open(f)); R.append(dict(id=k,n=nom,g=gr,kb=os.path.getsize(f)//1024,c=[[c,v['n'],v['m']] for c,v in d['col'].items()]))
    if R: out.append(dict(id=t,n=n,r=R))
todas={k for tb in(formas.P,formas.G,formas.B) for k in tb}; dichas={k for _,_,rs in T for k,_,_ in rs}
LU='/home/claude/g3d/demo/lugares/'; pesos={f[:-5]:os.path.getsize(LU+f)//1024 for f in os.listdir(LU)}
open('/home/claude/g3d/demo/catalogo.js','w').write('// Lo arma taller/catalogo.py: tipos de animal, razas (primero los callejeros) y colores.\nexport const TIPOS='+json.dumps(out,ensure_ascii=False,separators=(',',':'))+';\nexport const PESO_LUGAR='+json.dumps(pesos)+';\n')
print('tipos',len(out),'razas',sum(len(t['r']) for t in out),'colores',sum(len(r['c']) for t in out for r in t['r']),'faltan',falta,'sin nombre',todas-dichas)
