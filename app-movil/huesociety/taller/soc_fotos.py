# fotos de cada cosa para la tienda: soc/fotos/<id>[_variante].webp
import sys,base64,os; sys.path.insert(0,'/home/claude/g3d'); from shot import *
server('/home/claude/g3d',8163); D='/home/claude/g3d/soc_taller/fotos/'; os.makedirs(D,exist_ok=True); N='/home/claude/rh/app-movil/node_modules/three/'
with sync_playwright() as pw:
    br=nav(pw); g=br.new_page(viewport={'width':240,'height':220}); g.on('pageerror',lambda x:print('ERR',str(x)[:300])); g.route('https://cdn.jsdelivr.net/npm/three@0.185.1/**',lambda ro:ro.fulfill(path=N+ro.request.url.split('three@0.185.1/')[1],content_type='text/javascript')); g.goto('http://127.0.0.1:8163/soc/taller_fotos.html'); g.wait_for_function('window.listo'); L=g.evaluate("[...Object.entries(CATA).map(([k,q])=>[k,(q.col||[]).length]),...Object.entries(ROPA).filter(([k])=>k.startsWith('g_')).map(([k,q])=>[k,(q.col||[]).length]),...Object.entries(ROPA).filter(([k])=>!k.startsWith('g_')).map(([k,q])=>[k,(q.col||[]).length]),...['x_zanahoria','x_frutilla','x_tomate','x_girasol','x_zapallo','x_pez1','x_pez2','x_pez3','x_bota','x_regalo'].map(k=>[k,0])]"); n=0; tot=0
    if len(sys.argv)>1: L=[x for x in L if any(x[0]==q or q.endswith('_') and x[0].startswith(q) for q in sys.argv[1].split(','))]
    for k,v in L:
        for i in range(v+1):
            try: u=g.evaluate("([k,i])=>ROPA[k]&&!k.startsWith('g_')?fotoRopa(k,i):foto(k,i)",[k,i]); b=base64.b64decode(u.split(',')[1]); open(D+k+(f'_{i}' if i else '')+'.webp','wb').write(b); n+=1; tot+=len(b)
            except Exception as e: print('FALLA',k,i,str(e)[:160])
    br.close()
print(n,'fotos',tot//1024,'KB'); import runpy; runpy.run_path('/home/claude/g3d/soc_hojas.py')
