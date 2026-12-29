from kit import *
X0,X1,Z0,Z1=-3.6,3.6,-3.2,4.0; CAL,TEJ='#f3ead9','#c06a44'
CFG.update(sol=(-.62,.80,.52),solE=5.2,solC=(1,.90,.74),cieloE=1.15,cieloC=(.52,.72,1.),expo=-.35,exterior=1)
plano((X0-.02,0,Z1),(X1,0,Z1),(X1,0,Z0),(X0-.02,0,Z0),'#c08262','piso')
def tejas(p0,U,g,n,prof=.34,c=('#c2693f','#b55d37','#cd7a4e')):   # remate de tejas
    U=np.array(U,float); L=np.linalg.norm(U); u=U/L; N=np.cross(u,(0,1,0)); p0=np.array(p0,float); w=L/n
    for i in range(n):
        q=p0+u*w*(i+.5); V=[];F=[]
        for k in range(6):
            t=k/5; r=w*.62*(1-.10*t)
            for j in range(9): a=math.pi*j/8; V.append(tuple(q+u*math.cos(a)*r+np.array((0,1,0))*(math.sin(a)*r*.75-.10*t+.05)+N*(prof*(t-.45))))
        for k in range(5):
            for j in range(8): F.append((k*9+j,k*9+j+1,(k+1)*9+j+1,(k+1)*9+j))
        caras(V,F,random.choice(c),g,.6,True,180)
# ---- fondo: medianera de ladrillo con santa rita
A='atras'; hb=2.15; ladrillos((X0,0,Z0),(X1-X0,0,0),hb,A); caja(X1-X0+.3,.09,.30,0,hb+.045,Z0-.05,CAL,A,.015); tejas((X0,hb+.08,Z0-.05),(X1-X0,0,0),A,34); plano((X0-.2,0,Z0-.22),(X1+.2,0,Z0-.22),(X1+.2,hb,Z0-.22),(X0-.2,hb,Z0-.22),CAL,A,.2)
caja(X1-X0,.16,.05,0,.08,Z0+.03,CAL,A,.012)
H_=Hojas('h_atras'); FUC=('#d6286f','#c21f63','#e8488a','#d9357c')
tronco(-2.75,Z0+.14,1.35,.035,'#7a5a42',A,((.55,.45,.03,.7,.75),(-.45,.55,.02,.7,.8),(.95,.62,.03,.6,.95)),(.10,.02))
r_=np.random.default_rng(5)
for (x,y,rx,ry,n) in((-2.70,1.85,.75,.48,520),(-1.85,2.05,.70,.36,420),(-3.2,1.55,.42,.55,260),(-1.15,2.16,.45,.24,200),(-2.45,1.35,.36,.34,150)):
    bulto(x,y,Z0+.10,rx*.78,ry*.78,.13,'#2c4a22','h_atras',.18,int(x*10)+50)
    for i in range(n):
        a=r_.random()*6.28; q=math.sqrt(r_.random()); d=np.array((math.cos(a)*q,math.sin(a)*q)); z=Z0+.10+.24*math.sqrt(max(0,1-q*q))*(.7+.5*r_.random()); p=(x+rx*d[0],y+ry*d[1],z); no=np.array((d[0]*.7,.35+d[1]*.6,1.))+r_.normal(size=3)*.45
        if r_.random()<.62: H_.pon(p,no,r_.normal(size=3)-np.array((0,.6,0)),.075+.03*r_.random(),.070,FUC[int(r_.integers(4))],.22)
        else: H_.pon(p,no,r_.normal(size=3)-np.array((0,.9,0)),.095,.058,VERDE[int(r_.integers(4))])
