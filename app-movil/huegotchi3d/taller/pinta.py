from malla import *
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def hexa(h): h=h.lstrip('#'); return np.array([int(h[i:i+2],16)/255 for i in(0,2,4)],np.float32)
def lin(c): return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
class Campo:
    """Coordenadas utiles del cuerpo en cada punto: que parte es, que tan arriba esta, posicion en la cabeza."""
    def __init__(c,s,P,N):
        _,g=s.d(P,True); G={k:v[0] for k,v in s.g.items()}; c.P,c.N,c.s=P,N,s; m=s.med; dt=g[:,G['tronco']]; dc=g[:,G['cabeza']]
        R,o,e=s.Tcab; c.q=((P-o)@R)/e; c.cab=sm(1.6,-1.6,dc-dt); mn=lambda *n:np.min([g[:,G[x]] for x in n if x in G] or [np.full(len(P),99.)],0)
        dp=mn('pdI','pdD'); dtq=mn('ptI','ptD'); c.pd=sm(1.8,-1.4,dp-np.minimum(dt,dc)); c.pt=sm(1.8,-1.4,dtq-dt); c.cola=sm(1.2,-1.,g[:,G['cola']]-np.minimum(dt,dtq)) if 'cola' in G else np.zeros(len(P)); c.ore=sm(.40,.08,mn('orI','orD')); c.trufa=sm(.12,-.10,g[:,G['trufa']]-dc); c.parp=sm(.3,-.3,g[:,G['parp']]-dc); c.mand=sm(.25,.05,g[:,G['mand']])*(1-c.trufa); c.lengua=sm(.10,.03,g[:,G['lengua']]); c.unas=sm(.09,.02,g[:,G['unas']]); c.cab=np.maximum.reduce([c.cab,c.mand,c.lengua]); c.dc=dc
        zz=np.linspace(P[:,2].min(),P[:,2].max(),90); yy=np.linspace(0,110,240); L_=np.stack(np.meshgrid(zz,yy,indexing='ij'),-1).reshape(-1,2); Q=np.c_[np.zeros(len(L_)),L_[:,1],L_[:,0]].astype(np.float32); _,gg=s.d(Q,True); dd=gg[:,G['tronco']].reshape(90,240)<0; top=np.array([yy[r].max() if r.any() else np.nan for r in dd]); bot=np.array([yy[r].min() if r.any() else np.nan for r in dd]); ok=~np.isnan(top); top=np.interp(zz,zz[ok],top[ok]); bot=np.interp(zz,zz[ok],bot[ok])
        c.top=np.interp(P[:,2],zz,top); c.bot=np.interp(P[:,2],zz,bot); c.v=np.clip((P[:,1]-c.bot)/(c.top-c.bot),-.3,1.2); c.h=P[:,1]/m['codo']          # altura en la pata: 0 piso, 1 codo
        c.lat=np.abs(P[:,0]); c.z=P[:,2]
        c.ojo=np.min([np.linalg.norm(P-np.array(w[:3]),axis=1)/w[3] for w in s.ojos],0)
        b=np.array(s.boca); bb=b[0]+(b[1]-b[0])*np.linspace(0,1,9)[:,None]; c.filtro=np.min([np.linalg.norm(c.q-x,axis=1) for x in bb],0)
        qa=np.c_[np.abs(c.q[:,0]),c.q[:,1:]]; c.nariz=np.linalg.norm(qa-np.array(s.nariz[0]),axis=1)/s.nariz[1]
        z0,zt=s.cara['zh'],s.ztrufa; c.mu=np.clip((c.q[:,2]-z0)/(zt-z0),-3,1.4); c.ax=np.abs(c.q[:,0]); c.gato=s.cara['tipo']=='gato'
        cp=np.array(s.colap); se=np.linalg.norm(np.diff(cp,axis=0),axis=1); ac=np.r_[0,np.cumsum(se)]; mejor=np.full(len(P),1e9); c.ct=np.zeros(len(P),np.float32)
        for i in range(len(cp)-1):
            u=np.clip(((P-cp[i])@(cp[i+1]-cp[i]))/se[i]**2,0,1); dd_=np.linalg.norm(P-cp[i]-u[:,None]*(cp[i+1]-cp[i]),axis=1); m_=dd_<mejor; mejor[m_]=dd_[m_]; c.ct[m_]=((ac[i]+u*se[i])/ac[-1])[m_]
        # adentro de la boca y abertura del ojo: la superficie que dejo cada hueco tallado
        dp_=s.porprim(P); ad=np.min([np.abs(dp_[:,i]) for i in s.huecos],0); c.dentro=sm(.34,.10,ad)*(1-c.lengua)*(1-c.trufa)*c.cab; c.dientes=sm(.09,.02,g[:,G['dientes']]); c.dentro*=(1-c.dientes)
        if s.b.get('tipo') in('ave','tortuga','pez'):
            pr_=np.array(s.P); c.dh={h:dp_[:,(pr_[:,4]==i)&(pr_[:,1]<.5)].min(1) for i,h in enumerate(s.hu) if ((pr_[:,4]==i)&(pr_[:,1]<.5)).any()}; c.gd={k:g[:,v] for k,v in G.items()}
        c.borde=np.min([np.abs(dp_[:,i]) for i in s.abre],0)*np.where(c.ojo<1.9,1,99); c.borde=np.where(c.ojo<1.06,0,c.borde)

