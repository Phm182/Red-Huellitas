# hoja.py salida.jpg columnas ancho alto  raza[/color[/postura[/az[/el[/cara]]]]] ...
import sys,time; sys.path.insert(0,'/home/claude/g3d'); from shot import *; from PIL import Image,ImageDraw
def hoja(sal,col,W,H,L,port=8140):
    server('/home/claude/g3d',port); I=[]
    with sync_playwright() as pw:
        br=nav(pw); g=br.new_page(viewport={'width':W,'height':H}); g.on('pageerror',lambda x:print('ERR',x)); g.on('console',lambda m:print('·',m.text[:400]) if m.type=='error' and '404' not in m.text else None); g.goto(f'http://127.0.0.1:{port}/taller/banco.html'); g.wait_for_function('window.listo',timeout=60000); ult=None
        for a in L:
            k,c,q,az,el,mo=(a.split('/')+['']*6)[:6]; 
            if (k,c)!=ult: g.evaluate(f"cargar('{k}',{repr(c) if c else 'null'})"); ult=(k,c)
            if q: g.evaluate(f"pose('{q}')")
            g.evaluate(f"ver({az or 38},{el or 9},'{mo}')"); g.screenshot(path='/tmp/_h.png'); i=Image.open('/tmp/_h.png').convert('RGB'); ImageDraw.Draw(i).text((6,4),k+(' '+c if c else ''),fill=(20,20,20)); I.append(i)
        br.close()
    n=-(-len(I)//col); S=Image.new('RGB',(W*col,H*n)); [S.paste(a,(i%col*W,i//col*H)) for i,a in enumerate(I)]; S.save(sal,quality=88)
if __name__=='__main__': t=time.time(); hoja(sys.argv[1],*map(int,sys.argv[2:5]),sys.argv[5:]); print('hoja',round(time.time()-t,1),'s')
