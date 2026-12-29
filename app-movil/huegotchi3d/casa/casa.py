# Living de HueGotchi. Se modela y se ilumina con Cycles; al telefono va la luz ya calculada.
# Ejes como en three: x derecha, y arriba, z hacia la camara. Metros.
import bpy,bmesh,math,numpy as np,random,sys,json
from mathutils import Matrix,Vector,Euler
random.seed(4); rnd=random.random; rad=math.radians
bpy.ops.wm.read_factory_settings(use_empty=True); esc=bpy.context.scene; col=esc.collection
C2B=Matrix(((1,0,0,0),(0,0,-1,0),(0,1,0,0),(0,0,0,1)))
def lin(h): h=h.lstrip('#'); v=[int(h[i:i+2],16)/255 for i in(0,2,4)]; return [x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in v]
MAT={}
def mat(h):
    if h not in MAT:
        m=bpy.data.materials.new(h); m.use_nodes=True; n=m.node_tree; n.nodes.clear(); d=n.nodes.new('ShaderNodeBsdfDiffuse'); d.inputs[0].default_value=(*lin(h),1); o=n.nodes.new('ShaderNodeOutputMaterial'); n.links.new(d.outputs[0],o.inputs[0]); MAT[h]=m
    return MAT[h]
OBJ=[]
def obj(V,F,c,g,pos=(0,0,0),rot=(0,0,0),den=1.,liso=True,ang=38,bev=0,seg=3,esca=(1,1,1),uv=None):
    me=bpy.data.meshes.new(g); me.from_pydata([tuple(map(float,v)) for v in V],[],[tuple(map(int,f)) for f in F]); me.update()
    o=bpy.data.objects.new(g,me); col.objects.link(o); M=Matrix.Translation(pos)@Euler([rad(a) for a in rot],'YXZ').to_matrix().to_4x4()@Matrix.Diagonal((*esca,1)); o.matrix_world=C2B@M
    if bev: b=o.modifiers.new('b','BEVEL'); b.width=bev; b.segments=seg; b.limit_method='ANGLE'; b.angle_limit=rad(35); b.harden_normals=False
    dg=bpy.context.evaluated_depsgraph_get(); m2=bpy.data.meshes.new_from_object(o.evaluated_get(dg)); bpy.data.objects.remove(o); 
    if (C2B@M).determinant()<0: m2.flip_normals()
    m2.transform(C2B@M); o=bpy.data.objects.new(g,m2); col.objects.link(o); m2.materials.clear(); m2.materials.append(mat(c)); 
    for p in m2.polygons: p.use_smooth=liso
    if liso and ang<180:
        bm=bmesh.new(); bm.from_mesh(m2)
        for e in bm.edges:
            if len(e.link_faces)!=2 or e.calc_face_angle(0)>rad(ang): e.smooth=False
        bm.to_mesh(m2); bm.free()
    o['g']=g; o['c']=c; o['den']=den; OBJ.append(o); return o
CU=[(-.5,-.5,-.5),(.5,-.5,-.5),(.5,.5,-.5),(-.5,.5,-.5),(-.5,-.5,.5),(.5,-.5,.5),(.5,.5,.5),(-.5,.5,.5)]; CF=[(0,3,2,1),(4,5,6,7),(0,1,5,4),(2,3,7,6),(1,2,6,5),(0,4,7,3)]
def caja(w,h,d,x,y,z,c,g,r=.012,rot=(0,0,0),den=1.,seg=3): return obj([(a*w,b*h,e*d) for a,b,e in CU],CF,c,g,(x,y,z),rot,den,bev=min(r,.49*min(w,h,d)),seg=seg)
def rev(P,x,y,z,c,g,n=28,rot=(0,0,0),den=1.,ang=38):   # perfil [(radio,alto)...] girado
    V=[];F=[]
    for r,h in P: V+=[(r*math.cos(2*math.pi*i/n),h,r*math.sin(2*math.pi*i/n)) for i in range(n)]
    for k in range(len(P)-1):
        for i in range(n): j=(i+1)%n; F.append((k*n+i,(k+1)*n+i,(k+1)*n+j,k*n+j))
    if P[0][0]>1e-4: F.append(tuple(range(n)))
    if P[-1][0]>1e-4: F.append(tuple(range(len(V)-1,len(V)-n-1,-1)))
    return obj(V,F,c,g,(x,y,z),rot,den,ang=ang)
