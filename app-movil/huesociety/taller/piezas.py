# Piezas de los disfraces y cosas para los trucos. Todo diseño propio: ningun personaje de nadie.
# Los sombreros (g_) van sobre un craneo de radio .10 apoyado en y=0, frente hacia +z. Los demas, a escala de mascota.
def lamina(P,W,e,c,g,N=(0,0,1),m=10,ang=180):     # cinta gorda: sigue los puntos P con ancho W(t) y espesor e, siempre de cara a N
    P=[np.array(p,float) for p in P]; n=len(P); V=[]; F=[]; N=np.array(N,float)
    for i,p in enumerate(P):
        t=P[min(i+1,n-1)]-P[max(i-1,0)]; t/=np.linalg.norm(t)+1e-12; s=np.cross(N,t); s/=np.linalg.norm(s)+1e-12; k=np.cross(t,s); w=W(i/(n-1)) if callable(W) else W
        for j in range(m): a=2*math.pi*j/m; V.append(tuple(p+s*math.copysign(abs(math.cos(a))**.7,math.cos(a))*w+k*math.copysign(abs(math.sin(a))**.7,math.sin(a))*min(e,w)))
    F=[(i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j) for i in range(n-1) for j in range(m)]+[tuple(range(m-1,-1,-1)),tuple(range((n-1)*m,n*m))]; return obj(V,F,c,g,ang=ang)
def estrella(x,y,z,R,c,g='te',e=.30,pun=5,ri=.50,n=60,rot=(0,0,0),redo=.10):     # estrella de peluche: gordita, de puntas apenas redondas
    be=math.pi/pun
    def r(a):
        k=a%(2*be); k=min(k,2*be-k); A=(1.,0.); Bb=(ri*math.cos(be),ri*math.sin(be)); d=(math.cos(k),math.sin(k)); w=(Bb[0]-A[0],Bb[1]-A[1]); q=(A[0]*Bb[1]-A[1]*Bb[0])/(d[0]*w[1]-d[1]*w[0]); return R*min(q,1-redo*.6)*(1-redo)+R*.62*redo
    def f(u,v): a=2*math.pi*u; t=(v-.5)*math.pi; q=r(a)*max(0,math.cos(t))**.62; return (q*math.sin(a),q*math.cos(a),R*e*math.sin(t))
    superf(f,n,12,c,g,(x,y,z),rot,cerr=True)
def huesop(x,y,z,s_,c,g='te',pr=.004,rot=0):     # hueso chato, para escudos y banderas
    m=Matrix.Rotation(rad(rot),3,'Z'); p=lambda a,b:(lambda v:(x+v.x,y+v.y,z))(m@Vector((a*s_,b*s_,0))); caja(s_*.70,s_*.17,pr*1.6,x,y,z,c,g,pr*.6,(0,0,rot)); [esfera(1,*p(a,b),c,g,(s_*.135,s_*.135,pr),16) for a in(-.37,.37) for b in(-.105,.105)]
def luna(x,y,z,R,c,g='te',e=.10,rot=(0,0,0)): P=[(R*math.cos(a),R*math.sin(a),0) for a in np.linspace(rad(50),rad(310),22)]; m=Euler([rad(q) for q in rot],'YXZ').to_matrix(); lamina([tuple(m@Vector(p)+Vector((x,y,z))) for p in P],lambda t:R*.34*max(.05,math.sin(math.pi*t))**.8,R*e,c,g,tuple(m@Vector((0,0,1))))
def domo(rx,h,c,g,k=.85,n=72,m=14,ner=0,ho=0,rz=None,y0=.004): superf(lambda u,v:(lambda a,t:(rx*math.cos(t)**k*math.cos(a)*(1+ho*abs(math.cos(a*ner/2))**8),y0+h*math.sin(t),(rz or rx)*math.cos(t)**k*math.sin(a)*(1+ho*abs(math.cos(a*ner/2))**8)))(2*math.pi*u,v*math.pi/2*.985),n,m,c,g,cerr=True); desde(0,0,0)
@item('g_pirata')
def _():
    c='#2d2b38'; domo(.100,.098,c,'te')
    def ala(sg):
        def f(u,v): s=u*2-1; q=max(0,1-abs(s)**2.7); return (.205*s,.002+.034*s*s+(.014+.134*q**1.15)*v,sg*(.106*max(0,1-abs(s)**2.1)**.62+.003+.020*v*q))
        superf(f,56,9,c,'te'); desde(0,.05,0); tubo([f(i/56,1) for i in range(57)],.0058,DO,'me',8,ang=180); tubo([f(i/56,0) for i in range(57)],.0040,c,'te',6,ang=180)
    ala(1); ala(-1); z=.1215
    for r in(24,-24): huesop(0,.040,z-.004+.0022*(r>0),.112,'#e3b95a','te',.0040,r)
    huella(0,.098,z+.005,.070,B,'te',pr=.0045)
