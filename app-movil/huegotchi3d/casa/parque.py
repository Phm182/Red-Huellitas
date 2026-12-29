from kit import *
X0,X1,Z0,Z1=-9.,9.,-9.,9.; PAS='#7fae4c'
CFG.update(sol=(-.70,.72,.46),solE=5.0,solC=(1,.91,.76),cieloE=1.10,cieloC=(.52,.73,1.),expo=-.35,exterior=1)
n_=96; caras([(9*math.cos(2*math.pi*i/n_),0,-9*math.sin(2*math.pi*i/n_)) for i in range(n_)],[tuple(range(n_))],PAS,'piso'); campo(8.97,36,PAS); A='atras'; H_=Hojas('h_atras'); r_=np.random.default_rng(11); CORT='#7a5a42'
T_=lambda *a: arbol(H_,*a)
T_(-3.3,-3.9,1.75,1.55,VS[0],2100,1,.16,.25,.155); T_(3.6,-5.6,2.1,1.8,VS[1],2100,2,.17,.28,.17); T_(5.4,1.0,1.9,1.65,VS[2],1700,3,.16,.27,.165); T_(-5.8,1.6,2.0,1.7,VS[1],1700,4,.16,.28,.17); T_(.4,-7.6,2.3,1.9,VS[2],1700,5,.18,.30,.18); T_(-1.5,6.6,2.0,1.7,VS[0],1100,6,.16,.32,.20); T_(4.6,6.4,2.1,1.7,VS[1],1000,7,.16,.32,.20)
# sendero de tierra
def sx(z): return 2.55+.9*math.sin(z*.42+.4)+.03*z*z*.15
P=[(sx(z),z) for z in np.linspace(-9,9,60)]
def sendero(u,v):
    i=v*59; k=min(58,int(i)); t=i-k; x=P[k][0]*(1-t)+P[k+1][0]*t; z=P[k][1]*(1-t)+P[k+1][1]*t; w=.62+.05*math.sin(z*5)+.03*math.sin(z*11); return (x+(u-.5)*2*w,.012+.020*(1-(2*u-1)**2)+.004*math.sin(z*9+u*13),z)
superf(sendero,14,240,'#cfa877',A,den=1.)
for i in range(150):    # piedritas del borde
    z=-8.8+i*.118; s=1 if i%2 else -1; q=.045+.05*r_.random(); bulto_=esfera(q,sx(z)+s*(.66+.06*r_.random()),.018,z,('#a9a193','#8f887b','#bdb5a6')[i%3],A,(1,.62,.8+.3*r_.random()),10,(0,r_.random()*180,0))
banco(1.05,-3.05,16,A)
# estanque con juncos, piedras y patos
ex,ez,er=-1.55,-5.6,(1.75,1.05)
def orilla(u,v): a=u*2*math.pi; k=1+.10*math.sin(a*3+1)+.05*math.sin(a*5); t=.86+v*.30; return (ex+er[0]*k*math.cos(a)*t,.02+.05*math.sin(v*math.pi),ez+er[1]*k*math.sin(a)*t)
superf(orilla,64,6,'#b09a72',A,cerr=True)
n=64; caras([(ex+er[0]*(1+.10*math.sin(a*3+1)+.05*math.sin(a*5))*.93*math.cos(a),.034,ez+er[1]*(1+.10*math.sin(a*3+1)+.05*math.sin(a*5))*.93*math.sin(a)) for a in np.linspace(0,2*math.pi,n+1)[:-1]],[tuple(range(n-1,-1,-1))],'#4f93ab',A)
for i in range(22):
    a=i/22*6.283+.1*r_.random(); k=1+.10*math.sin(a*3+1)+.05*math.sin(a*5); s=.09+.11*r_.random(); esfera(s,ex+er[0]*k*1.05*math.cos(a),.03,ez+er[1]*k*1.05*math.sin(a),('#a9a59b','#8c887e','#bcb8ad')[i%3],A,(1,.65,.8+.3*r_.random()),12,(0,r_.random()*180,0))
