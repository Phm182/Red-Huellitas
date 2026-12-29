# Muebles de HueSociety, a escala de mascota (un perro mide .60 de alto). Frente hacia +z, apoyados en y=0; lo de pared, espalda en z=0.
# Grupo = material: ma madera, te tela, ce pintado o ceramica, me metal, ho hojas, vi vidrio, pa pantalla de lampara, em brilla solo, es espejo
import sys; sys.path.insert(0,'/home/claude/g3d/casa'); from kit import *
M=MAD; O=OSC; B=BLA; CO='#cf5a4b'; VE='#2d8478'; MO='#e0a83a'; AZ='#4f7fa8'; RO='#e9a59a'; NE='#33302e'; DO='#d9a842'
I={}
def dentro(): OBJ[-1]['dentro']=1     # se ve del lado de adentro
def mira(x,y,z): OBJ[-1]['mira']=(float(x),float(y),float(z))     # hacia donde mira esta lamina
def desde(x,y,z): OBJ[-1]['desde']=(float(x),float(y),float(z))   # lamina que envuelve a este punto: mira para afuera
def disco(R,x,y,z,c,g='es',n=48,rz=None): superf(lambda u,v:(x+R*v*math.cos(2*math.pi*u),y,z+(rz or R)*v*math.sin(2*math.pi*u)),n,3,c,g,cerr=True); mira(0,1,0)
def perfil(P,k=5):     # la misma silueta pero redondeada
    Q=[]
    for i in range(len(P)-1):
        a,b,c,d=P[max(0,i-1)],P[i],P[i+1],P[min(len(P)-1,i+2)]
        for j in range(k): t=j/k; Q.append(tuple(.5*(2*b[m]+(c[m]-a[m])*t+(2*a[m]-5*b[m]+4*c[m]-d[m])*t*t+(3*b[m]-a[m]-3*c[m]+d[m])*t**3) for m in(0,1)))
    return Q+[P[-1]]
def arco(A,B,x0,x1,T,c,g):     # cascara cerrada: dos curvas (afuera y adentro) estiradas a lo ancho. T pasa (a lo largo, para arriba) a (y,z)
    n=len(A); V=[]; F=[]
    for x in(x0,x1): V+=[(x,*T(*p)) for p in A]+[(x,*T(*p)) for p in B]
    k=2*n
    for i in range(n-1): F+=[(i,i+1,k+i+1,k+i),(n+i,k+n+i,k+n+i+1,n+i+1),(i,n+i,n+i+1,i+1),(k+i,k+i+1,k+n+i+1,k+n+i)]
    F+=[(0,k,k+n,n),(n-1,2*n-1,k+2*n-1,k+n-1)]; obj(V,F,c,g,ang=40)
def item(n): return lambda f: I.__setitem__(n,f) or f
def patas(xs,zs,h,r,c=O,g='ma',ab=.012):
    for x in xs:
        for z in zs: tubo([(x*1+math.copysign(ab,x) if x else 0,0,z+math.copysign(ab,z) if z else 0),(x,h,z)],[r*.66,r],c,g,12)
def cil(r,h,x,y,z,c,g,rot=(0,0,0),b=.004,n=28): b=min(b,h*.42); return rev([(0,0),(r-b,0),(r,b),(r,h-b),(r-b,h),(0,h)],x,y,z,c,g,n,rot)
def huella(x,y,z,s,c,g='ce',e='z',pr=.006):
    def el(a,b,rx,ry): esfera(1,x+a*s,y+b*s,z,c,g,(rx*s,ry*s,pr),18) if e=='z' else esfera(1,x+a*s,y,z-b*s,c,g,(rx*s,pr,ry*s),18)
    el(0,-.24,.34,.27)
    for a,b,q in((-.46,.12,.13),(-.17,.40,.15),(.17,.40,.15),(.46,.12,.13)): el(a,b,q,q*1.28)
def manta(X,Z,Y,z0,z1,D,c,nu,nv,r=.045):     # tela tendida: apoya arriba, dobla el borde y cae a los costados (y a los pies si z1 es None)
    A,T=X-r,Z-r
    def f(u,v):
        s=(u-.5)*2*(A+D); t=z0+v*((T+D if z1 is None else z1)-z0); ds=max(0,abs(s)-A); dt=max(0,t-T) if z1 is None else 0; d=max(ds,dt); q=math.pi*r/2; y=Y+.005*math.sin(s*15+t*4)*math.sin(t*13); sg=1 if s>=0 else -1; bx=max(-A,min(A,s)); bz=min(t,T) if z1 is None else t
        if d<=0: x,z=s,t
        else:
            th=min(d,q)/r; ca=max(0,d-q); o=r*math.sin(th)+ca*.07+(.010*math.sin((t if ds>=dt else s)*24)*ca/.18); y-=r*(1-math.cos(th))+ca; ph=math.atan2(dt,ds); o+=.020*math.sin(ph*2)*ca/.18; x=bx+sg*o*math.cos(ph); z=bz+o*math.sin(ph)
        e=v*(t-z0+1e-9)/v if v else 0; y-=.010*max(0,1-(t-z0)/.018)**2; y-=.010*max(0,1-(z1-t)/.018)**2 if z1 is not None else 0
        return (x,y,z)
    superf(f,nu,nv,c,'te')
def hueso(x,y,z,s,c,g='ce',pr=.010,rot=0):
    m=Matrix.Rotation(rad(rot),3,'Z')
    def p(a,b): v=m@Vector((a*s,b*s,0)); return x+v.x,y+v.y,z
    tubo([p(-.30,0),p(.30,0)],s*.11,c,g,12)
    for a in(-.36,.36):
        for b in(-.12,.12): esfera(s*.15,*p(a,b),c,g,n=16)
@item('sofa')
def _(w=1.35,n=2,c=CO):
    patas((-w/2+.10,w/2-.10),(-.24,.27),.08,.022); mullido(w-.04,.17,.68,0,.155,.02,c,'te',e1=.22,e2=.10)
    for s in(1,-1): mullido(.19,.33,.70,s*(w/2-.095),.245,.02,c,'te',e1=.42,e2=.16)
    mullido(w-.22,.40,.19,0,.43,-.255,c,'te',rot=(-9,0,0),e1=.36,e2=.16); q=(w-.36)/n
    for i in range(n): mullido(q-.006,.13,.52,-(w-.36)/2+q*(i+.5),.285,.075,c,'te',e1=.42,e2=.18,pan=.02); mullido(q-.012,.30,.13,-(w-.36)/2+q*(i+.5),.46,-.150,c,'te',rot=(-12,0,0),e1=.45,e2=.22)
    if n>1: cojin(.27,.27,.12,-w/2+.27,.47,-.03,MO,'te',(-20,14,6)); cojin(.24,.24,.11,w/2-.26,.46,-.02,B,'te',(-22,-16,-5))
@item('butaca')
def _(): I['sofa'](.84,1,VE)
@item('puf')
def _(): rev([(0,0),(.21,0),(.262,.020),(.285,.075),(.287,.14),(.270,.205),(.225,.244),(.10,.256),(.02,.250),(0,.246)],0,0,0,MO,'te',40,ang=180); esfera(.017,0,.252,0,O,'te',(1,.5,1)); rosca(.279,.0055,0,.205,0,'#b98322','te'); rosca(.268,.0055,0,.034,0,'#b98322','te')
@item('mesa_ratona')
def _():
    rev([(0,.255),(.40,.255),(.425,.262),(.432,.275),(.425,.288),(.41,.293),(0,.293)],0,0,0,M,'ma',56); [tubo([(.36*math.cos(a),0,.36*math.sin(a)),(.20*math.cos(a),.258,.20*math.sin(a))],[.014,.024],M,'ma',12) for a in(.52,2.62,4.71)]
    caja(.20,.022,.15,-.10,.304,.06,VE,'ce',.004,(0,18,0)); caja(.19,.020,.14,-.10,.325,.06,B,'ce',.004,(0,8,0)); rev([(0,0),(.040,0),(.062,.030),(.066,.055),(.061,.055),(.050,.022),(0,.018)],.16,.293,-.04,CO,'ce',28)
@item('mesa')
def _(): caja(1.16,.038,.74,0,.421,0,M,'ma',.014); caja(1.00,.050,.58,0,.380,0,'#97643c','ma',.006); patas((-.49,.49),(-.28,.28),.40,.030,M)
@item('silla')
def _():
    rev([(0,0),(.185,0),(.20,.012),(.195,.026),(.17,.030),(0,.024)],0,.235,0,M,'ma',40); patas((-.12,.12),(-.12,.12),.24,.018,M,ab=.03)
    tubo(suave([(-.165,.25,-.09),(-.175,.42,-.17),(-.12,.555,-.205),(0,.60,-.212),(.12,.555,-.205),(.175,.42,-.17),(.165,.25,-.09)],6),.014,M,'ma',10)
    for x in(-.075,0,.075): tubo([(x,.255,-.145),(x*1.1,.575-abs(x)*.18,-.207)],.0085,M,'ma',8)
    mullido(.32,.035,.32,0,.272,.01,CO,'te',e1=.6,e2=.8)
@item('biblioteca')
def _():
    w,h,d=1.05,1.18,.30
    for s in(1,-1): caja(.030,h,d,s*(w/2-.015),h/2+.03,0,M,'ma',.006)
    caja(w-.05,h-.03,.014,0,h/2+.03,-d/2+.010,'#8c5c3a','ma',.002)
    Y=[.055,.34,.62,.90,h+.02]; [caja(w-.055,.026,d-.02,0,y,.005,M,'ma',.004) for y in Y]; caja(w+.03,.030,d+.03,0,h+.045,0,M,'ma',.008); caja(w-.02,.045,.02,0,.022,d/2-.03,O,'ma',.003)
    random.seed(7); libros(-.48,.068,-.01,13,'ce',alto=.23,prof=.17); libros(.05,.068,-.01,6,'ce',alto=.22,prof=.17); libros(-.10,.353,-.01,15,'ce',alto=.23,prof=.17); libros(-.48,.633,-.01,9,'ce',alto=.23,prof=.17); libros(.12,.913,-.01,10,'ce',alto=.21,prof=.17)
    esfera(.060,.34,.128,.02,CO,'ce'); rev([(0,0),(.05,0),(.072,.05),(.06,.10),(.03,.13),(.036,.16),(.028,.16),(0,.12)],-.33,.353,0,VE,'ce',28); hueso(.05,.70,.05,.20,B); caja(.20,.16,.016,.32,.725,-.02,O,'ma',.004,(-9,-12,0)); caja(.16,.12,.004,.317,.727,-.010,RO,'ce',.001,(-9,-12,0)); planta(-.28,.0,'ho',9,.15,.04,.075,.17,B,.050,.913)
@item('tele')
def _():
    caja(1.10,.26,.36,0,.185,0,M,'ma',.018); patas((-.45,.45),(-.12,.12),.07,.018)
    for s in(1,-1): caja(.50,.20,.012,s*.265,.187,.184,'#c08a58','ma',.006); esfera(.014,s*.05,.19,.196,DO,'me')
    caja(.70,.48,.13,0,.585,-.02,O,'ma',.040); caja(.075,.36,.012,.285,.585,.048,'#e9d9bd','ce',.004); caja(.52,.38,.020,-.045,.585,.044,NE,'ce',.030)
    superf(lambda u,v:(-.045+(u-.5)*.47,.585+(v-.5)*.33,.058+.012*(1-(2*u-1)**2)*(1-(2*v-1)**2)),14,10,'#8fd0c4','em')
    for y in(.70,.63): cil(.020,.018,.285,y,.052,NE,'ce',(90,0,0))
    [caja(.045,.006,.006,.285,.545-i*.018,.055,O,'ce',.001) for i in range(5)]
    for s in(1,-1): tubo([(s*.02,.82,-.03),(s*.17,1.02,-.04)],.005,DO,'me',8); esfera(.011,s*.17,1.02,-.04,DO,'me',n=12)
    cil(.040,.018,0,.815,-.03,NE,'ce')
