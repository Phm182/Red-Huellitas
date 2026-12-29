# Tortuga, aves y peces: cuerpo y esqueleto propios. Los huesos que comparten nombre con los demas permiten usar el mismo cargador.
from bichos import *
def ojo(s,c,p,oj,ang,x,alto=.80,giro=0.,cuenca=.9,vert=0.,hundir=.0):
    """Ojo con parpado: p posicion, ang hacia el costado."""
    S_,C_=math.sin(math.radians(ang)),math.cos(math.radians(ang)); D=lambda k,y=0.:np.array((S_*k*x,y+vert*k,C_*k)); e=np.array((p[0]*x,p[1],p[2]),float)
    s.el(c,c,e+D(cuenca),(oj*1.08,oj*.96,oj*.96),(0,ang*x,0),.5,1); s.el('parp',c,e,(oj+.16,)*3,(0,0,0),.08); s.el('parp',c,e+D(oj*.98),(oj*1.05,oj*alto,oj*.82),(0,ang*x,giro*x),.2,1); s.abre.append(len(s.P)-1); d=s.T[0]@D(1.); s.ojos.append([*s.w(e),oj*s.T[2],*(d/np.linalg.norm(d)),1.12])
def boca_falsa(s,c,m,zt,y=-.4,w=.6):
    """Piezas minimas que el resto del taller espera: lengua, dientes y huecos escondidos adentro."""
    s.tubo('lengua','lengua',[(0,y,zt*.45),(0,y,zt*.55),(0,y,zt*.65),(0,y,zt*.72)],[w*.5,w*.6,w*.6,w*.4],.2,3,esc=(1,.4,1)); s.lengua=[(0,y,zt*.45),(0,y,zt*.6)]
    for x in(1,-1): s.co('dientes',c,(.2*x,y,zt*.5),(.2*x,y-.1,zt*.5),.08,.05,.05)
def grupos(s,extra=(),col=(.75,.70,.62)):
    g=s.grupo; g('tronco',0,1,col); g('cabeza',2.0,1,col); 
    for n in extra: g(n[0],n[1],1,col)
    g('orI',.6); g('orD',.6); g('trufa',.3,1,(.35,.30,.26)); g('parp',.35); g('mand',.5,1,(.75,.70,.6)); g('lengua',0,1,(.75,.30,.32)); g('unas',0,1,(.2,.17,.14)); g('dientes',0,1,(.95,.93,.86))