for i in range(46):
    a=2.4+1.3*r_.random(); k=1.0+.10*r_.random(); x,z=ex+er[0]*k*math.cos(a),ez+er[1]*k*math.sin(a); h=.45+.45*r_.random(); tubo([(x,0,z),(x+.05*r_.normal(),h*.6,z+.05*r_.normal()),(x+.16*r_.normal(),h,z+.10*r_.normal())],[.012,.009,.002],('#5b8f3e','#76a44c')[i%2],A,5,den=.6)
    if i%5==0: tubo([(x,h*.8,z),(x,h*1.05,z)],.022,'#6b4527',A,8)
def patito(x,z,giro,g,e=1.,c='#fbf7ee'):
    m=Matrix.Rotation(rad(giro),3,'Y'); q=lambda a,b_,d:(x+(m@Vector((a,0,d))).x*e,.03+b_*e,z+(m@Vector((a,0,d))).z*e)
    esfera(.11*e,*q(0,.05,0),c,g,(.80,.72,1.30),20,(0,giro,0)); tubo([q(0,.08,.08),q(0,.17,.115),q(0,.21,.13)],[.048*e,.036*e,.036*e],c,g,12); esfera(.050*e,*q(0,.225,.14),c,g,n=18); caja(.040*e,.016*e,.052*e,*q(0,.215,.20),'#ee9a2f',g,.006,(0,giro,0)); [esfera(.0085*e,*q(s*.036,.240,.165),'#1c1512',g,n=10) for s in(1,-1)]; caras([q(-.03,.07,-.12),q(.03,.07,-.12),q(0,.135,-.20)],[(0,1,2),(2,1,0)],c,g)
patito(-1.9,-5.35,70,A); patito(-1.2,-5.75,115,A,.95); [patito(-2.35-.22*i,-5.42-.06*i,80,A,.48,'#f6d95a') for i in range(3)]
# flores silvestres, matas y hongos
for i in range(210):
    a=r_.random()*6.283; R=2.3+4.9*r_.random()**.8; x,z=R*math.cos(a),R*math.sin(a)
    if abs(x-sx(z))<.8 or ((x-ex)/er[0])**2+((z-ez)/er[1])**2<1.5: continue
    h=.09+.10*r_.random(); c=('#f7f4ea','#f2c53c','#e98bb0','#c65a8a','#8f7fd0')[int(a*2.2)%5]; tubo([(x,0,z),(x+.01,h,z)],.0035,'#5b8f3e',A,4,den=.5); H_.flor((x+.01,h,z),(r_.normal()*.25,1,r_.normal()*.25),.046+.016*r_.random(),c,'#f2c53c' if c!='#f2c53c' else '#a9682a',6)
def mata(x,z,R,h,cs,n,sem): copa(H_,x,h*.55,z,R,h*.62,R,n,cs,.125,.080,sem,'#3a6229')
for i,(x,z,R,h) in enumerate(((-3.0,-2.75,.42,.50),(-2.5,-3.15,.34,.40),(2.1,-4.4,.50,.60),(4.5,-2.3,.55,.70),(-5.2,-1.6,.60,.75),(-4.4,3.6,.55,.65),(1.0,5.0,.60,.70),(5.6,3.7,.5,.6))): mata(x,z,R,h,VS[i%3],420,70+i)
# mas lejos: lomas y arboleda
for i in range(9): loma(i*.75,31,1.35,5.2+2.2*math.sin(i*2.1),('#8fb58c','#9dbf9a','#86ad84')[i%3],i)
arboleda(46,13.5,18.5,12)
H_.cerrar()
if __name__=='__main__':
    from luz2 import *
    previa('/home/claude/g3d/casa/p_parque.jpg',[((1.0,1.15,2.9),(-.3,.75,-1.8),58),((-1.8,1.35,-1.6),(2.2,.7,.8),64),((2.1,1.2,1.0),(-2.8,.9,-.4),62)],spp=12)
