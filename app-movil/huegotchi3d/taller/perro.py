from esc import *
BASE=dict(alto=1.,largo=1.,ancho=1.,prof=1.,hueso=1.,panza=1.,cab=1.21,cuello=.80,cuello_ang=0.,cab_ang=0.,
  hoc_l=1.,hoc_w=1.,hoc_h=1.,stop=1.,craneo_w=1.,frente=1.,labio=1.,cachete=1.,ojo=1.,ojo_sep=1.,trufa=1.,
  oreja='caida',oreja_e=1.,cola='sable',pata=1.,boca=17.,trufa_y=0.,arruga=0.,escala=1.,surco=1.6,belfo=0.,musculo=1.,tuck=0.,oreja_ab=0.,copete=0.,barba=0.,cejas=0.,papada=0.,melena=0.,polleras=0.,menton=0.,hoc_y=0.,arrugas_cuerpo=0.,pincel=0.,cola_r=1.,ojo_lat=0.,dientes=0.,mentonz=0.,unas=1.,cola_p=None)
def perro(b={}):
    """Perro parado, en cm: y arriba, z adelante. Con BASE sale un labrador adulto."""
    b={**BASE,**b}; s=Esc(); g=s.grupo; al,la,an,pr,hu=b['alto'],b['largo'],b['ancho'],b['prof'],b['hueso']
    g('tronco',0); g('cabeza',3.2)
    for n in('pdI','pdD'): g(n,3.4)
    for n in('ptI','ptD'): g(n,3.4)
    g('cola',2.4); g('orI',1.2); g('orD',1.2); g('trufa',.3,1,(.06,.05,.05)); g('parp',.45); g('mand',.8,1,(.80,.72,.64)); g('lengua',0,1,(.75,.30,.32)); g('unas',0,1,(.12,.10,.09)); g('dientes',0,1,(.95,.93,.86))
    # Alturas: las patas mandan; el tronco se apoya arriba. zF/zT: donde nacen las patas.
    codo=30.5*al; dy=codo-30.5; zF=9*la; zT=-25*la
    Y=lambda y:y+dy; Z=lambda z:z*la if z<0 else 9*la+(z-9)
    # --- tronco
    s.el('tronco','pecho',(0,Y(43),Z(5)),(9.7*an*b['musculo']**.4,13.6*pr,15*la),(-5,0,0))
    s.el('tronco','pecho',(0,Y(42.5),Z(14)),(8.6*an,11.2*pr,8.6),(-12,0,0),4)
    s.el('tronco','lomo',(0,Y(45.6),Z(-10)),(8.6*an,10.2*pr**.7,15*la),(3,0,0),6)
    s.el('tronco','lomo',(0,Y(40.5)-(pr-1)*6+b['tuck']*5,Z(-6)+b['tuck']*3),(7.2*an*b['panza'],7.4*b['panza'],15*la),(6+9*b['tuck'],0,0),5)
    s.el('tronco','pelvis',(0,Y(47.2),Z(-24)),(8.4*an,9.0,10.5),(14,0,0),5)
    s.tubo('tronco',['pecho','lomo','pelvis'],[(0,Y(54.6),Z(8)),(0,Y(53.4),Z(-4)),(0,Y(52.8),Z(-16)),(0,Y(51.6),Z(-27))],[3.6*an,3.4*an,3.6*an,3.8*an],4)
    s.el('tronco','pecho',(0,Y(43)-11.6*pr,Z(7)),(4.8*an,4.0,11*la),(5,0,0),5)
    s.el('tronco','pecho',(0,Y(44.6),Z(19.4)),(5.6*an,7.2*min(1,pr),3.9),(-16,0,0),5)
    # --- cuello y cabeza
    a=math.radians(b['cuello_ang']); lc=b['cuello']; base=np.array((0,Y(51),Z(13.5))); v=np.array((0,16.8*lc,12.2*lc)); v=np.array((0,v[1]*math.cos(a)-v[2]*math.sin(a),v[1]*math.sin(a)+v[2]*math.cos(a)))
    nuca=base+v
    s.co('tronco','cuello',base,nuca+(0,-1.5,-.5),9.4*an,6.9*b['cab'],6,esc=(.92,1,1))
    s.co('tronco','cuello',(0,Y(45),Z(18)),nuca+(0,-4.5,3.5),6.4*an,4.6*b['cab'],5,esc=(.92,1,1))
    s.nuca=nuca; mus=b['musculo']
    if b['papada']: s.el('tronco','cuello',(0,Y(47),Z(19.5))+(nuca-base)*.35,(3.6*an,6.*b['papada'],3.4),(-34,0,0),4)
    if b['melena']: s.el('tronco','cuello',base+(nuca-base)*.45+(0,-2.,1.5),(10.2*an*b['melena']**.5,11.*b['melena']**.5,8.5),(-38,0,0),5)
    if b['polleras']: s.el('tronco','lomo',(0,Y(38.5)-3*b['polleras'],Z(-8)),(8.6*an,9.*b['polleras'],22*la),(3,0,0),5)
    def lado(x):
        n='I' if x>0 else 'D'; pd='pd'+n; pt='pt'+n; X=lambda *v:(v[0]*x*an,v[1],v[2]); sx=7.7
        s.el('tronco','pecho',X(6.4,Y(46),Z(10.5)),(3.7*mus,10.5*pr,7*mus),(-22,0,-5*x),5)              # paleta
        s.co(pd,'brazo'+n,X(6.8,Y(41),Z(13.2)),X(7.7,codo+.4,zF-.6),4.9*hu*mus,3.9*hu*mus**.5,3)
        s.co(pd,'ante'+n,X(7.7,codo,zF-.6),X(sx,14.6*al,zF+1.5),3.95*hu,2.7*hu,2)
        s.el(pd,'ante'+n,X(7.8,25.5*al,zF+.3),(3.3*hu,6*al,3.8*hu),(4,0,0),2)
        s.el(pd,'ante'+n,X(sx,13.6*al,zF+1.7),(2.62*hu,2.8,2.75*hu),(0,0,0),1.8)                # muneca
        s.co(pd,'mano'+n,X(sx,13*al,zF+1.8),X(sx,4.8,zF+3.3),2.55*hu,2.5*hu,1.2)
        pata(s,pd,'dedoF'+n,X(sx,2.75,zF+5.6),x,1.1*b['pata'])
        kY=32*al+(1-al)*3; hY=16*al+(1-al)*2
        s.el(pt,'muslo'+n,X(6.6,Y(41.5),zT+.6),(4.9*mus,10.6,9.0*mus),(-18,0,0),2)
        s.co(pt,'muslo'+n,X(6.7,Y(45),zT),X(7.3,kY,zT+7.4),6.4,4.3*hu,4.2,esc=(.88,1,1))
        s.co(pt,'pierna'+n,X(7.3,kY,zT+6.6),X(7.1,hY,zT-7.2),4.4*hu,2.6*hu,3.4,esc=(.9,1,1))
        s.el(pt,'pierna'+n,X(7.2,(kY+hY)/2+3,zT+.6),(3.3*hu,6*al+.6,4.1*hu),(42,0,0),2.2)
        s.co(pt,'pie'+n,X(7.1,hY+.2,zT-7.9),X(7.1,4.8,zT-5.5),2.6*hu,2.5*hu,1.6)
        s.co(pt,'pierna'+n,X(7.2,hY+8*al,zT-4.4),X(7.1,hY+.8,zT-8.7),1.1*hu,1.75*hu,1.8)
        pata(s,pt,'dedoT'+n,X(7.1,2.75,zT-3.2),x,1.05*b['pata'])
    s.par(lado)
    cola(s,b,np.array((0,Y(51.4),Z(-31.5))))
    s.marco(nuca,(b['cab_ang'],0,0),b['cab']); s.Tcab=s.T; {'gato':cabeza_gato,'perro':cabeza}.get(b.get('tipo','perro'),cabeza_chico)(s,b); s.marco()
    X=lambda x,*v:np.array((v[0]*x*an,v[1],v[2])); kY=32*al+(1-al)*3; hY=16*al+(1-al)*2; H=lambda *v:s.Tcab[1]+s.Tcab[2]*(s.Tcab[0]@np.array(v,float))
    J=s.J={}; J['pelvis']=(None,(0,Y(49),Z(-23))); J['lomo']=('pelvis',(0,Y(50),Z(-13))); J['pecho']=('lomo',(0,Y(50),Z(1))); J['cuello']=('pecho',base); J['cabeza']=('cuello',nuca); J['mandibula']=('cabeza',H(*s.piv)); J['lengua1']=('mandibula',H(*s.lengua[0])); J['lengua']=('lengua1',H(*s.lengua[1]))
    ct=s.colap; 
    for i,p in enumerate(ct[:4]): J[f'cola{i+1}']=('pelvis' if i==0 else f'cola{i}',p)
    for x,n in((1,'I'),(-1,'D')):
        J['brazo'+n]=('pecho',X(x,6.8,Y(41),Z(13.2))); J['ante'+n]=('brazo'+n,X(x,7.7,codo+.2,zF-.6)); J['mano'+n]=('ante'+n,X(x,7.7,13.3*al,zF+1.7)); J['dedoF'+n]=('mano'+n,X(x,7.7,4.2,zF+3.3))
        J['muslo'+n]=('pelvis',X(x,6.7,Y(45),zT)); J['pierna'+n]=('muslo'+n,X(x,7.4,kY,zT+7.6)); J['pie'+n]=('pierna'+n,X(x,7.1,hY+.2,zT-7.6)); J['dedoT'+n]=('pie'+n,X(x,7.1,4.2,zT-5.6))
        for i,p in enumerate(s.orep[n]): J[f'oreja{i+1}{n}']=('cabeza' if i==0 else f'oreja{i}{n}',H(*p))
    s.b=b; s.med=dict(codo=codo,dy=dy,zF=zF,zT=zT,la=la,an=an,pr=pr); return s
