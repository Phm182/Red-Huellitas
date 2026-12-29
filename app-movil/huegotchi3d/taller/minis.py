# Retratos de todas las razas y colores -> demo/minis/<raza>.webp (una tira por raza). minis.py [razas]
import sys,time,base64,io,os; sys.path.insert(0,'/home/claude/g3d'); from shot import *; from PIL import Image
D='/home/claude/g3d/demo/animales/'; S='/home/claude/g3d/demo/minis/'; os.makedirs(S,exist_ok=True); ks=sys.argv[1].split(',') if len(sys.argv)>1 else sorted(f[:-5] for f in os.listdir(D)); L=184; t=time.time(); server('/home/claude/g3d',8141); tot=0
with sync_playwright() as pw:
    br=nav(pw); g=br.new_page(viewport={'width':L,'height':L}); g.on('pageerror',lambda x:print('ERR',x)); g.goto('http://127.0.0.1:8141/taller/banco.html'); g.wait_for_function('window.listo',timeout=60000)
    for i,k in enumerate(ks):
        if i and i%12==0: g.reload(); g.wait_for_function('window.listo',timeout=60000)
        im=Image.open(io.BytesIO(base64.b64decode(g.evaluate(f"tira('{k}',{L})").split(',')[1]))).convert('RGB'); im.save(S+k+'.webp',quality=80,method=6); tot+=os.path.getsize(S+k+'.webp')
    br.close()
print(len(ks),'tiras',tot//1024,'KB',round(time.time()-t),'s')