def superf(f,nu,nv,c,g,pos=(0,0,0),rot=(0,0,0),den=1.,cerr=False):
    V=[f(i/nu,j/nv) for j in range(nv+1) for i in range(nu+(0 if cerr else 1))]; w=nu if cerr else nu+1; F=[(j*w+i,j*w+(i+1)%w,(j+1)*w+(i+1)%w,(j+1)*w+i) for j in range(nv) for i in range(nu)]; return obj(V,F,c,g,pos,rot,den,ang=180)
def cojin(w,h,d,x,y,z,c,g,rot=(0,0,0),q=.36,n=18,punta=.11,arr=.004):    # almohadon inflado
    V=[];F=[]; s=random.random()*9
    for cara in(1,-1):
        o=len(V)
        for j in range(n+1):
            for i in range(n+1):
                u,v=2*i/n-1,2*j/n-1; e=max(0,(1-abs(u)**2.6))*max(0,(1-abs(v)**2.6)); t=e**q; k=1-punta*(1-abs(u*v))*(abs(u)**3+abs(v)**3)*.8; ru=arr*math.sin(9*u+s)*math.sin(7*v+s*2)*t
                V.append((w/2*u*k,h/2*v*k,cara*(d/2*t+ru+.004)))
        for j in range(n):
            for i in range(n): a=o+j*(n+1)+i; f=(a,a+1,a+n+2,a+n+1); F.append(f if cara>0 else f[::-1])
    N=(n+1)**2; b=[i for i in range(n+1)]+[(j)*(n+1)+n for j in range(1,n+1)]+[n*(n+1)+i for i in range(n-1,-1,-1)]+[j*(n+1) for j in range(n-1,0,-1)]
    for a,e in zip(b,b[1:]+b[:1]): F.append((a,a+N,e+N,e))
    return obj(V,F,c,g,(x,y,z),rot,ang=70)
def mullido(w,h,d,x,y,z,c,g,rot=(0,0,0),e1=.34,e2=.17,nu=56,nv=18,pan=.012):   # caja blanda, como un almohadon de sillon
    P=lambda a,e: math.copysign(abs(a)**e,a) if abs(a)>1e-9 else 0.
    def f(u,v): t=(v-.5)*math.pi; p=u*2*math.pi; ct=P(math.cos(t),e1); X,Y,Z=ct*P(math.cos(p),e2),P(math.sin(t),e1),ct*P(math.sin(p),e2); k=max(0,1-X*X)*max(0,1-Z*Z); return (w/2*X,h/2*Y+(pan*k if Y>0 else 0)+.0025*math.sin(X*23+Z*17)*k,d/2*Z)
    superf(f,nu,nv,c,g,(x,y,z),rot,cerr=True); m=OBJ[-1].data; bm=bmesh.new(); bm.from_mesh(m); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(m); bm.free()