def pata(s,g,h,c,x,e):
    c=np.array(c,float); s.el(g,h,c+(0,.2,-.5),(3.0*e,2.6*e,3.7*e),(0,0,0),1.8)
    for dx,dz,r in((-2.0,2.0,1.3),(-.74,3.1,1.45),(.74,3.1,1.45),(2.0,2.0,1.3)):
        s.el(g,h,c+np.array((dx*e,-.95*e,dz*e)),(r*.88*e,r*1.06*e,r*1.5*e),(12,dx*7,0),.5)
        s.co('unas',h,c+np.array((dx*1.10*e,-1.25*e,(dz+r*1.05)*e)),c+np.array((dx*1.16*e,-1.95*e,(dz+r*1.05+.95)*e)),.40*e,.17*e,.1)
def cola(s,b,o):
    hs=['cola1','cola2','cola3','cola4']; P={
     'sable':([(0,0,0),(0,-1.5,-8),(0,-6.5,-16),(0,-11,-25)],[3.4,2.9,2.3,1.2]),
     'enroscada':([(0,1,0),(0,9,-5),(1.5,15,2),(3.2,11,9),(4.0,5.5,6.5)],[3.3,3.0,2.9,2.5,1.5]),
     'alta':([(0,1,0),(0,7,-5.5),(0,15,-9.5),(0,22,-10.5)],[2.9,2.4,1.9,1.0]),
     'gato':([(0,.5,0),(0,1.0,-10),(0,4.0,-20),(0,11,-27.5),(0,19.5,-29)],[2.5,2.15,2.0,1.9,1.45]),
     'latigo':([(0,0,0),(0,-2.5,-9),(0,-5,-19),(0,-3.5,-29)],[2.8,2.0,1.5,.75]),
     'baja':([(0,-.5,0),(0,-6.5,-5),(0,-15,-8),(0,-24,-12)],[3.3,2.8,2.4,1.2]),
     'pluma':([(0,1,0),(0,8.5,-3.5),(1.2,13.5,3.5),(2.4,11,11)],[2.8,2.8,2.9,1.8]),
     'munon':([(0,.4,0),(0,1.8,-3.4)],[2.5,1.7]),
     'pompon':([(0,.8,0),(0,3.4,-2.6)],[3.4,3.0]),
     'gato_l':([(0,.5,0),(0,.5,-10),(0,2.5,-20),(0,8,-28),(0,16,-31)],[2.6,2.4,2.3,2.2,1.6]),
     'nada':([(0,0,.6),(0,0,-.6)],[1.8,1.4]),
     'huron':([(0,-.5,0),(0,-3.5,-8),(0,-5.5,-17),(0,-5.0,-25)],[2.5,2.1,1.7,.9]),
     'rulito':([(0,1,0),(1.6,3.2,-2.4),(-.6,5.2,-3.6),(-1.4,3.0,-5.0)],[1.3,1.15,1.0,.6]),
     'corta':([(0,1,0),(0,4.5,-3)],[2.6,1.5])}[b['cola']]
    s.colap=[o+np.array(p,float) for p in P[0]]; s.tubo('cola',hs[:len(P[0])],s.colap,[r*b['cola_r'] for r in P[1]],1.5,8)