@item('hogar')
def _():
    c='#ece2d0'
    for s in(1,-1): caja(.26,.655,.36,s*.42,.3275,0,c,'ce',.006)
    caja(1.10,.20,.36,0,.76,0,c,'ce',.010); caja(1.24,.050,.44,0,.885,.01,M,'ma',.010); caja(1.14,.035,.52,0,.0175,.03,'#a58d78','ce',.008); caja(.60,.68,.03,0,.36,-.155,'#4a3a34','ce',.002)
    for s in(1,-1):
        for k in range(5): caja(.11+(k%2)*.03,.055,.014,s*(.335+(k%2)*.015),.10+k*.115,.183,'#cdb79c','ce',.006)
    for a,z,r in((12,.05,.036),(-14,.0,.034),(4,.10,.030)): tubo([(-.20,.075+z*.3,z+.03*math.sin(a)),(.20,.075+z*.3+a*.002,z)],r,'#6b4a34','ma',12)
    tubo([(-.17,.13,.04),(.14,.16,.06)],.030,'#7a5640','ma',12)
    for i,(x,z,s) in enumerate(((-.12,.05,.9),(.0,.07,1.25),(.11,.04,1.),(-.05,.0,1.1),(.06,.0,.85))): rev([(0,0),(.045*s,.03*s),(.052*s,.075*s),(.036*s,.13*s),(.014*s,.19*s),(0,.235*s)],x,.10,z,('#ff8a2a','#ffb02e','#ff7a22','#ffc84a','#ff9b30')[i],'em',12,ang=180)
    rev([(0,0),(.036,0),(.05,.03),(.03,.10),(.036,.13),(.028,.13),(0,.10)],-.42,.91,0,VE,'ce',24); caja(.17,.21,.02,.30,1.012,-.05,O,'ma',.005,(-8,0,0)); huella(.30,1.008,-.036,.105,CO,'ce'); [tubo([(.02+i*.09,.91,.02),(.02+i*.09,1.00+.03*i,.02)],.013,B,'ce',12) for i in range(2)]
@item('piano')
def _():
    c=O; caja(1.12,.74,.24,0,.40,-.13,c,'ma',.014); caja(1.16,.035,.28,0,.785,-.13,c,'ma',.010); caja(1.12,.075,.26,0,.355,.09,c,'ma',.014); [caja(.05,.32,.05,s*.50,.16,.17,c,'ma',.008) for s in(1,-1)]
    n=22; q=1.00/n
    for i in range(n): caja(q-.003,.016,.145,-.50+q*(i+.5),.400,.125,B,'ce',.0025,(0,0,0),1,2)
    for i in range(n-1):
        if i%7 not in(2,6): caja(q*.52,.016,.085,-.50+q*(i+1),.414,.095,NE,'ce',.0025,(0,0,0),1,2)
    caja(.46,.20,.010,0,.58,.0,'#8a5a40','ma',.004); caja(.34,.22,.006,0,.60,.030,B,'ce',.001,(-10,0,0))
    for i in range(4): caja(.27,.003,.004,0,.66-i*.040,.044-i*.0068,NE,'ce',.0008,(-10,0,0),1,1)
    for s in(1,-1): tubo([(s*.36,.62,.0),(s*.36,.65,.06),(s*.36,.70,.07)],.006,DO,'me',8); tubo([(s*.36,.70,.07),(s*.36,.77,.07)],.010,B,'ce',10)
@item('vitrola')
def _():
    caja(.42,.30,.42,0,.21,0,M,'ma',.016); patas((-.16,.16),(-.16,.16),.07,.016); caja(.46,.030,.46,0,.375,0,M,'ma',.010); cil(.165,.014,-.01,.390,.01,NE,'ce',n=48); cil(.052,.004,-.01,.4035,.01,CO,'ce'); huella(0,.215,.213,.17,'#c98f58','ma')
    P=suave([(.17,.40,-.16),(.17,.52,-.17),(.12,.62,-.15),(.02,.70,-.06),(-.05,.745,.06),(-.09,.77,.17)],7); n=len(P); rs=[.012+.155*(i/(n-1))**3.2 for i in range(n)]; tubo(P,rs,DO,'me',26,tapas=False,ang=180); tubo(P,[r-.004 for r in rs],'#b5502f','me',26,tapas=False,ang=180); dentro(); rosca(1,.03,0,0,0,DO,'me') if 0 else None
    tubo([(.17,.39,-.16),(.17,.415,-.16)],.022,DO,'me',14); tubo([(.17,.415,-.13),(.06,.425,.0)],.006,DO,'me',8)
@item('reloj_pie')
def _():
    c=O; caja(.34,.16,.26,0,.08,0,c,'ma',.010); caja(.26,.62,.20,0,.46,0,c,'ma',.008); caja(.36,.32,.25,0,.93,0,c,'ma',.012); caja(.40,.035,.29,0,1.105,0,c,'ma',.010); superf(lambda u,v:((u-.5)*.36,1.12+.075*math.sin(math.pi*u),.12-.24*v),16,2,c,'ma'); caja(.36,.085,.02,0,1.155,.0,c,'ma',.004) if 0 else None
    cil(.125,.012,0,.93,.124,B,'ce',(90,0,0),n=40); rosca(.126,.008,0,.93,.130,DO,'me',rot=(90,0,0)); caja(.008,.080,.004,0,.965,.139,NE,'ce',.001,(0,0,0),1,1); caja(.008,.055,.004,.021,.941,.139,NE,'ce',.001,(0,0,-118),1,1); esfera(.009,0,.93,.139,DO,'me',n=10)
    for i in range(12): a=i*math.pi/6; esfera(.006,.100*math.sin(a),.93+.100*math.cos(a),.137,NE,'ce',n=8)
    caja(.17,.46,.008,0,.47,.100,'#4a3226','ma',.004); tubo([(0,.66,.108),(0,.36,.108)],.004,DO,'me',8); cil(.045,.010,0,.345,.106,DO,'me',(90,0,0),n=32)
@item('lampara')
def _():
    rev([(0,0),(.135,0),(.14,.012),(.12,.024),(.03,.032),(0,.034)],0,0,0,O,'ma',36); tubo([(0,.02,0),(0,.98,0)],.010,DO,'me',12); rev([(.185,.80),(.118,1.06),(.113,1.06),(.180,.80)],0,0,0,'#f3dfb4','pa',44,ang=60); esfera(.032,0,.93,0,'#fff0cc','em',n=14); esfera(.013,0,1.075,0,DO,'me',n=12); [tubo([(0,1.0,0),(.115*math.cos(a),1.03,.115*math.sin(a))],.003,DO,'me',6) for a in(0,2.09,4.19)]; tubo([(.09,.80,.03),(.09,.70,.03)],.0025,DO,'me',6); esfera(.009,.09,.695,.03,CO,'ce',n=10)
@item('velador')
def _():
    caja(.38,.030,.34,0,.345,0,M,'ma',.010); caja(.32,.15,.28,0,.255,0,M,'ma',.008); caja(.27,.11,.010,0,.255,.144,'#c08a58','ma',.004); esfera(.012,0,.255,.156,DO,'me',n=12); patas((-.14,.14),(-.12,.12),.19,.016)
    rev([(0,0)]+perfil([(.050,0),(.063,.022),(.058,.058),(.030,.095),(.012,.115)])+[(0,.118)],-.05,.36,-.02,VE,'ce',36); rev([(.105,.105),(.066,.215),(.062,.215),(.101,.105)],-.05,.36,-.02,'#f3dfb4','pa',36,ang=60); esfera(.022,-.05,.52,-.02,'#fff0cc','em',n=12); caja(.10,.018,.075,.10,.369,.07,CO,'ce',.003,(0,20,0))
@item('planta')
def _(): random.seed(3); planta(0,0,'ho',20,.40,.105,.26,.62,B,.150)
@item('cactus')
def _():
    maceta(0,0,'ho',.17,.115,'#c4693f')
    def nerv(x,y,z,r,h,c='#5a9a5c',q0=.12):
        n=10
        def f(u,v): a=2*math.pi*u; q=r*(math.sin(math.pi*min(1,q0+v*(1-q0)))**.45)*(1+.10*math.cos(n*a)); return (x+q*math.cos(a),y+h*v,z+q*math.sin(a))
        superf(f,60,24,c,'ho',cerr=True); desde(x,y+h/2,z)
    nerv(0,.14,0,.082,.40); 
    for s,y,h in((1,.28,.17),(-1,.33,.13)): tubo(suave([(s*.06,y,0),(s*.13,y+.01,0),(s*.145,y+.05,0)],5),[.032]*5+[.031,.029,.026,.023,.019,.014][:len(suave([(s*.06,y,0),(s*.13,y+.01,0),(s*.145,y+.05,0)],5))-5],'#5a9a5c','ho',14,ang=180); nerv(s*.145,y+.022,0,.041,h+.013,q0=.03)
    H=Hojas('ho'); H.flor((0,.545,.01),(0,1,.2),.045,'#e87a9a'); H.flor((.145,.49,.005),(.2,1,.2),.030,'#e87a9a'); H.cerrar()
@item('florero')
def _():
    rev([(0,0)]+perfil([(.055,0),(.083,.045),(.089,.105),(.058,.175),(.040,.215),(.053,.246)])+[(.046,.245),(.034,.215),(0,.20)],0,0,0,AZ,'ce',40); H=Hojas('ho'); random.seed(5)
    for i in range(9):
        a=i*2.4; r=.03+.10*math.sqrt(i/9); h=.44-.10*(i/9)+.02*rnd(); x,z=r*math.cos(a),r*math.sin(a); tubo(suave([(x*.12,.21,z*.12),(x*.6,.34,z*.6),(x,h,z)],4),.0035,'#4f8f3a','ho',6); H.flor((x,h,z),(x*4,1,z*4+.5),.052,('#e87a5a','#f2c04a','#f3efe4','#d85f83')[i%4],'#7a4a1c' if i%4==1 else '#f2c53c',7); H.pon((x*.5,.33,z*.5),(x,1,z),(x,.3,z),.09,.035,'#5b9a3f')
    H.cerrar()