# cucha de madera con nombre
kx,kz=-1.55,-2.45; MA='#cf5a4b'; W_,D_,HH=.74,.72,.52
def cucha(x,z,g):
    y0=.07; caja(W_+.06,.05,D_+.06,x,y0-.02,z,OSC,g,.008); 
    for s in(1,-1): 
        for k in range(5): caja(.024,.098,D_,x+s*(W_/2-.012),y0+.055+k*.101,z,MAD if k%2 else '#b27d52',g,.004)
    f0=z+D_/2-.012; caras([(x-W_/2,y0,z-D_/2+.01),(x+W_/2,y0,z-D_/2+.01),(x+W_/2,y0+HH,z-D_/2+.01),(x,y0+HH+.34,z-D_/2+.01),(x-W_/2,y0+HH,z-D_/2+.01)],[(0,1,2,3,4)],MAD,g)
    n=16; rx,ry=.185,.25; ar=[(x+rx*math.cos(a),y0+.04+max(0,.17+ry*math.sin(a)*1.0),f0) for a in np.linspace(math.pi,0,n)]; arc=[(x-rx,y0+.02,f0)]+ar+[(x+rx,y0+.02,f0)]
    ex=[(x-W_/2,y0,f0)]+[(x-W_/2,y0+HH*k/6,f0) for k in range(1,7)]+[(x-W_/2*(1-k/5),y0+HH+.34*k/5,f0) for k in range(1,6)]+[(x+W_/2*k/5,y0+HH+.34*(1-k/5),f0) for k in range(1,6)]+[(x+W_/2,y0+HH*(1-k/6),f0) for k in range(1,7)]
    m=len(ex); q=[arc[round(i*(len(arc)-1)/(m-1))] for i in range(m)]; V=ex+q+[(a,b_,c_-.03) for a,b_,c_ in q]; F=[(i,m+i,m+i+1,i+1) for i in range(m-1)]+[(m+i,2*m+i,2*m+i+1,m+i+1) for i in range(m-1)]; caras(V,F,'#c58d5e',g)
    plano((x-W_/2+.03,y0+.01,z-D_/2+.03),(x+W_/2-.03,y0+.01,z-D_/2+.03),(x+W_/2-.03,y0+.01,z+D_/2-.03),(x-W_/2+.03,y0+.01,z+D_/2-.03),'#5a3b28',g); mullido(.56,.07,.52,x,y0+.045,z,'#e6d3b4',g)
    for s in(1,-1):   # techo de tablitas
        an=math.atan2(.34,W_/2); L=math.hypot(.34,W_/2)+.10
        for k in range(5): t=(k+.5)/5; caja(L/5+.012,.026,D_+.18,x+s*(math.cos(an)*L*t),y0+HH+.34+.018-math.sin(an)*L*t+.006*(k%2),z+.01,MA if k%2 else '#d8695a',g,.005,(0,0,-s*math.degrees(an)))
    caja(.09,.03,D_+.19,x,y0+HH+.37,z+.01,'#b64a3d',g,.008); caja(.36,.11,.018,x,y0+HH+.055,f0+.012,'#f7efe0',g,.006); disco(x,y0+HH+.038,f0+.0225,.020,.017,'#cf5a4b',g)
    for a,b_,q_ in((-.024,.062,.35),(-.008,.075,.12),(.008,.075,-.12),(.024,.062,-.35)): disco(x+a,y0+HH+b_,f0+.0225,.0066,.010,'#cf5a4b',g,giro=q_)
cucha(kx,kz,A)
# macetas con flores
def florero(x,z,g,gh,R=.16,h0=.28,pot='#c4693f',cf=('#e8483a','#f0614f'),n=26,al=.22,fl=11,pet=5,rf=.030,aro=True):
    maceta(x,z,g,h0,R,pot,0.,aro); H=Hojas(gh); r=np.random.default_rng(int(abs(x*100+z*37))+3); bulto(x,h0+al*.35,z,R*.85,al*.50,R*.85,'#2c4a22',gh,.12,4,12)
    for i in range(n*4): a=r.random()*6.28; e=r.random()*1.35; d=np.array((math.sin(e)*math.cos(a),math.cos(e),math.sin(e)*math.sin(a))); p=np.array((x,h0+al*.15,z))+d*np.array((R*1.25,al*.95,R*1.25))*(.78+.28*r.random()); H.pon(p,d+r.normal(size=3)*.4,r.normal(size=3),.062,.056,VERDE[i%4],.12)
    for i in range(fl):
        a=i*2.4; e=.2+1.0*math.sqrt(i/fl); d=np.array((math.sin(e)*math.cos(a),math.cos(e),math.sin(e)*math.sin(a))); p=np.array((x,h0+al*.15,z))+d*np.array((R*1.35,al*1.12,R*1.35)); 
        for k in range(3): H.flor(p+r.normal(size=3)*.022,d+r.normal(size=3)*.4,rf*(.8+.4*r.random()),cf[(i+k)%len(cf)],'#f2c53c',pet)
    H.cerrar()