# ---------- cascara
X0,X1,Z0,Z1,H=-3.,3.,-2.5,3.6,2.7
def plano(a,b,c_,d,c,g,den=1.): return obj([a,b,c_,d],[(0,1,2,3)],c,g,den=den,liso=False)
SAL,CRE,BLA,MAD,OSC='#84ab9c','#ecdcc4','#f4eee3','#a8734a','#6d4631'
plano((X0-.02,0,Z1),(X1,0,Z1),(X1,0,Z0),(X0-.02,0,Z0),'#b07f55','piso')
plano((X0,H,Z0),(X1,H,Z0),(X1,H,Z1),(X0,H,Z1),'#fbf5ea','techo',.2)
plano((X0,.95,Z0),(X1,.95,Z0),(X1,H,Z0),(X0,H,Z0),SAL,'atras'); plano((X0,0,Z0),(X1,0,Z0),(X1,.95,Z0),(X0,.95,Z0),BLA,'atras')
# friso de madera pintada
caja(6,.14,.03,0,.07,Z0+.015,BLA,'atras',.006); caja(6,.05,.045,0,.95,Z0+.02,BLA,'atras',.01); caja(6,.08,.02,0,.865,Z0+.01,BLA,'atras',.005)
for i in range(9): caja(.07,.70,.02,-3+.03+i*.7425,.48,Z0+.01,BLA,'atras',.005)
caja(6,.09,.05,0,H-.045,Z0+.025,BLA,'atras',.015)
vz0,vz1,vy1=-.55,2.05,2.32        # ventanal
for a,b,y0,y1 in((Z0,vz0,0,H),(vz1,Z1,0,H),(vz0,vz1,vy1,H)): plano((X0,y0,b),(X0,y0,a),(X0,y1,a),(X0,y1,b),CRE,'izq')
for z in(vz0,vz1): plano(*(((X0-.18,0,z),(X0,0,z),(X0,vy1,z),(X0-.18,vy1,z)) if z==vz0 else ((X0,0,z),(X0-.18,0,z),(X0-.18,vy1,z),(X0,vy1,z))),BLA,'izq')
plano((X0-.18,vy1,vz0),(X0,vy1,vz0),(X0,vy1,vz1),(X0-.18,vy1,vz1),BLA,'izq')
for z in(vz0+.035,(vz0+vz1)/2,vz1-.035): caja(.07,vy1,.07 if abs(z-(vz0+vz1)/2)>.1 else .11,X0-.08,vy1/2,z,BLA,'izq',.01)
for y,hh in((.12,.24),(vy1-.04,.08)): caja(.06,hh,vz1-vz0,X0-.08,y,(vz0+vz1)/2,BLA,'izq',.01)
for k in(0,1):
    a=vz0+.07+k*((vz1-vz0)/2-.015); w=(vz1-vz0)/2-.125; caja(.035,vy1-.3,.032,X0-.08,vy1/2+.1,a+w/2,BLA,'izq',.006)
    for i in range(1,4): caja(.035,.032,w,X0-.08,.24+(vy1-.32)*i/4,a+w/2,BLA,'izq',.006)
caja(.03,.09,.02,X0-.03,1.05,(vz0+vz1)/2-.03,'#c9a15a','izq',.008)
for a,b in((Z0,vz0),(vz1,Z1)): caja(.03,.14,b-a,X0+.015,.07,(a+b)/2,BLA,'izq',.006)
caja(.05,.09,Z1-Z0,X0+.025,H-.045,(Z0+Z1)/2,BLA,'izq',.015)
rev([(.012,0),(.012,3.3)],X0+.12,2.46,-.95,OSC,'izq',12,(90,0,0))
for z in(-.95,2.35): rev([(0,-.03),(.022,-.02),(.03,0),(.022,.02),(0,.03)],X0+.12,2.46,z,OSC,'izq',14)
def cortina(z,s,w=.62):
    def f(u,v):
        y=2.44-v*2.41; ab=1+.10*v; on=math.sin(u*math.pi*2*6.5+.6*math.sin(v*2.2+s))*(.045+.012*v)+.012*math.sin(u*19+v*3); return (X0+.12+on,y,z+(u-.5)*w*ab)
    superf(f,110,14,'#f3e4cb','izq',den=.8)
