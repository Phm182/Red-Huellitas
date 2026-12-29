# Lo que baja el telefono: malla comprimida, color por punto y la luz calculada en dos imagenes.
import numpy as np,json,io,base64,gzip,math,ctypes
from PIL import Image
import pyoidn as P
def oidn(rgb):
    h,w=rgb.shape[:2]; s=np.ascontiguousarray(rgb.astype(np.float32)); o=np.zeros_like(s)
    with P.Device() as d:
        d.commit()
        with P.Filter(d,'RTLightmap') as f:
            f.set_image('color',s,P.OIDN_FORMAT_FLOAT3,w,h); f.set_image('output',o,P.OIDN_FORMAT_FLOAT3,w,h); f.commit(); f.execute()
    return o
def rellena(a,m,n=12):   # estira los bordes de cada isla para que no asome lo negro
    a=a.copy(); m=m.copy()
    for _ in range(n):
        s=np.zeros_like(a); c=np.zeros(m.shape,np.float32)
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0),(1,1),(1,-1),(-1,1),(-1,-1)):
            mm=np.roll(m,(dy,dx),(0,1)); s+=np.roll(a,(dy,dx),(0,1))*mm[...,None]; c+=mm
        k=(~m)&(c>0); a[k]=s[k]/c[k][:,None]; m|=k
    return a,m
def srgb(x): return np.where(x<=.0031308,x*12.92,1.055*np.maximum(x,1e-9)**(1/2.4)-.055)
def im(L,mx,q,W=None):
    a=(np.clip(srgb(np.clip(L/mx,0,1)),0,1)*255+.5).astype(np.uint8); i=Image.fromarray(a)
    if W: i=i.resize((W,W),Image.LANCZOS)
    b=io.BytesIO(); i.save(b,'WEBP',quality=q,method=6); return base64.b64encode(b.getvalue()).decode(),len(b.getvalue())
z=np.load('malla.npz'); PP,vi,uv,mi,gr,cols=[z[k] for k in('P','vi','uv','mi','gr','cols')]
R=np.load('luz_resto.npy').astype(np.float32); F=np.load('luz_piso.npy').astype(np.float32)
m=R.sum(-1)>1e-5; med=R[m].mean(0); R1,_=rellena(R,m,16); R1[R1.sum(-1)<=1e-5]=med; R1=oidn(R1); F1=oidn(F)
# el calculo guarda la imagen de abajo hacia arriba, igual que las coordenadas: no se da vuelta
mr=float(np.percentile(R1[m],99.7)); mf=float(np.percentile(F1,99.8)); a,na=im(R1,mr,95); b,nb=im(F1,mf,92)
# puntos unicos por grupo
q=np.c_[np.round(PP[vi]/4.2*32767).astype(np.int32),np.round(uv*65535).astype(np.int32),np.repeat(mi,3)[:,None],np.repeat(gr,3)[:,None]]; u,inv=np.unique(q,axis=0,return_inverse=True); inv=inv.reshape(-1,3); bs=b''; J={}
def mete(k,x):
    global bs
    x=np.ascontiguousarray(x); J[k]=[len(bs),x.size]; bs+=x.tobytes(); bs+=b'\0'*((-len(bs))%4)
mete('pos',u[:,:3].astype('i2')); mete('uv',u[:,3:5].astype('u2')); mete('col',cols[u[:,5]].astype('u1')); G=[]; idx=[]; n=0
for g in range(4): t=inv[gr==g].ravel(); idx.append(t); G.append([n,len(t)]); n+=len(t)
mete('idx',np.concatenate(idx).astype('u4')); s=np.load('sueltos.npz')
for g in('emi','fuera'):
    c=s[g+'C'].astype(np.float32)/255; V=s[g+'V']
    if g=='fuera':
        y=V[:,1]; r=np.random.default_rng(3).random(len(y)); k=np.clip((y-.35-.55*r)/.95,0,1)[:,None]; k=k*k*(3-2*k); c=(1-k)*np.array((.50,.66,.40))*(.75+.45*r[:,None])+k*np.array((.80,.91,.97)); c=np.clip(c,0,1)
    mete(g+'P',np.round(V/12*32767).astype('i2')); mete(g+'C',(c*255).astype('u1')); mete(g+'I',s[g+'F'].ravel().astype('u2'))
gz=gzip.compress(bs,9); d=dict(q=J,grupos=G,luzR=a,maxR=mr,luzP=b,maxP=mf,bin=base64.b64encode(gz).decode()); t=json.dumps(d,separators=(',',':')); open('/home/claude/g3d/demo/razas/living.json','w').write(t)
print('puntos',len(u),'tri',len(inv),'malla',len(gz)//1024,'KB luz',na//1024,nb//1024,'KB max',round(mr,2),round(mf,2),'total',len(t)//1024,'KB')