florero(-.62,-2.86,A,'h_atras'); florero(-.16,-2.92,A,'h_atras',.13,.22,'#d98a5c',('#f7efe0','#fff8ec'),fl=9); florero(.26,-2.84,A,'h_atras',.18,.30,'#3f7d72',('#e98bb0','#d9628f'),fl=12)
# limonero en macetón
lx,lz=1.20,-2.62; rev([(0,0),(.22,0),(.235,.02),(.29,.36),(.31,.36),(.315,.44),(.275,.44),(.265,.39),(0,.39)],lx,0,lz,'#c4693f',A,38); rev([(0,.40),(.27,.41)],lx,0,lz,'#4b3427',A,24); tronco(lx,lz,.95,.030,'#8a6a4c',A,((.22,.28,.10,.6,.85),(-.22,.30,-.05,.6,.88),(.02,.3,.2,.6,.9)),(.03,.02),.40)
L_=Hojas('h_atras'); copa(L_,lx+.03,1.68,lz+.03,.52,.46,.48,620,('#3f8336','#55984a','#2f6e2c','#6aac52'),.095,.050,3)
for i in range(15): a=i*2.4; e=.7+1.4*((i*.618)%1); d=np.array((math.sin(e)*math.cos(a),math.cos(e),math.sin(e)*math.sin(a))); p=np.array((lx+.03,1.68,lz+.03))+d*np.array((.53,.47,.49)); esfera(.034,*p,'#f4d22f',A,(1,1.25,1),14)
L_.cerrar()
# ---- derecha: pared blanca, parrilla
D='der'; hd=2.0; plano((X1,0,Z0),(X1,0,Z1),(X1,hd,Z1),(X1,hd,Z0),CAL,D); caja(.28,.08,Z1-Z0,X1+.06,hd+.04,(Z0+Z1)/2,CAL,D,.012); tejas((X1+.06,hd+.07,Z0),(0,0,Z1-Z0),D,34); caja(.04,.30,Z1-Z0,X1-.02,.15,(Z0+Z1)/2,'#b5613f',D,.006)
gx,gz=3.02,-1.30; 
def lad(x,y,z,w,h,d,g): # bloque revestido de ladrillo por el frente (mira a -x) y costados
    caja(w-.03,h,d-.03,x,y+h/2,z,'#cbbba6',g,.002,seg=1); ladrillos((x-w/2+.012,y,z-d/2),(0,0,d),h,g); ladrillos((x-w/2,y,z+d/2-.012),(w,0,0),h,g); 
