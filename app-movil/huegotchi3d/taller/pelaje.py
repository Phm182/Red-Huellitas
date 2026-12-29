# Pelajes: se arman por capas (base, rayas, manto, fuego, mascara, puntas, parches, lunares, blanco) con los colores de cada variante.
from pinta import *
from scipy.spatial import cKDTree
def mez(a,b,w): return a*(1-w[:,None])+b*w[:,None]
def base(c,t): return lambda w,amp=.55,su=.10: sm(.5-su,.5+su,w+(t['fino']-.5)*amp+(t['mechon']-.5)*amp*.8)
def cara(c,A,t,labio='#33201b',ojo='#1c110c',trufa='#1d1817',una='#2b2420'):
    A=mez(A,hexa(ojo),sm(.36,.12,c.borde)*c.cab); bl=sm(.55,.95,c.dentro)
    A=mez(A,hexa(labio),np.maximum(sm(.02,.30,c.dentro),.8*sm(.4,.15,c.filtro)*(1-c.trufa))); A=mez(A,hexa('#8f3f3f'),bl*.85); A=mez(A,hexa('#f1ead9'),c.dientes); A=mez(A,hexa('#e07f86'),c.lengua)
    A=mez(A,hexa(trufa),c.trufa); A=mez(A,hexa(trufa)*.25,sm(1.15,.75,c.nariz)); return mez(A,hexa(una),c.unas)
def puntos(P,rmin,sem=1,n=9000):   # centros repartidos parejo sobre el cuerpo
    r=np.random.default_rng(sem); Q=P[r.permutation(len(P))[:n]]; ac=[]; 
    for p in Q:
        if not ac or np.min(((np.array(ac)-p)**2).sum(1))>rmin*rmin: ac.append(p)
    return np.array(ac)
def lunares(P,rmin,ra,sem=1,ruid=None):
    C=puntos(P,rmin,sem); r=np.random.default_rng(sem+5).uniform(*ra,len(C)); d,i=cKDTree(C).query(P,k=3); x=d/r[i]; 
    if ruid is not None: x=x+(ruid-.5)[:,None]*1.1
    return x.min(1)