@item('g_samurai')
def _():
    c='#2b3350'; domo(.106,.112,c,'ce',ner=16,ho=.026,n=160); rev([(0,.128),(.012,.126),(.017,.116),(.027,.112),(.030,.106)],0,0,0,DO,'me',24); rosca(.108,.0062,0,.006,0,DO,'me',n=64,m=8)
    superf(lambda u,v:(lambda a:((.106+.004*v)*math.cos(a),.008-.017*v**1.5,.106*math.sin(a)+.046*v*max(0,math.sin(a))**.7))(rad(22)+u*rad(136)),36,8,c,'ce'); mira(0,1,.4); tubo([((.110)*math.cos(a),-.009,.106*math.sin(a)+.046*max(0,math.sin(a))**.7) for a in np.linspace(rad(22),rad(158),30)],.0035,DO,'me',8)
    for k in range(3):
        r0,y0=.110+.017*k,.004-.027*k; L=[rad(192+156*i/44) for i in range(45)]
        superf(lambda u,v:(lambda a:((r0+.026*v)*math.cos(a),y0-.033*v,(r0+.026*v)*math.sin(a)))(rad(192)+u*rad(156)),44,4,c,'ce'); desde(0,.05,0); tubo([((r0+.0265)*math.cos(a),y0-.033,(r0+.0265)*math.sin(a)) for a in L],.0032,DO,'me',8)
        for i in range(17): a=rad(196+148*i/16); caja(.0055,.016,.004,(r0+.0145)*math.cos(a),y0-.016,(r0+.0145)*math.sin(a),CO,'te',.0015,(0,90-math.degrees(a),0),1,1)
    for s in(1,-1): lamina(suave([(s*.012,.034,.121),(s*.050,.060,.130),(s*.092,.115,.128),(s*.106,.185,.112),(s*.098,.235,.096)],7),lambda t:.0135*(1-t)**.55+.0012,.0034,DO,'me')
    cil(.031,.008,0,.048,.114,DO,'me',(90,0,0)); huella(0,.049,.1235,.046,CO,'ce',pr=.004)
@item('g_yelmo')
def _():
    c='#aeb8c4'; domo(.107,.116,c,'me'); lamina(suave([(0,.026,.108),(0,.075,.092),(0,.122,.030),(0,.124,-.030),(0,.080,-.090),(0,.020,-.110)],6),.010,.006,DO,'me',(1,0,0)) if 0 else tubo(suave([(0,.030,.107),(0,.078,.088),(0,.120,.034),(0,.121,-.034),(0,.078,-.088),(0,.020,-.108)],6),.0075,DO,'me',10)
    rosca(.108,.0075,0,.006,0,DO,'me',n=64,m=8); superf(lambda u,v:(lambda a:((.109+.016*v)*math.cos(a),.004-.046*v,(.109+.016*v)*math.sin(a)))(rad(200)+u*rad(140)),40,5,c,'me'); desde(0,.02,0); tubo([(.125*math.cos(a),-.042,.125*math.sin(a)) for a in np.linspace(rad(200),rad(340),36)],.004,DO,'me',8)
    vis=lambda a,v:((.112+.012*math.sin(math.pi*v))*math.cos(a),.040+.070*v+.012*math.sin(a),(.112+.026*math.sin(math.pi*v)-.018*v)*math.sin(a)); superf(lambda u,v:vis(rad(14)+u*rad(152),v),48,10,'#c6ced8','me'); desde(0,.05,0)
    for v in(0,1): tubo([vis(rad(14)+i/40*rad(152),v) for i in range(41)],.0042,DO,'me',8)
    for v in(.30,.52,.74): tubo([tuple(np.array(vis(rad(48)+i/20*rad(84),v))*np.array((1.006,1,1.012))) for i in range(21)],.0034,'#3a4048','me',6)
    for s in(1,-1): cil(.017,.012,s*.102,.050,.022,DO,'me',(0,0,-s*90))
    P=suave([(0,.112,-.028),(0,.172,-.026),(0,.214,-.062),(0,.212,-.122),(0,.166,-.172),(0,.108,-.186)],8); rev([(.015,0),(.012,.022),(.007,.024)],0,.112,-.028,DO,'me',16); [lamina(P,lambda t,k=k:.036*max(.05,math.sin(math.pi*min(1,t*.90+.10)))**.7*(1+.16*math.sin(t*34+k*2)*(t>.06)),.0085,cc,'te',(math.cos(rad(gi)),0,math.sin(rad(gi))),m=14) for k,(cc,gi) in enumerate(((CO,0),('#e27a66',38),('#b5453a',-38)))]; tubo(P[:-3],.0048,'#f4c9a8','te',8,ang=180)
