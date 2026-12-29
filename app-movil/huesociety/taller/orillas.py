# desvanece la sombra de apoyo hacia el borde (si no, se ve un rectangulo en el piso). Se puede correr de nuevo: marca lo hecho con "sf"
import json,glob,base64,io,sys; import numpy as np; from PIL import Image
def orilla(b64,sp,k=.24):
    im=np.asarray(Image.open(io.BytesIO(base64.b64decode(b64))).convert('L'),np.float32); h,w=im.shape; x0,x1,a0,a1=sp
    dx=(np.arange(w)+.5)/w*(x1-x0); dz=(np.arange(h)+.5)/h*(a1-a0); dx=np.minimum(dx,(x1-x0)-dx); dz=np.minimum(dz,(a1-a0)-dz); s=lambda d:(lambda t:t*t*(3-2*t))(np.clip(d/(k*.82),0,1))
    r=np.sqrt(np.clip(1-dx/k,0,1)[None,:]**2+np.clip(1-dz/k,0,1)[:,None]**2); q=np.clip((1-r)/.82,0,1); m=np.minimum(s(dx)[None,:]*s(dz)[:,None],q*q*(3-2*q)); b=io.BytesIO(); Image.fromarray(np.clip(im*m+.5,0,255).astype(np.uint8)).save(b,'WEBP',quality=84,method=6); return base64.b64encode(b.getvalue()).decode()
if __name__=='__main__':
    n=0
    for f in glob.glob('/home/claude/g3d/soc/muebles/*.json'):
        d=json.load(open(f))
        if 'so' in d and not d.get('sf'): d['so']=orilla(d['so'],d['sp']); d['sf']=1; open(f,'w').write(json.dumps(d,separators=(',',':'))); n+=1
    print(n,'sombras')
