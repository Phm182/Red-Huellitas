# Plumas, escamas y caparazon.
from pelaje import *
def reparto(P,r,sem=1,n=60000):
    g=np.random.default_rng(sem); Q=P[g.permutation(len(P))[:n]]; H={}; ac=[]; K=np.floor(Q/r).astype(int)
    for p,k in zip(Q,K):
        ok=True
        for i in(-1,0,1):
            for j in(-1,0,1):
                for l in(-1,0,1):
                    for o in H.get((k[0]+i,k[1]+j,k[2]+l),()):
                        if (p[0]-o[0])**2+(p[1]-o[1])**2+(p[2]-o[2])**2<r*r: ok=False; break
                    if not ok: break
                if not ok: break
            if not ok: break
        if ok: H.setdefault(tuple(k),[]).append(p); ac.append(p)
    return np.array(ac)
def escamas(P,D,N,paso,alarg=1.5,sem=1):
    """Tejas superpuestas en la direccion D. Devuelve u (-1 raiz, 1 punta) y b (borde de la teja)."""
    C=reparto(P,paso,sem); k=9; d,i=cKDTree(C).query(P,k=k); B=np.cross(N,D); best=np.full(len(P),1e9); u=np.zeros(len(P)); se=np.full(len(P),1e9)
    for q in range(k):
        r=P-C[i[:,q]]; la=np.einsum('ij,ij->i',r,D)/(paso*alarg); lb=np.einsum('ij,ij->i',r,B)/paso; m=np.sqrt((la-.25)**2+lb**2)+.35*la; w=m<best; se=np.where(w,best,np.minimum(se,m)); u=np.where(w,la,u); best=np.where(w,m,best)
    return np.clip(u,-1.2,1.2).astype(np.float32),np.clip(se-best,0,1).astype(np.float32)