cortina(-.80,0); cortina(2.24,2)
plano((X1,0,Z0),(X1,0,Z1),(X1,H,Z1),(X1,H,Z0),CRE,'der'); caja(.03,.14,Z1-Z0,X1-.015,.07,.55,BLA,'der',.006); caja(.05,.09,Z1-Z0,X1-.025,H-.045,.55,BLA,'der',.015)
plano((X1,0,Z1),(X0,0,Z1),(X0,H,Z1),(X1,H,Z1),CRE,'frente',.6); caja(6,.14,.03,0,.07,Z1-.015,BLA,'frente',.006); caja(6,.09,.05,0,H-.045,Z1-.025,BLA,'frente',.015)
# ---------- sillon
A='atras'; T1,T2,T3='#d8a03c','#e0ab49','#c98f30'; sx,sz=-.72,-1.86
caja(2.16,.24,.86,sx,.25,sz,T1,A,.05,seg=4); caja(2.16,.60,.24,sx,.58,sz-.35,T1,A,.10,(-7,0,0),seg=5)
for x in(-1.13,1.13): caja(.24,.50,.90,sx+x,.36,sz+.01,T1,A,.10,seg=5)
for x in(-.505,.505): mullido(.99,.20,.80,sx+x,.455,sz+.09,T2,A,(0,0,0),.36,.16,pan=.018); mullido(.97,.24,.50,sx+x,.755,sz-.17,T2,A,(76,0,0),.42,.20,pan=.03)
for x in(-1.02,1.02):
    for z in(-.34,.34): rev([(.016,0),(.026,.14)],sx+x,0,sz+z,OSC,A,14)
cojin(.48,.48,.25,-1.50,.80,-1.80,'#cf5a4b',A,(-20,24,4)); cojin(.42,.42,.23,-1.17,.765,-1.65,'#f3e7d3',A,(-24,8,-10)); cojin(.48,.48,.25,.05,.80,-1.80,'#2d8478',A,(-20,-22,-5)); cojin(.54,.32,.22,-.27,.715,-1.63,'#e9c9a8',A,(-24,-6,3))
def manta(u,v):
    s=v*1.25; x=(u-.5)*.46; w=.012*math.sin(u*16)+.006*math.sin(u*41+v*5); yT=.622
    if s<.42: p=(yT-.46+s*1.0,.145) ; return (sx+1.13-.135-w*.6-.004,p[0],sz+.16+x)
    if s<.72: a=(s-.42)/.30*math.pi; return (sx+1.13-.137*math.cos(a),yT-.045+.062*math.sin(a)+.012,sz+.16+x)
    return (sx+1.13+.135+w*.6+.006,yT-.045-(s-.72),sz+.16+x*(1+.05*(s-.72)))
superf(manta,60,40,'#d9786a',A)
for i in range(22): caja(.006,.05,.006,sx+1.13+.142,.045+.0,sz+.16-.23+i*.0215+.004,'#d9786a',A,.002,den=.5,seg=1)
# mesita, lampara, libros
mx,mz=.86,-1.95; rev([(0,.50),(.235,.50),(.245,.508),(.245,.522),(.235,.53),(0,.53)],mx,0,mz,MAD,A,40)
for k in range(3): a=k*2.094+.5; rev([(.010,0),(.017,.53)],mx+.17*math.cos(a),0,mz+.17*math.sin(a),MAD,A,12,(-9*math.sin(a),0,9*math.cos(a)))
rev([(0,0),(.075,0),(.085,.012),(.10,.07),(.095,.14),(.055,.20),(.022,.225),(.014,.24),(.014,.34)],mx-.05,.53,mz-.04,'#2d8478',A,32)
caja(.19,.028,.14,mx+.10,.545,mz+.12,'#cf5a4b',A,.004,(0,18,0)); caja(.17,.024,.125,mx+.10,.571,mz+.12,'#f0dfc4',A,.004,(0,6,0)); rev([(0,0),(.030,0),(.036,.01),(.038,.075),(.034,.078),(.032,.03),(0,.028)],mx+.10,.583,mz+.12,BLA,A,22)
LUZ=[]
def pantalla(x,y,z): LUZ.append((x,y,z)); rev([(.115,.0),(.075,.19)],x,y,z,'#fff0d2','emi',30)
pantalla(mx-.05,.84,mz-.04)
# planta grande
def hoja(L,W,dob,giro,x,y,z,c,g,tor=0,n=9):
    def f(u,v): a=2*u-1; w=W*math.sin(math.pi*min(1,v*.93+.05))**.8*(1-.15*v); b=dob*v*v; return (a*w, L*(v-.30*b*v), -L*(.62*b*v)+a*a*w*.30+.003*math.sin(v*11+giro)*a)
    superf(f,8,n+5,c,g,(x,y,z),(tor,giro,0),den=1.5)
