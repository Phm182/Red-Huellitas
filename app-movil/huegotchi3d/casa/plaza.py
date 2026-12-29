from kit import *
X0,X1,Z0,Z1=-9.,9.,-9.,9.; PAS='#7fae4c'
CFG.update(sol=(-.66,.74,.50),solE=5.0,solC=(1,.90,.74),cieloE=1.10,cieloC=(.52,.73,1.),expo=-.35,exterior=1)
n_=96; caras([(9*math.cos(2*math.pi*i/n_),0,-9*math.sin(2*math.pi*i/n_)) for i in range(n_)],[tuple(range(n_))],'#cbbfa9','piso'); campo(8.97,40,'#b9b1a2')
A='atras'; H_=Hojas('h_atras'); r_=np.random.default_rng(21); PIE='#ddd3c0'; HIE='#2f3b3a'
JAC=('#8d78cf','#7a64c2','#a18fe0','#9681d6')
# canteros curvos con cordon, pasto y jacarandas
def cantero(R0,R1,a0,a1,g=A,n=26):
    P=[(R1*math.cos(a),R1*math.sin(a)) for a in np.linspace(a0,a1,n)]+[(R0*math.cos(a),R0*math.sin(a)) for a in np.linspace(a1,a0,n)]; m=len(P)
    cen=np.mean(P,0); V=[];F=[]
    Ps=np.array(P); T=np.roll(Ps,-1,0)-np.roll(Ps,1,0); T/=np.linalg.norm(T,axis=1)[:,None]; N=np.c_[T[:,1],-T[:,0]]
    for off,y in((0,0),(0,.13),(-.02,.15),(-.13,.15),(-.15,.13),(-.15,.05)): V+=[(p[0]+q[0]*off,y,p[1]+q[1]*off) for p,q in zip(Ps,N)]
    for k in range(5): F+=[(k*m+i,(k+1)*m+i,(k+1)*m+(i+1)%m,k*m+(i+1)%m) for i in range(m)]
    caras(V,F,PIE,g,1.,True,30); q=[(p[0]-u[0]*.14,.105,p[1]-u[1]*.14) for p,u in zip(Ps,N)]; hn=n; caras(q,[(i,i+1,m-2-i,m-1-i) for i in range(n-1)],PAS,g,1.)
    return lambda u,v:(((R0+.22+(R1-R0-.44)*u)*math.cos(a0+(a1-a0)*(.03+.94*v))),((R0+.22+(R1-R0-.44)*u)*math.sin(a0+(a1-a0)*(.03+.94*v))))
q90=math.pi/2; CA=[cantero(4.1,7.4,i*q90+.24,(i+1)*q90-.24) for i in range(4)]
def pastito(f,n,sem):
    r=np.random.default_rng(sem)
    for i in range(n): u,v=r.random(),r.random(); x,z=f(u,v); H_.pon((x,.14,z),(r.normal(),.25,r.normal()),(r.normal()*.3,1,r.normal()*.3),.10+.05*r.random(),.022,('#6f9f43','#86b552','#5f8f3a')[i%3],.05)
for i,f in enumerate(CA): pastito(f,420,30+i)
# cada cantero: (u,v) y arbol
def en(c,u,v): return CA[c](u,v)
def jac(x,z,h,R,n,sem,rc=.15): arbol(H_,x,z,h,R,JAC,n,sem,rc,.21,.15,.80,'#6d5aa8','#75665a')
jac(*en(2,.45,.72),2.0,1.75,2300,1,.17); jac(*en(3,.55,.36),2.1,1.85,2300,2,.17); jac(*en(3,.5,.88),1.9,1.55,1500,8); arbol(H_,*en(2,.6,.22),2.1,1.6,VS[1],1500,3,.15,.27,.165); jac(*en(1,.5,.45),2.1,1.8,1500,4); arbol(H_,*en(0,.55,.5),2.1,1.75,VS[0],1300,5,.16,.29,.18)
for i in range(260):    # flores caidas de jacaranda
    c=(2,3)[i%2]; x0,z0=en(c,.45 if c==2 else .55,.72 if c==2 else .36); a,q=r_.random()*6.283,2.3*math.sqrt(r_.random()); x,z=x0+q*math.cos(a),z0+q*math.sin(a); R=math.hypot(x,z); H_.pon((x,.022 if R<4.1 else .16,z),(r_.normal()*.2,1,r_.normal()*.2),(r_.normal(),0,r_.normal()),.055,.050,JAC[i%4],.12)
for c,cs in((0,('#e8483a','#f0614f')),(1,('#f2c53c','#f6d968')),(2,('#f7f4ea','#fff8ec')),(3,('#e98bb0','#d9628f'))):  # flores al borde
    for i in range(70): x,z=en(c,.02+.10*r_.random(),r_.random()); h=.20+.07*r_.random(); H_.pon((x,.17,z),(r_.normal(),.6,r_.normal()),(r_.normal()*.4,1,r_.normal()*.4),.11,.05,VERDE[i%4]); H_.flor((x,h,z),(-x*.12+r_.normal()*.2,1,-z*.12+r_.normal()*.2),.045,cs[i%2],'#c98a2c' if c==1 else '#f2c53c',6)
