# De la escultura al archivo que baja el telefono: malla, relieve, detalle del pelo y una textura chica por color.
from pelaje import *
from pelaje2 import escamas
from PIL import Image
import io,gzip,base64,os
from scipy.ndimage import distance_transform_edt as edt
def webp(a,q,W=None):
    i=Image.fromarray(a); 
    if W and W!=a.shape[1]: i=i.resize((W,W),Image.BOX if a.shape[1]%W==0 else Image.LANCZOS)
    b=io.BytesIO(); i.save(b,'WEBP',quality=q,method=4); return base64.b64encode(b.getvalue()).decode()
def cuello(s):
    """Donde va el collar: centro, eje y radios."""
    b=np.array(s.J['cuello'][1],float); n=np.array(s.J['cabeza'][1],float); ax=(n-b)/np.linalg.norm(n-b); m=b+(n-b)*.46; ux=np.array((1.,0,0)); uz=np.cross(ax,ux); r=[]
    for a in range(16):
        d=ux*math.cos(a*math.pi/8)+uz*math.sin(a*math.pi/8); p=s.sup(m+d*30,-d,40); r.append(np.dot(p-m,d))
    r=np.array(r); cz=(r[4]-r[12])/2; return dict(c=((m+uz*cz)/100).tolist(),eje=ax.tolist(),rx=float((r[0]+r[8])/200),rz=float((r[4]+r[12])/200))