def cabeza(s,b):
    """En el marco de la nuca: z hacia el hocico, y hacia arriba."""
    ty0=b['trufa_y']; c='cabeza'; hl,hw,hh,cw=b['hoc_l'],b['hoc_w'],b['hoc_h'],b['craneo_w']; zs=10.6; Zh=lambda z:zs+(z-zs)*hl if z>zs else z
    s.el(c,c,(0,3.1,4.6),(6.1*cw,5.7,7.0),(-5,0,0))                                  # craneo
    s.el(c,c,(0,6.2*b['frente']**.5,7.3),(4.6*cw,2.9*b['frente'],4.4),(12,0,0),3)             # frente
    s.se(c,c,(0,-.75,Zh(14.6)),(3.7*hw,3.35*hh,6.4*hl),2.5,(3,0,0),3.2)                # hocico
    s.co(c,c,(0,2.7,10.6),(0,1.35+b['trufa_y']*.55,Zh(19.6)-2.6*(1-hl)),2.3*hw**.6,1.85*min(hw**.6,hl**.25),2.4)
    if b['arruga']:
        for i,(y,z,w) in enumerate(((4.5,11.0,3.2),(6.4,10.2,3.6),(8.1,8.3,3.4))):
            for x in(1,-1): s.co(c,c,(0,y-.5,z+.15),(w*x,y+.55,z-1.5),.62*b['arruga'],.40*b['arruga'],.7)
        for x in(1,-1): s.tubo(c,c,[(0*x,5.0+ty0*.45,Zh(12.6)),(2.0*x,4.3,Zh(13.0)),(3.9*x,1.9,Zh(12.4)),(5.0*x,-1.6,Zh(10.6))],[.72,.85,.85,.5],.8,5)                       # cana nasal
    s.el(c,c,(0,-5.0,2.5),(5.2*cw,4.4,6.6),(0,0,0),4)                                 # garganta
    if b['copete']: k_=b['copete']; s.el(c,c,(0,7.4+.8*k_,4.2),(5.0*cw*k_**.5,3.8*k_,5.6*k_**.5),(4,0,0),2.4)
    if b['barba']:
        for x in(1,-1): s.el(c,c,(2.7*hw*x,-2.6*hh-.8*b['barba'],Zh(15.2)),(2.5*hw,3.0*b['barba'],3.8*hl**.6),(4,-6*x,14*x),2.2)
    # paladar: hueco por debajo del hocico, deja los labios de los costados
    piv=np.array((0,-1.6,5.2)); s.huecos=[]; s.abre=[]
    def md(v): v=np.array(v,float)-piv; a=math.radians(b['boca']); return piv+np.array((v[0],v[1]*math.cos(a)-v[2]*math.sin(a),v[1]*math.sin(a)+v[2]*math.cos(a)))
    m='mandibula'; zc=Zh(18.3)
    for x in(1,-1): s.co('mand',m,md((2.9*hw**.5*x,-3.3,6.5)),md((1.15*hw*x,-4.3*hh**.4,zc-1.4)),1.75,1.35*hw**.5,1.5)      # ramas
    s.el('mand',m,md((0,-4.45*hh**.4,zc-1.6)),(2.15*hw,1.45,2.3),(b['boca'],0,0),1.3)                               # menton
    s.co('mand',m,md((0,-4.7,8)),md((0,-4.75*hh**.4,zc-2.5)),2.0,1.25*hw,2.2)                                       # piso
    s.se('mand',m,md((0,-2.65,13.2)),(1.55*hw,1.35,5.6*hl),2.6,(b['boca']+1,0,0),.5,1); s.huecos.append(len(s.P)-1)                               # hueco
    oj=1.55*b['ojo']; ex,ey,ez=3.2*b['ojo_sep'],3.05,9.4; s.cara=dict(ojo=(ex,ey,ez),tipo='perro',zh=zs,oj=oj)
    def lado(x):
        X=lambda *v:(v[0]*x,v[1],v[2]); q=b['cachete']
        s.el(c,c,X(3.9*cw,-.3,5.6),(2.9*q,4.0*q,5.2),(0,8*x,6*x),3)                   # cachete
        s.el(c,c,X(2.0*hw+.55*b['belfo'],-2.35*hh-.35*b['belfo'],Zh(15.9)-.25*b['belfo']),(2.05*hw*b['labio'],2.75*hh*b['labio'],4.9*hl),(3,(-3+16*b['belfo'])*x,0),b['surco'])  # labio
        s.el(c,c,X(2.9*b['ojo_sep'],5.05,8.5),(2.3,1.4,2.2),(0,14*x,-10*x),2.0)            # arco de la ceja
        s.el(c,c,X(3.7*b['ojo_sep'],1.0,9.0),(1.9,1.3,2.0),(0,16*x,0),1.8)                  # pomulo
        if b['cejas']: s.el(c,c,X(3.0*b['ojo_sep'],5.7,10.2),(1.9,.95*b['cejas'],1.4*b['cejas']),(-18,18*x,-14*x),1.4)
        e=np.array(X(ex,ey,ez)); s.el(c,c,e+np.array((.28*x,.0,.9)),(oj*1.08,oj*.92,oj*.95),(0,18*x,0),.8,1)
        s.el('parp',c,e,(oj+.2,)*3,(0,0,0),.1)
        s.el('parp',c,e+np.array((.42*x,-.26,1.70)),(oj*1.06,oj*.58,oj*1.25),(-3,15*x,7*x),.25,1); s.abre.append(len(s.P)-1)
        d=s.T[0]@np.array((.20*x,-.03,.98)); s.ojos.append([*s.w(e),oj*s.T[2],*d,1.02])
        oreja(s,b,'orI' if x>0 else 'orD',x)
    s.par(lado)
    zt=Zh(20.6); s.ztrufa=zt; t=b['trufa']                                                             # trufa
    ty=b['trufa_y']; s.el('trufa',c,(0,1.45+ty,zt),(2.05*t,1.55*t,1.5*t),(-14,0,0),.3)
    s.el('trufa',c,(0,.45+ty,zt+.35),(1.15*t,1.25*t,1.05*t),(0,0,0),.7)
    for x in(1,-1): s.el('trufa',c,(1.0*x*t,1.35+ty,zt+1.35*t),(.5*t,.42*t,.75*t),(0,32*x,0),.25,1)
    # hueco de la boca (despues de los labios, asi los recorta) y lengua
    s.se(c,c,(0,-4.55*hh**.5,Zh(13.0)),(2.2*hw,1.75,5.5*hl),2.4,(-4,0,0),.7,1); s.huecos.append(len(s.P)-1)
    # colmillos
    for x in(1,-1):
        s.co('dientes',c,(1.72*hw*x,-2.9,Zh(17.0)),(1.62*hw*x,-4.35,Zh(16.9)),.42,.10,.1); s.co('dientes',m,md((1.32*hw*x,-3.6,zc-2.0)),md((1.42*hw*x,-2.35,zc-1.9)),.38,.09,.1)
    for x in(-.75,-.25,.25,.75): s.co('dientes',m,md((x*hw,-3.6,zc-.75)),md((x*hw,-2.95,zc-.7)),.24,.17,.1)
    s.nariz=[(1.0*t,1.35+ty,zt+1.2*t),.62*t]; s.boca=[(0,.2+ty,zt+1.3),(0,-1.6,zt+.9)]
    lz=zc+.9; L=[md((0,-3.1,7.5)),md((0,-2.75,12)),md((0,-2.95,zc-1.6)),md((0,-3.55,lz)),md((0,-5.0,lz+1.0))]
    s.tubo('lengua','lengua',L,[1.2*hw,1.62*hw,1.72*hw,1.62*hw,1.15*hw],.4,6,esc=(1,.36,.8)); s.lengua=[md((0,-3.1,8.)),md((0,-2.9,zc-1.))]; s.piv=piv