# fuente al fondo
fx,fz=0.,-5.35; rosca_=lambda R,r,y,c,sy=1: rosca(R,r,fx,y,fz,c,A,sy,n=60)
rev([(1.36,0),(1.36,.10),(1.28,.12),(1.28,.40),(1.36,.44),(1.36,.52),(1.10,.52),(1.10,.44),(1.14,.42),(1.14,.12),(0,.12)],fx,0,fz,PIE,A,56); rev([(0,.40),(1.13,.40)],fx,0,fz,'#5fa6bd',A,56)
rev([(.30,.12),(.26,.22),(.14,.30),(.11,.60),(.17,.82),(.12,.90),(.30,1.00),(.60,1.10),(.66,1.18),(.62,1.19),(.52,1.12),(.10,1.06),(.08,1.12),(.07,1.35),(.11,1.44),(.24,1.52),(.32,1.60),(.29,1.61),(.20,1.555),(.05,1.53),(.045,1.66),(.07,1.72),(.0,1.80)],fx,0,fz,'#e9e0cf',A,44); rev([(0,1.135),(.585,1.16)],fx,0,fz,'#6fb2c8',A,44); rev([(0,1.565),(.275,1.592)],fx,0,fz,'#6fb2c8',A,30)
for x,z,g_ in((-2.55,-2.05,52),(2.60,-2.00,-52),(-2.7,2.2,128),(2.7,2.2,-128)): banco(x,z,g_,A)
def farol(x,z):
    rev([(0,0),(.13,0),(.13,.05),(.10,.09),(.085,.30),(.055,.36),(.045,.50),(.032,.60),(.028,2.20),(.045,2.24),(.03,2.30),(.028,2.42)],x,0,z,HIE,A,20); [tubo(suave([(x,2.16,z),(x+s*.14,2.10,z),(x+s*.26,2.20,z)],5),.012,HIE,A,8) for s in(1,-1)]
    for dx,y in((0,2.42),(.26,2.20),(-.26,2.20)): rev([(.05,0),(.07,.02),(.045,.04)],x+dx,y,z,HIE,A,16); esfera(.092,x+dx,y+.115,z,'#fff3d6','emi',n=18); rev([(.05,0),(.02,.03),(0,.06)],x+dx,y+.195,z,HIE,A,14)
farol(-1.75,-3.55); farol(1.75,-3.55); farol(-3.55,1.55); farol(3.55,1.55)
def cesto(x,z): rev([(0,0),(.13,0),(.15,.45),(.16,.46),(.16,.49),(.13,.49),(.115,.05),(0,.04)],x,.10,z,'#3f7d52',A,26); rev([(.02,0),(.02,.12)],x,0,z,HIE,A,10)
cesto(-3.35,-.95); cesto(3.45,-.75)
# juegos: tobogan y hamacas, a la derecha
jx,jz=6.9,-1.1; R_,AM,AZ='#d8483a','#eec03c','#3f86b8'
for s in(1,-1): tubo([(jx+.62,0,jz+s*.24),(jx+.35,1.35,jz+s*.22),(jx+.30,1.95,jz+s*.22)],.022,AZ,A,9); tubo([(jx-.05,0,jz+s*.26),(jx+.02,1.33,jz+s*.22)],.020,AZ,A,9)
for i in range(6): y=.20+i*.21; tubo([(jx+.62-.27*y/1.35,y,jz-.24),(jx+.62-.27*y/1.35,y,jz+.24)],.014,AM,A,8)
caja(.42,.035,.48,jx+.17,1.34,jz,AM,A,.008); tubo(suave([(jx+.30,1.95,jz-.22),(jx+.10,1.98,jz-.22),(jx+.0,1.45,jz-.24)],5),.016,AZ,A,8); tubo(suave([(jx+.30,1.95,jz+.22),(jx+.10,1.98,jz+.22),(jx+.0,1.45,jz+.24)],5),.016,AZ,A,8)
def tob(u,v):
    P=[(jx-.02,1.36),(jx-.45,1.02),(jx-.95,.58),(jx-1.35,.30),(jx-1.62,.24),(jx-1.80,.235)]; k=v*5; i=min(4,int(k)); t=k-i; a=P[max(0,i-1)],P[i],P[i+1],P[min(5,i+2)]; c=lambda q:.5*(2*a[1][q]+(a[2][q]-a[0][q])*t+(2*a[0][q]-5*a[1][q]+4*a[2][q]-a[3][q])*t*t+(3*a[1][q]-a[0][q]-3*a[2][q]+a[3][q])*t**3); w=2*u-1; return (c(0),c(1)+.10*abs(w)**6,jz+w*.24)