lad(gx+.10,0,gz-.66,.92,.86,.22,D); lad(gx+.10,0,gz+.66,.92,.86,.22,D); lad(gx+.10,0,gz,.92,.86,.12,D); caja(.98,.07,1.62,gx+.08,.895,gz,'#d8cdb8',D,.012); caja(.03,.80,1.40,gx+.52,.42,gz,'#6a4a38',D,.004)
for k in range(9): a=k*1.1; tubo([(gx-.20+.02*(k%3),.05+.075*(k//3),gz-.52+.05*(k%3)),(gx+.36,.05+.075*(k//3),gz-.50+.055*(k%3)+.02*math.sin(a))],.036,('#8a6242','#76512f','#9c7450')[k%3],D,9)   # leña
lad(gx+.20,.93,gz-.66,.74,.70,.16,D); lad(gx+.20,.93,gz+.66,.74,.70,.16,D); caja(.03,.72,1.30,gx+.53,1.28,gz,'#5a4236',D,.004); caja(.82,.09,1.56,gx+.18,1.67,gz,'#d8cdb8',D,.012)
caras([(gx-.18,1.715,gz-.72),(gx+.56,1.715,gz-.72),(gx+.56,1.715,gz+.72),(gx-.18,1.715,gz+.72),(gx+.14,2.30,gz-.24),(gx+.52,2.30,gz-.24),(gx+.52,2.30,gz+.24),(gx+.14,2.30,gz+.24)],[(0,4,7,3),(3,7,6,2),(1,5,4,0),(1,2,6,5),(4,5,6,7)],CAL,D); caja(.40,.62,.50,gx+.33,2.58,gz,CAL,D,.008); caja(.50,.05,.60,gx+.33,2.92,gz,'#b5613f',D,.01)
for i in range(22): tubo([(gx-.14,1.10,gz-.54+i*.0515),(gx+.46,1.13,gz-.54+i*.0515)],.0055,'#4a4d50',D,6)
for z in(-.56,.56): tubo([(gx-.15,1.095,gz+z),(gx+.48,1.13,gz+z)],.010,'#3a3d40',D,8)
for z in(-.56,.56): tubo([(gx-.02,1.10,gz+z),(gx-.02,1.62,gz+z)],.006,'#3a3d40',D,6)
for i in range(26): a=i*2.4; q=math.sqrt(i/26); esfera(.036+.012*rnd(),gx+.18+.22*q*math.cos(a),.955,gz+.36*q*math.sin(a),('#2a2523','#3a322e','#8a3a22')[i%3],D,(1.2,.8,1),9)
# manguera, regadera y mesita con sillon
def rollo(x,y,z,g):
    P=[]; 
    for i in range(150): a=i/150*2*math.pi*5; R_=.15+.010*math.sin(i*.7); P.append((X1-.055-.022*(i/150*5%2),y+R_*math.cos(a),z+R_*math.sin(a)))
    tubo(P+[(X1-.07,y-.3,z+.05),(X1-.10,.04,z+.10),(X1-.45,.02,z+.22),(X1-.62,.02,z+.10)],.011,'#4f9a5c',g,8,ang=180); caja(.05,.06,.12,X1-.03,y+.10,z,'#7a8084',g,.008)
rollo(0,1.05,.55,D)
wx,wz=2.72,.62; rev([(0,0),(.11,0),(.115,.01),(.105,.20),(.09,.215),(0,.215)],wx,0,wz,'#5c9d90',D,30); tubo(suave([(wx-.10,.06,wz),(wx-.20,.15,wz),(wx-.29,.27,wz)],5),[.017,.015,.013,.012,.011,.011,.011,.011,.012,.014,.016],'#5c9d90',D,10); rev([(.012,0),(.045,.03),(0,.034)],wx-.29,.27,wz,'#5c9d90',D,18,(0,0,48)); tubo(suave([(wx+.10,.05,wz),(wx+.18,.13,wz),(wx+.10,.27,wz),(wx-.02,.26,wz),(wx-.07,.21,wz)],5),.008,'#4a877b',D,8)
def sillon(x,z,giro,g,c='#e6b44c'):   # silla de jardin de tablas
    m=Matrix.Rotation(rad(giro),3,'Y'); q=lambda a,b_,d:(x+(m@Vector((a,0,d))).x,b_,z+(m@Vector((a,0,d))).z); tb=lambda w,h,d,a,b_,e,rx=0: caja(w,h,d,*q(a,b_,e),c,g,.006,(rx,giro,0))
    for i in range(6): tb(.56,.022,.080,0,.36-.028*i,.24-.092*i,18)
    for i in range(6): tb(.088,.80,.022,-.235+i*.094,.60-.012*abs(i-2.5),-.40,-22)
    for s in(1,-1): tb(.10,.024,.72,s*.34,.55,-.02); tb(.030,.55,.09,s*.33,.275,.27); tb(.030,.46,.09,s*.33,.24,-.30,14)
    tb(.62,.09,.026,0,.33,.285)
sillon(2.45,2.35,-118,D); rev([(0,0),(.16,0),(.16,.012),(.02,.03),(.018,.42),(.20,.44),(.205,.455),(0,.46)],2.50,0,1.52,'#f3ead9',D,34); rev([(0,0),(.032,0),(.038,.11),(.034,.11),(.030,.012),(0,.012)],2.46,.46,1.52,'#cf8a4b',D,20)
# ---- izquierda: casa con puerta, ventana, farol y soga con ropa
I='izq'; hi=2.75; dz0,dz1=-.15,.80; wz0,wz1,wy0,wy1=1.55,2.75,.95,2.05
for a,b_,y0,y1 in((Z0,dz0,0,hi),(dz0,dz1,2.12,hi),(dz1,wz0,0,hi),(wz0,wz1,0,wy0),(wz0,wz1,wy1,hi),(wz1,Z1,0,hi)): plano((X0,y0,b_),(X0,y0,a),(X0,y1,a),(X0,y1,b_),'#e9b98f',I)
plano((X0-3,hi+.02,Z1+.3),(X0+.02,hi+.02,Z1+.3),(X0+.02,hi+.02,Z0-.2),(X0-3,hi+.02,Z0-.2),CAL,I,.2); caja(.04,.34,Z1-Z0,X0+.02,.17,(Z0+Z1)/2,'#b5613f',I,.006); tejas((X0+.10,hi+.02,Z1),(0,0,-(Z1-Z0)),I,34,.62)
caja(.08,2.10,dz1-dz0,X0-.05,1.05,(dz0+dz1)/2,'#3f7d72',I,.004)
for y,h in((1.50,.88),(.55,.74)): caja(.03,h,.64,X0,y,(dz0+dz1)/2,'#48897d',I,.012)
for z in(dz0-.04,dz1+.04): caja(.07,2.18,.09,X0+.02,1.09,z,CAL,I,.010)
caja(.07,.10,dz1-dz0+.17,X0+.02,2.17,(dz0+dz1)/2,CAL,I,.010); esfera(.028,X0+.045,1.02,dz1-.12,'#c9a15a',I,n=16); caja(.42,.05,1.15,X0+.21,.025,(dz0+dz1)/2,'#d8cdb8',I,.012); caja(.38,.018,.62,X0+.62,.010,(dz0+dz1)/2,'#8a6a4c',I,.006)
plano((X0-.10,wy0,wz1),(X0-.10,wy0,wz0),(X0-.10,wy1,wz0),(X0-.10,wy1,wz1),'#6fa3b8',I)
for z in(wz0+.02,(wz0+wz1)/2,wz1-.02): caja(.05,wy1-wy0,.05,X0-.06,(wy0+wy1)/2,z,CAL,I,.006)
for y in(wy0+.02,(wy0+wy1)/2,wy1-.02): caja(.05,.05,wz1-wz0,X0-.06,y,(wz0+wz1)/2,CAL,I,.006)
for y0,h in((wy0-.05,.08),(wy1+.05,.08)): caja(.09,h,wz1-wz0+.18,X0+.02,y0,(wz0+wz1)/2,CAL,I,.010)
for s,z in((1,wz0-.30),(-1,wz1+.30)):
    caja(.035,wy1-wy0+.02,.50,X0+.025,(wy0+wy1)/2,z,'#3f7d72',I,.006)
    for k in range(11): caja(.020,.072,.42,X0+.045,wy0+.08+k*.094,z,'#48897d',I,.004,(0,0,-24),seg=1)
caja(.18,.16,1.24,X0+.13,wy0-.18,(wz0+wz1)/2,'#c4693f',I,.012); HI=Hojas('h_izq')
for i in range(150): z=wz0+rnd()*(wz1-wz0); a=rnd(); HI.pon((X0+.13+.12*(rnd()-.4),wy0-.10+.16*a,z),(1*rnd()-.2,1,rnd()-.5),(rnd()-.5,-.4,rnd()-.5),.065,.055,VERDE[i%4])
for i in range(30): z=wz0+.04+(i+rnd()*.6)/30*(wz1-wz0-.08); HI.flor((X0+.13+.10*(rnd()-.3),wy0+.02+.09*rnd(),z),(.7,1,rnd()-.5),.030,('#e8483a','#f0614f','#f7a08a')[i%3])
HI.cerrar(); caja(.05,.14,.09,X0+.03,1.95,1.12,'#2b2220',I,.006); tubo([(X0+.03,1.98,1.12),(X0+.16,2.02,1.12),(X0+.18,1.96,1.12)],.008,'#2b2220',I,8); rev([(.045,0),(.065,.13),(.03,.16)],X0+.18,1.79,1.12,'#ffdfae','emi',12); rev([(.07,0),(.012,.06),(0,.07)],X0+.18,1.945,1.12,'#2b2220',I,16)
planta(X0+.40,1.18,I,19,.44,.10,.30,.72,'#c4693f',.17,aro=True); planta(X0+.36,-1.10,I,16,.50,.06,.34,.84,'#e9d7b8',.18,aro=True,cs=('#5d8f5a','#4c7f4c','#73a56a'))
# ---- frente: soga con ropa, cerco verde
E_='frente'; plano((X1,0,Z1),(X0,0,Z1),(X0,1.7,Z1),(X1,1.7,Z1),CAL,E_,.7); caja(X1-X0,.08,.28,0,1.74,Z1+.06,CAL,E_,.012); tejas((X1,1.77,Z1+.06),(-(X1-X0),0,0),E_,34); caja(X1-X0,.30,.04,0,.15,Z1-.02,'#b5613f',E_,.006)
for x in(-2.2,2.0): tubo([(x,0,3.05),(x,2.02,3.05)],.024,'#8a9296',E_,12); tubo([(x-.0,1.96,2.80),(x,1.96,3.30)],.014,'#8a9296',E_,8)
tubo([(-2.2+4.2*t,1.96-.10*4*t*(1-t),3.05) for t in np.linspace(0,1,18)],.004,'#f3ead9',E_,6)
for i,(x,w,h,c,tp) in enumerate(((-1.55,.46,.60,'#cf5a4b','remera'),(-.72,.62,.74,'#f7efe0','toalla'),(.06,.44,.58,'#7f9cc0','remera'),(.70,.34,.40,'#e6b44c','remera'),(1.35,.56,.82,'#5c9d90','toalla'))):
    t=(x+2.2)/4.2; y=1.955-.10*4*t*(1-t); prenda(x,y,3.05,w,h,c,E_,tp,i*1.7); [caja(.014,.06,.016,x+s*w*.32,y+.01,3.05,MAD,E_,.003,seg=1) for s in(1,-1)]
HF=Hojas('h_frente')
for k in range(9): x=-3.2+k*.8; bulto(x,.34,Z1-.26,.44,.36,.22,'#2c4a22','h_frente',.14,k+2,14); [HF.pon((x+.46*math.cos(a)*q,.34+.40*math.sin(a)*q,Z1-.26-.26*math.sqrt(1-q*q)*(.85+.3*rnd())),(math.cos(a)*q*.7+rnd()-.5,.4+math.sin(a)*q,-1),(rnd()-.5,rnd()-.8,rnd()-.5),.085,.058,VERDE[i%4]) for i in range(130) for a,q in((rnd()*6.28,math.sqrt(rnd())),)]
HF.cerrar(); H_.cerrar()
if __name__=='__main__':
    from luz2 import *
    previa('/home/claude/g3d/casa/p_patio.jpg',[((1.0,1.25,3.0),(-.3,.8,-1.8),62),((-1.9,1.45,-1.2),(2.2,.7,.4),66),((2.1,1.3,1.4),(-2.8,.9,.2),64)],spp=16)