TB=dict(tipo='tortuga',cab=1.28,cx=19.,cy=16.5,cz=23.,dom=1.,pico=0.,pata=1.,escala=.42,boca=6.,oreja='nada',agua=0.,nY=15.5,nZ=30.)
def tortuga(b={}):
    b={**BASE,**TB,**b}; s=Esc(); grupos(s,[(n,2.4) for n in('pdI','pdD','ptI','ptD')]+[('cola',1.6)]); s.huecos=[]; s.abre=[]; cx,cy,cz=b['cx'],b['cy'],b['cz']; y0=8.6; ag=b['agua']
    # caparazon: cupula con reborde y placas marcadas
    s.se('tronco','lomo',(0,y0,0),(cx,cy*b['dom'],cz),2.25); s.se('tronco','lomo',(0,y0-1.0-cy,0),(cx*1.6,cy,cz*1.6),4.,(0,0,0),.8,1)
    s.se('tronco','lomo',(0,y0+.4,0),(cx*1.07,1.5,cz*1.06),2.3,(0,0,0),1.1); s.se('tronco','lomo',(0,y0-2.6,.5),(cx*.84,3.2,cz*.88),2.6,(0,0,0),1.2)
    s.placas=[]; H_=lambda x,z:y0+cy*b['dom']*max(0.,1-(abs(x)/cx)**2.25-(abs(z)/cz)**2.25)**(1/2.25)
    V=[(0,z*cz) for z in(-.74,-.38,0,.38,.74)]; C_=[(x*cx*.60,z*cz) for x in(1,-1) for z in(-.56,-.19,.19,.56)]
    for i,(x,z) in enumerate(V+C_): s.placas.append((x,H_(x,z),z)); s.el('tronco','lomo',(x,H_(x,z)-3.0,z),(4.6 if i<5 else 4.4,3.5,4.6),(0,0,0),2.6)
    nuca=np.array((0,b['nY'],b['nZ']),float); base=np.array((0,y0+1.0,cz*.70)); s.nuca=nuca
    s.co('tronco','cuello',base,nuca+(0,-.8,-1.2),4.6,3.5*b['cab'],1.6)
    J=s.J={}; xf,zf,xt,zt=cx*.80,cz*.56,cx*.78,-cz*.60
    def lado(x):
        n='I' if x>0 else 'D'; pd='pd'+n; pt='pt'+n; X=lambda *v:(v[0]*x,v[1],v[2]); p_=b['pata']
        if ag:
            s.co(pd,'brazo'+n,X(cx*.62,y0-1.5,zf),X(xf+1.5,6.6,zf+2.5),3.6*p_,3.0*p_,1.6); s.co(pd,'ante'+n,X(xf+1.5,6.4,zf+2.5),X(xf+4.5,3.4,zf+5.5),2.9*p_,2.4*p_,1.4); s.el(pd,'mano'+n,X(xf+5.6,2.0,zf+7.0),(3.4*p_,1.35,4.2*p_),(0,38*x,0),1.2)
            s.co(pt,'muslo'+n,X(cx*.60,y0-1.5,zt),X(xt+1.5,6.4,zt-2.5),4.2*p_,3.4*p_,1.6); s.co(pt,'pierna'+n,X(xt+1.5,6.2,zt-2.5),X(xt+4.0,3.4,zt-5.0),3.3*p_,2.5*p_,1.4); s.el(pt,'pie'+n,X(xt+5.2,2.0,zt-5.4),(3.6*p_,1.35,4.6*p_),(0,24*x,0),1.2)
        else:
            s.co(pd,'brazo'+n,X(cx*.60,y0-1.,zf),X(xf+1.2,8.0,zf+3.4),4.6*p_,4.2*p_,1.6); s.co(pd,'ante'+n,X(xf+1.2,7.8,zf+3.4),X(xf+1.0,3.6,zf+3.6),4.1*p_,3.5*p_,1.4); s.el(pd,'mano'+n,X(xf+1.0,2.6,zf+4.0),(3.8*p_,2.6,3.9*p_),(0,0,0),1.2)
            s.co(pt,'muslo'+n,X(cx*.58,y0-1.,zt),X(xt+1.0,7.6,zt-2.0),5.0*p_,4.4*p_,1.6); s.co(pt,'pierna'+n,X(xt+1.0,7.4,zt-2.0),X(xt+.8,3.6,zt-2.2),4.3*p_,3.7*p_,1.4); s.el(pt,'pie'+n,X(xt+.8,2.6,zt-1.8),(4.0*p_,2.6,4.0*p_),(0,0,0),1.2)
        for k_ in range(4):
            a=math.radians(-36+24*k_+(34*x if ag else 0)); fx,fz=(xf+(5.6 if ag else 1.0)),(zf+(7.0 if ag else 4.0)); r_=4.4*p_ if ag else 3.7*p_; s.co('unas','mano'+n,X(fx+math.sin(a)*r_*.86*(x if False else 1),1.6,fz+math.cos(a)*r_*.86),X(fx+math.sin(a)*(r_+1.3),.9,fz+math.cos(a)*(r_+1.3)),.72,.24,.1)
            fx,fz=(xt+(5.2 if ag else .8)),(zt-(5.4 if ag else 1.8)); a=math.radians(-36+24*k_+(20 if ag else 0)); s.co('unas','pie'+n,X(fx+math.sin(a)*r_*.86,1.6,fz+math.cos(a)*r_*.86),X(fx+math.sin(a)*(r_+1.2),.9,fz+math.cos(a)*(r_+1.2)),.72,.24,.1)
        J['brazo'+n]=('pecho',np.array(X(cx*.60,y0-1.,zf))); J['ante'+n]=('brazo'+n,np.array(X(xf+1.4,7.,zf+2.8))); J['mano'+n]=('ante'+n,np.array(X(xf+(4.2 if ag else 1.0),3.4,zf+(5.2 if ag else 3.6)))); J['dedoF'+n]=('mano'+n,np.array(X(xf+(5.6 if ag else 1.0),2.2,zf+(6.6 if ag else 4.6))))
        J['muslo'+n]=('pelvis',np.array(X(cx*.58,y0-1.,zt))); J['pierna'+n]=('muslo'+n,np.array(X(xt+1.2,6.8,zt-2.2))); J['pie'+n]=('pierna'+n,np.array(X(xt+(3.8 if ag else .8),3.4,zt-(4.8 if ag else 2.2)))); J['dedoT'+n]=('pie'+n,np.array(X(xt+(5.2 if ag else .8),2.2,zt-(5.0 if ag else 1.4))))
    J['pelvis']=(None,(0,y0,-cz*.4)); J['lomo']=('pelvis',(0,y0,0)); J['pecho']=('lomo',(0,y0,cz*.4)); s.par(lado)
    o=np.array((0,y0-2.0,-cz*.92)); s.colap=[o,o+(0,-1.6,-5.),o+(0,-2.8,-9.)]; s.tubo('cola',['cola1','cola2','cola2'],s.colap,[2.6,1.7,.5],1.4,6)
    s.marco(nuca,(0,0,0),b['cab']); s.Tcab=s.T; c='cabeza'; m='mandibula'
    s.el(c,c,(0,.6,2.6),(4.3,3.9,5.6)); s.el(c,c,(0,.3,6.6),(3.3,3.1,3.6),(8,0,0),2.0); s.co(c,c,(0,.4,8.6),(0,-.3-.5*b['pico'],10.0+.4*b['pico']),1.9,1.0,1.2)
    s.el('mand',m,(0,-2.3,5.6),(2.9,1.2,4.0),(-4,0,0),1.0); s.se(c,c,(0,-1.55,7.6),(2.6,.13,3.6),2.6,(-4,0,0),.12,1); s.huecos.append(len(s.P)-1); zt_=10.2; s.ztrufa=zt_
    s.el('trufa',c,(0,.9,9.9),(1.0,.5,.4),(0,0,0),.2); s.cara=dict(tipo='gato',zh=6.5,ojo=(3.1,1.5,5.4),oj=1.35)
    for x in(1,-1): s.el('trufa',c,(.42*x,.95,10.35),(.17,.17,.3),(0,0,0),.08,1); ojo(s,c,(3.0,1.55,5.5),1.35*b['ojo'],58,x,.74); s.el('orI' if x>0 else 'orD','oreja1I' if x>0 else 'oreja1D',(3.6*x,-.3,1.6),(1.0,1.6,1.6),(0,0,0),.6)
    s.nariz=[(.42,.95,10.3),.2]; s.boca=[(0,-1.4,10.4),(0,-1.5,10.3)]; boca_falsa(s,c,m,9.,-1.3); s.marco(); Hh=lambda *v:s.Tcab[1]+s.Tcab[2]*(s.Tcab[0]@np.array(v,float))
    J['cuello']=('pecho',base); J['cabeza']=('cuello',nuca); J['mandibula']=('cabeza',Hh(0,-1.6,2.4)); J['lengua1']=('mandibula',Hh(*s.lengua[0])); J['lengua']=('lengua1',Hh(*s.lengua[1])); J['cola1']=('pelvis',s.colap[0]); J['cola2']=('cola1',s.colap[1])
    for x,n in((1,'I'),(-1,'D')): J['oreja1'+n]=('cabeza',Hh(3.4*x,-.3,1.6)); J['oreja2'+n]=('oreja1'+n,Hh(3.8*x,-.3,1.6)); s.hueso('oreja2'+n)
    s.piv=(0,-1.6,2.4); s.b=b; s.med=dict(codo=8.,dy=0.,zF=zf,zT=zt,la=1.,an=1.6,pr=1.); return s
