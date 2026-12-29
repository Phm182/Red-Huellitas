# empaca2.py <lugar>: malla + luz -> demo/lugares/<lugar>.json
import sys,os; sys.argv,L=sys.argv[:1],sys.argv[1]
src=open('empaca.py').read(); src=src[:src.index("z=np.load('malla.npz')")]; exec(src)
D='h_'+L+'/'; da=json.load(open(D+'datos.json')); z=np.load(D+'malla.npz'); PP,vi,uv,mi,gr,cols,GR=[z[k] for k in('P','vi','uv','mi','gr','cols','grupos')]
R=np.load(D+'luz_resto.npy').astype(np.float32); F=np.load(D+'luz_piso.npy').astype(np.float32)
m=R.sum(-1)>1e-5; med=R[m].mean(0); R1,_=rellena(R,m,16); R1[R1.sum(-1)<=1e-5]=med; R1=oidn(R1)
if da['ext'] and da['AX']>10:   # piso redondo: afuera del circulo no hay dato
    h,w=F.shape[:2]; yy,xx=np.mgrid[0:h,0:w]; ok=np.hypot((xx+.5)/w-.5,(yy+.5)/h-.5)<.4965; F[~ok]=0; F1,_=rellena(F,ok,10); F1[F1.sum(-1)<=1e-5]=np.median(F[ok],0); F1=oidn(F1)
else: F1=oidn(F)
F1=np.maximum(F1,np.median(F1.reshape(-1,3),0)*.45)     # debajo de los muebles: si el mueble se esconde, que no quede un hueco negro
mr=float(np.percentile(R1[m],99.7)); mf=float(np.percentile(F1,99.8))
if da['ext']: R1=mr*np.clip(R1/mr,0,None)**.74; F1=mf*np.clip(F1/mf,0,None)**.86     # al sol, la sombra de verdad no es negra
a,na=im(R1,mr,90); b,nb=im(F1,mf,90)
E=float(np.abs(PP).max())*1.0001
# estorbos: lo que puede quedar entre la camara y el animal va aparte, para esconderlo cuando moleste  [x,z,radio]
EST=dict(plaza=[(-2.55,-2.05,.95),(2.60,-2.00,.95),(-2.7,2.2,.95),(2.7,2.2,.95),(-1.75,-3.55,.42),(1.75,-3.55,.42),(-3.55,1.55,.42),(3.55,1.55,.42),(-3.35,-.95,.24),(3.45,-.75,.24)],parque=[(1.05,-3.05,.98)]).get(L,[]); GR=[str(x) for x in GR]
if EST:
    C3=PP[vi].reshape(-1,3,3); ce=C3.mean(1); alto=C3[...,1].max(1)
    for i,(x,z_,r_) in enumerate(EST): k=(np.hypot(ce[:,0]-x,ce[:,2]-z_)<r_)&(alto>.03); gr=np.where(k,len(GR),gr); GR.append(f'e{i}')
q=np.c_[np.round(PP[vi]/E*32767).astype(np.int32),np.round(uv*65535).astype(np.int32),np.repeat(mi,3)[:,None],np.repeat(gr,3)[:,None]]; u,inv=np.unique(q,axis=0,return_inverse=True); inv=inv.reshape(-1,3)
# puntos en el orden en que se usan: asi los indices comprimen mucho mejor
def ordena(inv):
    f=inv.ravel(); _,pri=np.unique(f,return_index=True); viejo=f[np.sort(pri)]; nuevo=np.empty(f.max()+1,np.int64); nuevo[viejo]=np.arange(len(viejo)); return viejo,nuevo[inv]
o=np.argsort(gr,kind='stable'); inv=inv[o]; gr=gr[o]; v_,inv=ordena(inv); u=u[v_]
bs=b''; J={}
def mete(k,x):
    global bs
    x=np.ascontiguousarray(x); J[k]=[len(bs),x.size]; bs+=x.tobytes(); bs+=b'\0'*((-len(bs))%4)
dl=lambda x:np.diff(x.astype(np.int64),prepend=0).astype('i4')
mete('pos',u[:,:3].astype('i2')); mete('uv',u[:,3:5].astype('u2')); mete('col',cols[u[:,5]].astype('u1')); G=[[str(GR[g]),int((gr<g).sum()*3),int((gr==g).sum()*3)] for g in range(len(GR))]; mete('idx',dl(inv.ravel()))
s=np.load(D+'sueltos.npz'); SU={}
for k in sorted({x[:-1] for x in s.files}):
    V=s[k+'V']; Fi=s[k+'F']; e=float(np.abs(V).max())*1.0001; v_,Fi=ordena(Fi); V=V[v_]; it=dict(e=e); V=V.copy(); V[:,1]=np.minimum(V[:,1],2.5) if k=='fuera' else V[:,1]; mete(k+'P',np.round(V/e*32767).astype('i2')); mete(k+'I',dl(Fi.ravel()))
    if k+'L' in s.files: l=np.maximum(s[k+'L'][v_],0); mx=float(np.percentile(l,99.9)); l=mx*np.clip(l/mx,0,None)**(.66 if k!='lejos' else .80); it['max']=mx; c=np.clip(srgb(np.clip(l/mx,0,1)),0,1)*255+.5
    else:
        c=s[k+'C'][v_].astype(np.float32)
        if k=='fuera': y=s[k+'V'][v_][:,1]; r=np.random.default_rng(3).random(len(y)); t=np.clip((y-.35-.55*r)/.95,0,1)[:,None]; t=t*t*(3-2*t); c=np.clip((1-t)*np.array((.50,.66,.40))*(.75+.45*r[:,None])+t*np.array((.80,.91,.97)),0,1)*255
    mete(k+'C',c.astype('u1')); SU[k]=it
gz=gzip.compress(bs,9); d=dict(v=2,q=J,E=E,grupos=G,sueltos=SU,piso=[da['X0'],da['AX'],da['Z0'],da['AZ']],sol=da['sol'],ext=da['ext'],est=EST,luzR=a,maxR=mr,luzP=b,maxP=mf,bin=base64.b64encode(gz).decode()); t=json.dumps(d,separators=(',',':')); os.makedirs('/home/claude/g3d/demo/lugares',exist_ok=True); open(f'/home/claude/g3d/demo/lugares/{L}.json','w').write(t)
print(L,'puntos',len(u),'tri',len(inv),'sueltos',{k:J[k+'I'][1]//3 for k in SU},'malla',len(gz)//1024,'KB luz',na//1024,nb//1024,'KB max',round(mr,2),round(mf,2),'total',len(t)//1024,'KB')
