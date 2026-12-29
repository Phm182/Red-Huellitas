import sys,base64,io; sys.path.insert(0,'/home/claude/g3d'); from shot import *; from PIL import Image
D='/home/claude/g3d/soc_taller/fotos/'; N='/home/claude/rh/app-movil/node_modules/three/'; server('/home/claude/g3d',8174)
# disfraz: raza, color, pose, segundos, giro, altura, acercamiento
F={'karateca':('bulldog_frances','','dospatas',1.4,.42,.08,2.15),'superheroe':('labrador','dorado','sentado',1.2,.55,.08,2.1),'ninja':('siames','','sentado',1.2,.5,.10,2.1),'pirata':('beagle','','sentado',1.2,.45,.08,2.1),'dinosaurio':('salchicha','','quieto',1,.95,.12,2.1),'vampiro':('persa','','sentado',1.2,.35,.08,2.1),'mago':('schnauzer','','sentado',1.2,.4,.06,2.1),'robot':('labrador','negro','quieto',1,.75,.12,2.1),'caballero':('boxer','','quieto',1,.75,.10,2.1),'rockero':('caniche','','sentado',1.2,.45,.08,2.1),'astronauta':('yorkshire','','sentado',1.2,.5,.10,2.1),'samurai':('border_collie','','sentado',1.2,.5,.08,2.1),'estelar':('pomerania','','quieto',1.2,.70,.10,2.1)}
if len(sys.argv)>1: F={k:v for k,v in F.items() if k in sys.argv[1].split(',')}
import os; R={f[:-5] for f in os.listdir('/home/claude/g3d/soc/animales')}
with sync_playwright() as pw:
    br=nav(pw); g=br.new_page(viewport={'width':640,'height':600}); g.on('pageerror',lambda x:print('ERR',str(x)[:400])); g.route('https://cdn.jsdelivr.net/npm/three@0.185.1/**',lambda ro:ro.fulfill(path=N+ro.request.url.split('three@0.185.1/')[1],content_type='text/javascript')); g.goto('http://127.0.0.1:8174/soc/taller_fotos.html'); g.wait_for_function('window.listo')
    for k,(rz,co,po,t,az,el,dd) in F.items():
        if rz not in R: print('no hay',rz); continue
        T=[]
        for v in range(3):
            try: u=g.evaluate("([a,b,c,d,e,f,r,z])=>fotoPose(a,b||null,c,d,e,f,r,z,true)",[rz,co,po,t,az,el,{'disfraz':['d_'+k,v]},4.2]); T.append(Image.open(io.BytesIO(base64.b64decode(u.split(',')[1]))).convert('RGBA'))
            except Exception as e: print('FALLA',k,v,str(e)[:300])
        if not T: continue
        B=[m.getchannel('A').point(lambda x:255 if x>40 else 0).getbbox() for m in T]; x0=min(b[0] for b in B); y0=min(b[1] for b in B); x1=max(b[2] for b in B); y1=max(b[3] for b in B); w,h=x1-x0,y1-y0; W_,H_=220,200; e=min((W_-16)/w,(H_-14)/h); 
        for v,m in enumerate(T):
            c=m.crop((x0,y0,x1,y1)).resize((round(w*e),round(h*e)),Image.LANCZOS); o=Image.new('RGBA',(W_,H_)); o.paste(c,((W_-c.width)//2,H_-7-c.height)); o.save(D+'d_'+k+(f'_{v}' if v else '')+'.webp',quality=92)
        print(k,w,h)
    br.close()
L=[f'd_{k}'+(f'_{v}' if v else '') for k in F for v in range(3)]; W,H=220,200; S=Image.new('RGB',(W*9,H*-(-len(L)//9)),'#f3ead9')
for i,n in enumerate(L):
    try: m=Image.open(D+n+'.webp').convert('RGBA'); S.paste(m,(i%9*W,i//9*H),m)
    except Exception as e: print(e)
S.save('/tmp/fd.jpg',quality=88); print(S.size)