AB=dict(tipo='ave',cab=1.,pico='cono',cresta=0.,barbilla=0.,copete_a=0.,cuerpoL=1.,cuerpoW=1.,cuello_l=1.,cola_l=1.,cola_w=1.,cola_a=-38.,ala_l=1.,pata_l=.66,inc=46.,escala=.36,boca=5.,oreja='nada',ojo=1.,palmas=0.,pico_e=1.)
def ave(b={}):
    b={**BASE,**AB,**b}; s=Esc(); grupos(s,[(n,1.6) for n in('ptI','ptD')]+[('cola',1.2),('alI',.5),('alD',.5)]); s.huecos=[]; s.abre=[]; J=s.J={}; pl=b['pata_l']; y0=16.5*pl; W=8.6*b['cuerpoW']; LL=b['cuerpoL']; inc=math.radians(b['inc']); d=np.array((0,math.sin(inc),math.cos(inc))); c0=np.array((0,y0+9.2,0.)); u=np.array((0,math.cos(inc),-math.sin(inc)))
    s.el('tronco','pelvis',c0-d*5.0*LL,(W*.86,8.2,9.6*LL),(-b['inc'],0,0)); s.el('tronco','pecho',c0+d*3.6*LL-u*1.2,(W,9.0,9.8*LL),(-b['inc'],0,0),5)
    base=c0+d*8.0*LL; nuca=base+np.array((0,8.2*b['cuello_l'],2.4*b['cuello_l'])); s.nuca=nuca; s.co('tronco','cuello',base-(0,1.,0),nuca+(0,1.,.4),6.6*b['cuerpoW']**.6,4.6*b['cab'],4)
    # cola: abanico de plumas
    a=math.radians(b['cola_a']); dc=np.array((0,math.sin(a),-math.cos(a))); o=c0-d*11.5*LL; CL=20*b['cola_l']; s.colap=[o,o+dc*CL*.45,o+dc*CL]; cw=b['cola_w']
    for i in(-2,-1,0,1,2): s.co('cola','cola1' if i else 'cola2',o+(i*.7*cw,0,0),o+dc*CL*(1-.05*abs(i))+(i*1.9*cw,-.18*abs(i),0),2.0,1.55,.35,esc=(1,.30,1),R=(math.degrees(-a)*-1,0,0))
    s.el('cola','cola1',o+dc*2.,(4.2*cw**.5,2.8,5.5),(b['cola_a']*1.,0,0),1.6)
    hip=c0-d*3.0*LL-(0,4.,0)
    def lado(x):
        n='I' if x>0 else 'D'; pt='pt'+n; al='al'+n; X=lambda v:(v[0]*x,v[1],v[2])
        # ala plegada con dos hileras de plumas
        h=c0+d*7.0*LL+np.array((W*.80,1.0,0)); lw=26*b['ala_l']*LL**.5; e1=np.array((-.12,-.40,-.90)); e1/=np.linalg.norm(e1); s.el(al,'ala1'+n,X(h+e1*lw*.28+np.array((0,-.6,0))),(2.2,6.4,lw*.40),(-24,8*x,0),.5)
        for i in range(6): p0=h+e1*lw*(.28+.03*i)+np.array((.55,2.4-1.7*i,-.4*i)); s.co(al,'ala2'+n,X(p0),X(p0+e1*lw*(.64-.052*i)+np.array((-1.0,-.6+.35*i,0))),1.75,.95,.22,esc=(.42,1,1))
        for i in range(5): p0=h+e1*lw*(.10+.05*i)+np.array((1.05,3.0-1.9*i,0)); s.co(al,'ala1'+n,X(p0),X(p0+e1*lw*.26),1.7,1.25,.25,esc=(.45,1,1))
        J['ala1'+n]=('pecho',np.array(X(h))); J['ala2'+n]=('ala1'+n,np.array(X(h+e1*lw*.36)))
        k=hip+np.array((4.4*b['cuerpoW'],-2.6,2.2)); t=np.array((4.6*b['cuerpoW'],2.0,3.4)); tb=np.array((4.6*b['cuerpoW'],y0*.52,-.6))
        s.co(pt,'muslo'+n,X(hip+np.array((3.4*b['cuerpoW'],0,0))),X(tb+np.array((0,1.4,0))),4.2,1.7,2.4); s.co('trufa','pierna'+n,X(tb+np.array((0,1.6,0))),X(t+np.array((0,.3,-.4))),1.05,.95,.5)
        for a_,l_ in((-24,6.4),(0,7.4),(24,6.4),(180,4.6)):
            r=math.radians(a_); q=t+np.array((math.sin(r)*l_,-1.1,math.cos(r)*l_-.3)); s.co('trufa','pie'+n,X(t+np.array((0,-.6,0))),X(q),.98,.72,.4); s.co('unas','pie'+n,X(q),X(q+np.array((math.sin(r)*1.5,-.3,math.cos(r)*1.5))),.5,.12,.1)
        if b['palmas']: s.el('trufa','pie'+n,X(t+np.array((0,-1.25,3.4))),(3.4,.42,4.2),(0,0,0),.5)
        J['muslo'+n]=('pelvis',np.array(X(hip+np.array((3.4*b['cuerpoW'],0,0))))); J['pierna'+n]=('muslo'+n,np.array(X(tb))); J['pie'+n]=('pierna'+n,np.array(X(t)))
    J['pelvis']=(None,c0-d*2.); J['pecho']=('pelvis',c0+d*2.); s.par(lado); J['cuello']=('pecho',base); J['cola1']=('pelvis',o); J['cola2']=('cola1',s.colap[1])
    s.marco(nuca,(0,0,0),b['cab']); s.Tcab=s.T; c='cabeza'; m='mandibula'; s.el(c,c,(0,3.4,1.6),(5.5,5.4,5.9)); s.el(c,c,(0,2.4,4.2),(4.3,4.0,4.0),(0,0,0),3); pk=b['pico']; zt=9.6; q_=b['pico_e']
    if pk=='cono': s.co('trufa',c,(0,2.9,5.6),(0,2.2,11.2),2.5,.35,.5); s.co('mand',m,(0,1.7,5.4),(0,1.5,10.2),1.9,.30,.4); zt=11.2; cv=(0,1.98,8.8)
    if pk=='loro': s.tubo('trufa',c,[(0,3.6+.4*q_,5.8),(0,3.5+.6*q_,6.2+2.4*q_),(0,2.6-.2*q_,6.6+4.0*q_),(0,2.2-2.8*q_,6.6+4.0*q_)],[2.5*q_,2.3*q_,1.6*q_,.35],.4,6); s.co('mand',m,(0,1.8-.8*q_,5.6),(0,1.7-1.1*q_,6.2+2.4*q_),2.1*q_,1.1*q_,.5); zt=6.6+4.0*q_; cv=(0,1.75,8.2)
    if pk=='gallina': s.co('trufa',c,(0,3.2,5.8),(0,1.7,11.6),2.0,.4,.5); s.co('mand',m,(0,1.8,5.6),(0,1.1,10.2),1.5,.32,.4); zt=11.6; cv=(0,1.95,8.6)
    if pk=='pato': s.co('trufa',c,(0,2.7,5.6),(0,1.7,12.0),2.4,2.1,.6,esc=(1.25,.62,1)); s.co('mand',m,(0,1.0,5.6),(0,.7,11.4),2.0,1.8,.4,esc=(1.2,.42,1)); zt=13.6; cv=(0,1.15,9.5)
    if pk=='paloma': s.co('trufa',c,(0,2.8,5.8),(0,1.9,11.4),1.45,.45,.4); s.el('trufa',c,(0,3.7,7.4),(1.25,.8,1.3),(-10,0,0),.4); s.co('mand',m,(0,1.7,5.6),(0,1.3,10.4),1.15,.35,.4); zt=11.4; cv=(0,1.9,8.6)
    s.se(c,c,cv,(1.7,.10,3.0),2.4,(4,0,0),.1,1); s.huecos.append(len(s.P)-1); s.ztrufa=zt; s.cara=dict(tipo='gato',zh=5.8,ojo=(4.6,4.6,3.6),oj=1.3)
    if b['cresta']:
        k_=b['cresta']; g_=s.grupo('cresta',.3,1,(.78,.18,.16))
        for i,(z,h_) in enumerate(((5.6,3.0),(3.4,4.4),(1.0,4.6),(-1.4,3.8),(-3.4,2.4))): s.el('cresta',c,(0,8.2+h_*.35*k_-.18*abs(i-1.5),z),(.62,h_*.62*k_,1.55),(-14+9*i,0,0),.5)
        s.el('cresta',c,(0,7.8,1.4),(.75,1.6*k_,5.4),(0,0,0),.6)
    if b['barbilla']:
        s.grupo('cresta',.3,1,(.78,.18,.16))
        for x in(1,-1): s.el('cresta',c,(1.0*x,-1.9*b['barbilla'],6.6),(.75,2.5*b['barbilla'],1.5),(0,0,4*x),.4)
    if b['copete_a']:
        for i,(l_,a_) in enumerate(((1.0,24),(.92,38),(.78,52))): s.co(c,c,(0,7.6-.2*i,2.6-1.0*i),(0,7.6+9.5*b['copete_a']*l_*math.cos(math.radians(a_)),2.6-9.5*b['copete_a']*l_*math.sin(math.radians(a_))),1.0,.35,.5,esc=(.5,1,1))
    for x in(1,-1): s.el('trufa',c,(.72*x,3.7 if pk!='loro' else 5.2,6.9),(.26,.26,.5),(0,0,0),.12,1); ojo(s,c,(4.05,4.5,3.4),1.42*b['ojo'],66,x,.92,0,.75); s.el('orI' if x>0 else 'orD','oreja1I' if x>0 else 'oreja1D',(4.6*x,2.4,.2),(1.0,1.5,1.5),(0,0,0),.8)
    s.nariz=[(.72,3.7 if pk!='loro' else 5.2,7.2),.3]; s.boca=[(0,cv[1],zt),(0,cv[1]-.1,zt-.2)]; boca_falsa(s,c,m,8.,cv[1]-.3,.8); s.marco(); Hh=lambda *v:s.Tcab[1]+s.Tcab[2]*(s.Tcab[0]@np.array(v,float))
    J['cabeza']=('cuello',nuca); J['mandibula']=('cabeza',Hh(0,1.6,3.6)); J['lengua1']=('mandibula',Hh(*s.lengua[0])); J['lengua']=('lengua1',Hh(*s.lengua[1]))
    for x,n in((1,'I'),(-1,'D')): J['oreja1'+n]=('cabeza',Hh(4.2*x,2.4,.2))
    s.piv=(0,1.6,3.6); s.b=b; s.med=dict(codo=y0*.7,dy=0.,zF=4.,zT=-6.,la=1.,an=.9,pr=1.); return s