def planta(x,z,g,n=21,L=.50,W=.115,h0=.34,h1=.80,pot='#f1ebe0',R=.19,aro=None):
    rev([(0,0),(R*.74,0),(R*.80,.015),(R,h0*.94),(R*1.02,h0),(R*.93,h0),(R*.90,h0*.86),(0,h0*.86)],x,0,z,pot,g,36)
    rev([(0,h0*.87),(R*.89,h0*.88)],x,0,z,'#4b3427',g,24)
    for i in range(n):
        a=i*137.5; t=i/n; y=h0*.85+(1-t)*(h1-h0)*1.0+.05; r=.03+.02*t; X,Z=x+r*math.sin(rad(a)),z+r*math.cos(rad(a)); hoja(L*(.72+.4*t),W*(.8+.35*t),.65+.7*t,a+180+rnd()*24,X,y,Z,('#3f8a55','#2f7747','#58a268')[i%3],g,18+44*t+rnd()*8)
    rev([(.016,h0*.8),(.010,h1+.12)],x,0,z,'#6b7d45',g,10)
planta(2.42,-1.92,'atras')
# cuadros con huellas
def cuadro(x,y,w,h,c1,c2,k):
    z=Z0; caja(w+.06,h+.06,.03,x,y,z+.015,MAD,A,.006); caja(w,h,.012,x,y,z+.028,c1,A,.002,seg=1)
    def el(a,b,r1,r2,g=0): rev([(1,0),(1,.004),(0,.004)],x+a*w,y+b*h,z+.0335,c2,A,28,(90,0,0)); o=OBJ[-1]
    def disco(a,b,r1,r2,g=0):
        n=28; V=[(r1*w*math.cos(2*math.pi*i/n)*math.cos(g)-r2*w*math.sin(2*math.pi*i/n)*math.sin(g),r1*w*math.cos(2*math.pi*i/n)*math.sin(g)+r2*w*math.sin(2*math.pi*i/n)*math.cos(g),0) for i in range(n)]; obj(V,[tuple(range(n))],c2,A,(x+a*w,y+b*h,z+.0352),liso=False)
    if k=='huella':
        disco(0,-.13,.20,.16)
        for a,b,g in((-.25,.08,.35),(-.09,.22,.12),(.09,.22,-.12),(.25,.08,-.35)): disco(a,b,.072,.105,g)
    if k=='hueso':
        V=[(-.2*w,-.05*w,0),(.2*w,-.05*w,0),(.2*w,.05*w,0),(-.2*w,.05*w,0)]; obj(V,[(0,1,2,3)],c2,A,(x,y,z+.0352),(0,0,-24),liso=False); q=rad(-24)
        for s in(1,-1):
            for t in(1,-1): px,py=.23*s,.065*t; disco(px*math.cos(q)-py*math.sin(q),(px*math.sin(q)+py*math.cos(q))*w/h,.082,.082)
cuadro(-1.42,1.62,.50,.62,'#f6e2cf','#cf5a4b','huella'); cuadro(-.74,1.72,.42,.42,'#dcebe4','#2d8478','hueso'); cuadro(-.74,1.21+.02,.42,.30,'#f3e7d3','#d8a03c','hueso'); cuadro(-.10,1.62,.46,.58,'#2d8478','#f6e2cf','huella')
# estante flotante a la derecha de la pared del fondo
caja(1.15,.035,.22,1.75,1.45,Z0+.11,MAD,A,.006); 
def libros(x,y,z,n,g,eje='x',prof=.16,alto=.22):
    p=0; cs=['#cf5a4b','#2d8478','#d8a03c','#f0dfc4','#3f5f7a','#8c5a3c','#e9b7a0','#6f9e8c']
    for i in range(n):
        w=.018+rnd()*.022; h=alto*(.72+rnd()*.28); d=prof*(.8+rnd()*.2); inc=(0,0,0)
        if eje=='x': caja(w,h,d,x+p+w/2,y+h/2,z,random.choice(cs),g,.003,inc,.6,1)
        else: caja(d,h,w,x,y+h/2,z+p+w/2,random.choice(cs),g,.003,inc,.6,1)
        p+=w+.002
    return p