@item('g_robot')
def _():
    c='#9db7c9'; caja(.216,.122,.214,0,.060,0,c,'ce',.036,seg=6); caja(.104,.012,.110,0,.124,0,'#e08a3c','ce',.006); caja(.182,.046,.014,0,.046,.106,NE,'ce',.010); caja(.158,.026,.004,0,.046,.1135,'#74f0e2','em',.0018)
    for s in(1,-1):
        cil(.034,.020,s*.106,.052,.0,'#e08a3c','ce',(0,0,-s*90)); cil(.017,.026,s*.106,.052,.0,c,'me',(0,0,-s*90))
        for z in(.075,-.075): esfera(.0055,s*.084,.112,z,'#d6dde4','me',n=10)
    tubo([(0,.126,-.01),(0,.212,-.01)],.0045,'#c3ccd6','me',10); esfera(.0060,0,.2225,-.01,'#c3ccd6','me',n=12); rosca(.010,.003,0,.160,-.01,'#e08a3c','ce',n=20,m=8); esfera(.016,0,.206,-.01,'#ff9a5c','em',n=16)
    for i in range(5): caja(.060,.0042,.004,0,.040+.013*i,-.1075,'#5b7284','ce',.001)
@item('g_dino')
def _():
    c,c2,o='#6db255','#cfe08a','#ef9a3d'; Z=perfil([(-.112,.0),(-.106,.050),(-.070,.092),(0,.112),(.060,.106),(.110,.088),(.160,.079),(.198,.060),(.214,.030),(.218,.0)],5); Hh=perfil([(-.112,.0),(-.106,.055),(-.070,.104),(0,.130),(.060,.120),(.110,.084),(.160,.068),(.198,.050),(.214,.026),(.218,.0)],5); n=len(Z)
    def f(u,v,k=1.): i=min(n-1,int(v*(n-1)+.5)); z=Z[i][0]; W,H=max(1e-4,Z[i][1])*k,max(1e-4,Hh[i][1])*k; a=rad(-6)+u*rad(192); s=math.sin(a); co=math.cos(a); return (W*math.copysign(abs(co)**.86,co),.004+H*(abs(s)**.86 if s>0 else s*.5),z*(1 if k==1 else .985))
    superf(f,40,n-1,c,'te'); desde(0,.03,0); superf(lambda u,v:f(u,v,.955),40,n-1,'#d8695c','te'); desde(0,.03,0); dentro()
    for s in(0,1): tubo([f(s,v/50) for v in range(4,50)],.0062,c2,'te',8,ang=180)
    for s in(1,-1):
        for i in range(9): t=.40+.066*i; p=f(0 if s>0 else 1,t); rev([(0,-.021),(.0032,-.018),(.0085,.0),(.0065,.006),(0,.007)],p[0]*.985,p[1]-.002,p[2],B,'te',12)
        esfera(.029,s*.060,.120,.050,c,'te',(1,1.02,1),n=20); esfera(.0225,s*.066,.127,.062,B,'ce',n=30); esfera(.0125,s*.069,.130,.0765,NE,'es',(1,1.1,.75),n=30); esfera(.0040,s*.0655,.1355,.0862,'#ffffff','ce',n=8); esfera(1,s*.026,.067,.190,'#4d8f3c','te',(.0075,.0055,.006),12)
        esfera(1,s*.088,.036,.075,'#f0a7a0','te',(.004,.013,.016),14)
        for a,b,q in((.085,.060,.012),(.097,.030,.009),(.075,.085,.008)): esfera(1,s*a,b,-.035-.4*q,'#559a42','te',(.006,q,q),12)
    for i,(y,z,q) in enumerate(((.108,.092,.62),(.133,.028,.95),(.126,-.038,1.),(.096,-.086,.85))): d=Vector((0,y-.03,z*.9)).normalized(); b=Vector((0,y,z)); L=.052*q; lamina([tuple(b-d*.010),tuple(b+d*L*.35),tuple(b+d*L*.75),tuple(b+d*L)],lambda t:.026*q*(1-t)**.8+.002,.0085,o,'te',(1,0,0))