def exportar(s,pelo,colores,sal,W=1024,WC=640,qc=80,**kw):
    t0=time.time(); s.pelo=pelo; V,Fa,N=mallar(s,**kw); I,w,Wh=pesos(s,V,Fa); cv=Campo(s,V,N); o=s.Tcab[1]+s.Tcab[2]*(s.Tcab[0]@np.array((0,2.,7.))); wc=sm(9.,-1.,cv.dc)[:,None]; vm,fi,uv=atlas(V,Fa,N,W,V+(V-o)*(.60*wc))
    D=peinado(s,cv,Wh); L_=largo(s,cv,pelo); ao=sombra(s,V,N); ao=np.maximum(ao,cv.ore*.62)
    P2,N2=V[vm],N[vm]; ok,mz=texeles(P2,fi,N2,uv,W); P=mz(P2).astype(np.float32); ni=mz(N2); ni/=np.linalg.norm(ni,axis=1,keepdims=True)
    for _ in range(3): dd=np.clip(s.d(P),-.25,.25); P=(P-ni*(dd*.95)[:,None]).astype(np.float32)
    n=s.nor(P,.04); mal=np.einsum('ij,ij->i',n,ni)<.35; n[mal]=ni[mal]; n=n.astype(np.float32)
    a_,b_,c_=(P2[fi[:,i]] for i in range(3)); ua,ub,uc=(uv[fi[:,i]] for i in range(3)); e1,e2=b_-a_,c_-a_; d1,d2=ub-ua,uc-ua; det=d1[:,0]*d2[:,1]-d2[:,0]*d1[:,1]; det=np.where(np.abs(det)<1e-12,1e-12,det); Tt=(e1*d2[:,1:2]-e2*d1[:,1:2])/det[:,None]; Bt=(e2*d1[:,0:1]-e1*d2[:,0:1])/det[:,None]; TI=mz.tri; Tt=Tt[TI]; Bt=Bt[TI]
    Tt-=ni*np.einsum('ij,ij->i',Tt,ni)[:,None]; Tt/=np.maximum(np.linalg.norm(Tt,axis=1,keepdims=True),1e-9); Bt-=ni*np.einsum('ij,ij->i',Bt,ni)[:,None]; Bt-=Tt*np.einsum('ij,ij->i',Bt,Tt)[:,None]; Bt/=np.maximum(np.linalg.norm(Bt,axis=1,keepdims=True),1e-9)
    nz_=np.maximum(np.einsum('ij,ij->i',n,ni),.25); rx=np.clip(np.einsum('ij,ij->i',n,Tt)/nz_,-1.2,1.2); ry=np.clip(np.einsum('ij,ij->i',n,Bt)/nz_,-1.2,1.2); d=mz(D[vm]); d-=n*np.einsum('ij,ij->i',d,n)[:,None]; d/=np.maximum(np.linalg.norm(d,axis=1,keepdims=True),1e-4); lt=mz(L_[vm]).astype(np.float32)
    c=Campo(s,P,n); lp=np.clip(lt*1.1,.75,3.).astype(np.float32); rz_=pelo.get('rizo',0); t=dict(fino=pelos(P,d,lp*(1-.5*rz_),6.5,12,1),mechon=pelos(P,d,lp*1.7*(1-.55*rz_),1.9,12,7),mancha=ruido(P,.10,3,11),mancha2=ruido(P,.42,2,23),grano=ruido(P,9,2,5))
    for k in('fino','mechon'): x=t[k]; x=(x-x.mean())/(x.std()+1e-6); t[k]=np.clip(.5+x*.22,0,1)
    esc_=pelo.get('pluma') or pelo.get('escama')
    if esc_: t['pl']=escamas(P,d,n,{'ave':1.75,'pez':1.45,'tortuga':1.5}[s.b['tipo']],1.5 if s.b['tipo']=='ave' else 1.1)
    pel=sm(.02,.25,lt); pelo_no=pelo.get('calvo',0); co=pel*(.35+.65*sm(.2,.8,lt))*(1-.45*np.maximum(c.pd,c.pt)); f=1+co*((t['fino']-.5)*.42+(t['mechon']-.5)*(.28+.5*rz_)); hu=np.zeros(len(P),np.float32)
    for hh,ww in((.25,.5),(.6,.35),(1.2,.25)): hu+=ww*np.clip((hh-s.d(P+n*hh))/hh,0,1)
    f=f*np.clip(1-hu*.75*(1-.7*c.ore),.25,1); m=np.zeros(W*W,bool); m[ok]=1; m=m.reshape(W,W); ind=edt(~m,return_distances=False,return_indices=True)
    det_=np.zeros(W*W,np.float32); det_[ok]=np.clip(f/1.4,0,1); det_=det_.reshape(W,W)[tuple(ind)]
    zp=(c.borde>.55)&(c.ojo>1.05)&(c.ojo<1.8)&(c.q[:,1]>s.cara['ojo'][1]+.2); vs={}
    for cid,(nom,capa_,oj) in colores.items():
        A=np.clip(capa_(c,t),0,1); par=A[zp]; lu=par@np.array((.3,.6,.1)); par=par[(lu>=np.quantile(lu,.4))&(lu<=np.quantile(lu,.92))].mean(0)
        im=np.zeros((W*W,3),np.float32); im[ok]=A; im=im.reshape(W,W,3)[tuple(ind)]; mu_=A[(c.v>.35)&(c.cab<.3)&(np.maximum(c.pd,c.pt)<.4)]; vs[cid]=dict(n=nom,ojo=oj,par=[round(float(x),3) for x in par],m='#%02x%02x%02x'%tuple(int(x*255) for x in (mu_.mean(0) if len(mu_) else A.mean(0))),t=webp((im*255+.5).astype(np.uint8),qc,WC))
    h=np.full(W*W,.5,np.float32); h[ok]=.5+co*((t['fino']-.5)*.8+(t['mechon']-.5)*(1.0+.9*rz_))+(1-pel)*c.trufa*(t['grano']-.5)*.55+pelo_no*0.;
    if esc_: u_,b_e=t['pl']; am={'ave':.9,'pez':.8,'tortuga':.8}[s.b['tipo']]; sh_=(1. if s.b['tipo']!='tortuga' else sm(-.2,.3,c.gd['tronco']-np.min([c.gd[k] for k in('pdI','pdD','ptI','ptD','cabeza','cola')],0))); h[ok]+=am*sh_*(.35*sm(-1.,.6,u_)-.75*sm(.14,.0,b_e))*(1-c.trufa)*(1-c.cab*(.6 if s.b['tipo']=='pez' else 0))
    h=h.reshape(W,W); gx=np.zeros_like(h); gy=np.zeros_like(h); gx[:,1:-1]=(h[:,2:]-h[:,:-2]); gy[1:-1]=(h[2:]-h[:-2]); m2=m.copy(); m2[1:-1,1:-1]&=m[2:,1:-1]&m[:-2,1:-1]&m[1:-1,2:]&m[1:-1,:-2]; gx*=m2;gy*=m2; q=1.5*W/1024; mx_=np.zeros(W*W,np.float32); my_=mx_.copy(); mx_[ok]=rx; my_[ok]=ry; nn=np.stack([-gx*q+mx_.reshape(W,W),-gy*q+my_.reshape(W,W),np.ones_like(h)],-1); nn/=np.linalg.norm(nn,axis=-1,keepdims=True)
    hs=list(s.J); mapa=np.array([hs.index(x) for x in s.hu]); torso=Wh[:,[i for i,x in enumerate(s.hu) if x in('pecho','lomo')]].sum(1); anca=Wh[:,[i for i,x in enumerate(s.hu) if x.startswith('muslo')]].sum(1)
    pos=P2/100; nv=len(pos); lim=float(np.abs(pos).max()); Q={}; bs=[b'']; of=[0]
    def mete(k,a): a=np.ascontiguousarray(a); Q[k]=[of[0],a.size]; b=a.tobytes(); b+=b'\0'*((-len(b))%4); bs.append(b); of[0]+=len(b)
    i8=lambda a:np.c_[np.round(np.clip(a,-1,1)*127),np.zeros(len(a))].astype('i1'); LL=L_[vm]/100; lm=max(float(LL.max()),1e-4); w2=w[vm]; w8=np.floor(w2*255).astype(int); w8[np.arange(nv),w2.argmax(1)]+=255-w8.sum(1)
    mete('pos',np.round(pos/lim*32767).astype('i2')); mete('uv',np.round(np.clip(uv,0,1)*65535).astype('u2')); mete('nor',i8(N2)); mete('si',mapa[I[vm]].astype('u1')); mete('sw',w8.astype('u1')); mete('pei',i8(D[vm])); mete('ao',np.round(np.c_[ao[vm],torso[vm],anca[vm],np.sqrt(np.clip(LL/lm,0,1))].clip(0,1)*255).astype('u1')); mete('idx',fi.reshape(-1).astype('u2')); assert nv<65536
    lado=math.sqrt(float(np.linalg.norm(np.cross(P2[fi[:,1]]-P2[fi[:,0]],P2[fi[:,2]]-P2[fi[:,0]]),axis=1).sum()/2)/ (np.abs((lambda a,b:a[:,0]*b[:,1]-a[:,1]*b[:,0])(uv[fi[:,1]]-uv[fi[:,0]],uv[fi[:,2]]-uv[fi[:,0]])).sum()/2)); r3=lambda v:[round(float(x),5) for x in v]
    j=dict(v=2,tipo=s.b.get('tipo','perro'),q=Q,nv=nv,lim=lim,huesos=[[k,hs.index(v[0]) if v[0] else -1,r3(np.array(v[1],float)/100)] for k,v in s.J.items()],ojos=[r3([float(x)/(100 if i<4 else 1) for i,x in enumerate(o_)]) for o_ in s.ojos],cm_uv=lado,med={k:float(v) for k,v in s.med.items()},largo_pelo=lm*100,rizo=rz_,duro=pelo.get('duro',0),calvo=pelo_no,trufa=r3((s.Tcab[1]+s.Tcab[2]*(s.Tcab[0]@np.array((0,s.nariz[0][1]+(.1 if s.cara['tipo']=='perro' else 0),s.ztrufa+(1.4 if s.cara['tipo']=='perro' else .6)))))/100),boca=float(s.b['boca']),pata=float(s.b['pata']),escala=float(s.b['escala']),cab=[s.Tcab[0].tolist(),(s.Tcab[1]/100).tolist(),s.Tcab[2]],collar=cuello(s) if s.b.get('tipo','perro') in('perro','gato','chancho','conejo','huron','cobayo') else None,puas=pelo.get('puas',0),tupido=pelo.get('tupido',1.02),tumba=pelo.get('tumba',1.),cierra=s.b.get('cierra'),brillo={'pez':1.,'tortuga':.4}.get(s.b.get('tipo'),0.),bigotes=([2.2*s.b['hoc_w'],-.75+s.b['hoc_y'],s.ztrufa-.75,1.] if s.b.get('tipo')=='gato' else [1.9*s.b['hoc_w'],-.7+s.b['hoc_y'],s.ztrufa-1.3,.72] if s.b.get('tipo') in('conejo','hamster','cobayo','huron','erizo') else None),oreja=s.b['oreja'],zt=float(s.ztrufa))
    out=dict(j=j,bin=base64.b64encode(gzip.compress(b''.join(bs),9)).decode(),nor=webp(((nn*.5+.5)*255).astype(np.uint8),84),det=webp((det_*255+.5).astype(np.uint8),70),col=vs); tx=json.dumps(out,separators=(',',':')); open(sal,'w').write(tx)
    kb=lambda x:len(x)*3//4//1024; print(os.path.basename(sal)[:-5],'listo',round(time.time()-t0,1),'s',nv,'verts',len(fi),'tris | geo',kb(out['bin']),'nor',kb(out['nor']),'det',kb(out['det']),'col',[kb(v['t']) for v in vs.values()],'total',len(tx)//1024,'KB',flush=True)