def oreja(s,b,g,x):
    X=lambda v:(v[0]*x,v[1],v[2]); n=g[-1]; e=b['oreja_e']; h=['oreja1'+n,'oreja2'+n]; cw=b['craneo_w']
    o=np.array((5.0*cw,5.2,2.6)); t=b['oreja']; s.orep=getattr(s,'orep',{})
    if t in('caida','larga'):
        L=1. if t=='caida' else 1.5; o=np.array((4.7*cw,4.2,1.5))
        P=[(-.2,.3,-.2),(1.7,.45,.4),(2.6,-2.0*L,1.3),(2.75,-5.3*L,2.9),(2.3,-8.3*L,4.4)]; W=[2.3,2.95,2.6,1.7,.6]
        s.tubo(g,h,[X(o+np.array(p)*(1,e,e)) for p in P],[w*e for w in W],1.2,6,esc=(.27/e**.5,1,1)); s.orep[n]=[X(o),X(o+np.array(P[2])*(1,e,e))]
    elif t=='gato':
        a=np.array((3.55*cw+.6*b['oreja_ab'],5.3-.8*b['oreja_ab'],3.2)); q=np.array((1.9+3.2*b['oreja_ab'],6.4-1.2*b['oreja_ab'],-.6)); s.orep[n]=[X(a),X(a+q*.5*e)]; Rr=(-6,30*x,0)
        s.co(g,h[0],X(a),X(a+q*e),3.75*e,.50*e,1.9,esc=(1,1,.27),R=Rr); s.co(g,h[0],X(a+np.array((.45,.6,1.30))),X(a+q*e*.88+np.array((.25,0,.66))),2.85*e,.28*e,.4,1,esc=(1,1,.40),R=Rr)
        if b['pincel']: s.co(g,h[0],X(a+q*e*.92),X(a+q*e+np.array((.35,2.4,-.1))*b['pincel']),.55,.10,.5)
    elif t=='spaniel':
        P=[(-.1,-1.0,-.2),(1.6,-1.2,.5),(2.6,-4.6,1.3),(2.9,-9.2,2.3),(2.4,-13.2,3.3)]; W=[2.4,3.2,3.6,3.5,1.7]; o=np.array((4.7*cw,4.2,1.5))
        s.tubo(g,h,[X(o+np.array(p)*(1,e,e)) for p in P],[w*e for w in W],1.2,6,esc=(.27/e**.5,1,1)); s.orep[n]=[X(o),X(o+np.array(P[2])*(1,e,e))]
    elif t=='boton':
        P=[(-.5,1.2,.2),(.7,2.3,.7),(1.8,1.4,1.9),(2.2,-.8,3.1),(2.1,-3.0,4.0)]; W=[1.9,2.5,2.4,1.6,.5]; o=np.array((4.5*cw,4.4,1.6))
        s.tubo(g,h,[X(o+np.array(p)*(1,e,e)) for p in P],[w*e for w in W],1.2,6,esc=(.30/e**.5,1,1)); s.orep[n]=[X(o),X(o+np.array(P[2])*(1,e,e))]
    elif t=='triangulo':     # caida en triangulo, corta: boxer, rottweiler
        P=[(-.5,.7,.1),(1.2,1.1,.6),(2.6,-.3,1.5),(3.0,-2.7,2.5),(2.6,-4.9,3.2)]; W=[1.9,2.6,2.5,1.7,.45]; o=np.array((4.5*cw,4.4,1.4))
        s.tubo(g,h,[X(o+np.array(p)*(1,e,e)) for p in P],[w*e for w in W],1.2,6,esc=(.28/e**.5,1,1)); s.orep[n]=[X(o),X(o+np.array(P[2])*(1,e,e))]
    elif t=='rosa':
        P=[(-.4,.9,.3),(.8,1.6,-.7),(1.8,1.0,-2.2),(2.3,-.5,-3.5),(2.4,-1.9,-4.2)]; W=[1.8,2.1,1.8,1.2,.4]; o=np.array((4.5*cw,4.2,1.8))
        s.tubo(g,h,[X(o+np.array(p)*(1,e,e)) for p in P],[w*e for w in W],1.2,6,esc=(.36/e**.5,1,1)); s.orep[n]=[X(o),X(o+np.array(P[2])*(1,e,e))]
    elif t=='semi':
        a=o+(-1.35,1.5,.9); q=np.array((1.4,4.4,-.4)); s.orep[n]=[X(a),X(a+q*.8*e)]; Rr=(-8,24*x,0); f_=a+q*e
        s.co(g,h[0],X(a),X(f_),2.95*e,1.95*e,1.6,esc=(1,1,.34),R=Rr); s.co(g,h[0],X(a+np.array((.5,.4,1.2))),X(a+q*e*.86+np.array((.2,0,.8))),2.1*e,1.2*e,.45,1,esc=(1,1,.40),R=Rr)
        s.tubo(g,h[1],[X(f_+np.array((-.05,-.2,-.1))),X(f_+np.array((.25,1.0,.9))*e),X(f_+np.array((.55,.4,2.5))*e),X(f_+np.array((.75,-1.5,3.6))*e)],[1.9*e,1.75*e,1.3*e,.4*e],.7,5,esc=(1,.42,.62))
    elif t=='murcielago':
        a=o+(-1.5,1.4,.9); q=np.array((1.0+3*b['oreja_ab'],6.6,-.3)); s.orep[n]=[X(a),X(a+q*.5*e)]; Rr=(-8,24*x,0)
        s.co(g,h[0],X(a),X(a+q*e),2.9*e,1.75*e,1.7,esc=(1,1,.34),R=Rr); s.co(g,h[0],X(a+np.array((.45,.4,1.25))),X(a+q*e*.95+np.array((.25,0,.8))),2.15*e,1.2*e,.45,1,esc=(1,1,.40),R=Rr)
    elif t=='conejo':
        a=np.array((2.4*cw,6.6,1.6)); q=np.array((1.5+5*b['oreja_ab'],15.5,-3.6)); s.orep[n]=[X(a),X(a+q*.42*e)]; Rr=(-14,34*x,0); m_=a+q*.5*e
        s.co(g,h[0],X(a),X(m_),1.75,2.55,1.4,esc=(1,1,.40),R=Rr); s.co(g,h[1],X(m_),X(a+q*e),2.55,1.0,.3,esc=(1,1,.36),R=Rr); s.co(g,h[0],X(a+np.array((.3,1.4,.95))),X(m_+np.array((.3,0,.9))),.9,1.75,.3,1,esc=(1,1,.42),R=Rr); s.co(g,h[1],X(m_+np.array((.3,0,.9))),X(a+q*e*.94+np.array((.2,0,.75))),1.75,.5,.2,1,esc=(1,1,.42),R=Rr)
    elif t=='belier':
        P=[(-.2,.6,-.4),(2.2,1.0,-.7),(3.9,-2.2,-.9),(4.3,-7.4,-.5),(4.0,-12.4,.1)]; W=[1.9,2.4,2.7,2.7,1.2]; o=np.array((3.4*cw,6.0,.2))
        s.tubo(g,h,[X(o+np.array(p)*(1,e,e)) for p in P],[w*e for w in W],1.3,6,esc=(.34/e**.5,1,1)); s.orep[n]=[X(o),X(o+np.array(P[2])*(1,e,e))]
    elif t=='redonda':       # hamster, cobayo, huron, raton
        a=np.array((4.3*cw,6.0,2.2)); q=np.array((1.3+2*b['oreja_ab'],2.6,-.4)); s.orep[n]=[X(a),X(a+q*.6*e)]; Rr=(-6,34*x,0)
        s.co(g,h[0],X(a),X(a+q*e),2.3*e,2.2*e,1.1,esc=(1,1,.30),R=Rr); s.co(g,h[0],X(a+np.array((.35,.5,1.0))),X(a+q*e+np.array((.25,0,.75))),1.6*e,1.5*e,.35,1,esc=(1,1,.42),R=Rr)
    elif t=='erecta':
        a=o+(-1.35,1.5,.9); q=np.array((1.15+5*b['oreja_ab'],6.3-1.6*b['oreja_ab'],-.5)); s.orep[n]=[X(a),X(a+q*.5*e)]; Rr=(-10,26*x,0)
        s.co(g,h[0],X(a),X(a+q*e),2.95*e,.62*e,1.6,esc=(1,1,.36),R=Rr)
        s.co(g,h[0],X(a+np.array((.55,.3,1.25))),X(a+q*e*.86+np.array((.35,0,.75))),2.15*e,.30*e,.45,1,esc=(1,1,.40),R=Rr)