@item('g_hechicero')
def _():
    c='#3f7355'; superf(lambda u,v:(lambda a,r:(r*math.cos(a),.004+.020*(max(0,r-.095)/.10)**1.5*(1+.9*math.sin(2*a+.6)),r*math.sin(a)))(2*math.pi*u,.092+.100*v),80,10,c,'te',cerr=True); mira(0,1,0); tubo([(.192*math.cos(a),.004+.020*.97**1.5*(1+.9*math.sin(2*a+.6)),.192*math.sin(a)) for a in np.linspace(0,2*math.pi,81)],.0045,DO,'te',8,ang=180)
    P=suave([(0,.002,0),(0,.075,0),(.004,.140,-.008),(.012,.190,-.030),(.040,.225,-.062),(.085,.215,-.080)],7); n=len(P); R=[.1005*(1-(i/(n-1))**.92*.95)*(1+.045*math.sin(i*1.9)*(i>5)) for i in range(n)]; tubo(P,R,c,'te',36,ang=180); esfera(.012,.092,.209,-.082,DO,'me',n=12)
    rev([(.0985,.006),(.103,.010),(.0965,.034),(.093,.034)],0,0,0,'#8a5a38','te',56); caja(.034,.034,.008,0,.021,.101,DO,'me',.004,(-10,0,0)); caja(.020,.020,.010,0,.021,.1015,'#8a5a38','te',.002,(-10,0,0))
    luna(0,.098,.072,.030,DO,'te',.20,(-24,0,0)); estrella(.052,.120,.040,.017,DO,'te',.22,rot=(-20,52,0)); estrella(-.054,.080,.058,.019,DO,'te',.22,rot=(-22,-42,0)); estrella(-.030,.155,.030,.012,DO,'te',.22,rot=(-18,-35,0))
@item('g_estrella')
def _():
    c='#b99be0'; tubo([(.107*math.cos(a),.110*math.sin(a),0) for a in np.linspace(rad(-4),rad(184),44)],.0072,c,'te',10,ang=180)
    for s in(1,-1): P=suave([(s*.040,.101,0),(s*.050,.135,.004),(s*.072,.172,.012)],8); n=len(P); tubo([(p[0]+.006*math.cos(i*1.5),p[1],p[2]+.006*math.sin(i*1.5)) for i,p in enumerate(P)],.0026,DO,'me',6,ang=180); estrella(s*.080,.205,.014,.043,'#ffd766','te',.30,rot=(0,0,-s*14)); esfera(1,s*.0645,.2045,.0275,'#e87a9a','te',(.006,.0045,.002),10) if 0 else None
    estrella(0,.118,.006,.022,'#f6b7cf','te',.32)
@item('g_cresta')
def _():
    random.seed(8)
    for i in range(15):
        t=i/14; a=rad(32+150*t); b=np.array((0,.094*math.sin(a),.104*math.cos(a))); d=np.array((0,math.sin(a),math.cos(a)*.80-.10)); d/=np.linalg.norm(d); L=.112*(.62+.38*math.sin(math.pi*min(1,t*.9+.12)))
        for s in(-1,0,1):
            x=s*.0125; e=np.array((s*.10+.05*(rnd()-.5),0,.16*(rnd()-.5))); l=L*(.86+.26*rnd()); p=[b+np.array((x,-.012,0))+(d+e*k)*l*k for k in(0,.35,.62,.86,1.)]; tubo(p[:4],[.0165,.0165,.0125,.0080],'#d13c86','te',9,ang=180); tubo(p[2:],[.0127,.0082,.0012],'#ffa04a','te',9,ang=180)
# ---- sobre el lomo y el pecho. d_: apoyo en y=0 (para arriba = para afuera del cuerpo), frente +z
@item('g_d_mochila')
def _():
    c='#eef0f2'; caja(.150,.070,.170,0,.037,0,c,'ce',.022,seg=5); caja(.112,.020,.120,0,.078,-.005,'#c9d2da','ce',.008)
    for s in(1,-1): tubo(suave([(s*.094,.042,.085),(s*.094,.042,-.075)],8),.026,'#e2743c','ce',18); esfera(.026,s*.094,.042,.085,'#e2743c','ce',(1,1,.6),n=18); esfera(.026,s*.094,.042,-.075,'#e2743c','ce',(1,1,.6),n=18); rev([(.010,0),(.020,.022),(.018,.022),(.008,.002)],s*.094,.042,-.086,'#8b98a5','me',18,(-90,0,0)); [rosca(.0262,.003,s*.094,.042,z,'#f4eee3','ce',n=26,m=6,rot=(90,0,0)) for z in(.045,-.035)]
    esfera(.0095,-.030,.090,.030,'#7af0b0','em',n=12); esfera(.0095,0,.090,.030,'#ffd05a','em',n=12); esfera(.0095,.030,.090,.030,'#ff8a6a','em',n=12); huella(0,.089,-.025,.060,'#2f5fa8','ce',e='y',pr=.0022); tubo([(.052,.075,-.065),(.052,.125,-.075)],.0026,'#c3ccd6','me',8); esfera(.0065,.052,.129,-.076,CO,'ce',n=10)