libros(1.26,1.468,Z0+.10,9,A); rev([(0,0),(.045,0),(.07,.05),(.055,.12),(.026,.16),(.032,.18)],1.70,1.468,Z0+.11,'#e9b7a0',A,26); rev([(0,0),(.055,0),(.065,.10),(.058,.10),(.055,.085),(0,.085)],2.12,1.468,Z0+.11,'#cf5a4b',A,26)
for i in range(9): a=i*137.5; hoja(.17,.032,.9,a,2.12,1.55,Z0+.11,('#58a268','#3f8a55')[i%2],A,20+rnd()*42,6)
# ---------- pared derecha: biblioteca y cucha
D='der'; bx,bz,bw,bh=X1-.17,-.15,1.9,1.62
for z in(-1,0,1): caja(.32,bh,.03,bx,bh/2+.06,bz+z*(bw/2-.015),MAD,D,.005)
for i in range(5): caja(.32,.03,bw,bx,.075+i*(bh-.03)/4,bz,MAD,D,.005)
caja(.012,bh,bw,X1-.02,bh/2+.06,bz,'#c99a6d',D,.002,seg=1); caja(.26,.06,bw-.06,bx,.03,bz,OSC,D,.004)
for i in range(4):
    y=.09+i*(bh-.03)/4
    for k in(0,1):
        z=bz-bw/2+.05+k*(bw/2-.01)
        if (i+k)%2==0: p=libros(bx-.02,y,z,random.randint(9,14),D,'z',.20,.28); 
        if (i,k) in((0,1),(1,0),(2,1)): rev([(0,0),(.13,0),(.15,.05),(.15,.20),(.135,.20),(.13,.06),(0,.05)],bx-.01,y,z+.42,('#e3c79f','#cf5a4b','#e3c79f')[i],D,30)
        elif (i,k)==(3,0): rev([(0,0),(.05,0),(.09,.07),(.085,.15),(.03,.21),(.04,.24)],bx-.02,y,z+.65,'#2d8478',D,28)
        elif (i,k)==(3,1): rev([(0,0),(.04,0),(.05,.02),(.016,.05),(.014,.10),(.05,.15),(.075,.23),(.07,.235),(.045,.165),(0,.15)],bx-.03,y,z+.30,'#d8a03c',D,28)
rev([(0,0),(.10,0),(.12,.13),(.11,.13),(.10,.11),(0,.11)],bx,bh+.075,bz-.55,'#cf5a4b',D,28)
for i in range(16): a=i*137.5; hoja(.27,.045,1.1,a,bx,bh+.17,bz-.55,('#58a268','#3f8a55','#2f7747')[i%3],D,16+rnd()*50,7)
caja(.03,.34,.27,bx+.06,bh+.24,bz+.10,MAD,D,.005,(0,0,8)); caja(.012,.28,.21,bx+.042,bh+.24,bz+.10,'#f6e2cf',D,.002,(0,0,8),seg=1)
def rosca(R,r,x,y,z,c,g,sy=.8,on=0,n=56,m=18):
    V=[];F=[]
    for i in range(n):
        a=2*math.pi*i/n
        for j in range(m): b=2*math.pi*j/m; q=r*(1+on*math.sin(a*14)*max(0,math.sin(b))); V.append(((R+q*math.cos(b))*math.cos(a),q*sy*math.sin(b),(R+q*math.cos(b))*math.sin(a)))
    for i in range(n):
        for j in range(m): F.append((i*m+j,i*m+(j+1)%m,((i+1)%n)*m+(j+1)%m,((i+1)%n)*m+j))
    obj(V,F,c,g,(x,y,z),ang=180)