def cabeza_gato(s,b):
    c='cabeza'; m='mandibula'; s.huecos=[]; s.abre=[]; piv=np.array((0,-1.2,5.0)); an=b['boca']; hl,hw,cw,hy=b['hoc_l'],b['hoc_w'],b['craneo_w'],b['hoc_y']; Zg=lambda z:8.6+(z-8.6)*hl if z>8.6 else z
    def md(v): v=np.array(v,float)-piv; a=math.radians(an); return piv+np.array((v[0],v[1]*math.cos(a)-v[2]*math.sin(a),v[1]*math.sin(a)+v[2]*math.cos(a)))
    s.el(c,c,(0,3.0,4.2),(6.3*cw,5.5,6.4),(-4,0,0)); s.el(c,c,(0,5.5,6.5),(4.5*cw,2.8*b['frente'],4.0),(14,0,0),3); s.el(c,c,(0,-1.4,3.0),(5.2*cw,4.2,5.6),(0,0,0),4)
    if b['copete']: s.el(c,c,(0,7.0,3.2),(4.6*cw,2.6*b['copete'],5.),(4,0,0),2.6)
    s.co(c,c,(0,4.7,8.2),(0,1.25+hy,Zg(11.5)),2.3,1.20,2.2); s.se(c,c,(0,-.1+hy*.6,Zg(9.4)),(3.1*hw,2.4,3.0*hl**.5),2.4,(4,0,0),2.6)
    s.el('mand',m,md((0,-3.05,Zg(10.2))),(1.75*hw+.35*b['menton'],1.15+.3*b['menton'],1.7),(an,0,0),1.2); s.co('mand',m,md((0,-3.0,6.5)),md((0,-3.15,Zg(9.6))),1.7,1.2,1.6)
    for x in(1,-1): s.co('mand',m,md((2.6*x,-2.5,5.6)),md((.9*x,-3.05,Zg(9.7))),1.5,1.15,1.4)
    s.se('mand',m,md((0,-1.75,Zg(9.2))),(1.05*hw,.75,2.5*hl**.5),2.6,(an+1,0,0),.4,1); s.huecos.append(len(s.P)-1)
    oj=1.95*b['ojo']; ex,ey,ez=3.0*b['ojo_sep'],2.55,8.35; s.cara=dict(ojo=(ex,ey,ez),tipo='gato',zh=9.0,oj=oj); g_=b.get('ojo_giro',17.); al_=b.get('ojo_alto',.61)
    def lado(x):
        X=lambda *v:(v[0]*x,v[1],v[2]); q=b['cachete']
        s.el(c,c,X(3.8*cw,-.6,5.9),(2.9*q,3.2*q,3.9),(0,10*x,4*x),3); s.el(c,c,X(1.34*hw,-1.15+hy*.8,Zg(11.35)),(1.74*hw,1.42*b['labio'],1.62*hl**.4),(0,12*x,-8*x),.9); s.el(c,c,X(2.9*b['ojo_sep'],4.75,7.7),(2.3,1.2,2.0),(0,18*x,-14*x),1.8)
        if b['barba']: s.el(c,c,X(5.2*cw,-2.4,4.4),(2.6,4.6*b['barba'],3.4),(0,10*x,22*x),2.6)
        if b['arrugas_cuerpo']:
            for i_ in range(3): s.co(c,c,X(.6+.9*i_,7.6-.35*i_,7.4-.6*i_),X(.8+1.1*i_,5.2,9.3-.5*i_),.34,.26,.5)
        e=np.array(X(ex,ey,ez)); s.el(c,c,e+np.array((.34*x,0,.9)),(oj*1.08,oj*.95,oj*.95),(0,22*x,0),.8,1); s.el('parp',c,e,(oj+.2,)*3,(0,0,0),.1)
        s.el('parp',c,e+np.array((.55*x,-.05,1.75)),(oj*1.08,oj*al_,oj*1.25),(-2,18*x,g_*x),.25,1); s.abre.append(len(s.P)-1)
        d=s.T[0]@np.array((.26*x,.0,.965)); s.ojos.append([*s.w(e),oj*s.T[2],*d,1.02]); oreja(s,b,'orI' if x>0 else 'orD',x)
    s.par(lado); zt=Zg(12.65)+1.25*max(0,1-hl); s.ztrufa=zt; t=b['trufa']
    s.el('trufa',c,(0,.62+hy,zt),(1.02*t,.50*t,.52),(-20,0,0),.25); s.el('trufa',c,(0,.12+hy,zt+.02),(.42*t,.62*t,.40),(0,0,0),.3)
    for x in(1,-1): s.el('trufa',c,(.55*x*t,.50+hy,zt+.48),(.22,.14,.28),(0,30*x,0),.12,1); s.co('dientes',c,(.95*x,-1.9,Zg(11.2)),(.92*x,-3.0,Zg(11.2)),.22,.06,.1)
    s.se(c,c,(0,-2.95+hy*.5,Zg(9.4)),(1.5*hw,.95,2.7*hl**.5),2.4,(-3,0,0),.45,1); s.huecos.append(len(s.P)-1); s.nariz=[(.55*t,.50+hy,zt+.45),.28]; s.boca=[(0,-.1+hy,zt+.45),(0,-1.9+hy*.7,zt+.15)]
    s.tubo('lengua','lengua',[md((0,-2.5,6.8)),md((0,-2.2,8.4)),md((0,-2.25,Zg(9.8))),md((0,-2.5,Zg(10.6)))],[.7,.95,.95,.5],.3,5,esc=(1,.32,.8)); s.lengua=[md((0,-2.4,7.2)),md((0,-2.2,Zg(9.2)))]; s.piv=piv