superf(tob,22,40,R_,A); [tubo([(jx-1.55,0,jz+s*.20),(jx-1.55,.25,jz+s*.20)],.018,AZ,A,8) for s in(1,-1)]
hx,hz=6.3,1.75
for s in(1,-1):
    for e in(1,-1): tubo([(hx+e*.55,0,hz+s*1.15),(hx,2.05,hz+s*.98)],.026,(R_,AM)[e>0],A,10)
    tubo([(hx-.30,.95,hz+s*1.07),(hx+.30,.95,hz+s*1.07)],.016,AZ,A,8)
tubo([(hx,2.05,hz-1.05),(hx,2.05,hz+1.05)],.028,AZ,A,10)
for i,c in((-1,.10),(1,-.16)):
    z=hz+i*.45; [tubo([(hx,2.03,z+s*.20),(hx+c*2.2,.46,z+s*.20)],.006,'#8a9296',A,6) for s in(1,-1)]; caja(.20,.030,.46,hx+c*2.2,.45,z,R_ if i<0 else AM,A,.008,(0,0,c*60))
# casas alrededor
def casa_(ang,R,w,h,c,sem,alto=0,tj=True):
    r=np.random.default_rng(sem); m=lambda a,y,d:((R-d)*math.sin(ang)+a*math.cos(ang),y,-(R-d)*math.cos(ang)+a*math.sin(ang)); q=lambda a0,a1,y0,y1,d,c_: caras([m(a0,y0,d),m(a1,y0,d),m(a1,y1,d),m(a0,y1,d)],[(0,1,2,3)],c_,'lejos')
    def bl(a0,a1,y0,y1,d0,d1,c_): caras([m(a,y,d) for d in(d0,d1) for a,y in((a0,y0),(a1,y0),(a1,y1),(a0,y1))],[(4,5,6,7),(0,4,7,3),(1,2,6,5),(3,7,6,2),(0,1,5,4)],c_,'lejos')
    bl(-w/2,w/2,-.1,h,-3,0,c); bl(-w/2-.1,w/2+.1,h,h+.18,-3,.16,'#f3ead9'); bl(-w/2,w/2,-.1,.45,0,.05,'#b9a58a')
    if tj:
        for k in range(5): bl(-w/2-.15+.0*k,w/2+.15,h+.18+k*.20,h+.30+k*.20,-3,.22-k*.42,('#bf6a45','#b25f3c')[k%2])
    pis=2 if h>4.4 else 1; nv=max(2,int(w/1.55))
    for p in range(pis):
        y=.95+p*2.55
        for i in range(nv):
            a=-w/2+w*(i+.5)/nv
            if p==0 and i==nv//2: bl(a-.52,a+.52,-.1,2.35,0,.05,'#f3ead9'); q(a-.42,a+.42,-.1,2.22,.06,('#3f7d72','#7a4a32','#2f5a7a')[sem%3]); continue
            bl(a-.45,a+.45,y-.08,y+1.38,0,.05,'#f3ead9'); q(a-.35,a+.35,y,y+1.28,.06,'#7fa9ba'); q(a-.02,a+.02,y,y+1.28,.07,'#f3ead9'); q(a-.35,a+.35,y+.72,y+.76,.07,'#f3ead9')
            for s in(1,-1): bl(a+s*.45,a+s*.86,y-.03,y+1.32,0,.045,('#3f7d72','#5c9d90','#8a5a3c')[sem%3])
            if p==1: bl(a-.7,a+.7,y-.42,y-.34,0,.45,'#f3ead9'); [q(a-.66+.16*k,a-.63+.16*k,y-.34,y+.22,.43,HIE) for k in range(9)]; q(a-.7,a+.7,y+.20,y+.25,.44,HIE)
Cs=('#e8b98a','#d98a74','#e9d49a','#b9c9b4','#e6a68e','#c9b7d4','#f0dcc0','#a9c4cf'); a=0.; i=0
while a<6.18:
    w=5.0+1.6*((i*.618)%1); R=15.5; da=2*math.atan(w/2/R); casa_(a+da/2,R,w,3.5+(2.6 if i%3==1 else 0)+.4*((i*.37)%1),Cs[i%8],i,tj=i%3!=1); a+=da+.012; i+=1
arboleda(18,11.2,12.6,31,h0=2.4,h1=1.4,salta=lambda x,z:abs(x)<1.6)
H_.cerrar()
if __name__=='__main__':
    from luz2 import *
    previa('/home/claude/g3d/casa/p_plaza.jpg',[((.9,1.15,3.0),(-.2,.85,-1.8),60),((-2.4,1.35,-.8),(2.2,.8,-.2),66),((2.1,1.2,1.6),(-2.6,.9,-.6),64)],spp=12)
