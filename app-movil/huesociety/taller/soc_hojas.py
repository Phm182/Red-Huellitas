# junta las fotos sueltas (soc_taller/fotos) en una lamina por categoria: menos pedidos en el telefono. Escribe soc/fotos/<lamina>.webp y soc/fotos.js
import json,os,math,subprocess; from PIL import Image
D='/home/claude/g3d/soc_taller/fotos/'; S='/home/claude/g3d/soc/'
J=json.loads(subprocess.check_output(['node','--input-type=module','-e',"import {CATA,ROPA} from '/tmp/cat_m.mjs'; console.log(JSON.stringify([...Object.entries(CATA).map(([k,q])=>[k,q.cat,(q.col||[]).length]),...Object.entries(ROPA).map(([k,q])=>[k,q.t,(q.col||[]).length])]))"]) if not subprocess.call(['cp',S+'catalogo_m.js','/tmp/cat_m.mjs']) else 0)
G={}
for k,c,n in J:
    for i in range(n+1): G.setdefault(c,[]).append(k+(f'_{i}' if i else ''))
G['cosas']=sorted(f[:-5] for f in os.listdir(D) if f.startswith('x_')); G['trucos']=sorted(f[:-5] for f in os.listdir(D) if f.startswith('t_')); F={}; C={}; tot=0; W,H=220,200
for f in os.listdir(S+'fotos'): os.remove(S+'fotos/'+f)
for c,L in G.items():
    n=len(L); co=math.ceil(math.sqrt(n)); fi=math.ceil(n/co); im=Image.new('RGBA',(co*W,fi*H))
    for i,k in enumerate(L): im.paste(Image.open(D+k+'.webp').convert('RGBA').resize((W,H)),(i%co*W,i//co*H)); F[k]=[c,i]
    im.save(S+f'fotos/{c}.webp',quality=84,method=6); C[c]=[co,fi]; tot+=os.path.getsize(S+f'fotos/{c}.webp')
open(S+'fotos.js','w').write('// que lamina y que lugar le toca a cada foto de la tienda (lo escribe soc_hojas.py)\nexport const COLS='+json.dumps(C,separators=(',',':'))+';\nexport const FOTOS='+json.dumps(F,separators=(',',':'))+';\n'); print(len(F),'fotos en',len(C),'laminas',tot//1024,'KB',C)