def tonos(c,cl,me,os_): A=np.repeat(hexa(me)[None],len(c.P),0); A=mez(A,hexa(os_),.8*sm(.55,1.,c.v)); return mez(A,hexa(cl),.9*sm(.45,.08,c.v))
def capa_ave(**g):
    def f(c,t):
        k=base(c,t); H=hexa; q=c.q; u,b=t['pl']; G=c.gd; al=sm(.25,-.15,np.minimum(G['alI'],G['alD'])-G['tronco']); pr=al*sm(.5,-.5,np.minimum(c.dh['ala2I'],c.dh['ala2D'])-np.minimum(c.dh['ala1I'],c.dh['ala1D'])); co=sm(.5,-.3,G['cola']-np.minimum(G['tronco'],np.minimum(G['alI'],G['alD']))); cb=c.cab*(1-c.trufa)
        A=tonos(c,*g['cuerpo']); esp=sm(-.1,.55,-c.N[:,2]*.6+c.N[:,1]*.8)   # espalda
        if 'espalda' in g: A=mez(A,H(g['espalda']),k(esp)*(1-cb)*(1-co))
        if 'pecho' in g: A=mez(A,H(g['pecho']),k(sm(.0,.5,c.N[:,2])*sm(.25,.55,c.v))*(1-cb)*(1-al))
        if 'collar' in g: d=(q[:,1]+2.6)/1.8; A=mez(A,H(g['collar']),k(sm(1.6,.6,np.abs(d+.9)))*sm(1.,.0,c.dc-6)*(1-al))
        if 'cabeza' in g: A=mez(A,H(g['cabeza']),k(sm(-3.2,-1.0,q[:,1]+.25*q[:,2]))*np.maximum(cb,sm(5.,1.,c.dc))*(1-al))
        if 'cara' in g: A=mez(A,H(g['cara']),k(sm(1.2,3.2,q[:,2]+.25*np.abs(q[:,0])*0-.12*np.abs(q[:,1]-2.6)))*cb)
        if 'mejilla' in g: d=np.sqrt(((c.ax-4.8)/2.4)**2+((q[:,1]-1.9)/1.75)**2+((q[:,2]-1.8)/1.9)**2); A=mez(A,H(g['mejilla']),k(sm(1.15,.85,d))*cb)
        A=mez(A,H(g['ala'][0]),al); A=mez(A,H(g['ala'][1]),pr*.95); A=mez(A,H(g.get('cola',g['ala'][1])),co); A=mez(A,H(g['ala'][1])*.55,pr*sm(.55,.95,-c.z/20.)*.6)
        if 'franja_ala' in g: A=mez(A,H(g['franja_ala']),al*(1-pr)*sm(.5,.9,np.sin(c.z*.75+c.P[:,1]*.25))*.9)
        if 'barrado' in g: w=sm(.10,.42,u)*sm(1.1,.75,u); A=mez(A,H(g['barrado']),w*np.maximum(al*(1-pr)*.95,k(esp)*(1-co)*sm(.9,.2,sm(1.8,3.6,q[:,2])*cb)*.92*(1-al)))
        if 'motas' in g: x=lunares(c.P,2.6,(.35,.62),4); A=mez(A,H(g['motas']),sm(1.1,.8,x)*(1-cb)*(1-pr)*(1-c.trufa)*.9)
        A=A*(1+.16*sm(-.8,.5,-u)-.26*sm(.18,.0,b)*sm(-.2,.6,u)-.10*sm(.3,1.,u))[:,None]*(1+(t['fino']-.5)*.22)[:,None]
        ra=pr+co; A=A*(1-.34*np.clip(ra,0,1)*sm(.25,.0,np.abs(np.sin(c.P[:,1]*1.9+c.ax*1.2)))*.6)[:,None]
        A=mez(A,H('#1a1412'),sm(.36,.12,c.borde)*c.cab)
        if 'anillo' in g: A=mez(A,H(g['anillo']),sm(1.75,1.45,c.ojo)*sm(1.0,1.2,c.ojo)*cb)
        pata=sm(.12,-.12,G['trufa']-np.minimum(G['ptI'],G['ptD']))*sm(3.,8.,c.dc)*sm(.7,.2,G['trufa']); pico=c.trufa*sm(8.,3.,c.dc); A=mez(A,H(g['patas'])*1.,pata); A=A*(1-.22*pata*sm(.4,.9,np.sin(c.P[:,1]*5.2)))[:,None]; A=mez(A,H(g['pico']),pico); A=mez(A,H(g['pico']),c.mand)
        if 'cera' in g: A=mez(A,H(g['cera']),pico*sm(7.6,6.7,q[:,2])*sm(3.2,4.2,q[:,1]))
        A=mez(A,H(g['pico'])*.35,sm(1.1,.7,c.nariz)*pico); A=mez(A,H('#4a2f2a'),c.dentro*.8)
        if 'cresta' in G: A=mez(A,H(g.get('cresta','#c5362d')),sm(.2,-.1,G['cresta']-G['cabeza'])*sm(.5,.1,G['cresta']))
        return mez(A,H(g.get('unas','#3a322c')),c.unas)
    f.g=g; return f