@item('pecera')
def _():
    caja(.52,.030,.34,0,.355,0,O,'ma',.008); patas((-.21,.21),(-.12,.12),.35,.018); caja(.44,.02,.26,0,.12,0,O,'ma',.005); caja(.46,.022,.28,0,.381,0,NE,'ce',.004); caja(.445,.035,.262,0,.408,0,'#e9d3a2','ce',.004)
    random.seed(2); [hoja(.13+.05*rnd(),.018,.25,rnd()*360,-.15+.05*(i%3),.42,-.05+.03*(i//3),('#4f9a4a','#76b558')[i%2],'ho',6) for i in range(7)]; rosca(.045,.012,.12,.42,-.04,'#d98a74','ce',rot=(90,20,0))
    for x,y,z,c,s in((.05,.52,.03,'#f0803c',1),(-.05,.58,-.02,'#f4c23e',.8),(.13,.60,.02,'#f0803c',.7)): esfera(1,x,y,z,c,'ce',(.032*s,.019*s,.012*s),16); caras([(x-.026*s,y,z),(x-.058*s,y+.022*s,z),(x-.050*s,y,z),(x-.058*s,y-.022*s,z)],[(0,1,2,3)],c,'ce'); esfera(.0035*s,x+.018*s,y+.005*s,z+.0105*s,NE,'ce',n=8)
    caja(.45,.26,.27,0,.52,0,'#bfe9f2','vi',.006); caja(.46,.016,.28,0,.655,0,NE,'ce',.004)
@item('cama')
def _():
    w,l=1.00,1.24; caja(w,.10,l-.06,0,.13,0,M,'ma',.014); patas((-.42,.42),(-.50,.50),.09,.026); mullido(w-.05,.17,l-.10,0,.245,.01,B,'te',e1=.30,e2=.12)
    superf(lambda u,v:((u-.5)*w,v*(.62+.13*math.sin(math.pi*u)**.6),-l/2+.01),24,8,M,'ma'); mira(0,0,1)
    superf(lambda u,v:((u-.5)*w,v*(.62+.13*math.sin(math.pi*u)**.6),-l/2-.030),24,8,M,'ma'); mira(0,0,-1); superf(lambda u,v:((u-.5)*w,.62+.13*math.sin(math.pi*u)**.6,-l/2-.030+.040*v),24,1,M,'ma'); [caja(.03,.62,.040,s*(w/2-.004),.31,-l/2-.010,M,'ma',.006) for s in(1,-1)]
    huella(0,.60,-l/2+.014,.17,'#c08a58','ma')
    manta(.515,.607,.348,-.21,None,.235,AZ,60,46); manta(.521,.607,.357,-.30,-.165,.225,B,60,10)
    for s in(1,-1): cojin(.40,.26,.12,s*.215,.400,-l/2+.17,B,'te',(-62,s*4,0))
@item('canasta')
def _():
    def trenza(u,v): a=2*math.pi*u; b=v*math.pi*1.05-.12; R=.385; r=.075; o=.007*math.sin(a*26+(int(v*7)%2)*math.pi)*math.sin(v*math.pi*7)**2; ab=.60 if abs(((a-math.pi/2+math.pi)%(2*math.pi))-math.pi)<.55 else 1; k=1-.42*max(0,math.cos(a-math.pi/2))**8; q=.045+.165*v*k; e=.02*math.sin(v*math.pi)+o; return ((R+e)*math.cos(a),q,(R+e)*math.sin(a))
    superf(trenza,150,16,'#c99a5e','ma',cerr=True); superf(lambda u,v:(lambda a,k:((.352-.0*v)*math.cos(a),.05+(.165*k-.004)*v,.352*math.sin(a)))(2*math.pi*u,1-.42*max(0,math.cos(2*math.pi*u-math.pi/2))**8),90,3,'#b98a50','ma',cerr=True); dentro(); superf(lambda u,v:(lambda a,b,k:((.369+.024*math.cos(b))*math.cos(a),.045+.165*k+.022*math.sin(b),(.369+.024*math.cos(b))*math.sin(a)))(2*math.pi*u,2*math.pi*v,1-.42*max(0,math.cos(2*math.pi*u-math.pi/2))**8),110,12,'#d8ab6c','ma',cerr=True); cil(.39,.045,0,0,0,'#b98a50','ma',n=60)
    mullido(.68,.15,.68,0,.115,0,CO,'te',e1=.55,e2=1.,pan=-.030)
@item('cucha')
def _():
    c='#d8685a'; w,d,h=.86,.84,.50
    for s in(1,-1): [caja(.026,.096,d,s*(w/2),.055+i*.098,0,c,'ma',.004) for i in range(5)]
    [caja(w,.096,.026,0,.055+i*.098,-d/2,c,'ma',.004) for i in range(5)]
    n=26; X=lambda q:.245*math.cos(q); arco=[(.245,0)]+[(X(q),.27+.225*math.sin(q)) for q in np.linspace(0,math.pi,n)]+[(-.245,0)]; ext=[(w/2,0),(w/2,h)]+[(w/2-(w/2)*(k/12),h+.34*(k/12)) for k in range(1,13)]+[(-(w/2)*(k/12),h+.34*(1-k/12)) for k in range(1,13)]+[(-w/2,0)]
    m=len(arco); e2=[ext[round(i*(len(ext)-1)/(m-1))] for i in range(m)]; e2[1]=(w/2,.27) if e2[1][0]>=w/2-1e-6 else e2[1]; V=[(x,y,d/2+z) for z in(.013,-.013) for q in(arco,e2) for x,y in q]; F=[(i,m+i,m+i+1,i+1) for i in range(m-1)]+[(2*m+i,2*m+i+1,3*m+i+1,3*m+i) for i in range(m-1)]+[(i,i+1,2*m+i+1,2*m+i) for i in range(m-1)]; caras(V,F,c,'ma'); caras([(x,y,-d/2-.013) for x,y in((-w/2,h),(w/2,h),(0,h+.34))],[(1,0,2)],c,'ma')
    tubo([(x*1.05,y+.0,d/2+.018) for x,y in arco],.017,B,'ma',8)
    an=math.degrees(math.atan2(.34,w/2)); L=math.hypot(.34,w/2)+.09
    for s in(1,-1):
        for k in range(6): q=(k+.5)/6; caja(L/6+.020,.024,d+.17,s*(w/2+.055)*(q),h+.385-.385*q*(w/2+.055)/(w/2)*.90+.004,0,VE if k%2 else '#2a7a6f','ma',.006,(0,0,-s*an),1,2)
    caja(.07,.05,d+.19,0,h+.395,0,'#256c62','ma',.012); caja(w-.04,.02,d-.04,0,.012,0,M,'ma',.004); mullido(.62,.08,.62,0,.055,.04,B,'te',e1=.6,e2=.3); caja(.30,.085,.020,0,.595,d/2+.022,B,'ma',.012); hueso(0,.595,d/2+.036,.15,'#b98a50','ma',.006)
@item('ropero')
def _():
    c='#7fae9f'; caja(1.02,1.22,.40,0,.66,0,c,'ma',.014); caja(1.10,.045,.46,0,1.29,0,c,'ma',.014); caja(1.06,.06,.42,0,.05,0,'#5f8f80','ma',.010)
    for s in(1,-1): caja(.475,1.05,.018,s*.245,.675,.205,c,'ma',.006); caja(.36,.60,.010,s*.245,.86,.217,'#a9cbbf','ma',.010); caja(.36,.26,.010,s*.245,.34,.217,'#a9cbbf','ma',.010); esfera(.018,s*.045,.68,.228,DO,'me',n=14); huella(s*.245,.86,.224,.17,c,'ma')
@item('comoda')
def _():
    c='#e9c27a'; caja(.88,.52,.38,0,.33,0,c,'ma',.014); caja(.94,.030,.42,0,.602,0,M,'ma',.010); patas((-.36,.36),(-.13,.13),.08,.020)
    for i in range(3):
        for s in(1,-1): caja(.405,.145,.014,s*.211,.165+i*.165,.193,'#f3d79c','ma',.006); esfera(.013,s*.211,.165+i*.165,.206,O,'ma',n=12)
    caja(.17,.14,.015,.22,.685,-.06,O,'ma',.004,(-10,-14,0)); caja(.135,.105,.004,.218,.687,-.049,'#cfe3e6','ce',.001,(-10,-14,0)); rev([(0,0),(.04,0),(.055,.03),(.05,.06),(.045,.06),(0,.02)],-.22,.617,.0,CO,'ce',24)
@item('espejo')
def _():
    superf(lambda u,v:(.205*v*math.cos(2*math.pi*u),.66+.40*v*math.sin(2*math.pi*u),.012),48,2,'#dfe9ea','es',cerr=True); n=64; tubo([(.218*math.cos(2*math.pi*i/n),.66+.415*math.sin(2*math.pi*i/n),.006) for i in range(n+1)],.020,DO,'me',12,tapas=False,ang=180); superf(lambda u,v:(.21*(1-v)*math.cos(2*math.pi*u),.66+.405*(1-v)*math.sin(2*math.pi*u),-.004),48,2,O,'ma',cerr=True); mira(0,0,-1)
    for s in(1,-1): tubo([(s*.27,.03,0),(s*.245,.70,0)],.015,O,'ma',12); tubo([(s*.27,.02,-.16),(s*.27,.045,0),(s*.27,.02,.16)],.015,O,'ma',12); esfera(.018,s*.245,.71,0,DO,'me',n=12)
    tubo([(-.27,.10,0),(.27,.10,0)],.011,O,'ma',10)
@item('baul')
def _():
    c='#cf8a4e'; W,H,Q,y0,zc=.72,.30,.40,.02,.03; zb=zc-Q/2
    [caja(W,H,.030,0,y0+H/2,zc+s*(Q/2-.015),c,'ma',.008) for s in(1,-1)]; [caja(.030,H-.004,Q-.058,s*(W/2-.0155),y0+H/2-.002,zc,c,'ma',.004) for s in(1,-1)]; caja(W-.058,.02,Q-.058,0,y0+.185,zc,'#8a5a3a','ma',.001); [caja(.034,H+.004,.010,s*.25,y0+H/2,zc+t*(Q/2+.002),O,'ma',.003) for s in(1,-1) for t in(1,-1)]
    fi=rad(76); T=lambda l,h:(y0+H+l*math.sin(fi)+h*math.cos(fi),zb+l*math.cos(fi)-h*math.sin(fi)); n=22; ar=lambda e,h:[(e+(Q-2*e)*i/n,h*max(0,math.sin(math.pi*i/n))**.62) for i in range(n+1)]
    arco(ar(0,.125),ar(.024,.101),-W/2,W/2,T,c,'ma'); [arco(ar(.020,.106),[(l,0) for l,_ in ar(.020,.1)],s*(W/2-.030),s*(W/2-.004),T,c,'ma') for s in(1,-1)]; [arco(ar(-.004,.132),ar(.004,.120),s*.25-.017,s*.25+.017,T,O,'ma') for s in(1,-1)]
    esfera(.088,-.18,.300,zc+.02,'#c8dc3c','te'); hueso(.10,.345,zc+.05,.29,B,'ce',rot=24); esfera(.062,.25,.285,zc-.07,CO,'ce'); rosca(.062,.019,-.03,.300,zc+.09,AZ,'ce',rot=(58,0,12)); esfera(.055,.02,.275,zc-.10,MO,'ce'); caja(.070,.055,.014,0,y0+H-.055,zc+Q/2+.006,DO,'me',.004); esfera(.010,0,y0+H-.060,zc+Q/2+.014,O,'me',n=10)
@item('rascador')
def _():
    caja(.52,.035,.52,0,.0175,0,'#d9c4a2','te',.010); caja(.36,.032,.36,.03,.72,0,'#d9c4a2','te',.012); tubo([(.03,.03,0),(.03,.71,0)],.044,'#cda46c','ma',18); [rosca(.0465,.0072,.03,.05+i*.0143,0,'#d7b27c' if i%2 else '#c49a60','ma',n=22,m=6) for i in range(46)]
    mullido(.36,.10,.36,.03,.775,0,CO,'te',e1=.55,e2=.9,pan=-.025); tubo([(-.10,.71,.11),(-.10,.52,.11)],.0025,NE,'ce',6); esfera(.032,-.10,.495,.11,MO,'te',n=16); mullido(.26,.08,.26,-.12,.075,.12,VE,'te',e1=.6,e2=.8)
@item('heladera')
def _():
    c='#8ec5b8'; caja(.62,1.10,.54,0,.60,0,c,'ce',.075,seg=6); patas((-.22,.22),(-.17,.17),.07,.022,NE,'ce'); tubo([(sx*(.2355)+.0745*math.cos(a),.80,sz*(.1955)+.0745*math.sin(a)) for sx,sz,a0 in((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270),(1,1,360)) for a in([rad(a0+q*15) for q in range(7)] if a0<360 else [0.])],.0045,'#5d9488','ce',8,tapas=False,ang=180)
    for y,l in((.90,.13),(.62,.20)): tubo(suave([(-.23,y-l/2,.268),(-.23,y-l/2,.305),(-.23,y+l/2,.305),(-.23,y+l/2,.268)],5),.012,'#e9ecec','me',12)
    caja(.15,.030,.008,.14,.98,.272,'#e9ecec','me',.003); huella(.12,.62,.272,.12,CO,'ce'); hueso(.02,.46,.274,.09,MO,'ce',rot=20)
@item('cocina')
def _():
    c='#f1e9da'; caja(.62,.58,.54,0,.33,0,c,'ce',.022,seg=4); patas((-.24,.24),(-.18,.18),.05,.020,NE,'ce'); caja(.64,.022,.56,0,.630,0,NE,'ce',.008); caja(.62,.16,.035,0,.72,-.255,c,'ce',.012); caja(.44,.28,.016,0,.28,.274,NE,'ce',.020); caja(.36,.19,.006,0,.27,.283,'#7a4a2a','em',.012); tubo([(-.20,.455,.31),(.20,.455,.31)],.011,'#e9ecec','me',12); [tubo([(s*.20,.455,.27),(s*.20,.455,.31)],.008,'#e9ecec','me',8) for s in(1,-1)]
    for i in range(4): cil(.020,.020,-.20+i*.133,.555,.270,CO,'ce',(90,0,0))
    for x in(-.15,.15):
        for z in(-.12,.12): rosca(.070,.006,x,.645,z,'#55504c','me',n=30,m=8); rosca(.035,.005,x,.645,z,'#55504c','me',n=22,m=8)
    rev([(0,0),(.095,0),(.105,.012),(.105,.085),(.098,.085),(.096,.018),(0,.014)],-.15,.655,-.10,CO,'me',32); rev([(0,.105),(.03,.103),(.100,.088),(.104,.082)],-.15,.655,-.10,CO,'me',32); esfera(.014,-.15,.772,-.10,NE,'ce',n=12); [tubo([(-.15+s*.10,.72,-.10),(-.15+s*.135,.725,-.10)],.009,NE,'ce',8) for s in(1,-1)]
@item('mesada')
def _():
    c='#8ec5b8'; caja(1.18,.50,.50,0,.33,-.01,c,'ma',.012); caja(1.18,.06,.44,0,.045,-.02,'#5d9488','ma',.006); caja(1.24,.040,.56,0,.60,0,M,'ma',.012)
    for i in range(3): caja(.365,.42,.014,-.385+i*.385,.33,.246,'#a9d6cb','ma',.006); esfera(.014,-.385+i*.385+.13*(1 if i<2 else -1),.48,.26,DO,'me',n=12)
    caja(.42,.03,.34,.22,.607,.02,'#eef0ee','ce',.012); caja(.36,.016,.28,.22,.618,.02,'#aeb8b8','ce',.006); tubo(suave([(.22,.62,-.17),(.22,.80,-.17),(.22,.845,-.10),(.22,.80,-.04)],6),.011,'#e9ecec','me',12); [cil(.014,.03,.22+s*.07,.62,-.17,'#e9ecec','me') for s in(1,-1)]
    caja(.24,.014,.16,-.30,.627,.04,'#c98f58','ma',.004,(0,14,0)); tubo([(-.36,.647,.03),(-.22,.647,.07)],[.017,.007],'#ee7d2b','ho',12); [esfera(.026,-.44+.05*i,.646,-.13+.02*i,('#d23f31','#e6b02c','#d23f31')[i],'ce',n=14) for i in range(3)]
@item('comedero')
def _():
    caja(.56,.10,.28,0,.055,0,M,'ma',.020)
    for s,c in((1,CO),(-1,AZ)): rev([(0,.104),(.098,.104),(.112,.114),(.110,.136),(.104,.142),(.097,.140),(.086,.116),(0,.110)],s*.135,0,0,c,'ce',36)
    random.seed(4); [esfera(.0105,.135+.076*math.sqrt(i/64)*math.cos(i*2.4),.117+.012*(1-i/64)+.004*(i%3),.076*math.sqrt(i/64)*math.sin(i*2.4),('#9a5f30','#8a5228','#a86a38')[i%3],'ma',n=8) for i in range(64)]; disco(.092,-.135,.128,0,'#a9d8ec'); huella(0,.055,.141,.07,B,'ce')
@item('fuentecita')
def _():
    rev([(0,0),(.17,0),(.185,.02),(.19,.09),(.18,.105),(.165,.10),(.155,.045),(0,.04)],0,0,0,B,'ce',44); superf(lambda u,v:(.163*v*math.cos(2*math.pi*u),.085,.163*v*math.sin(2*math.pi*u)),40,5,'#a9d8ec','es',cerr=True); rev([(.035,.04),(.028,.18),(.05,.20),(.075,.222),(.068,.226),(.03,.212),(0,.21)],0,0,-.05,B,'ce',30); disco(.068,0,.2205,-.05,'#a9d8ec',n=30); huella(0,.055,.188,.075,VE,'ce'); esfera(.016,0,.235,-.05,AZ,'ce',n=12)
@item('banera')
def _():
    a_,b_=.62,.33
    def f(s,gr): return lambda u,v:(lambda a,k,h:((a_*k+gr)*math.cos(a)*(1+.0*math.cos(a)),h,(b_*k+gr)*math.sin(a)))(2*math.pi*u,(.62+.38*math.sin(min(1,v*1.02)*math.pi/2)**.55),.11+.36*v+.035*v*v*math.cos(2*math.pi*u)**2)
    superf(f(1,.0),64,16,'#f6f3ec','ce',cerr=True); superf(f(1,-.022),64,16,'#f6f3ec','ce',cerr=True); dentro(); superf(lambda u,v:(lambda a:((a_*.62-.022*0)*v*math.cos(a),.112,(b_*.62)*v*math.sin(a)))(2*math.pi*u),40,3,'#f6f3ec','ce',cerr=True)
    n=72; tubo([((a_-.008)*math.cos(2*math.pi*i/n),.475+.035*math.cos(2*math.pi*i/n)**2,(b_-.008)*math.sin(2*math.pi*i/n)) for i in range(n+1)],.021,'#f6f3ec','ce',12,tapas=False,ang=180); superf(lambda u,v:(a_*.93*v*math.cos(2*math.pi*u),.385,b_*.90*v*math.sin(2*math.pi*u)),44,3,'#a9d8ec','es',cerr=True)
    random.seed(6)
    for i in range(44): q=math.sqrt(rnd()); a=rnd()*6.28; esfera(.022+.030*rnd(),a_*.80*q*math.cos(a),.392+.012*rnd(),b_*.74*q*math.sin(a),'#ffffff','ce',n=12)
    for x in(-.36,.36):
        for z in(-.17,.17): tubo(suave([(x*1.10,0,z*1.18),(x*1.12,.05,z*1.2),(x*1.02,.13,z*1.02),(x*.93,.18,z*.93)],4),[.022,.020,.017,.017,.018,.02,.023,.027,.030,.032,.032,.030,.026],DO,'me',10)
    tubo(suave([(.58,.40,0),(.66,.52,0),(.62,.66,0),(.50,.66,0),(.47,.62,0)],6),.013,DO,'me',12); [esfera(.022,.61,.54,s*.055,DO,'me',n=12) for s in(1,-1)]; esfera(.045,-.30,.43,.10,'#f4c23e','ce',(1.25,.9,1),16) if 0 else None
    esfera(1,-.22,.425,.08,'#f4c23e','ce',(.048,.034,.038),16); esfera(.027,-.195,.468,.08,'#f4c23e','ce',n=14); rev([(0,0),(.010,0),(0,.02)],-.172,.466,.08,'#ee7d2b','ce',10,(0,0,-90))
@item('lavarropas')
def _():
    caja(.56,.62,.52,0,.34,0,'#f3f1ec','ce',.030,seg=4); patas((-.2,.2),(-.18,.18),.04,.022,NE,'ce'); caja(.50,.085,.012,0,.585,.262,'#d9dedd','ce',.006); cil(.028,.022,.16,.585,.266,NE,'ce',(90,0,0)); [cil(.011,.012,-.19+i*.045,.585,.266,(CO,VE,MO)[i],'ce',(90,0,0)) for i in range(3)]
    rosca(.165,.022,0,.315,.268,'#c9d0cf','me',rot=(90,0,0)); cil(.150,.006,0,.315,.262,'#5f7f8e','ce',(90,0,0),n=44); random.seed(3); [mullido(.12+.04*rnd(),.07,.03,-.07+.14*rnd(),.24+.05*i,.275,c,'te') for i,c in enumerate((CO,B,MO))]; superf(lambda u,v:(.150*v*math.cos(2*math.pi*u),.315+.150*v*math.sin(2*math.pi*u),.300-.018*v*v),40,5,'#cfe9f2','vi',cerr=True)
@item('pelota')
def _():
    r=.17; cs=(CO,B,VE,MO,AZ,B)
    for k in range(6): superf(lambda u,v:(lambda a,t:(r*math.sin(t)*math.cos(a),r+r*math.cos(t),r*math.sin(t)*math.sin(a)))((k+u)*math.pi/3,.001+v*(math.pi-.002)),12,26,cs[k],'ce'); desde(0,r,0)
    cil(.030,.004,0,2*r-.004,0,B,'ce')
@item('tunel')
def _():
    n=70; L=1.10; R=.29
    for k,(a,b,c) in enumerate(((0,.25,CO),(.25,.5,MO),(.5,.75,VE),(.75,1,AZ))): 
        for dr in(0,-.008): superf(lambda u,v:(lambda t,q:((-.5+t)*L,max(.004 if dr==0 else .012,.02+R+(R+dr+.010*math.sin(t*2*math.pi*14))*math.sin(q)),(R+dr+.010*math.sin(t*2*math.pi*14))*math.cos(q)))(a+(b-a)*u,2*math.pi*v),22,40,c,'te',cerr=False); (dentro() if dr else None)
    [rosca(R+.004,.012,x,.02+R,0,B,'ce',rot=(0,0,90),n=48) for x in(-L/2,L/2)]
@item('trampolin')
def _():
    R=.46; rosca(R,.024,0,.21,0,'#c9d0cf','me',n=60); cil(R-.075,.008,0,.206,0,NE,'te',n=56); [tubo([((R-.078)*math.cos(a),.21,(R-.078)*math.sin(a)),((R-.012)*math.cos(a),.212,(R-.012)*math.sin(a))],.004,'#c9d0cf','me',6) for a in np.linspace(0,6.2832,41)[:-1]]
    superf(lambda u,v:(lambda a,q:((R-.07+q*.11)*math.cos(a),.222+.016*math.sin(math.pi*q),(R-.07+q*.11)*math.sin(a)))(2*math.pi*u,v),60,6,CO,'te',cerr=True); [tubo([((R-.0)*math.cos(a),.20,(R-.0)*math.sin(a)),((R+.02)*math.cos(a),0,(R+.02)*math.sin(a))],.016,'#c9d0cf','me',10) for a in np.linspace(.5,6.78,7)[:-1]]; huella(0,.2145,0,.30,MO,'ce','y',.003)
@item('caballito')
def _():
    c='#e6b271'
    for s in(1,-1): tubo(suave([(-.36,.075,s*.10),(-.20,.022,s*.10),(0,.012,s*.10),(.20,.022,s*.10),(.38,.085,s*.10)],6),.017,CO,'ma',10)
    [tubo([(x,.03,.10),(x,.03,-.10)],.012,O,'ma',8) for x in(-.18,.18)]; [tubo([(x,.03,s*.085),(x*.62,.26,s*.055)],[.020,.030],c,'ma',12) for x in(-.18,.18) for s in(1,-1)]
    esfera(1,0,.31,0,c,'ma',(.21,.115,.105),28); tubo(suave([(.13,.33,0),(.21,.44,0),(.25,.52,0)],5),[.085,.082,.078,.074,.07,.066,.062,.06,.058,.056,.055],c,'ma',18,ang=180); esfera(1,.295,.545,0,c,'ma',(.095,.058,.050),22,); [rev([(0,0),(.016,0),(0,.05)],.225,.585,s*.03,c,'ma',10) for s in(1,-1)]; [esfera(.009,.325,.560,s*.044,NE,'ce',n=10) for s in(1,-1)]
    for i in range(9): t=i/8; esfera(.030,.115+.105*t,.40+.185*t,0,O,'te',n=12)
    tubo(suave([(-.20,.35,0),(-.27,.33,0),(-.29,.22,0)],4),[.018,.026,.03,.03,.028,.026,.02,.014,.006],O,'te',10); mullido(.20,.05,.19,-.01,.415,0,CO,'te',e1=.7,e2=.6); tubo([(.24,.50,.075),(.24,.50,-.075)],.010,CO,'ma',10)
@item('banco')
def _():
    for i in range(4): caja(1.26,.026,.078,0,.262,-.10+i*.088,'#3f7d52','ma',.008)
    for i in range(3): caja(1.26,.078,.024,0,.36+i*.092,-.165-.018*i,'#3f7d52','ma',.008,(-11,0,0))
    for s in(1,-1): tubo(suave([(s*.52,0,-.20),(s*.52,.24,-.13),(s*.52,.42,-.185),(s*.52,.56,-.215)],5),.015,NE,'me',10); tubo(suave([(s*.52,0,.20),(s*.52,.14,.165),(s*.52,.25,.17)],5),.015,NE,'me',10); tubo([(s*.52,.245,-.14),(s*.52,.245,.18)],.013,NE,'me',10); tubo(suave([(s*.56,.25,.17),(s*.56,.37,.185),(s*.56,.395,.10),(s*.56,.39,-.17)],5),.011,NE,'me',9)
@item('fuente')
def _():
    c='#d9cfc0'; rev([(0,0),(.56,0),(.575,.03),(.565,.17),(.59,.19),(.595,.215),(.58,.225),(.52,.225),(.505,.20),(.495,.08),(0,.075)],0,0,0,c,'ce',64); disco(.503,0,.175,0,'#9ad4e8',n=60); rev([(.10,.07),(.085,.12),(.055,.20),(.05,.36),(.075,.40),(.20,.44),(.255,.475),(.262,.49),(.245,.492),(.18,.462),(0,.455)],0,0,0,c,'ce',44); disco(.226,0,.479,0,'#a9d8ec',n=44); rev([(.04,.45),(.03,.56),(.045,.60),(0,.625)],0,0,0,c,'ce',24); esfera(.055,0,.67,0,c,'ce'); [huella(.572*math.sin(a),.105,.572*math.cos(a),.09,'#bfae97','ce') if abs(a)<.01 else None for a in(0,)]
@item('arbol')
def _(): H=Hojas('ho'); copa(H,0,1.12,0,.50,.42,.48,420,VS[0],.15,.095,3); copa(H,.26,.92,.10,.30,.25,.30,130,VS[0],.14,.09,4); copa(H,-.27,.97,-.06,.31,.26,.30,130,VS[0],.14,.09,5); H.cerrar(); tronco(0,0,.95,.058,'#7a5a42','ma',[(.24,.10,.08,.55,.62),(-.24,.14,-.05,.55,.66)],(.03,.02)); [esfera(.038,.49*math.cos(a),.90+.22*((i*.618)%1),.47*math.sin(a),'#d8432f','ce',n=14) for i,a in enumerate((.3,1.1,1.9,2.8,3.9,5.2))]
@item('topiario')
def _(): H=Hojas('ho'); maceta(0,0,'ho',.22,.15,B,0,False); tubo([(0,.2,0),(0,.50,0)],.018,'#7a5a42','ma',10); copa(H,0,.62,0,.19,.19,.19,300,VS[0],.055,.036,2,cae=.05); copa(H,0,.90,0,.115,.115,.115,140,VS[0],.05,.032,6,cae=.05); H.cerrar()
@item('cantero')
def _():
    caja(.88,.14,.34,0,.075,0,'#b9774a','ma',.014); caja(.80,.02,.27,0,.145,0,'#4b3427','ho',.004); [caja(.90,.028,.018,0,.05+i*.055,.176,'#a4663c','ma',.004) for i in range(2)]; H=Hojas('ho'); random.seed(8)
    for i in range(34): x=-.37+.74*((i*.618)%1); z=-.10+.20*((i*.39)%1); h=.20+.12*rnd(); H.flor((x,h,z),(rnd()-.5,1.2,.5+rnd()*.5),.036+.014*rnd(),('#e87a5a','#f2c04a','#f3efe4','#d85f83','#8a6fc0')[i%5],'#f2c53c' if i%5!=1 else '#7a4a1c',6); [H.pon((x+.03*(rnd()-.5),h*(.55+.25*q),z+.03*(rnd()-.5)),(rnd()-.5,.7,rnd()-.2),(rnd()-.5,1,rnd()-.5),.085,.030,VERDE[(i+q)%4]) for q in range(3)]
    H.cerrar()
@item('farol')
def _():
    c=NE; rev([(0,0),(.10,0),(.105,.02),(.07,.05),(.035,.10),(.022,.14),(.018,.9),(.03,.94),(.055,.96),(0,.965)],0,0,0,c,'me',24); rev([(.055,.965),(.085,1.13),(.080,1.13),(.051,.968)],0,0,0,'#ffe9b8','pa',20,ang=60); rev([(.11,1.13),(.10,1.145),(.05,1.20),(.018,1.225),(.012,1.25),(0,1.255)],0,0,0,c,'me',24); esfera(.030,0,1.04,0,'#fff0cc','em',n=14); [tubo([(.056*math.cos(a),.965,.056*math.sin(a)),(.088*math.cos(a),1.135,.088*math.sin(a))],.005,c,'me',6) for a in(.785,2.356,3.927,5.498)]
@item('reposera')
def _():
    for s in(1,-1): tubo([(s*.26,.02,.50),(s*.26,.22,-.08),(s*.26,.58,-.40)],.016,M,'ma',10); tubo([(s*.22,0,-.36),(s*.24,.23,.02)],.014,M,'ma',10)
    n=9
    for i in range(n): superf(lambda u,v:(lambda q:((-.23+.46*(i+u)/n),.045+.175*q/.56*1. if q<.56 else .22+.36*(q-.56)/.44,.49-1.02*q*.56/.56*.56 if q<.56 else -.08-.32*(q-.56)/.44))(v),2,16,CO if i%2 else B,'te')
    cojin(.30,.16,.08,0,.545,-.335,CO,'te',(-40,0,0)); tubo([(.42,0,-.25),(.42,1.28,-.25)],.013,M,'ma',10); cil(.13,.04,.42,0,-.25,'#8d8a85','ce')
    for k in range(8): superf(lambda u,v:(lambda a,r:(.42+r*math.cos(a),1.30-.20*(r/.56)**1.6-.012*math.sin(u*math.pi)*(r/.56),-.25+r*math.sin(a)))((k+u)*math.pi/4,.56*v),6,8,CO if k%2 else B,'te')
    esfera(.016,.42,1.31,-.25,MO,'ce',n=12)
@item('pileta')
def _():
    for i,(c,r) in enumerate(((AZ,.60),(B,.605),(CO,.60))): rosca(r,.062,0,.062+i*.095,0,c,'ce',sy=.92,n=72,m=18)
    disco(.565,0,.205,0,'#86d3ea',n=60); esfera(1,.22,.235,.12,'#f4c23e','ce',(.052,.036,.042),16); esfera(.030,.25,.285,.12,'#f4c23e','ce',n=14); rev([(0,0),(.011,0),(0,.022)],.276,.283,.12,'#ee7d2b','ce',10,(0,0,-90)); rosca(.12,.036,-.22,.225,-.10,MO,'ce',n=36,m=12)
@item('parrilla')
def _():
    c='#b5613f'
    for f in range(9):
        for s in(1,-1):
            for k in range(2): caja(.135,.052,.30,s*(.27),.028+f*.057,-.0,('#b5613f','#a9563a','#c07150')[(f+k)%3],'ce',.004,(0,0,0),1,1) if k==0 else None
        for k in range(4): caja(.165,.052,.10,-.255+k*.170+(f%2)*.0,.028+f*.057,-.20,('#a9563a','#c07150','#b5613f','#9c4e35')[(f+k)%4],'ce',.004,(0,0,0),1,1)
    caja(.74,.035,.46,0,.53,-.03,'#cfc6b8','ce',.008); caja(.42,.02,.34,0,.10,.0,'#cfc6b8','ce',.004); [tubo([(-.21,.38,-.13+i*.030),(.21,.38,-.13+i*.030)],.0045,NE,'me',6) for i in range(10)]; random.seed(2); [esfera(.022+.012*rnd(),-.16+.32*rnd(),.13,-.10+.20*rnd(),'#ff7a2a' if i%2 else '#3a302c','em' if i%2 else 'ce',n=10) for i in range(16)]
    [tubo(suave([(-.14+i*.075,.396,-.07),(-.12+i*.075,.40,.0),(-.13+i*.075,.396,.07)],4),.015,'#a5442c','ce',10) for i in range(3)]; caja(.13,.030,.11,.12,.402,.0,'#7a3a24','ce',.012); caja(.50,.42,.36,0,.76,-.08,c,'ce',.02) if 0 else None
    superf(lambda u,v:(lambda q:((q[0]*(.36-.22*v)),.548+.34*v,-.03+q[1]*(.21-.12*v)))([(-1,-1),(1,-1),(1,1),(-1,1),(-1,-1)][min(4,int(u*4+1e-6))]),4,1,'#e6dccb','ce',cerr=False); caja(.26,.20,.17,0,.97,-.03,'#e6dccb','ce',.006); caja(.31,.030,.22,0,1.08,-.03,c,'ce',.006)
@item('cerca')
def _():
    for i in range(7): x=-.39+i*.13; caras([(x-.045,0,.012),(x+.045,0,.012),(x+.045,.36,.012),(x,.42,.012),(x-.045,.36,.012),(x-.045,0,-.012),(x+.045,0,-.012),(x+.045,.36,-.012),(x,.42,-.012),(x-.045,.36,-.012)],[(0,1,2,3,4),(9,8,7,6,5),(1,6,7,2),(2,7,8,3),(3,8,9,4),(4,9,5,0)],B,'ma')
    [caja(.90,.05,.018,0,y,-.022,B,'ma',.004) for y in(.12,.29)]
@item('casita_aves')
def _():
    tubo([(0,0,0),(0,.92,0)],.018,M,'ma',10); caja(.20,.18,.18,0,1.00,0,CO,'ma',.006); [caja(.155,.014,.24,s*.060,1.125,0,VE,'ma',.004,(0,0,-s*38)) for s in(1,-1)]; caras([(-.10,1.09,.09),(.10,1.09,.09),(0,1.165,.09),(-.10,1.09,-.09),(.10,1.09,-.09),(0,1.165,-.09)],[(0,1,2),(4,3,5)],CO,'ma'); cil(.030,.004,0,1.02,.089,NE,'ce',(90,0,0)); tubo([(0,.96,.09),(0,.96,.14)],.006,M,'ma',8); caja(.30,.014,.28,0,.905,.02,M,'ma',.004)
    esfera(1,.10,.945,.09,'#e6b02c','te',(.034,.030,.042),16); esfera(.022,.10,.982,.115,'#e6b02c','te',n=14); rev([(0,0),(.007,0),(0,.018)],.10,.980,.134,'#ee7d2b','ce',8,(90,0,0)); [esfera(.0035,.10+s*.012,.988,.133,NE,'ce',n=8) for s in(1,-1)]
def marco(w,h,c=O,f=B,e=.022,y=0):
    for s in(1,-1): caja(e*1.5,h,.026,s*(w/2-e*.75),y,.013,c,'ma',.005); caja(w-e*3+.001,e*1.5,.024,0,y+s*(h/2-e*.75),.012,c,'ma',.004)
    caja(w-e*2,h-e*2,.008,0,y,.008,f,'ce',.001)
@item('cuadro_huella')
def _(): marco(.44,.44); huella(0,0,.014,.24,CO)
@item('cuadro_hueso')
def _(): marco(.52,.36,M,'#f3dfb4'); hueso(0,0,.018,.28,VE,rot=18)
@item('cuadro_paisaje')
def _():
    marco(.66,.46,M,'#bfe0ea'); esfera(1,.16,.09,.013,'#f6c945','ce',(.042,.042,.004),20)
    for k,(c,a,h,q) in enumerate((('#9cc79a',1.2,.06,.0),('#5fa06a',2.4,.0,.9),('#3f7d52',3.4,-.07,2.))): n=20; z=.014+k*.003; P=[((-.305+.61*i/n),h+.045*math.sin(a*i/n*3+q)) for i in range(n+1)]; caras([(x,y,z) for x,y in P]+[(x,-.205,z) for x,y in P],[(i,n+1+i,n+2+i,i+1) for i in range(n)],c,'ce')
    caja(.08,.055,.010,-.12,-.045,.024,CO,'ce',.002); caras([(-.17,-.018,.030),(-.07,-.018,.030),(-.12,.022,.030)],[(0,1,2)],O,'ce')
@item('espejo_pared')
def _():
    superf(lambda u,v:(.17*v*math.cos(2*math.pi*u),.17*v*math.sin(2*math.pi*u),.014),40,2,'#dfe9ea','es',cerr=True); rosca(.178,.013,0,0,.012,DO,'me',rot=(90,0,0)); [tubo([(.19*math.cos(a),.19*math.sin(a),.010),((.27 if i%2 else .235)*math.cos(a),(.27 if i%2 else .235)*math.sin(a),.010)],[.007,.003],DO,'me',8) for i,a in enumerate(np.linspace(0,6.2832,25)[:-1])]
@item('reloj')
def _():
    cil(.17,.030,0,0,0,VE,'ce',(90,0,0),n=48); cil(.148,.006,0,0,.028,B,'ce',(90,0,0),n=44); caja(.010,.095,.004,.0,.040,.038,NE,'ce',.001,(0,0,0),1,1); caja(.010,.066,.004,.026,-.012,.038,NE,'ce',.001,(0,0,-115),1,1); esfera(.011,0,0,.038,CO,'ce',n=10)
    for i in range(12): a=i*math.pi/6; esfera(.0075 if i%3 else .012,.122*math.sin(a),.122*math.cos(a),.034,CO if i%3==0 else NE,'ce',(1,1,.4) if 0 else (1,1,1),8)
@item('estante')
def _():
    caja(.78,.026,.17,0,0,.085,M,'ma',.006); [caja(.020,.10,.12,s*.30,-.06,.06,M,'ma',.004) for s in(1,-1)]; random.seed(12); libros(-.34,.013,.085,9,'ce',alto=.17,prof=.12); rev([(0,0),(.035,0),(.045,.03),(.02,.08),(.024,.10),(.018,.10),(0,.07)],.10,.013,.085,CO,'ce',24); planta(.27,.085,'ho',9,.13,.036,.070,.15,B,.045,.013)
@item('guirnalda')
def _():
    n=40; P=[(-.75+1.5*i/n,-.16*(1-(2*((i/n*3)%1)-1)**2)*1. if 1 else 0,.03) for i in range(n+1)]; tubo(P,.0035,NE,'ce',6)
    for i in range(1,n,3): x,y,z=P[i]; esfera(1,x,y-.032,z,('#ffd27a','#ff9d7a','#9fe0cf','#ffe9b8')[i//3%4],'em',(.024,.032,.024),14); cil(.010,.016,x,y-.014,z,NE,'ce')
@item('banderines')
def _():
    n=13; tubo([(-.75+1.5*i/40,-.13*(1-(2*i/40-1)**2),.02) for i in range(41)],.004,B,'te',6)
    for i in range(n): t=(i+.5)/n; x=-.75+1.5*t; y=-.13*(1-(2*t-1)**2); caras([(x-.050,y,.022),(x+.050,y,.022),(x,y-.125,.030)],[(0,2,1)],(CO,B,VE,MO)[i%4],'te')
@item('repisa_copas')
def _():
    caja(.62,.024,.15,0,0,.075,O,'ma',.006)
    for i,(c,s) in enumerate(((DO,1.),('#c9d0cf',.82),('#c08050',.74))): x=-.20+i*.20; rev([(0,0),(.034*s,0),(.034*s,.018*s),(.010*s,.030*s),(.009*s,.055*s),(.030*s,.085*s),(.042*s,.13*s),(.038*s,.13*s),(0,.09*s)],x,.012,.075,c,'me',28); [rosca(.018*s,.0035*s,x+q*.045*s,.012+.105*s,.075,c,'me',rot=(90,0,0),n=18,m=6) for q in(1,-1)]
# ---- sombreros: radio del aro = 1 decimetro (se escalan a la cabeza de cada animal); apoyan en y=0
@item('g_lana')
def _():
    superf(lambda u,v:(lambda a,t:(.104*math.cos(t)*math.cos(a)*(1+.035*math.sin(a*22)),.020+.125*math.sin(t),.104*math.cos(t)*math.sin(a)*(1+.035*math.sin(a*22))))(2*math.pi*u,v*math.pi/2*.985),110,14,CO,'te',cerr=True); superf(lambda u,v:(lambda a,b:((.106+.013*math.cos(b))*math.cos(a)*(1+.02*math.sin(a*30)),.016+.026*math.sin(b),(.106+.013*math.cos(b))*math.sin(a)*(1+.02*math.sin(a*30))))(2*math.pi*u,2*math.pi*v),120,12,B,'te',cerr=True)
    H=Hojas('te'); r=np.random.default_rng(3)
    for i in range(260): d=r.normal(size=3); d/=np.linalg.norm(d); H.pon(np.array((0,.165,0))+d*.030,d+r.normal(size=3)*.5,r.normal(size=3),.020,.009,B)
    H.cerrar(); esfera(.030,0,.165,0,B,'te',n=14)
@item('g_paja')
def _():
    c='#e6c27a'; superf(lambda u,v:(lambda a,r:(r*math.cos(a),.012+.030*((r-.10)/.10)**2*(1+.5*math.sin(2*a))+.0016*math.sin(r*900),r*math.sin(a)))(2*math.pi*u,.095+.115*v),90,20,c,'te',cerr=True); superf(lambda u,v:(lambda a,t:(.098*math.cos(t)**.42*math.cos(a),.012+.092*math.sin(t)+.0014*math.sin(t*46),.098*math.cos(t)**.42*math.sin(a)))(2*math.pi*u,v*1.5707),70,24,c,'te',cerr=True); rev([(.0995,.016),(.103,.020),(.102,.045),(.098,.048)],0,0,0,CO,'te',60)
@item('g_corona')
def _():
    n=80
    for dr in(0,.006): superf(lambda u,v:(lambda a:((.094+dr+.012*v)*math.cos(a),v*(.052+.040*abs(math.cos(a*2.5))**1.6),(.094+dr+.012*v)*math.sin(a)))(2*math.pi*u),n,8,DO,'me',cerr=True)
    rosca(.098,.007,0,.004,0,DO,'me',n=60,m=10); [esfera(.011,.108*math.cos(i*2*math.pi/5),.098,.108*math.sin(i*2*math.pi/5),(CO,AZ,VE,'#e87a9a',MO)[i],'ce',n=12) for i in range(5)]; [esfera(.0085,.103*math.cos(i*2*math.pi/5+.628),.026,.103*math.sin(i*2*math.pi/5+.628),(AZ,CO)[i%2],'ce',n=10) for i in range(5)]
@item('g_galera')
def _(): rev([(.0,.158),(.088,.158),(.096,.150),(.090,.08),(.093,.012),(.145,.006),(.160,.018),(.158,.022),(.142,.012),(.088,.002)],0,0,0,NE,'te',56); rev([(.0945,.016),(.0965,.018),(.0945,.048),(.0925,.05)],0,0,0,CO,'te',56)
@item('g_gorra')
def _():
    superf(lambda u,v:(lambda a,t:(.104*math.cos(t)*math.cos(a),.004+.094*math.sin(t),.104*math.cos(t)*math.sin(a)))(2*math.pi*u,v*1.5707),54,14,AZ,'te',cerr=True); esfera(.010,0,.099,0,B,'te',n=10)
    for dy in(0,-.004): superf(lambda u,v:(lambda a:((.100+.0*v)*math.cos(a)*(1+.0*v),.010-.014*v*v-.018*(math.cos(a)*v)**2+dy,.098*math.sin(a)+.095*v*math.sin(a)**.6))(.28+u*2.58),26,10,CO,'te')
    huella(0,.050,.0965,.052,B,'te',pr=.004)
@item('g_cumple')
def _():
    superf(lambda u,v:(lambda a,r:(r*math.cos(a),.205*v,r*math.sin(a)))(2*math.pi*u,.078*(1-v)+.0015),50,20,'#e87a9a','ce',cerr=True)
    for i in range(26): v=.06+.80*((i*.618)%1); a=i*2.4; r=.078*(1-v)+.001; esfera(1,r*math.cos(a),.205*v,r*math.sin(a),(MO,B,VE)[i%3],'ce',(.0085,.0085,.0085),10)
    H=Hojas('te'); r_=np.random.default_rng(3)
    for i in range(150): d=r_.normal(size=3); d/=np.linalg.norm(d); H.pon(np.array((0,.212,0))+d*.017,d,r_.normal(size=3),.022,.006,(MO,B)[i%2])
    H.cerrar(); [H.pon((0,0,0),(0,1,0),(1,0,0),.01,.01,B) for _ in range(0)]; rosca(.079,.005,0,.003,0,B,'te',n=44,m=8)
@item('g_flores')
def _():
    H=Hojas('ho'); random.seed(4); rosca(.098,.008,0,.008,0,'#4f8f3a','ho',n=50,m=8)
    for i in range(15): a=i*2*math.pi/15; H.flor((.100*math.cos(a),.016,.100*math.sin(a)),(math.cos(a),.9,math.sin(a)),.026+.008*(i%3==0),('#e87a5a','#f3efe4','#f2c04a','#d85f83','#8a6fc0')[i%5],'#f2c53c' if i%5!=2 else '#7a4a1c',6); H.pon((.106*math.cos(a+.2),.006,.106*math.sin(a+.2)),(math.cos(a),.5,math.sin(a)),(math.cos(a),.2,math.sin(a)),.040,.017,VERDE[i%4])
    H.cerrar()
@item('g_navidad')
def _():
    P=suave([(0,.0,0),(0,.07,-.004),(.010,.135,-.020),(.055,.165,-.035),(.100,.130,-.030)],7); n=len(P); tubo(P,[.104*max(.09,(1-(i/(n-1))**1.15*.92)) for i in range(n)],'#c9332c','te',34,ang=180); superf(lambda u,v:(lambda a,b:((.106+.017*math.cos(b))*math.cos(a),.010+.019*math.sin(b),(.106+.017*math.cos(b))*math.sin(a)))(2*math.pi*u,2*math.pi*v),60,12,B,'te',cerr=True)
    H=Hojas('te'); r=np.random.default_rng(5)
    for i in range(420): a=r.random()*6.283; b=r.random()*6.283; d=np.array((math.cos(b)*math.cos(a),math.sin(b),math.cos(b)*math.sin(a))); H.pon(np.array((.106*math.cos(a),.010,.106*math.sin(a)))+d*.017,d+r.normal(size=3)*.5,r.normal(size=3),.014,.007,B)
    for i in range(140): d=r.normal(size=3); d/=np.linalg.norm(d); H.pon(np.array((.102,.112,-.030))+d*.020,d,r.normal(size=3),.015,.007,B)
    H.cerrar(); esfera(.021,.102,.112,-.030,B,'te',n=12)
@item('g_chef')
def _():
    superf(lambda u,v:(lambda a:(.099*math.cos(a),.075*v,.099*math.sin(a)))(2*math.pi*u),56,4,B,'te',cerr=True); superf(lambda u,v:(lambda a,t:((.099+.046*math.sin(t)**.8)*(math.cos(t*.5)**.5 if t>0 else 1)*math.cos(a)*(1+.045*math.sin(a*9)),.075+.085*math.sin(t*.5)+.0*a,(.099+.046*math.sin(t)**.8)*(math.cos(t*.5)**.5 if t>0 else 1)*math.sin(a)*(1+.045*math.sin(a*9))))(2*math.pi*u,v*math.pi*.999),90,20,B,'te',cerr=True)
@item('g_mago')
def _():
    c='#5a4a94'; rev([(.098,.006),(.165,.0),(.172,.006),(.165,.010),(.10,.018)],0,0,0,c,'te',56); P=suave([(0,.01,0),(0,.10,.0),(.008,.18,-.010),(.040,.245,-.030)],7); n=len(P); tubo(P,[.100*(1-.93*i/(n-1)) for i in range(n)],c,'te',34,ang=180); rev([(.0985,.014),(.101,.018),(.092,.042),(.089,.042)],0,0,0,MO,'te',56)
    for i in range(9): v=.32+.55*((i*.618)%1); a=i*2.4; p=P[int(v*(n-1))]; r=.100*(1-.93*v); esfera(1,p[0]+r*math.cos(a),p[1],p[2]+r*math.sin(a),MO,'ce',(.0075,.0075,.0075),8)
# ---- cosas de la huerta y del juego
@item('x_tierra')
def _():
    caja(.60,.10,.60,0,.05,0,'#b9774a','ma',.012); superf(lambda u,v:((u-.5)*.54,.090+.016*math.sin(v*math.pi*8)**2+.004*math.sin(u*40)*math.sin(v*37),(v-.5)*.54),30,40,'#5a3d2b','ho')
def vegetal(n,f):
    @item('x_'+n)
    def _(): random.seed(5); f()
def zan():
    for x in(-.13,0,.13):
        for z in(-.13,0,.13): rev([(0,-.06),(.014,-.03),(.019,0),(.012,.012),(0,.014)],x,0,z,'#ee7d2b','ho',12); [hoja(.10+.04*rnd(),.018,.5,q*72+rnd()*30,x,.008,z,VERDE[q%4],'ho',14,n=6,m=4) for q in range(5)]
vegetal('zanahoria',zan)
def fru():
    H=Hojas('ho')
    for i in range(9):
        x,z=-.15+.15*(i%3),-.15+.15*(i//3)
        for q in range(6): a=q*1.05+i; H.pon((x+.045*math.cos(a),.05+.012*(q%2),z+.045*math.sin(a)),(math.cos(a)*.4,1,math.sin(a)*.4),(math.cos(a),.2,math.sin(a)),.075,.060,VERDE[q%4])
        for q in range(2): a=q*2.6+i*1.7; rev([(0,0),(.010,.006),(.017,.022),(.015,.032),(0,.036)],x+.062*math.cos(a),.012,z+.062*math.sin(a),'#d8302c','ho',12)
        if i%2==0: H.flor((x,.075,z),(0,1,.3),.018,'#f3efe4')
    H.cerrar()
vegetal('frutilla',fru)
def gir():
    H=Hojas('ho')
    for i,(x,z,h) in enumerate(((-.13,-.10,.62),(.12,-.13,.72),(0,.10,.52),(-.16,.14,.44),(.17,.13,.56))):
        tubo(suave([(x,0,z),(x+.01,h*.5,z),(x,h,z+.02)],5),.009,'#5b9a3f','ho',8); [H.pon((x+.05*math.cos(q*2.4),h*(.25+.15*q),z+.05*math.sin(q*2.4)),(0,1,.4),(math.cos(q*2.4),.2,math.sin(q*2.4)),.12,.070,VERDE[q%4]) for q in range(4)]
        n=np.array((0,.45,1.)); H.flor((x,h+.01,z+.035),n,.075,'#f2b632','#6a3f1c',14); H.flor((x,h+.012,z+.030),n,.066,'#f7cb4c','#6a3f1c',11); cil(.034,.012,x,h+.002,z+.036,'#6a3f1c','ho',(66,0,0))
    H.cerrar()
vegetal('girasol',gir)
def zap():
    H=Hojas('ho')
    for x,z,r in((-.10,.08,.105),(.13,-.08,.085),(.12,.16,.06)): superf(lambda u,v:(lambda a,t:(x+r*(1.0+.10*math.cos(a*9))*math.cos(t)**.8*math.cos(a),r*.80*(1+math.sin(t)*.92)-.0,z+r*(1.0+.10*math.cos(a*9))*math.cos(t)**.8*math.sin(a)))(2*math.pi*u,-1.55+3.1*v),64,16,'#e8812e','ho',cerr=True); tubo([(x,r*1.5,z),(x+.01,r*1.95,z+.005)],[.014,.009],'#5b7a34','ho',8)
    for q in range(13): a=q*2.4; e=.10+.14*(q/13); H.pon((e*math.cos(a),.05+.05*rnd(),e*math.sin(a)),(math.cos(a)*.5,1,math.sin(a)*.5+.2),(math.cos(a),.1,math.sin(a)),.13,.12,VERDE[q%4])
    H.cerrar()
vegetal('zapallo',zap)
def tom():
    H=Hojas('ho')
    for x,z in((-.13,-.12),(.13,-.12),(-.13,.12),(.13,.12)):
        tubo([(x,0,z),(x,.46,z)],.007,M,'ma',6); tubo(suave([(x,0,z),(x+.02,.2,z+.01),(x,.42,z)],4),.006,'#5b9a3f','ho',6)
        for q in range(9): a=q*2.4; y=.08+.042*q; H.pon((x+.055*math.cos(a),y,z+.055*math.sin(a)),(math.cos(a)*.4,1,math.sin(a)*.4),(math.cos(a),-.1,math.sin(a)),.085,.055,VERDE[q%4])
        for q in range(5): a=q*2.4+1; esfera(.024+.006*rnd(),x+.052*math.cos(a),.12+.062*q,z+.052*math.sin(a),'#d9352b' if q<4 else '#e98a3a','ho',n=14)
    H.cerrar()
vegetal('tomate',tom)
@item('x_brote')
def _():
    H=Hojas('ho')
    for i in range(9):
        x,z=-.15+.15*(i%3),-.15+.15*(i//3); tubo([(x,0,z),(x,.030,z)],.003,'#7db84e','ho',5); [H.pon((x+s*.014,.034,z),(s*.4,1,.2),(s,.4,0),.030,.017,'#7db84e') for s in(1,-1)]
    H.cerrar()
@item('x_valla')
def _():
    for s in(1,-1): tubo([(s*.42,0,0),(s*.42,.40,0)],.022,B,'ma',12); tubo([(s*.42,.02,-.13),(s*.42,.02,.13)],.020,B,'ma',10); esfera(.028,s*.42,.41,0,CO,'ce',n=12)
    for k in range(6): tubo([(-.42+.14*k,.28,0),(-.28+.14*k,.28,0)],.020,CO if k%2 else B,'ma',12)
    for k in range(6): tubo([(-.42+.14*k,.15,0),(-.28+.14*k,.15,0)],.014,B if k%2 else CO,'ma',12)
@item('x_huesito')
def _(): hueso(0,.09,0,.20,'#fbf3df','ce')
@item('x_regalo')
def _():
    caja(.34,.26,.34,0,.13,0,CO,'ce',.012); caja(.37,.07,.37,0,.285,0,CO,'ce',.012); caja(.055,.265,.345,0,.132,0,B,'te',.002); caja(.345,.265,.055,0,.132,0,B,'te',.002); caja(.056,.072,.375,0,.286,0,B,'te',.002); caja(.375,.072,.056,0,.286,0,B,'te',.002)
    for s in(1,-1): superf(lambda u,v:(lambda a:(s*(.005+.075*(1-math.cos(a))),.325+.055*math.sin(a),(v-.5)*.045))(2*math.pi*u),24,2,B,'te')
@item('x_monton')
def _():
    superf(lambda u,v:(lambda a,r:(r*math.cos(a)*(1+.10*math.sin(a*5)),.095*(1-(r/.24)**2)**1.3*(1+.18*math.sin(a*4+r*30)) if r<.24 else 0,r*math.sin(a)*(1+.10*math.sin(a*5))))(2*math.pi*u,.24*v),46,12,'#6a4631','ho',cerr=True); random.seed(3); [esfera(.012+.014*rnd(),(.10+.14*rnd())*math.cos(i*2.4),.02+.03*rnd(),(.10+.14*rnd())*math.sin(i*2.4),'#7d5640','ho',n=8) for i in range(16)]
@item('puerta')
def _():
    c=CO; caja(.60,1.02,.030,0,.51,.012,c,'ma',.006); [caja(.050,1.08,.055,s*.325,.54,.018,B,'ma',.006) for s in(1,-1)]; caja(.76,.065,.065,0,1.10,.020,B,'ma',.008)
    for y,h in((.76,.36),(.30,.36)): caja(.42,h,.010,0,y,.030,'#dd7466','ma',.010)
    esfera(.022,.235,.53,.055,DO,'me',n=16); huella(0,.76,.037,.18,c,'ma'); caja(.72,.02,.16,0,.010,.08,'#a58d78','ce',.004)
@item('ventana')
def _():
    w,h=.80,.62
    for s in(1,-1): caja(.045,h,.050,s*(w/2),0,.015,B,'ma',.006); caja(w+.05,.045,.050,0,s*(h/2),.015,B,'ma',.006)
    caja(.022,h,.030,0,0,.012,B,'ma',.004); caja(w,.022,.030,0,0,.012,B,'ma',.004); caja(w+.14,.030,.11,0,-h/2-.03,.050,B,'ma',.008); tubo([(-.60,.42,.055),(.60,.42,.055)],.010,DO,'me',10); [esfera(.018,s*.61,.42,.055,DO,'me',n=12) for s in(1,-1)]
    for s in(1,-1): superf(lambda u,v:(s*(.60-.27*u*(1-.30*math.sin(math.pi*min(1,v*1.25))**2)),.42-.92*v,.055+.016*math.sin(u*math.pi*7)*(.6+.4*v)),44,14,RO,'te')
# ---- la villa: casitas, tiendas y cosas de los juegos (escala de maqueta)
def ventanita(x,y,z,w=.20,h=.22,ry=0,flor=True,luz='#ffe2a0'):
    m=Matrix.Rotation(rad(ry),3,'Y'); q=lambda a,b_,c_:(x+(m@Vector((a,0,c_))).x,y+b_,z+(m@Vector((a,0,c_))).z); r_=(0,ry,0)
    caja(w,h,.012,*q(0,0,.004),luz,'pa',.002,r_); [caja(.022,h+.03,.030,*q(s*w/2,0,.008),B,'ma',.004,r_) for s in(1,-1)]; [caja(w+.03,.022,.030,*q(0,s*h/2,.008),B,'ma',.004,r_) for s in(1,-1)]; caja(.012,h,.020,*q(0,0,.010),B,'ma',.002,r_); caja(w,.012,.020,*q(0,0,.010),B,'ma',.002,r_)
    if flor:
        caja(w+.05,.045,.055,*q(0,-h/2-.030,.035),'#a8623c','ma',.006,r_); H=Hojas('ho')
        for i in range(9): p=q(-w/2+w*i/8,-h/2+.012+.010*(i%2),.036+.012*((i%3)-1)); H.flor(p,m@Vector((0,1,.8)),.020,('#e87a5a','#f2c04a','#f3efe4','#d85f83')[i%4],'#f2c53c',5); H.pon((p[0],p[1]-.012,p[2]),m@Vector((0,.6,1)),(rnd()-.5,1,0),.030,.018,VERDE[i%4])
        H.cerrar()
def puertita(x,y,z,c,ry=0,w=.24,h=.40):
    m=Matrix.Rotation(rad(ry),3,'Y'); q=lambda a,b_,c_:(x+(m@Vector((a,0,c_))).x,y+b_,z+(m@Vector((a,0,c_))).z); n=14; r=w/2
    P=[(-r,0),(r,0)]+[(r*math.cos(t),h-r+r*math.sin(t)) for t in np.linspace(0,math.pi,n)]; caras([q(a,b_,.016) for a,b_ in P]+[q(a,b_,0) for a,b_ in P],[tuple(range(len(P)))]+[(i,(i+1)%len(P)+0,(i+1)%len(P)+len(P),i+len(P))[::-1] for i in range(len(P))],c,'ma'); tubo([q(a*1.10,b_*1.0+(.012 if b_>h-r else 0),.012) for a,b_ in [P[1]]+P[2:]+[P[0]]],.016,B,'ma',8); esfera(.014,*q(r*.55,h*.42,.028),DO,'me',n=10); caja(w+.14,.03,.12,*q(0,.012,.06),'#cfc0a8','ce',.008,(0,ry,0))
def tejado(w,d,y,alto,c,c2,al=.07,g='ma'):
    L=math.hypot(alto,w/2+al*w/ w); an=math.degrees(math.atan2(alto,w/2)); L=math.hypot(alto,w/2)+al; f=max(3,round(L/.10))
    for s in(1,-1):
        for k in range(f):
            q=(k+.5)/f*L; X=s*(q*math.cos(rad(an))); Yq=y+alto-q*math.sin(rad(an))+.012; n=max(4,round((d+2*al)/.11))
            for j in range(n): cc=c if (j*7+k*3)%5 else c2; caja(L/f+.016,.018,(d+2*al)/n-.004,X,Yq+.006*((j+k)%2),-(d+2*al)/2+(j+.5)*(d+2*al)/n,cc,g,.004,(0,0,-s*an-3*s),.8,1)
    tubo([(0,y+alto+.024,-d/2-al),(0,y+alto+.024,d/2+al)],.026,c2,g,10)
def casa(w,d,h,alto,pared_,techo,t2,puerta,arb=True,extra=None):
    caja(w+.05,.07,d+.05,0,.035,0,'#b9ab98','ce',.012); caja(w,h,d,0,.05+h/2,0,pared_,'ce',.008); 
    for s in(1,-1): z=s*(d/2-.0); caras([(-w/2,h+.05,z),(w/2,h+.05,z),(0,h+.05+alto,z)],[(0,1,2) if s>0 else (1,0,2)],pared_,'ce')
    [caja(.030,h,.030,sx*(w/2),.05+h/2,sz*(d/2),B,'ma',.006) for sx in(1,-1) for sz in(1,-1)]; tejado(w,d,h+.05,alto,techo,t2)
    if extra: extra()
@item('v_casa1')
def _():
    def e(): puertita(-.20,.05,.402,CO); ventanita(.24,.32,.402); ventanita(.502,.32,0,ry=90); ventanita(-.502,.32,0,ry=-90); cil(.075,.012,0,.86,.402,B,'ma',(90,0,0)); cil(.055,.016,0,.86,.402,'#ffe2a0','pa',(90,0,0)); caja(.15,.36,.15,.26,1.06,-.16,'#b5613f','ce',.008); caja(.19,.04,.19,.26,1.25,-.16,'#cfc0a8','ce',.008)
    casa(1.0,.80,.52,.50,'#f3e6cd','#b5523f','#9c4334',CO,extra=e)
@item('v_casa2')
def _():
    n=40; r=.50; superf(lambda u,v:(r*math.cos(2*math.pi*u)*(1-.03*v),.05+.50*v,r*math.sin(2*math.pi*u)*(1-.03*v)),n,3,'#cfe0d2','ce',cerr=True); cil(r+.03,.06,0,0,0,'#b9ab98','ce',n=44)
    for k in range(9):
        q=k/9; R0=(r+.14)*(1-q)+.05*q; m=max(6,round(R0*2*math.pi/.12))
        for j in range(m): a=(j+.5*(k%2))/m*2*math.pi; caja(.105*(R0/(r+.14))**.25,.018,.115,(R0-.035)*math.cos(a),.545+q*.62+.10*q*q,(R0-.035)*math.sin(a),'#4b7f8c' if (j*5+k)%6 else '#3c6a76','ma',.004,(-math.degrees(math.atan2(.62,r+.10))-0 if 0 else 0,-math.degrees(a)+90,0),.8,1) if 0 else obj([((x_)*.5,(y_)*.5,(z_)*.5) for x_,y_,z_ in((-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1))],CF,'#4b7f8c' if (j*5+k)%6 else '#3c6a76','ma',((R0-.03)*math.sin(a),.560+q*.66,(R0-.03)*math.cos(a)),(50,math.degrees(a),0),.8,bev=.004,seg=1,esca=(2*math.pi*R0/m+.012,.018,.125))
    esfera(.055,0,1.235,0,DO,'me'); superf(lambda u,v:((.04+(r+.05)*(1-v))*math.cos(2*math.pi*u),.55+.655*v,(.04+(r+.05)*(1-v))*math.sin(2*math.pi*u)),36,2,'#3c6a76','ma',cerr=True); puertita(0,.05,r-.004,MO); [ventanita((r+.0)*math.sin(rad(a)),.33,(r+.0)*math.cos(rad(a)),.17,.20,a) for a in(52,-52,128,-128)]
@item('v_casa3')
def _():
    def e(): puertita(.0,.05,.352,VE); ventanita(-.20,.76,.352,.17,.20); ventanita(.20,.76,.352,.17,.20); ventanita(.402,.36,0,ry=90); ventanita(-.402,.36,0,ry=-90); ventanita(.402,.76,0,ry=90,flor=False); ventanita(-.402,.76,0,ry=-90,flor=False); caja(.84,.030,.74,0,.555,0,B,'ma',.006); caja(.44,.026,.22,0,.545,.45,'#8a5f96','ma',.006,(14,0,0)); [tubo([(s*.19,.05,.52),(s*.19,.53,.53)],.014,B,'ma',10) for s in(1,-1)]
    casa(.80,.70,.92,.42,'#e9c7bd','#7d5688','#6a4774',VE,extra=e)
def toldo(w,z,y,c,prof=.24,n=8):
    for i in range(n): superf(lambda u,v:(-w/2+w*(i+u)/n,y-.12*v-(.035*math.sin(math.pi*u) if v>.99 else 0),z+prof*v),6,6,c if i%2 else B,'te'); superf(lambda u,v:(-w/2+w*(i+u)/n,y-.12-.05*v*math.sin(math.pi*u)**.5,z+prof),8,2,c if i%2 else B,'te')
@item('v_tienda')
def _():
    w,d,h=1.25,.85,.66; caja(w+.05,.07,d+.05,0,.035,0,'#b9ab98','ce',.012); caja(w,h,d,0,.05+h/2,0,'#f0dcb4','ce',.010); caja(w+.10,.07,d+.10,0,.745,0,VE,'ma',.012); caja(w,.20,.05,0,.87,d/2-.03,VE,'ma',.014); caja(w-.06,.05,d-.06,0,.80,0,'#c9b89a','ce',.008)
    puertita(.36,.05,d/2+.002,CO,w=.26,h=.44); caja(.60,.36,.012,-.24,.30,d/2+.004,'#ffe2a0','pa',.002); [caja(.026,.40,.034,x,.30,d/2+.010,B,'ma',.004) for x in(-.55,-.24,.07)]; [caja(.66,.026,.034,-.24,y,d/2+.010,B,'ma',.004) for y in(.11,.49)]; toldo(w+.02,d/2,.66,CO)
    mullido(.20,.07,.10,-.40,.17,d/2+.05,CO,'te'); mullido(.20,.11,.04,-.40,.23,d/2+.02,CO,'te'); rev([(.05,.20),(.03,.29),(.028,.29),(.046,.20)],-.09,.0,d/2+.05,'#f3dfb4','pa',20); tubo([(-.09,.12,d/2+.05),(-.09,.22,d/2+.05)],.006,DO,'me',8)
    hueso(0,.875,d/2+.010,.24,B,'ma',.014); ventanita(w/2+.002,.36,0,ry=90); ventanita(-w/2-.002,.36,0,ry=-90); [cil(.07,.05,x,.80,-.12,'#d8c8ac','ce') for x in(-.3,.3)]
@item('v_ropa')
def _():
    w,d,h=1.05,.80,.60
    def e():
        puertita(-.28,.05,d/2+.002,'#8a5f96',w=.25,h=.42); caja(.44,.36,.012,.22,.30,d/2+.004,'#ffe2a0','pa',.002); [caja(.026,.40,.034,x,.30,d/2+.010,B,'ma',.004) for x in(0,.44)]; [caja(.48,.026,.034,.22,y,d/2+.010,B,'ma',.004) for y in(.11,.49)]; toldo(w,d/2,.66,'#8a5f96')
        rev([(0,0),(.045,0),(.05,.05),(.03,.10),(0,.115)],.14,.13,d/2+.05,'#c9332c','te',18); esfera(.020,.14,.25,d/2+.05,B,'te',n=10); rev([(0,0),(.075,0),(.075,.006),(.04,.012),(.038,.06),(0,.065)],.31,.13,d/2+.055,'#e6c27a','te',22); cil(.13,.026,0,.86,d/2+.004,B,'ma',(90,0,0),n=36); [esfera(1,s*.052,.86,d/2+.036,'#d85f83','te',(.045,.036,.014),14) for s in(1,-1)]; esfera(.018,0,.86,d/2+.042,'#b9476a','te',n=10)
        ventanita(w/2+.002,.34,0,ry=90); ventanita(-w/2-.002,.34,0,ry=-90)
    casa(w,d,h,.46,'#f4d9d4','#5a8f86','#4a7a72',CO,extra=e)
@item('v_muelle')
def _():
    for i in range(9): caja(.50,.024,.088,0,.12,.40-i*.098,('#b98a5a','#a97a4c','#c4966a')[i%3],'ma',.005)
    for z in(.38,-.02,-.40): [tubo([(s*.23,-.20,z),(s*.23,.20,z)],.024,'#8a6240','ma',12) for s in(1,-1)]; 
    [tubo([(s*.23,.085,.42),(s*.23,.085,-.42)],.016,'#8a6240','ma',8) for s in(1,-1)]
    for s in(1,-1): tubo(suave([(s*.23,.185,-.40),(s*.23,.15,-.20),(s*.23,.185,-.02),(s*.23,.15,.18),(s*.23,.185,.38)],5),.007,'#e8d9bd','te',6)
@item('v_arco')
def _():
    for s in(1,-1): tubo([(s*.95,0,0),(s*.95,1.25,0)],.045,B,'ma',14); [rosca(.047,.016,s*.95,.12+i*.20,0,CO,'ce',n=22,m=6,sy=2.6) for i in range(6)]; esfera(.075,s*.95,1.30,0,MO,'ce'); rev([(0,0),(.13,0),(.13,.05),(0,.06)],s*.95,0,0,'#b9ab98','ce',24)
    caja(1.94,.30,.03,0,1.08,0,VE,'te',.010); [caja(.0625,.0625,.034,-.94+.0625*(i+.5)*1.0,1.235-.0625*(j+.0),.002,NE if (i+j)%2 else B,'te',.001,(0,0,0),1,1) for i in range(30) for j in range(1)]; [caja(.0625,.0625,.034,-.94+.0625*(i+.5),.955-.0*j,.002,NE if (i+j)%2 else B,'te',.001,(0,0,0),1,1) for i in range(30) for j in range(1)]; huella(0,1.09,.022,.17,B,'te'); [hueso(s*.45,1.09,.022,.26,MO,'te',.008) for s in(1,-1)]
@item('v_cartel')
def _():
    tubo([(0,0,0),(0,.62,0)],.022,M,'ma',10); 
    for y,a,c in((.54,12,CO),(.42,-20,VE),(.30,30,MO)): caja(.30,.085,.020,.05*math.cos(rad(a)),y,.012,c,'ma',.006,(0,a,0))
@item('v_bote')
def _():
    superf(lambda u,v:(lambda t,q:((.17*math.sin(math.pi*min(1,.06+t*.94))**.6)*math.sin(q),.02+.13*(1-math.cos(q))*1.0+.05*(2*t-1)**2,(t-.5)*.80))(u,-1.45+2.9*v),30,14,'#c9583f','ma'); superf(lambda u,v:(lambda t,q:((.155*math.sin(math.pi*min(1,.06+t*.94))**.6)*math.sin(q),.032+.125*(1-math.cos(q))+.05*(2*t-1)**2,(t-.5)*.77))(u,-1.45+2.9*v),30,14,'#d9b080','ma'); [caja(.27,.016,.09,0,.115,z,'#a97a4c','ma',.004) for z in(-.12,.16)]
def pez(c,c2,s=1.):
    superf(lambda u,v:(lambda t,a:((-.5+t)*.20*s,(.052*math.sin(math.pi*min(1,.02+t*.90))**.75)*math.sin(a)*s,(.026*math.sin(math.pi*min(1,.02+t*.90))**.75)*math.cos(a)*s))(u,2*math.pi*v),26,18,c,'ce'); 
    caras([(-.088*s,0,0),(-.150*s,.050*s,.004),(-.128*s,0,0),(-.150*s,-.050*s,-.004)],[(0,1,2),(0,2,3)],c2,'ce'); caras([(-.03*s,.045*s,0),(.045*s,.045*s,0),(-.01*s,.082*s,0)],[(0,1,2)],c2,'ce'); caras([(-.02*s,-.042*s,0),(.03*s,-.044*s,0),(-.01*s,-.070*s,0)],[(0,2,1)],c2,'ce')
    for q in(1,-1): esfera(.0095*s,.066*s,.010*s,q*.0165*s,B,'ce',n=10); esfera(.0055*s,.069*s,.011*s,q*.0225*s,NE,'ce',n=8)
@item('x_pez1')
def _(): pez('#e98a3a','#f2c04a')
@item('x_pez2')
def _(): pez('#5b8fc4','#8fc1e0',1.15)
@item('x_pez3')
def _(): pez('#d9a842','#f4dc8a',1.35)
@item('x_bota')
def _(): tubo(suave([(0,.17,0),(0,.08,0),(.005,.035,0),(.06,.022,0),(.11,.022,0)],6),[.042,.042,.042,.042,.041,.040,.040,.040,.041,.040,.038,.037,.036,.036,.036,.036,.035,.034,.032,.030,.028,.026,.022,.016,.006],'#6d5a4a','te',18,ang=180); rosca(.043,.007,0,.168,0,'#54443a','te',n=24,m=8)
@item('x_boya')
def _(): esfera(.030,0,.0,0,CO,'ce',n=20); rev([(.030,-.002),(.0312,0),(.030,.002)],0,0,0,B,'ce',20); tubo([(0,.026,0),(0,.075,0)],.0035,B,'ma',8); esfera(.007,0,.078,0,MO,'ce',n=8)
exec(compile(open('/home/claude/g3d/soc_taller/piezas.py').read(),'piezas.py','exec'))