ZB=dict(tipo='pez',bL=1.,bH=1.,bW=1.,af=1.,ac=1.,doble=0.,veda=0.,redonda=0.,escala=.30,boca=5.,oreja='nada',ojo=1.,labios=1.)
def pez(b={}):
    b={**BASE,**ZB,**b}; s=Esc(); grupos(s,[('cola',.8),('aleta',.6),('alI',.5),('alD',.5)]); s.huecos=[]; s.abre=[]; L,H,W=b['bL'],b['bH'],b['bW']; y=26.; J=s.J={}; af,ac=b['af'],b['ac']; F_=(.13,1,1)
    s.el('tronco','pelvis',(0,y,1.),(6.0*W,8.6*H,13.*L)); s.co('tronco','cola1',(0,y+.2,-5*L),(0,y+.3,-15*L),6.6*H*.86,2.5*H**.5,4,esc=(.62*W,1,1)); s.nuca=np.array((0,y,8.*L))
    z0=-14.5*L
    if b['redonda']: s.co('cola','cola3',(0,y+.3,z0+1),(0,y+.3,z0-8*ac),2.2,6.6*ac,.6,esc=F_)
    else:
        for u in(1,-1): s.co('cola','cola3',(0,y+.3,z0+1.),(0,y+.3+u*(5.2+3.*b['veda'])*ac,z0-9.*ac),1.9,4.6*ac,1.2,esc=F_); s.co('cola','cola4',(0,y+.3+u*(4.6+3.*b['veda'])*ac,z0-8.*ac),(0,y+.3+u*(8.8+2.*b['veda'])*ac,z0-(16.+8*b['veda'])*ac),4.8*ac,(1.6+3.2*b['veda'])*ac,.8,esc=F_)
        if b['doble']:
            for u in(1,-1): s.co('cola','cola3',(0,y,z0+1.),(4.2*u*ac,y-3.4*ac,z0-10.*ac),1.7,4.0*ac,1.,esc=(1,.13,1),R=(0,0,-38*u))
    # aletas
    s.co('aleta','pelvis',(0,y+6.6*H,5.*L),(0,y+8.6*H+4.4*af,-1.5*L),2.2,4.6*af,1.,esc=F_); s.co('aleta','cola1',(0,y+8.0*H+3.8*af,-1.*L),(0,y+5.6*H+2.8*af*(1+b['veda']),-9.*L-4*b['veda']),4.4*af,2.2*af*(1+.8*b['veda']),1.,esc=F_)
    s.co('aleta','cola1',(0,y-6.4*H,-3.*L),(0,y-7.*H-3.4*af*(1+1.6*b['veda']),-9.*L-3*b['veda']),2.0,3.0*af*(1+.8*b['veda']),1.,esc=F_)
    for u in(1,-1):
        n='I' if u>0 else 'D'; h=np.array((5.0*W*u,y-2.6*H,7.0*L)); s.co('al'+n,'aleta'+n,h,h+np.array((4.6*u*af,-2.6*af,-5.6*af)),.9,2.9*af,.6,esc=(1,.16,1),R=(0,0,-34*u)); J['aleta'+n]=('pelvis',h); q=np.array((2.2*W*u,y-7.6*H,3.*L)); s.co('aleta','pelvis',q,q+np.array((1.8*u,-4.6*af,-3.6*af)),1.0,2.0*af,.7,esc=(.20,1,1),R=(0,0,18*u))
    c='cabeza'; m='mandibula'; s.marco((0,y,8.*L),(0,0,0),1.); s.Tcab=s.T; s.el(c,c,(0,-.2,1.6),(5.3*W,7.0*H,8.4)); s.el(c,c,(0,-.6,6.4),(3.7*W,4.4*H,4.6),(0,0,0),2.4)
    s.co(c,c,(0,.3,9.4),(0,.35,10.9),1.7,1.35*b['labios'],.8); s.co('mand',m,(0,-1.4,8.4),(0,-1.1,10.5),1.5,1.05*b['labios'],.7); s.se(c,c,(0,-.42,10.6),(1.3,.36,1.8),2.4,(0,0,0),.3,1); s.huecos.append(len(s.P)-1)
    zt=11.8; s.ztrufa=zt; s.cara=dict(tipo='gato',zh=6.,ojo=(4.2,1.6,5.2),oj=1.5)
    for u in(1,-1): ojo(s,c,(3.55*W,1.7*H,5.0),1.75*b['ojo'],74,u,.97,0,.55); s.el('orI' if u>0 else 'orD','oreja1I' if u>0 else 'oreja1D',(4.4*W*u,-.8,-1.),(1.1,3.6*H,2.4),(0,0,0),.5); s.el('trufa',c,(.7*u,2.0*H**.6,9.3),(.3,.25,.3),(0,0,0),.1)
    s.nariz=[(.8,2.4,9.8),.3]; s.boca=[(0,-.4,11.9),(0,-.5,11.8)]; boca_falsa(s,c,m,8.,-.6); s.marco(); Hh=lambda *v:s.Tcab[1]+np.array(v,float)
    J['pelvis']=(None,(0,y,1.)); J['cabeza']=('pelvis',(0,y,6.*L)); J['cola1']=('pelvis',(0,y,-4.*L)); J['cola2']=('cola1',(0,y,-10.*L)); J['cola3']=('cola2',(0,y,z0+.5)); J['cola4']=('cola3',(0,y,z0-8.*ac)); s.colap=[np.array(J['cola%d'%i][1],float) for i in(1,2,3,4)]+[np.array((0,y,z0-18*ac))]
    J['mandibula']=('cabeza',Hh(0,-.6,6.)); J['lengua1']=('mandibula',Hh(*s.lengua[0])); J['lengua']=('lengua1',Hh(*s.lengua[1]))
    for u,n in((1,'I'),(-1,'D')): J['oreja1'+n]=('cabeza',Hh(4.*W*u,-.8,1.))
    s.piv=(0,-.6,6.); s.b=b; s.med=dict(codo=8.,dy=0.,zF=6.,zT=-6.,la=1.,an=.7,pr=1.); return s
