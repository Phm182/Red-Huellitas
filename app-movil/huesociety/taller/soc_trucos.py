# miniaturas de los trucos (soc_taller/fotos/t_<truco>.webp): se sacan del juego mismo, sin la casa atras
import sys,base64,io; sys.path.insert(0,'/home/claude/g3d'); from shot import *; from PIL import Image
D='/home/claude/g3d/soc_taller/fotos/'; N='/home/claude/rh/app-movil/node_modules/three/'; PO=8175; server('/home/claude/g3d',PO)
#        raza color  hasta cuando   giro de la camara, altura
F=dict(pata=('beagle','perro','t>.85',.0,.10),girar=('golden','perro','t>.75',.2,.18),reverencia=('caniche','perro','t>2.1',.35,.12),estirar=('siames','gato','t>.95',.0,.12),dospatas=('jack_russell','perro','t>2',.15,.08),muerto=('salchicha','perro','t>2.4',.1,.30),rodar=('labrador:dorado','perro','a.rod<-2.6||a.rod>2.6',.1,.22),cantar=('border_collie','perro','t>3',.1,.06),cola=('cocker','perro','t>1.0',.3,.22),luna=('husky','perro','t>2.2',.0,.10),equilibrio=('pug','perro','t>2.3&&bo(a)<.22',.25,.06),jueguito=('boxer','perro','t>2.6&&bo(a)<.30',.2,.08),mortal=('bengali','gato','a.incl<-2.9||a.incl>2.9',.0,.05),aro=('border_collie','perro','t>2&&soc.K.FX.children[0]&&Math.hypot(a.x-soc.K.FX.children[0].position.x,a.z-soc.K.FX.children[0].position.z)<.09',.55,.12),hula=('dalmata','perro','t>2.6',.15,.10),trompo=('persa','gato','t>1.9',.2,.30),skate=('bulldog_frances','perro','t>2.0&&Math.cos(a.h-soc.E.az*Math.PI/180)>.35&&Math.cos(a.h-soc.E.az*Math.PI/180)<.75',.0,.14))
if len(sys.argv)>1: F={k:v for k,v in F.items() if k in sys.argv[1].split(',')}
with sync_playwright() as pw:
    br=nav(pw); cx=br.new_context(viewport={'width':300,'height':380},device_scale_factor=1); cx.add_init_script("window.SOC_QUIETO=1; window.bombea=async(s,q=1/30)=>{const E=window.soc.E; for(let i=0;i<Math.round(s/q);i++){E.pasar(q*1); await new Promise(r=>setTimeout(r,0)); await 0}}"); g=cx.new_page(); g.on('pageerror',lambda x:print('ERR',str(x)[:500]))
    g.route('https://cdn.jsdelivr.net/npm/three@0.185.1/**',lambda ro:ro.fulfill(path=N+ro.request.url.split('three@0.185.1/')[1],content_type='text/javascript'))
    for k,(rc,ti,cu,az,el) in F.items():
        rz,co=(rc.split(':')+[''])[:2]; g.goto(f'http://127.0.0.1:{PO}/soc/index.html'); g.wait_for_function('window.soc')
        g.evaluate("([t,r,c])=>{const s=window.soc; s.D.yo={nombre:'Rita',ap:{t,r,c:c||null,e:'adulto'}}; s.D.huesos=100000; s.D.xp=9000; s.D.visto.hola=1; s.D.regalo.dia=s.dt.hoy(); s.D.stats={hambre:90,felicidad:90,energia:90,higiene:90}; s.D.casa.living.items=[]; document.getElementById('inicio').hidden=true; document.documentElement.dataset.hora='dia'; window.li=0; s.aCasa('living').then(()=>window.li=1)}",[ti,rz,co]); g.wait_for_function('window.li',timeout=90000); g.evaluate("bombea(.6)")
        g.evaluate("k=>{window.fin=0; soc.yo.x=0; soc.yo.z=.2; soc.K.hacer(soc.yo,k,1).then(()=>window.fin=1); 0}",k)
        t=g.evaluate("async c=>{const bo=a=>{const V=a.P.raiz.position.clone(), h=a.P.H.cabeza.getWorldPosition(V); return Math.min(9,...soc.K.FX.children.map(o=>o.position.distanceTo(h)))}, f=(new Function('bo','return (a,t)=>'+c))(bo); const a=soc.yo; let t=0; while(!window.fin&&t<14){ await bombea(1/30); t+=1/30; if(f(a,t)) break } return t}",cu)
        u=g.evaluate("""([az,el])=>{ const E=soc.E, a=soc.yo, V=E.cam.position.clone(), vis=[]; const guarda=new Set([soc.K.FX]); for(const o of E.s.children){ if(o.isLight||guarda.has(o)) continue; let t=false; o.traverse(x=>{if(x===a.P.raiz) t=true}); if(!t){vis.push([o,o.visible]); o.visible=false} }
          const h=a.h, cen=a.P.H.lomo?a.P.H.lomo.getWorldPosition(V.clone()):a.P.raiz.position.clone(); const c=E.foto(1210,1100,cam=>{ cam.fov=22; const D=5.2*Math.max(.55,a.E), g=E.az*Math.PI/180+az; cam.position.set(cen.x+D*Math.sin(g)*Math.cos(el),cen.y+D*Math.sin(el),cen.z+D*Math.cos(g)*Math.cos(el)); cam.lookAt(cen) }); for(const[o,v]of vis) o.visible=v; return c.toDataURL('image/png') }""",[az,el])
        m=Image.open(io.BytesIO(base64.b64decode(u.split(',')[1]))).convert('RGBA'); b=m.getchannel('A').point(lambda x:255 if x>60 else 0).getbbox(); print(k,round(t,2),b)
        if not b: continue
        w,h=b[2]-b[0],b[3]-b[1]; e=min(206/w,186/h); c=m.crop(b).resize((round(w*e),round(h*e)),Image.LANCZOS); o=Image.new('RGBA',(220,200)); o.paste(c,((220-c.width)//2,193-c.height)); o.save(D+'t_'+k+'.webp',quality=92)
    br.close()
L=list(F); S=Image.new('RGB',(220*9,200*-(-len(L)//9)),'#f3ead9')
for i,k in enumerate(L):
    try: m=Image.open(D+'t_'+k+'.webp').convert('RGBA'); S.paste(m,(i%9*220,i//9*200),m)
    except Exception as e: print(e)
S.save('/tmp/tr.jpg',quality=88); print(S.size)