def cabeza_chico(s,b):
    """Cabeza de animal chico: conejo, hamster, cobayo, huron, erizo, chanchito. Ojos a los costados y boca chica."""
    c='cabeza'; m='mandibula'; s.huecos=[]; s.abre=[]; an=b['boca']; hl,hw,hh,cw=b['hoc_l'],b['hoc_w'],b['hoc_h'],b['craneo_w']; hy=b['hoc_y']; z0=7.4; Z=lambda z:z0+(z-z0)*hl if z>z0 else z; piv=np.array((0,-1.4+hy*.5,4.6)); q=b['cachete']; ch=b['tipo']=='chancho'
    def md(v): v=np.array(v,float)-piv; a=math.radians(an); return piv+np.array((v[0],v[1]*math.cos(a)-v[2]*math.sin(a),v[1]*math.sin(a)+v[2]*math.cos(a)))
    s.el(c,c,(0,2.7,3.4),(5.5*cw,5.1*b['frente'],6.4),(-6,0,0)); s.el(c,c,(0,-1.2,2.8),(4.9*cw,4.2,5.4),(0,0,0),4)
    s.se(c,c,(0,.3+hy,Z(9.0)),(3.35*hw,3.1*hh,4.3*hl),2.3,(6,0,0),3.4); s.co(c,c,(0,4.4,7.0),(0,1.7+hy,Z(12.2)),2.9*hw**.5,1.6*hw,2.6)
    zt=Z(13.2)+(1.9 if ch else 0); s.ztrufa=zt; s.cara=dict(tipo='gato',zh=z0,oj=0)
    if ch:       # hocico de chancho: disco con dos agujeros
        s.co(c,c,(0,.5+hy,Z(9.)),(0,.75+hy,zt-2.75),3.0*hw,2.55*hw,1.4); s.se('trufa',c,(0,.8+hy,zt-.1),(2.85*hw,2.35*hw,1.05),3.4,(-4,0,0),.45)
        for x in(1,-1): s.el('trufa',c,(1.05*x*hw,.85+hy,zt+.95),(.52,.80,.95),(0,0,0),.22,1); s.co('dientes',c,(.4*x,-1.6,7.5),(.4*x,-1.7,7.5),.08,.06,.05)
        s.nariz=[(1.05*hw,.85+hy,zt+.55),.75]; s.boca=[(0,-1.5+hy,zt-.2),(0,-2.1+hy,zt-.6)]
    else:
        for x in(1,-1): s.el(c,c,(1.22*x*hw,-1.0+hy,Z(12.0)),(1.62*hw,1.45*b['labio'],1.6),(0,12*x,-6*x),.9)
        t=b['trufa']; s.el('trufa',c,(0,.75+hy,zt),(.92*t,.52*t,.55),(-22,0,0),.25); s.el('trufa',c,(0,.25+hy,zt+.05),(.32*t,.55*t,.38),(0,0,0),.3)
        for x in(1,-1):
            s.el('trufa',c,(.5*x*t,.62+hy,zt+.5),(.20,.13,.26),(0,30*x,0),.1,1); g_=b['dientes']; 
            s.se('dientes',c,(.42*x,-2.05+hy,Z(12.6)),(.40,(.75 if g_ else .1),.22),3,(0,0,0),.05)
        s.nariz=[(.5*t,.62+hy,zt+.45),.26]; s.boca=[(0,0.+hy,zt+.45),(0,-1.8+hy,zt+.1)]
    s.el('mand',m,md((0,-2.95+hy*.6,Z(10.4))),(1.7*hw,1.15,1.8*hl**.5),(an,0,0),1.2); s.co('mand',m,md((0,-2.9+hy*.4,6.0)),md((0,-3.05+hy*.6,Z(9.8))),1.9*hw**.5,1.25*hw,1.6)
    s.se('mand',m,md((0,-1.85+hy*.6,Z(9.6))),(.9*hw,.6,2.2*hl**.5),2.6,(an+1,0,0),.35,1); s.huecos.append(len(s.P)-1); s.se(c,c,(0,-2.75+hy*.6,Z(10.0)),(1.15*hw,.7,2.3*hl**.5),2.4,(-3,0,0),.4,1); s.huecos.append(len(s.P)-1)
    lat=b['ojo_lat']; oj=1.62*b['ojo']; an_=16+52*lat; ex=(3.1+1.55*lat)*b['ojo_sep']*(.5+.5*cw); ey=2.75; ez=8.1-2.6*lat; s.cara.update(ojo=(ex,ey,ez),oj=oj)
    def lado(x):
        X=lambda *v:(v[0]*x,v[1],v[2]); S_,C_=math.sin(math.radians(an_)),math.cos(math.radians(an_)); D=lambda k,y=0.:np.array((S_*k*x,y,C_*k))
        s.el(c,c,X(3.4*cw,-.9,4.6),(2.9*q,3.5*q,4.3),(0,8*x,6*x),3); s.el(c,c,X(ex*.92,ey+1.75*b['ojo'],ez-.9),(1.9,.80,1.9),(0,an_*x,12*x),2.0)
        e=np.array(X(ex,ey,ez)); s.el(c,c,e+D(.95),(oj*1.08,oj*.95,oj*.95),(0,an_*x,0),.8,1); s.el('parp',c,e,(oj+.2,)*3,(0,0,0),.1); s.el('parp',c,e+D(1.72,.02),(oj*1.08,oj*.86,oj*1.2),(-2,an_*x,-7*x),.25,1); s.abre.append(len(s.P)-1)
        d=s.T[0]@D(1.); s.ojos.append([*s.w(e),oj*s.T[2],*d,1.10]); oreja(s,b,'orI' if x>0 else 'orD',x)
    s.par(lado); s.tubo('lengua','lengua',[md((0,-2.3+hy*.5,6.6)),md((0,-2.1+hy*.5,8.0)),md((0,-2.15+hy*.5,Z(9.6))),md((0,-2.3+hy*.5,Z(10.4)))],[.6,.8,.8,.45],.3,5,esc=(1,.32,.8)); s.lengua=[md((0,-2.3,7.0)),md((0,-2.1,Z(9.0)))]; s.piv=piv
if __name__=='__main__':
    import time,sys; t=time.time(); s=perro(); at=(0,40,0); n=s.nuca; f=tuple(n+(0,1,10))
    I=[s.ver(90,4,225,at),s.ver(38,10,225,at),s.ver(0,6,225,at),s.ver(28,4,92,f),s.ver(90,2,92,f),s.ver(0,2,92,f)]
    hoja(I,3,'arcilla.jpg'); print(len(s.P),'piezas',round(time.time()-t,1),'s')