def peinado(s,c,Wh):
    """Hacia donde cae el pelo, en cada punto."""
    J=s.J; d={}; tp=s.b.get('tipo'); hijo={'pelvis':(0,-.35,-1),'lomo':(0,-.35,-1),'pecho':(0,-.45,-1),'cuello':(0,-1.,-.75),'cabeza':(0,-.05,-1),'mandibula':(0,-.35,-1)}
    if tp=='ave': a_=math.radians(s.b['inc']); hijo.update(pelvis=(0,-math.sin(a_),-math.cos(a_)),pecho=(0,-math.sin(a_)-.15,-math.cos(a_)))
    if tp=='pez': hijo={k:(0,-.03,-1) for k in hijo}
    if tp=='tortuga': hijo.update(pelvis=(0,-.5,-1),lomo=(0,-.5,-1),pecho=(0,-.5,-1),cuello=(0,.1,-1))
    D=np.zeros((len(c.P),3),np.float32)
    for i,h in enumerate(s.hu):
        if h in hijo: v=np.array(hijo[h],float)
        elif h.startswith('cola'): 
            k=[x for x in J if J[x][0]==h]; v=np.array(J[k[0]][1])-J[h][1] if k else np.array(J[h][1])-J[J[h][0]][1]
        elif h.startswith('oreja'): v=np.array(J['oreja2'+h[-1]][1])-J['oreja1'+h[-1]][1] if 'oreja2'+h[-1] in J else np.array((0,-.5,-1.))
        elif h.startswith('ala'): v=np.array(((-.12 if h[-1]=='I' else .12),-.40,-.90)) if s.b['tipo']=='ave' else np.array((0,-.2,-1.))
        else: v=np.array((0,-1,-.18))
        D+=Wh[:,i:i+1]*(v/np.linalg.norm(v))
    # en la cara se abre desde la trufa hacia atras y arriba
    R=s.Tcab[0]; q=c.q; f=np.c_[q[:,0]*.10,(q[:,1]-1.)*.07,-np.ones(len(q))]@R.T; k=(c.cab*(1-c.ore))[:,None]; D=D*(1-k)+f*k
    pl=s.pelo; sg=np.sign(q[:,0]+1e-6); V_=lambda x,y,z:(np.c_[x*np.ones(len(q)),y*np.ones(len(q)),z*np.ones(len(q))])@R.T
    for n_,w_,v_ in(('bigote',zonas(s,c)['bigote'],V_(sg*.55,-1.,.05)),('copete',zonas(s,c)['copete'],V_(q[:,0]*.22,-.25,-.55)),('ceja',zonas(s,c)['ceja'],V_(sg*.12,-.75,.7))):
        if pl.get(n_): D=D*(1-w_[:,None])+v_*w_[:,None]
    if pl.get('rizo') or pl.get('duro'): D=D+(pl.get('rizo',0)*3.4+pl.get('duro',0)*1.1)*np.c_[ruido(c.P,.62,2,41)-.5,ruido(c.P,.62,2,42)-.5,ruido(c.P,.62,2,43)-.5]
    D-=c.N*np.einsum('ij,ij->i',D,c.N)[:,None]; return D/np.maximum(np.linalg.norm(D,axis=1,keepdims=True),1e-4)
