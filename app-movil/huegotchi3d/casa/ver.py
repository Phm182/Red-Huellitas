# ver.py salida.jpg WxH "js1" "js2" ... : abre el juego, corre cada paso y saca una foto por paso. "-" = solo foto; "@seg" = pasar tiempo
import sys,time; sys.path.insert(0,'/home/claude/g3d'); from shot import *; from PIL import Image
def main(sal,W,H,pasos,port=8150,col=None):
    server('/home/claude/g3d',port); I=[]; t=time.time()
    with sync_playwright() as pw:
        br=nav(pw); cx=br.new_context(viewport={'width':W,'height':H},device_scale_factor=1,has_touch=True); g=cx.new_page(); g.on('pageerror',lambda x:print('ERR',str(x)[:600])); g.on('console',lambda m:print('·',m.type,m.text[:500]) if m.type in('error','warning') and 'GPU stall' not in m.text and '404' not in m.text else None); g.on('requestfailed',lambda q:print('falla',q.url[-80:])); g.on('response',lambda q:print(q.status,q.url[-60:]) if q.status>=400 else None)
        N='/home/claude/rh/app-movil/node_modules/three/'; g.route('https://cdn.jsdelivr.net/npm/three@0.185.1/**',lambda ro:ro.fulfill(path=N+ro.request.url.split('three@0.185.1/')[1],content_type='text/javascript')); g.goto(f'http://127.0.0.1:{port}/demo/index.html'); g.wait_for_function('window.juego',timeout=60000)
        for p in pasos:
            if p.startswith('@'): g.evaluate(f"juego.mundo.quieto(true);juego.mundo.pasar({p[1:]});juego.mundo.dibujar()")
            elif p[0]=='w' and p[1:].replace('.','').isdigit(): g.wait_for_timeout(float(p[1:])*1000); continue
            elif p=='listo': g.wait_for_function("document.getElementById('carga').hidden&&document.getElementById('inicio').hidden&&juego.mundo&&juego.mundo.P&&juego.mundo.casa",timeout=180000); g.evaluate("juego.mundo.quieto(true)"); continue
            elif p!='-': 
                r=g.evaluate(p); 
                if r is not None: print('=>',str(r)[:700])
            if not p.startswith('!'): g.wait_for_timeout(350); g.screenshot(path='/tmp/_v.png',timeout=120000); I.append(Image.open('/tmp/_v.png').convert('RGB'))
        br.close()
    n=col or len(I); f=-(-len(I)//n); S=Image.new('RGB',(W*n,H*f),'white'); [S.paste(a,(i%n*W,i//n*H)) for i,a in enumerate(I)]; S.save(sal,quality=88); print('listo',round(time.time()-t,1),'s')
if __name__=='__main__': W,H=map(int,sys.argv[2].split('x')); main(sys.argv[1],W,H,sys.argv[3:])