cx,cz=2.28,1.75; rosca(.36,.115,cx,.10,cz,'#8c9fae',D,.95,.035); rev([(0,.10),(.20,.095),(.30,.06),(.34,.03)],cx,0,cz,'#f3e7d3',D,40,ang=180); cojin(.34,.22,.09,cx+.02,.135,cz-.10,'#cf5a4b',D,(-88,0,20),.35,10)
rev([(0,0),(.17,0),(.20,.03),(.21,.22),(.195,.225),(.185,.05),(0,.04)],2.62,0,1.02,'#e3c79f',D,34)
for i in range(7): a=i*2.4; r=.045+.018*rnd(); rev([(r*math.sin(t*math.pi/8),-r*math.cos(t*math.pi/8)) for t in range(9)],2.62+.09*math.cos(a)*(i>0),.17+.03*(i%2)+.04*(i==0),1.02+.09*math.sin(a)*(i>0),('#cf5a4b','#2d8478','#c8dc3c','#d8a03c')[i%4],D,18,ang=180)
# ---------- pared del frente: aparador, espejo, puerta
E_='frente'; ax=-.95; caja(1.5,.56,.40,ax,.42,Z1-.22,MAD,E_,.012)
for k in range(3): caja(.47,.48,.018,ax-.49+k*.49,.42,Z1-.425,'#b98458',E_,.006); rev([(0,0),(.012,0),(.012,.018),(0,.02)],ax-.49+k*.49+(.17 if k<2 else -.17),.55,Z1-.434,'#c9a15a',E_,14,(-90,0,0))
for x in(-.68,.68): rev([(.014,0),(.022,.14)],ax+x,0,Z1-.32,OSC,E_,12)
rosca(.36,.022,ax,1.45,Z1-.03,MAD,E_,1); o=OBJ[-1]; o.data.transform(Matrix.Translation(Vector((ax,-(Z1-.03),1.45)))@Euler((rad(90),0,0)).to_matrix().to_4x4()@Matrix.Translation(-Vector((ax,-(Z1-.03),1.45)))); obj([(.35*math.cos(2*math.pi*i/48),.35*math.sin(2*math.pi*i/48),0) for i in range(48)],[tuple(range(47,-1,-1))],'#d9e6e6',E_,(ax,1.45,Z1-.025),liso=False)
rev([(0,0),(.06,0),(.09,.06),(.07,.15),(.03,.20),(.04,.23)],ax+.48,.70,Z1-.22,'#f1ebe0',E_,28)
for i in range(7): hoja(.36,.03,.5,i*137.5,ax+.48,.90,Z1-.22,('#7ea36a','#5d8a58')[i%2],E_,8+rnd()*20,7)
libros(ax-.62,.70,Z1-.22,7,E_)
px=1.55; caja(1.02,2.16,.05,px,1.08,Z1-.025,BLA,E_,.01); caja(.86,2.05,.03,px,1.03,Z1-.055,'#2d8478',E_,.008)
for x in(-.2,.2):
    for y,h in((1.50,.80),(.55,.70)): caja(.30,h,.016,px+x,y,Z1-.072,'#2d8478',E_,.008)
rev([(0,0),(.022,0),(.014,.03),(.03,.05),(.032,.07),(.02,.085),(0,.088)],px-.36,1.02,Z1-.068,'#c9a15a',E_,18,(-90,0,0))
# ---------- alfombra (aparte: lleva dibujo) y jardin de afuera
R=1.18; rev([(R-.012,0),(R,.004),(R-.006,.011),(0,.0125)],0,0,.12,'#e2cdb0','alfombra',96)
def jardin(u,v): a=(u-.5)*2.4; return (X0-1.4-2.0*math.cos(a)*.5,-.1+v*3.4,.75+5.4*math.sin(a)*.75)
superf(jardin,48,24,'#9cc7d6','fuera',cerr=False)
plano((X0-5,-.06,6),(X0-.18,-.06,6),(X0-.18,-.06,-5),(X0-5,-.06,-5),'#8fb56a','fuera')
if __name__=='__main__': print(len(OBJ),'objetos',sum(len(o.data.polygons) for o in OBJ),'caras')