def capa(**g):
    def f(c,t):
        k=base(c,t); pa=np.maximum(c.pd,c.pt); q=c.q; ax=c.ax; y=q[:,1]; cb=c.cab*(1-c.ore); cu=(1-c.cab)*(1-c.ore); tr=cu*(1-c.cola); on=t['mancha']-.5; ga=c.gato; zF,zT=c.s.med['zF'],c.s.med['zT']; ex,ey,ez=c.s.cara['ojo']; mu=c.mu; n1=len(c.P); H=hexa
        cla,med,osc=g['base']; pt_=g.get('patas',.5); A=np.repeat(H(med)[None],n1,0)
        A=mez(A,H(osc),.75*sm(.55,1.05,c.v)*(1-pa*.6)*cu); A=mez(A,H(cla),.9*sm(.42,.0,c.v)*cu); A=mez(A,H(cla),pt_*pa*sm(1.1,.3,c.h)); A=mez(A,H(cla),pt_*pa*sm(0,-.8,c.N[:,2]))
        A=mez(A,H(osc),.35*c.cab*sm(3,7,y)); A=mez(A,H(g.get('hoc',cla)),.7*c.cab*sm(-.3,.4,mu)); A=mez(A,H(cla),.6*c.cab*sm(0,-4,y)); A=mez(A,H(cla),.55*c.cola*sm(.2,-.7,c.N[:,1]))
        ro=c.N@c.s.Tcab[0][:,2]      # orejas: que cara mira adelante
        if 'sable' in g: w=k(.30+.55*sm(.25,.8,c.v),1.1,.25); A=mez(A,H(g['sable']),w*tr*(1-pa*.7)*.85); A=mez(A,H(g['sable']),k(.35*np.ones(n1)+.3*sm(-.2,.5,c.N[:,1]),1.,.25)*c.cola*.8); A=mez(A,H(g['sable']),k(.32*sm(4,7,y)+.12,.9,.2)*cb*.7*g.get('sable_cara',1.))
        # ---- rayas
        if 'raya' in g:
            r_=g['raya']; R=H(r_['col']); fu=r_.get('f',.85); tp=r_.get('tipo','gato'); cb_=cu*(1-pa*sm(1.35,1.0,c.h))
            if tp in('gato','clasico'):
                fr=np.sin((c.z+on*9+c.v*3.0)*.86) if tp=='gato' else np.sin((np.hypot((c.z-(zF+zT)/2)*.8,(c.v-.55)*22)+on*10)*.62); A=mez(A,R,k(sm(.0,.75,fr)*sm(.18,.50,c.v),.8,.18)*cb_*(1-c.cola)*fu); A=mez(A,R,k(sm(.90,1.02,c.v))*tr*.75*fu)
            elif tp=='brindle':
                fr=np.sin((c.z*1.05+c.P[:,0]*.25+on*26+c.v*4.5)*1.25+(t['mancha2']-.5)*6); w=k(sm(-.15,.65,fr)*sm(-.05,.25,c.v),1.0,.2); A=mez(A,R,w*(cu*(1-c.cola)*(1-pa)+pa*sm(.15,.4,c.h))*fu); A=mez(A,R,k(sm(.0,.7,np.sin((y*1.0+q[:,2]*.9+on*18)*1.5)),1.,.2)*cb*sm(.55,.1,mu)*fu*.8); A=mez(A,R,.5*fu*c.ore)
            elif tp=='motas':
                x=lunares(c.P,3.2,(1.15,1.75),7,t['mancha2']); A=mez(A,H(r_.get('col2',r_['col'])),k(sm(1.25,.85,x),.5,.12)*cb_*sm(.02,.22,c.v)*fu*.75); A=mez(A,R,k(np.maximum(sm(.60,.80,x)*sm(1.28,.98,x),0),.6,.15)*cb_*sm(.02,.22,c.v)*fu)
                A=mez(A,R,k(sm(.92,1.02,c.v))*tr*.8*fu)
            if tp!='brindle':
                A=mez(A,R,k(sm(.15,.8,np.sin(c.P[:,1]*1.05+on*5)),.8,.18)*pa*sm(.22,.42,c.h)*sm(1.5,1.1,c.h)*.75*fu)
                if ga: A=mez(A,R,k(sm(.1,.8,np.cos(ax*2.35))*sm(4.6,5.8,y)*sm(11.,8.5,q[:,2]),.7,.2)*cb*.85*fu); A=mez(A,R,k(sm(.2,.8,np.sin((y+.45*q[:,2])*1.75))*sm(3.9,5.0,ax)*sm(9.2,7.5,q[:,2]),.7,.2)*cb*.75*fu)
            A=mez(A,R,k(sm(.0,.7,np.sin(c.ct*28)),.7,.2)*c.cola*.85*fu*(tp!='brindle')); A=mez(A,R,c.cola*sm(.82,.93,c.ct)*.85*fu)
        # ---- manto oscuro del lomo, mascara, fuego
        if 'manto' in g:
            M=H(g['manto']); lim=g.get('manto_h',.46); w=sm(lim-.08,lim+.10,c.v+on*.30)*sm(zF+17,zF+9,c.z+on*8-6*c.v)*sm(zT-14,zT-7,c.z); A=mez(A,M,k(w)*tr*(1-pa*sm(1.15,.95,c.h))); A=mez(A,M,k(c.cola*sm(-.45,.15,c.N[:,1]+.25)+c.cola*sm(.6,.85,c.ct))); A=mez(A,M,.9*k(sm(.55,.85,c.v)*sm(zF+4,zF+12,c.z))*tr)
            if g.get('manto_cara',1): A=mez(A,M,k(sm(4.9,6.6,y+.15*(8-q[:,2])))*cb*.8*g.get('manto_cara',1))
        if 'fuego' in g:
            F_=H(g['fuego']); y0=c.bot+.36*(c.top-c.bot); A=mez(A,F_,k(pa*sm(.95,.62,c.h))); A=mez(A,F_,k(sm(.16,.02,c.v)*cu*sm(-20,-30,c.z)))
            A=mez(A,F_,k(sm(1.3,.75,np.hypot((np.abs(c.P[:,0])-3.6)/2.6,(c.P[:,1]-y0)/2.6))*sm(.25,.6,c.N[:,2])*sm(zF+3,zF+7,c.z)*cu*(1-c.pd)))
            ho=np.maximum(sm(.05,.32,mu+.05*(2.-y))*sm(2.3,.9,y-.02*(q[:,2]-12)),sm(-1.8,-3.4,y)*sm(3,6,q[:,2])); d=np.sqrt(((ax-ex*.82)/1.0)**2+((y-ey-2.15)/.8)**2+((q[:,2]-ez-.2)/2.2)**2); A=mez(A,F_,k(ho)*cb); A=mez(A,F_,k(sm(1.25,.8,d))*cb); A=mez(A,F_,k(sm(4.6,5.6,ax)*sm(1.5,-.5,y)*sm(9,7,q[:,2]))*cb*g.get('fuego_mej',.7)); A=mez(A,F_,.5*k(sm(.45,.8,ro))*c.ore)
        if 'mascara' in g:
            M=H(g['mascara']); fm=g.get('mascara_f',.96); w=k(sm(-.10,.34,mu+.07*(1.5-y))*sm(4.6,2.6,y-1.3*sm(3.2,1.2,ax))); A=mez(A,M,w*cb*fm); A=mez(A,M,sm(2.15,1.3,c.ojo)*c.cab*.9*fm); A=mez(A,M,c.ore*.95*g.get('mascara_ore',1.))
        if 'antifaz' in g:           # husky
            M=H(g['antifaz']); cap=np.maximum(sm(4.6,6.0,y+.10*(q[:,2]-6)),sm(1.7,.9,ax-.05*(q[:,2]-9))*sm(.95,.25,mu)*sm(1.2,2.6,y)); cap=np.maximum(cap,sm(4.6,5.8,ax)*sm(-1.5,1.5,y)*sm(9.5,6.5,q[:,2])); d=np.sqrt(((ax-2.75)/1.5)**2+((y-5.3)/1.0)**2+((q[:,2]-9.3)/2.4)**2); A=mez(A,M,k(cap*(1-sm(1.35,.8,d)))*cb); A=mez(A,M,c.ore*sm(.35,-.15,ro))
        if 'puntas' in g:            # siames, himalayo, ragdoll
            M=H(g['puntas']); fp_=g.get('puntas_f',1.); w=np.maximum.reduce([cb*sm(4.6,1.6,np.sqrt((ax/1.05)**2+((y-1.2)/1.15)**2+(np.minimum(0,q[:,2]-9.5)/1.1)**2)),c.ore,c.cola*sm(-.05,.25,c.ct),pa*sm(.95,.30,c.h)]); A=mez(A,M,sm(.0,1.,w+(t['mechon']-.5)*.35)*.94*fp_)
            A=mez(A,H(osc),.35*tr*sm(.6,1.,c.v))
        if 'ojeras' in g: A=mez(A,H(g['ojeras']),k(sm(1.15,.75,np.sqrt(((ax-ex*.72)/3.3)**2+((y-ey-.1)/1.75)**2+(np.minimum(0,q[:,2]-ez+.5)/3.2)**2)))*cb*.92)
        if 'cabeza' in g: w=k(sm(3.5,-.5,c.dc-.0*on)*sm(zF+4,zF+10,c.z+on*8)); A=mez(A,H(g['cabeza']),np.maximum(w*(1-pa),c.cab)); A=mez(A,H(g['cabeza'])*.8,.5*c.ore)
        # ---- parches y lunares
        for i,(co,um,fr,se) in enumerate(g.get('parches',[])):
            w=sm(um-.035,um+.035,ruido(c.P,fr,2,se)+(t['fino']-.5)*.07+(t['mechon']-.5)*.05); w=w*(1-g.get('parche_patas',0.)*pa*sm(1.1,.6,c.h)); A=mez(A,H(co),w*(1-c.cab*g.get('parche_cara',0.)))
        if 'parche_ojo' in g: d=np.sqrt(((q[:,0]-ex)/3.6)**2+((y-ey-.4)/3.4)**2+((q[:,2]-ez+1.5)/5.)**2); A=mez(A,H(g['parche_ojo']),k(sm(1.15,.85,d))*c.cab*(1-c.ore)); A=mez(A,H(g['parche_ojo']),c.ore*(c.P[:,0]>0))
        if 'linea' in g: A=mez(A,H(g['linea']),k(sm(1.9,.8,np.abs(c.P[:,0])))*sm(.80,.97,c.v)*(1-c.ore)*(1-pa)*sm(9.,5.,q[:,2]))
        if 'orej' in g: A=mez(A,H(g['orej']),g.get('orej_f',.85)*c.ore)
        if 'lunares' in g: l_=g['lunares']; x=lunares(c.P,l_.get('d',4.2),l_.get('r',(1.0,1.9)),l_.get('s',3),t['mancha2']); A=mez(A,H(l_['col']),sm(1.08,.90,x+(t['fino']-.5)*.25)*(1-c.cab*(1-l_.get('cara',.75))*sm(.1,.4,mu)))
        # ---- blancos
        if 'blanco' in g:
            b=g['blanco']; W=H(b.get('col','#f5f0e7')); G=lambda n,d=0.: b.get(n,d)
            if G('pecho'): A=mez(A,W,k(sm(.62*G('pecho'),.30*G('pecho'),c.v+on*.2)*sm(zF+1,zF+8,c.z)*sm(-.35,.35,c.N[:,2]+.4*(1-G('pecho'))))*tr*(1-pa*sm(1.2,.95,c.h)*.6))
            if G('panza'): A=mez(A,W,k(sm(.42*G('panza'),.14*G('panza'),c.v+on*.25))*tr)
            if G('botas'): A=mez(A,W,k(pa*sm(G('botas')*1.18,G('botas')*.85,c.h+on*.18)))
            if G('collar'): u=c.z-(zF+7)+(c.P[:,1]-c.s.med['codo']-20)*.42; A=mez(A,W,k(sm(0,4,u)*sm(17*G('collar'),12*G('collar'),u+on*5))*cu*(1-pa))
            if G('cola'): A=mez(A,W,k(c.cola*sm(1-G('cola')-.07,1-G('cola')+.07,c.ct+on*.08)))
            if G('hocico'): h_=G('hocico'); A=mez(A,W,k(np.maximum(sm(.02,.36,mu/h_**.3+.06*(1.4-y))*sm(3.6*h_,1.7*h_,y),sm(-1.4,-3.0,y)*sm(1.,5.,q[:,2])))*cb)
            if G('lista'): l_=G('lista'); A=mez(A,W,k(sm(1.45*l_,.75*l_,ax+.09*np.maximum(0,y-4)*(1 if G('lista_fin',1) else 0)+on*.5))*cb*sm(-3,0,y+.5*q[:,2]))
            if G('cara'): A=mez(A,W,k(sm(ex+.6+on*2,ex-.9+on*2,ax-G('cara')+.10*np.maximum(0,y-3)))*cb*sm(-1.,-.4,mu+.02*y))
            if G('lomo'): A=mez(A,W,k(sm(.50,.40,ruido(c.P,.055,2,int(G('sem',4)))+.10*(c.v-.5)))*cu*G('lomo'))
        # ---- orejas por dentro y cara
        if g.get('oreja_dentro'): A=mez(A,H(g['oreja_dentro']),c.ore*sm(.25,.7,ro)*g.get('oreja_dentro_f',.8))
        elif ga or c.s.b['oreja'] in('erecta','murcielago','semi'): A=mez(A,H('#dba79a' if ga else '#cfa896'),c.ore*sm(.25,.7,ro)*(.8 if ga else .6))
        return cara(c,A,t,labio=g.get('labio','#33201b'),ojo=g.get('borde','#1c110c'),trufa=g.get('nariz','#d98a80' if ga else '#1d1817'),una=g.get('una','#e9ddcf' if ga else '#2b2420'))
    f.g=g; return f