def capa_tortuga(**g):
    def f(c,t):
        H=hexa; n=len(c.P); G=c.gd; on=t['mancha2']-.5; piel=mez(np.repeat(H(g['piel'][0])[None],n,0),H(g['piel'][1]),sm(.35,.65,t['mancha2'])*.55); u,b=t['pl']; piel=piel*(1-.40*sm(.16,.02,b))[:,None]*(1+(t['grano']-.5)*.25)[:,None]
        pat=np.min([G[k] for k in('pdI','pdD','ptI','ptD')],0); sh=sm(.3,-.2,G['tronco']-np.minimum(pat,np.minimum(G['cabeza'],G['cola'])))*(1-sm(.6,-.4,c.dh['cuello']-c.dh['lomo'])); C=np.array(c.s.placas); d,i=cKDTree(C).query(c.P*np.array((1,.75,1)),k=2) if 0 else cKDTree(C).query(c.P,k=2); bo=d[:,1]-d[:,0]; r=d[:,0]
        A=np.repeat(H(g['placa'][1])[None],n,0); A=mez(A,H(g['placa'][0]),sm(5.2,1.6,r+on*2.4)); A=A*(1-.20*sm(.3,.9,np.sin(r*3.1+on*3)))[:,None]; A=mez(A,H(g['placa'][2]),sm(1.05,.25,bo+on*.6)); y=c.P[:,1]; an=np.arctan2(c.P[:,0]/19.,c.P[:,2]/23.); rb=sm(11.2,9.8,y); A=mez(A,mez(np.repeat(H(g['reborde'][0])[None],n,0),H(g['reborde'][1]),sm(.1,.5,np.cos(an*22))),rb); A=mez(A,H(g['placa'][2]),rb*sm(.93,.99,np.abs(np.cos(an*11+.0)))*.7)
        A=mez(A,H(g['plastron']),sm(-.35,-.7,c.N[:,1])*sm(9.,7.4,y)); A=A*(1+(t['grano']-.5)*.16)[:,None]; A=piel*(1-sh[:,None])+A*sh[:,None]
        if 'rayas' in g: q=c.q; ln=sm(.55,.95,np.sin(np.arctan2(q[:,0],q[:,1]-.3)*9.+q[:,2]*.10)); A=mez(A,H(g['rayas']),ln*np.maximum(c.cab,sm(.6,-.4,c.dh['cuello']-c.dh['lomo']))*(1-sh)*.85); A=mez(A,H(g['rayas']),sm(.6,.95,np.sin(c.P[:,2]*1.3+c.P[:,1]))*sm(.3,-.3,pat-G['tronco'])*.6*(1-sh))
        if 'franja' in g: q=c.q; A=mez(A,H(g['franja']),sm(1.25,.8,np.sqrt(((q[:,1]-1.2)/1.0)**2+((q[:,2]-1.4)/2.9)**2))*sm(2.2,3.2,c.ax)*c.cab)
        A=mez(A,H('#17110d'),sm(.30,.10,c.borde)*c.cab); A=mez(A,H('#2a1c16'),c.dentro*.8); A=mez(A,H('#17110d'),sm(1.1,.7,c.nariz)); return mez(A,H(g.get('una','#5a4a3a')),c.unas)
    f.g=g; return f
def capa_pez(**g):
    def f(c,t):
        H=hexa; G=c.gd; u,b=t['pl']; A=tonos(c,*g['cuerpo']); z=c.z; y=c.P[:,1]; al=np.min([G[k] for k in('aleta','alI','alD','cola')],0); fi=sm(.25,-.15,al-np.minimum(G['tronco'],G['cabeza'])); on=t['mancha']-.5
        A=A*(1+.30*sm(.3,-.6,u)*(1-c.cab)-.34*sm(.16,.0,b)*(1-c.cab))[:,None]
        for z0,z1,co,bd in g.get('bandas',[]):
            w=sm(z0-.5,z0+.2,z+on*1.5)*sm(z1+.5,z1-.2,z+on*1.5); w2=sm(z0-1.5,z0-.8,z+on*1.5)*sm(z1+1.5,z1+.8,z+on*1.5); A=mez(A,H(bd),w2*(1-fi)); A=mez(A,H(co),w*(1-fi))
        if 'cabeza' in g: A=mez(A,H(g['cabeza']),c.cab*sm(2.,5.,c.q[:,2]))
        if 'manchas' in g: A=mez(A,H(g['manchas']),sm(.52,.60,ruido(c.P,.11,2,9))*(1-.3*fi))
        F1=H(g['aletas'][0]); F2=H(g['aletas'][1]); o=np.array((0,26.3,-13.)); r=np.where(z<-13,np.hypot(z-o[2],y-o[1]),np.abs(y-26.)-6.); an=np.arctan2(y-26.,-(z+6.)); fa=np.repeat(F1[None],len(z),0); fa=mez(fa,F2,sm(4.,13.,r+on*4)); fa=fa*(1-.28*sm(.1,.8,np.sin(an*34+on*4)))[:,None]
        if 'borde' in g: fa=mez(fa,H(g['borde']),sm(12.5,15.,r+on*2))
        A=A*(1-fi[:,None])+fa*fi[:,None]; A=mez(A,A*.55,sm(1.3,.6,np.abs(np.hypot((z-8.)/1.,(y-25.4)/1.25)-6.4))*c.cab*.5*0)
        A=mez(A,H('#14100e'),sm(.30,.10,c.borde)*c.cab); return mez(A,H('#7a3f38'),c.dentro*.7)
    f.g=g; return f