def zonas(s,c):
    q=c.q; ex,ey,ez=s.cara['ojo']; cb=c.cab*(1-c.ore)*(1-c.trufa); d=np.sqrt(((c.ax-ex*.95)/2.0)**2+((q[:,1]-ey-2.35)/1.0)**2+((q[:,2]-ez-.9)/2.0)**2)
    return dict(bigote=cb*sm(1.9,.5,q[:,1])*sm(-.15,.18,c.mu)*sm(1.12,.86,c.mu+.35*sm(1.6,.6,c.ax)*(q[:,1]>-1.2)),copete=cb*sm(4.9,6.4,q[:,1])*sm(10.6,8.0,q[:,2]),ceja=cb*sm(1.25,.7,d))
def largo(s,c,p):
    """Largo del pelo en cm segun la parte."""
    L=np.full(len(c.P),p['cuerpo'],np.float32); m=lambda w,v:L*(1-w)+v*w
    L=m(sm(.45,.05,c.v)*(1-c.pd)*(1-c.pt),p.get('panza',p['cuerpo'])); L=m(sm(8,18,c.z-s.med['zF']+4)*(1-c.cab)*sm(-.2,.5,c.N[:,2]),p.get('pecho',p['cuerpo'])); pa=np.maximum(c.pd,c.pt); L=m(pa*sm(1.25,.75,c.h),p['pata']); L=m(pa*sm(.35,.15,c.h),p.get('pie',p['pata']*.7))
    fl=p.get('fleco',0); L=m(pa*sm(-.2,-.8,c.N[:,2])*sm(.25,.55,c.h)*(fl>0),fl); L=m(c.cola,p['cola']); L=m(c.cab,p['cabeza']); L=m(c.cab*sm(-.1,.45,c.mu),p['hocico'])
    if p.get('cuello'): L=m(sm(4,11,c.z-s.med['zF'])*(1-c.cab)*(1-pa),p['cuello'])
    zz_=zonas(s,c)
    for n_ in('copete','bigote','ceja'):
        if p.get(n_): L=m(zz_[n_],p[n_])
    if p.get('mejilla'): L=m(c.cab*(1-c.ore)*sm(3.2,4.8,c.ax)*sm(7.5,5.,c.q[:,2])*sm(3.,0.,c.q[:,1]),p['mejilla'])
    L=m(c.ore,p['oreja'])
    cero=np.maximum.reduce([c.trufa,sm(.42,.15,c.borde),sm(.35,.1,c.filtro),c.dentro,c.lengua,c.unas,c.dientes]); L=L*(1-cero); return np.maximum(L,0)
def sombra(s,P,N):
    a=np.zeros(len(P),np.float32); w=1.
    for h in(.5,1.2,2.4,4.5,8.): a+=w*np.clip((h-s.d(P+N*h))/h,0,1); w*=.72
    return np.clip(1-a*.36,.12,1)
def hebras(W=512,n=42,sem=3):
    r=np.random.default_rng(sem); A=np.zeros((W,W),np.float32); B=np.zeros((W,W),np.float32); yy,xx=np.mgrid[0:W,0:W]; c=W/n
    for j in range(n):
        for i in range(n):
            x=(i+.5*(j%2)+r.uniform(.1,.9))*c%W; y=(j+r.uniform(.1,.9))*c%W; h=r.uniform(.55,1.); t=r.random(); R=c*r.uniform(.52,.72); k=int(R)+2; X=np.arange(int(x)-k,int(x)+k+1); Y=np.arange(int(y)-k,int(y)+k+1); gx,gy=np.meshgrid(X,Y); d=np.hypot(gx+.5-x,gy+.5-y)/R; v=h*np.clip(1-d**1.5,0,1); I=(gy%W,gx%W); m=v>A[I]; A[I]=np.where(m,v,A[I]); B[I]=np.where(m,t,B[I])
    P=np.stack([xx/W*8*.999,yy/W*8*.999,np.zeros_like(xx)],-1).reshape(-1,3); return np.stack([A,B,np.zeros_like(A)],-1)