@item('g_d_panel')
def _():
    caja(.098,.070,.020,0,0,.006,'#dfe4e8','ce',.008,seg=4); caja(.044,.030,.004,-.020,.012,.0165,'#74f0e2','em',.0015); [esfera(.0062,.018+.017*(i%2),.018-.017*(i//2),.0165,('#ffd05a','#ff8a6a','#7af0b0','#7ab8ff')[i],'em',n=10) for i in range(4)]; [caja(.0075,.014,.006,-.034+.014*i,-.021,.0165,(CO,MO,VE)[i%3],'ce',.002) for i in range(4)]; cil(.0085,.007,.030,-.021,.015,'#e08a3c','ce',(90,0,0),n=18)
@item('g_d_espada')
def _():     # de madera, en su funda, atada con cordon
    P=suave([(0,.016,-.200),(0,.022,-.060),(0,.018,.070)],8); lamina(P,.0135,.0085,'#3a2f3f','ce',(1,0,0)) if 0 else tubo(P,.0125,'#3a2f3f','ce',14,ang=180); esfera(.0128,0,.016,-.200,DO,'me',n=12); cil(.026,.007,0,.018,.068,DO,'me',(90,0,0)); tubo([(0,.018,.076),(0,.012,.165)],.0115,'#c9473c','te',14)
    for i in range(6): t=(i+.5)/6; caja(.0105,.0105,.0245,0,.018-.006*t,.082+.080*t,'#f1e2c0','te',.002,(0,0,45),1,1)
    esfera(.0125,0,.012,.166,DO,'me',(1,1,.7),n=12); [rosca(.0132,.0028,0,.021,z,'#c9473c','te',n=18,m=6,rot=(90,0,0)) for z in(-.020,-.012,-.004)]
@item('g_d_lazo')
def _():
    c='#c9a6ea'
    for s in(1,-1):
        superf(lambda u,v:(lambda a,q:(s*(.006+.098*q),.028+.034*math.sin(a)*(.25+.75*q)*(1.1-.25*q)+.012*q,(.006+.040*math.cos(a)*(.25+.75*q))-.006))(2*math.pi*u,math.sin(math.pi*.5*v)),28,12,c,'te',cerr=True); lamina(suave([(s*.010,.016,-.010),(s*.045,.006,-.070),(s*.070,.0,-.135)],6),lambda t:.016+.012*t,.0030,'#b78fe0','te',(0,1,.2))
    estrella(0,.040,.0,.036,'#ffd766','te',.34,rot=(-90,0,0))
@item('g_d_barba')
def _():     # cuelga del menton: y=0 arriba
    c='#f1efe8'; superf(lambda u,v:(lambda a:(((.052*(1-v)**.75+.004)*(1+.10*math.sin(a*7+v*9)))*math.cos(a)*(1.-.0*v),-.150*v+.010*math.sin(a*3),.012+(.024*(1-v)**.7+.003)*(1+.12*math.sin(a*7+v*9))*math.sin(a)+.026*math.sin(v*3.4)))(2*math.pi*u),70,20,c,'te',cerr=True); desde(0,-.06,.012)
    for s in(1,-1): tubo(suave([(s*.004,.010,.030),(s*.030,.016,.030),(s*.058,.002,.018),(s*.074,.014,.006)],6),[.0095*max(.15,math.sin(math.pi*min(1,.25+.75*(1-i/18)))) for i in range(19)],c,'te',10,ang=180)
@item('g_d_escudo')
def _():     # escudo redondo con huella: mira a +z
    rev([(0,.020),(.050,.018),(.085,.008),(.092,0),(.086,-.004),(0,.008)],0,0,0,'#c9473c','ce',44,(90,0,0),ang=60); rosca(.090,.0068,0,0,.002,DO,'me',n=52,m=10,rot=(90,0,0)); huella(0,0,.021,.100,B,'ce',pr=.005); [esfera(.0052,.090*math.cos(a),.090*math.sin(a),.008,DO,'me',n=8) for a in np.linspace(0,2*math.pi,9)[:8]]
# ---- utileria de las acciones
@item('x_cofre')
def _():
    c='#8f5a34'; caja(.46,.20,.30,0,.115,0,c,'ma',.010); caja(.42,.03,.26,0,.203,0,'#4b2f1f','ma',.002)
    for x in(-.205,.205,0): caja(.034,.215,.312,x,.114,0,DO,'me',.005)
    for y in(.022,.205): caja(.472,.020,.312,0,y,0,DO,'me',.005) if y<.1 else [caja(.472,.022,.012,0,y,s*.150,DO,'me',.004) for s in(1,-1)]
    random.seed(4); [hueso(-.16+.32*rnd(),.212+.018*rnd(),-.08+.16*rnd(),.085,'#ffdf8a','me',rot=rnd()*180) for _ in range(22)]; [esfera(.016,-.17+.34*rnd(),.222,-.09+.18*rnd(),(CO,'#58b3a5','#e87a9a','#7ab8ff')[i%4],'es' if 0 else 'ce',n=12) for i in range(9)]
@item('x_tapa')
def _():     # la tapa gira en el borde de atras: el eje es el origen
    c='#8f5a34'; A=lambda a,r:(.0+.150+r*math.cos(a),r*math.sin(a)*.80); n=18
    for r,col_,w,g in((.150,c,.46,'ma'),(.157,DO,.034,'me')):
        for x in((0,) if g=='ma' else(-.205,0,.205)):
            superf(lambda u,v:(x+(v-.5)*w,A(math.pi*(1-u),r)[1],A(math.pi*(1-u),r)[0]),n,1,col_,g); desde(x,.02,.150)
    for s in(1,-1): obj([(s*.23,A(math.pi*i/n,.150)[1],A(math.pi*i/n,.150)[0]) for i in range(n+1)]+[(s*.23,0,.150)],[(i,i+1,n+1) for i in range(n)],c,'ma'); mira(s,0,0)
    superf(lambda u,v:((v-.5)*.44,A(math.pi*(1-u),.140)[1],A(math.pi*(1-u),.140)[0]),n,1,'#5a3a26','ma'); desde(0,.02,.150); dentro(); caja(.056,.066,.022,0,-.004,.304,DO,'me',.006); cil(.010,.006,0,-.004,.313,NE,'ce',(90,0,0),n=16)
@item('x_tabla')
def _():     # media tabla: el borde roto mira a +x
    c='#d9ab70'; random.seed(6); n=14; Z=[-.11+.22*i/n for i in range(n+1)]; D=[.012+.040*rnd()*(1 if i%2 else .35) for i in range(n+1)]; V=[];F=[]
    for y in(0,.026): V+=[(-.22,y,z) for z in Z]+[(D[i]*(1 if y else .75),y,z) for i,z in enumerate(Z)]
    k=n+1
    for i in range(n): F+=[(i,k+i,k+i+1,i+1),(2*k+i,2*k+i+1,3*k+i+1,3*k+i),(k+i,3*k+i,3*k+i+1,k+i+1),(i,i+1,2*k+i+1,2*k+i)]
    F+=[(0,2*k,3*k,k),(n,k+n,3*k+n,2*k+n)]; obj(V,F,c,'ma',ang=30)
@item('x_bloque')
def _(): caja(.10,.15,.24,0,.075,0,'#b8b2a8','ce',.008); [caja(.070,.052,.012,0,y,s*.119,'#9d978d','ce',.004) for y in(.042,.108) for s in(1,-1)]
@item('x_muneco')
def _():
    rev([(0,0),(.150,0),(.155,.010),(.150,.026),(.05,.040),(0,.042)],0,0,0,'#7a5236','ma',36); tubo([(0,.03,0),(0,.66,0)],.020,'#9a6b44','ma',14); [tubo([(.11*math.cos(a),.03,.11*math.sin(a)),(.0,.16,0)],.010,'#7a5236','ma',8) for a in(.6,2.7,4.8)]
@item('x_brazo')
def _():     # lo que gira: el eje es el origen. Escudo a la derecha, bolsa de plumas a la izquierda
    te_='#d8b98a'; tubo([(-.30,.0,0),(.26,.0,0)],.016,'#9a6b44','ma',12); rev([(0,-.13),(.075,-.12),(.092,-.05),(.085,.04),(.060,.085),(0,.09)],0,0,0,te_,'te',30,ang=180); esfera(.070,0,.155,0,te_,'te',(1,.95,.95),n=26); rosca(.050,.010,0,.090,0,CO,'te',n=30,m=8)
    [esfera(.011,s*.027,.165,.062,NE,'ce',n=12) for s in(1,-1)]; tubo(suave([(-.026,.132,.062),(0,.122,.068),(.026,.132,.062)],5),.0035,NE,'te',6); [tubo([(s*.062-.012,.190,.0),(s*.062+.012,.215,.0)],.004,'#8a5a38','te',6) for s in(1,-1)]
    H=Hojas('te'); r=np.random.default_rng(3); [H.pon((.010*r.normal(),.226,.012*r.normal()),(r.normal(),.3,r.normal()),(r.normal()*.6,1,r.normal()*.6),.052,.007,('#e6c06a','#d8ab4e')[i%2]) for i in range(40)]; [H.pon((-.30+.012*r.normal(),-.150+.02*r.normal(),.012*r.normal()),(r.normal(),.2,r.normal()),(0,-1,0),.05,.012,'#fbf7ee') for i in range(14)]; H.cerrar()
    rev([(0,.018),(.060,.016),(.090,.006),(.095,0),(.088,-.006),(0,.004)],.285,0,.020,'#c9473c','ce',36,(90,0,0),ang=60); rosca(.092,.006,.285,0,.020,DO,'me',n=44,m=8,rot=(90,0,0)); esfera(1,.285,0,.040,B,'ce',(.034,.034,.005),20); esfera(1,.285,0,.043,CO,'ce',(.015,.015,.005),16)
    tubo([(-.29,0,0),(-.30,-.055,0)],.004,B,'te',6); esfera(.052,-.30,-.105,0,'#c98f58','te',(1,1.12,1),n=22); rosca(.018,.007,-.30,-.052,0,CO,'te',n=18,m=8)
@item('x_lanza')
def _():     # lanza de feria con punta de esponja: apunta a +z, se agarra en el origen
    n=9; P=lambda t:-.20+.72*t
    for i in range(n): tubo([(0,0,P(i/n)),(0,0,P((i+1)/n))],[.0125-.0035*i/n,.0125-.0035*(i+1)/n],(CO,B)[i%2],'ma',14)
    rev([(.0,.0),(.040,.004),(.044,.012),(.022,.040),(.013,.046)],0,0,.02,DO,'me',26,(90,0,0)); esfera(.030,0,0,.545,'#f2c04a','te',(1,1,1.05),n=20); lamina(suave([(0,-.004,.44),(0,-.050,.41),(0,-.075,.43),(0,-.125,.39)],6),lambda t:.022*(1-t*.75),.002,VE,'te',(1,0,0))
@item('x_guitarra')
def _():     # cuerpo con forma de hueso. Acostada en el plano xy, mango a +x, cuerdas a +z
    c='#d13c86'; tubo([(-.115,0,0),(.055,0,0)],.040,c,'ce',24); [esfera(.050,x,y,0,c,'ce',(1,1,.62),n=26) for x in(-.128,.060) for y in(-.036,.036)]
    esfera(1,-.030,0,.020,B,'ce',(.085,.030,.020),26); caja(.235,.030,.018,.190,0,.026,'#8a5a38','ma',.005); caja(.225,.026,.004,.190,0,.036,'#3a2a22','ma',.001); [caja(.0022,.026,.002,.095+.021*i,0,.0387,DO,'me',.0005,seg=1) for i in range(10)]; huella(.150,0,.0388,.013,B,'ce',pr=.0008); caja(.066,.052,.014,.335,.003,.024,c,'ce',.008,(0,0,8)); [cil(.0052,.010,.318+.017*(i%3),(.034 if i<3 else -.028),.024,DO,'me',(90,0,0),n=10) for i in range(6)]
    [tubo([(-.105,-.0100+.0040*i,.0415),(.325,-.0085+.0034*i,.0400)],.0007,'#f3ead6','me',5) for i in range(6)]; [caja(.014,.034,.010,x,0,.037,NE,'ce',.003) for x in(-.035,-.005)]; caja(.010,.040,.012,-.105,0,.036,DO,'me',.003); [cil(.0068,.010,-.066+.020*i,-.040,.030,DO,'me',(90,0,0),n=14) for i in range(3)]
@item('x_ampli')
def _(): c='#3a3540'; caja(.34,.32,.20,0,.175,0,c,'te',.016); caja(.30,.21,.012,0,.140,.098,'#5b5160','te',.008); [rosca(.045,.006,x,.140,.105,DO,'me',n=30,m=8,rot=(90,0,0)) for x in(-.072,.072)]; [rev([(0,-.012),(.018,-.010),(.040,.002),(.042,.004)],x,.140,.104,NE,'ce',26,(90,0,0)) for x in(-.072,.072)]; caja(.30,.046,.012,0,.290,.098,DO,'me',.005); [cil(.0095,.012,-.11+.044*i,.290,.103,NE,'ce',(90,0,0),n=16) for i in range(5)]; esfera(.006,.125,.290,.106,'#ff8a6a','em',n=10); tubo(suave([(-.07,.33,0),(-.06,.365,0),(.06,.365,0),(.07,.33,0)],6),.009,NE,'te',10); [caja(.05,.03,.05,s*.13,.012,z,NE,'ce',.008) for s in(1,-1) for z in(.06,-.06)]
@item('x_skate')
def _():
    P=suave([(0,.118,-.260),(0,.086,-.205),(0,.074,-.150),(0,.074,.150),(0,.086,.205),(0,.118,.260)],7); n=len(P)
    lamina(P,lambda t:.070*(max(0,1-abs(2*t-1)**7))**.5+.004,.0075,'#e8a13a','ma',(0,1,0)); lamina([(p[0],p[1]+.0075,p[2]) for p in P],lambda t:.066*(max(0,1-abs(2*t-1)**7))**.5+.002,.0022,'#3a3540','te',(0,1,0))
    for z in(.135,-.135):
        caja(.040,.020,.050,0,.056,z,'#c3ccd6','me',.005); tubo([(-.066,.034,z),(.066,.034,z)],.0065,'#c3ccd6','me',10)
        for s in(1,-1): rev([(0,-.013),(.020,-.013),(.0265,-.008),(.0265,.008),(.020,.013),(0,.013)],s*.060,.027,z,'#58b3a5','ce',24,(0,0,90)); cil(.009,.004,s*.0725,.027,z,B,'ce',(0,0,-s*90),n=12)
@item('x_aro')
def _():     # aro en un pie, el centro a .44 de alto. Se pasa por +z
    rosca(.31,.017,0,.46,0,CO,'ce',n=72,m=12,rot=(90,0,0)); [rosca(.31,.0185,0,.46,0,B,'ce',n=int(72),m=12,rot=(90+0*i,0,0),arco=.055) if 0 else None for i in range(1)]
    for i in range(10): a=2*math.pi*i/10; L=[(.31*math.cos(a+t),.46+.31*math.sin(a+t),0) for t in np.linspace(-.13,.13,7)]; tubo(L,.0192,B,'ce',12,ang=180)
    tubo([(0,.020,0),(0,.15,0)],.016,'#9a6b44','ma',12); caja(.42,.028,.10,0,.014,0,'#8a5a38','ma',.008); caja(.09,.026,.32,0,.014,0,'#8a5a38','ma',.008); [estrella(.31*math.cos(a),.46+.31*math.sin(a),.026,.030,'#ffd766','ce',.24) for a in(math.pi/2,math.pi/2+1.0,math.pi/2-1.0)]
@item('x_varita')
def _(): tubo([(0,0,0),(0,.150,0)],[.0052,.0068],'#6b4630','ma',12); rosca(.0075,.0025,0,.142,0,DO,'me',n=18,m=6); estrella(0,.176,0,.036,'#ffdc7a','ce',.30); esfera(.0068,0,0,0,DO,'me',n=10)
@item('x_bambu')
def _():     # la parte de arriba (se corta): origen en el corte
    c='#7fae4a'; H=Hojas('ho'); r=np.random.default_rng(5)
    for i in range(4): y=.13*i; tubo([(0,y,0),(0,y+.008,0),(0,y+.120,0),(0,y+.130,0)],[.0245-.001*i,.0215-.001*i,.0210-.001*i,.0240-.001*i],c,'ho',16); 
    for i in range(46): y=.16+.36*r.random(); a=r.random()*6.28; d=np.array((math.cos(a),.15,math.sin(a))); H.pon(np.array((0,y,0))+d*(.055+.05*r.random()),(d[1],1,-.2*d[0]),d+np.array((0,-.5,0)),.105,.022,('#6fa03c','#8fbf52','#5b8f35')[i%3])
    H.cerrar(); disc=[(.0245*math.cos(t),-.0002+.012*math.cos(t),.0245*math.sin(t)) for t in np.linspace(0,2*math.pi,17)[:16]]; obj([(0,0,0)]+disc,[(0,i+1,(i+1)%16+1) for i in range(16)],'#e3edb4','ho')
@item('x_bambub')
def _(): c='#7fae4a'; rev([(0,0),(.075,0),(.080,.012),(.060,.034),(0,.040)],0,0,0,'#6b4a34','ho',28); [tubo([(0,.03+.11*i,0),(0,.038+.11*i,0),(0,.13+.11*i,0),(0,.14+.11*i,0)],[.0255,.0225,.0222,.0252],c,'ho',16) for i in range(2)]; esfera(1,0,.250,0,'#e3edb4','ho',(.0245,.004,.0245),16)
@item('x_almohada')
def _(): cojin(.27,.19,.085,0,0,0,'#f7f2e8','te',(0,0,0)); huella(0,0,.0455,.085,'#8fb7d8','te',pr=.004); huella(0,0,-.0455,.085,'#8fb7d8','te',pr=.004)
@item('x_micro')
def _():     # pie de microfono: la cabeza queda a 1 de alto en el origen; se estira por codigo
    rev([(0,0),(.060,0),(.063,.006),(.058,.014),(.010,.018),(0,.018)],0,0,0,NE,'me',30)
@item('x_microc')
def _(): tubo([(0,-.010,-.030),(0,.0,.030)],[.0085,.0125],NE,'ce',14); esfera(.0185,0,.003,.045,'#c3ccd6','me',(1,1,1.08),n=20); rosca(.0168,.0030,0,.002,.034,DO,'me',n=24,m=8,rot=(83,0,0)); caja(.014,.018,.020,0,-.012,-.004,NE,'me',.003)
