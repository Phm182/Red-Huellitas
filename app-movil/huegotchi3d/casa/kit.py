# Caja de herramientas para armar los lugares de HueGotchi (la usan habitacion, cocina, patio, parque y plaza).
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

BLA,MAD,OSC='#f4eee3','#a8734a','#6d4631'
LUZ=[]     # (x,y,z,energia,color) lamparas
COPAS=[]   # copas de los arboles del fondo: (x,y,z,rx,ry,rz,color,semilla,piso y techo de todo el arbol). Van sin objeto de Blender: masa irregular + hojas grandes
def copa_lejos(x,y,z,rx,ry,rz,c,sem,y0,y1,hojas=150,L=.40):
    r=np.random.default_rng(sem+50); K=r.normal(size=(9,3))*2.6; fa=r.random(9)*6; n=18; k=10; R=np.array((rx,ry,rz)); C=np.array((x,y,z)); V=[];N=[];F=[];Tn=[]
    ao=lambda p:.50+.62*np.clip((p-y0)/(y1-y0),0,1)**1.15
    for t in range(k+1):
        for i in range(n): d=np.array((math.sin(t*math.pi/k)*math.cos(2*math.pi*i/n),-math.cos(t*math.pi/k),math.sin(t*math.pi/k)*math.sin(2*math.pi*i/n))); e=.90*(1+.20*np.sin(K@d+fa).sum()/3); p=C+R*d*e; V.append(p); N.append(d); Tn.append(ao(p[1])*.80)
    F=[(t*n+i,(t+1)*n+i,(t+1)*n+(i+1)%n) for t in range(k) for i in range(n)]+[(t*n+i,(t+1)*n+(i+1)%n,t*n+(i+1)%n) for t in range(k) for i in range(n)]; m=len(V)
    for i in range(hojas):
        d=r.normal(size=3); d/=np.linalg.norm(d); d[1]=abs(d[1])*1. if d[1]<-.6 else d[1]; e=.90*(1+.20*np.sin(K@d+fa).sum()/3); p=C+R*d*e*(1.045+.12*r.random()); no=d*.85+np.array((0,.25,0))+r.normal(size=3)*.30; no/=np.linalg.norm(no); u=np.cross(no,r.normal(size=3)); u/=np.linalg.norm(u); w=np.cross(no,u); l=L*(.62+.6*r.random()); tn=ao(p[1])*(.72+.62*r.random())
        for q in(u*l*.5,w*l*.29,-u*l*.5,-w*l*.29): V.append(p+q); N.append(no); Tn.append(tn)
        F+=[(m,m+1,m+2),(m,m+2,m+3)]; m+=4
    return np.array(V,np.float32),np.array(F,np.int32),np.array(N,np.float32),np.array(Tn,np.float32)
CFG=dict(sol=(-1.,.60,.36),solE=6.5,solC=(1,.84,.64),cieloE=2.6,cieloC=(.62,.80,1),areas=[],portales=[])
def plano(a,b,c_,d,c,g,den=1.): return obj([a,b,c_,d],[(0,1,2,3)],c,g,den=den,liso=False)
def caras(V,F,c,g,den=1.,liso=False,ang=38): return obj(V,F,c,g,den=den,liso=liso,ang=ang)
def disco(cx,cy,cz,rx,ry,c,g,eje='z',giro=0.,n=28,den=1.):    # disco chato: eje = hacia donde mira
    V=[]
    for i in range(n):
        a=2*math.pi*i/n; u,v=rx*math.cos(a)*math.cos(giro)-ry*math.sin(a)*math.sin(giro),rx*math.cos(a)*math.sin(giro)+ry*math.sin(a)*math.cos(giro); V.append({'z':(cx+u,cy+v,cz),'-z':(cx-u,cy+v,cz),'x':(cx,cy+v,cz-u),'-x':(cx,cy+v,cz+u),'y':(cx+u,cy,cz-v)}[eje])
    return obj(V,[tuple(range(n))],c,g,den=den,liso=False)
def hoja(L,W,dob,giro,x,y,z,c,g,tor=0,n=9,den=1.5,m=8):
    def f(u,v): a=2*u-1; w=W*math.sin(math.pi*min(1,v*.93+.05))**.8*(1-.15*v); b=dob*v*v; return (a*w, L*(v-.30*b*v), -L*(.62*b*v)+a*a*w*.30+.003*math.sin(v*11+giro)*a)
    superf(f,m,n+(5 if m==8 else 0),c,g,(x,y,z),(tor,giro,0),den=den); OBJ[-1]['lam']=1
def maceta(x,z,g,h0=.30,R=.17,pot='#c4693f',y=0.,aro=True):
    if aro: rev([(0,0),(R*.70,0),(R*.74,.008),(R*.93,h0*.80),(R*1.06,h0*.80),(R*1.08,h0*.83),(R*1.08,h0),(R*.94,h0),(R*.90,h0*.88),(0,h0*.88)],x,y,z,pot,g,32)
    else: rev([(0,0),(R*.74,0),(R*.80,.015),(R,h0*.94),(R*1.02,h0),(R*.93,h0),(R*.90,h0*.86),(0,h0*.86)],x,y,z,pot,g,32)
    rev([(0,h0*.89),(R*.92,h0*.90)],x,y,z,'#4b3427',g,22)
def planta(x,z,g,n=21,L=.50,W=.115,h0=.34,h1=.80,pot='#f1ebe0',R=.19,y=0.,cs=('#3f8a55','#2f7747','#58a268'),aro=False,dob=(.65,.7),tor=(18,44)):
    maceta(x,z,g,h0,R,pot,y,aro)
    for i in range(n):
        a=i*137.5; t=i/n; Y=y+h0*.85+(1-t)*(h1-h0)*1.0+.05; r=.03+.02*t; hoja(L*(.72+.4*t),W*(.8+.35*t),dob[0]+dob[1]*t,a+180+rnd()*24,x+r*math.sin(rad(a)),Y,z+r*math.cos(rad(a)),cs[i%len(cs)],g,tor[0]+tor[1]*t+rnd()*8,m=4,n=7)
def libros(x,y,z,n,g,eje='x',prof=.16,alto=.22,cs=('#cf5a4b','#2d8478','#d8a03c','#f0dfc4','#3f5f7a','#8c5a3c','#e9b7a0','#6f9e8c')):
    p=0
    for i in range(n):
        w=.018+rnd()*.022; h=alto*(.72+rnd()*.28); d=prof*(.8+rnd()*.2)
        if eje=='x': caja(w,h,d,x+p+w/2,y+h/2,z,random.choice(cs),g,.003,(0,0,0),.6,1)
        else: caja(d,h,w,x,y+h/2,z+p+w/2,random.choice(cs),g,.003,(0,0,0),.6,1)
        p+=w+.002
    return p
def rosca(R,r,x,y,z,c,g,sy=.8,on=0,n=56,m=18,rot=(0,0,0),arco=1.,den=1.):
    V=[];F=[]; N=n if arco>=1 else n+1
    for i in range(N):
        a=2*math.pi*i/n*arco
        for j in range(m): b=2*math.pi*j/m; q=r*(1+on*math.sin(a*14)*max(0,math.sin(b))); V.append(((R+q*math.cos(b))*math.cos(a),q*sy*math.sin(b),(R+q*math.cos(b))*math.sin(a)))
    for i in range(n):
        for j in range(m): F.append((i*m+j,i*m+(j+1)%m,((i+1)%N)*m+(j+1)%m,((i+1)%N)*m+j))
    return obj(V,F,c,g,(x,y,z),rot,den,ang=180)
def tubo(Ps,Rs,c,g,m=12,den=1.,tapas=True,ang=60):     # tubo por puntos, con radio que cambia
    Ps=[np.array(p,float) for p in Ps]; Rs=Rs if hasattr(Rs,'__len__') else [Rs]*len(Ps); V=[];F=[]; u=None
    for i,p in enumerate(Ps):
        t=Ps[min(i+1,len(Ps)-1)]-Ps[max(i-1,0)]; t/=np.linalg.norm(t)+1e-12
        if u is None: u=np.cross(t,(0,0,1) if abs(t[2])<.9 else (1,0,0))
        u=u-t*np.dot(u,t); u/=np.linalg.norm(u); w=np.cross(t,u)
        for j in range(m): a=2*math.pi*j/m; V.append(tuple(p+Rs[i]*(math.cos(a)*u+math.sin(a)*w)))
    for i in range(len(Ps)-1):
        for j in range(m): F.append((i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j))
    if tapas: F.append(tuple(range(m-1,-1,-1))); F.append(tuple(range((len(Ps)-1)*m,len(Ps)*m)))
    return obj(V,F,c,g,den=den,ang=ang)
def esfera(r,x,y,z,c,g,esc=(1,1,1),n=22,rot=(0,0,0),den=1.): 
    k=max(6,n//2); return rev([(r*math.sin(t*math.pi/k),-r*math.cos(t*math.pi/k)) for t in range(k+1)],x,y,z,c,g,n,rot,den,180) if esc==(1,1,1) else obj([(esc[0]*r*math.sin(t*math.pi/k)*math.cos(2*math.pi*i/n),-esc[1]*r*math.cos(t*math.pi/k),esc[2]*r*math.sin(t*math.pi/k)*math.sin(2*math.pi*i/n)) for t in range(k+1) for i in range(n)],[(t*n+i,(t+1)*n+i,(t+1)*n+(i+1)%n,t*n+(i+1)%n) for t in range(k) for i in range(n)],c,g,(x,y,z),rot,den,ang=180)
def suave(P,n=6):  # curva suave por los puntos dados
    P=[np.array(p,float) for p in P]; Q=[P[0]*2-P[1]]+P+[P[-1]*2-P[-2]]; S=[]
    for i in range(1,len(Q)-2):
        a,b,c_,d=Q[i-1:i+3]
        for k in range(n): t=k/n; S.append(.5*((2*b)+(-a+c_)*t+(2*a-5*b+4*c_-d)*t*t+(-a+3*b-3*c_+d)*t**3))
    return S+[P[-1]]
# ---- hojas y flores: van con la luz por punto (grupo que empieza con 'h_')
VERDE=('#4f8f3a','#3f7d33','#67a548','#5b9a3f')
class Hojas:
    """Junta miles de hojitas en una sola malla por color."""
    def __init__(s,g): s.g=g; s.V={}; s.F={}
    def pon(s,p,n,up,L,W,c,dob=.18):
        n=np.array(n,float); n/=np.linalg.norm(n)+1e-9; up=np.array(up,float); d=up-n*np.dot(up,n); d/=np.linalg.norm(d)+1e-9; b=np.cross(n,d); p=np.array(p,float); V=s.V.setdefault(c,[]); F=s.F.setdefault(c,[]); k=len(V)
        V+=[tuple(p-d*L*.5),tuple(p+b*W*.5-n*dob*W),tuple(p+d*L*.5-n*dob*L*.6),tuple(p-b*W*.5-n*dob*W)]; F+=[(k,k+1,k+2),(k,k+2,k+3)]
    def flor(s,p,n,r,c,cc='#f2c53c',pet=5):
        n=np.array(n,float); n/=np.linalg.norm(n); u=np.cross(n,(0,1,0) if abs(n[1])<.9 else (1,0,0)); u/=np.linalg.norm(u); w=np.cross(n,u); p=np.array(p,float); a0=rnd()*6
        for i in range(pet):
            a=a0+2*math.pi*i/pet; d=u*math.cos(a)+w*math.sin(a); s.pon(p+d*r*.52+n*r*.10,n+d*-.35,d,r*.98,r*.86,c,.06)
        s.pon(p+n*r*.16,n,u,r*.42,r*.42,cc,0)
    def cerrar(s):
        for c in s.V: o=caras(s.V[c],s.F[c],c,s.g,liso=False); o['hoja']=1
def bulto(x,y,z,rx,ry,rz,c,g,rug=.14,sem=1,n=20):      # masa oscura de adentro de la copa
    r=np.random.default_rng(sem); K=r.normal(size=(7,3))*2.1; f=r.random(7)*6; k=n//2; V=[]
    for t in range(k+1):
        for i in range(n):
            d=np.array((math.sin(t*math.pi/k)*math.cos(2*math.pi*i/n),-math.cos(t*math.pi/k),math.sin(t*math.pi/k)*math.sin(2*math.pi*i/n))); e=1+rug*np.sin(K@d+f).sum()/2.6; V.append((x+rx*d[0]*e,y+ry*d[1]*e,z+rz*d[2]*e))
    o=caras(V,[(t*n+i,(t+1)*n+i,(t+1)*n+(i+1)%n,t*n+(i+1)%n) for t in range(k) for i in range(n)],c,g,liso=True,ang=180); o['hoja']=1; return o
def copa(H,x,y,z,rx,ry,rz,n,cs,L,W,sem=1,dentro='#3f6a2c',g=None,cae=.35):
    r=np.random.default_rng(sem); bulto(x,y,z,rx*.84,ry*.84,rz*.84,dentro,g or H.g,.16,sem,18)
    for i in range(n):
        d=r.normal(size=3); d/=np.linalg.norm(d)
        if d[1]<-.55 and r.random()<.7: d[1]*=-1
        q=.84+.22*r.random()**.7; p=np.array((x,y,z))+d*q*np.array((rx,ry,rz)); no=d*.9+r.normal(size=3)*.55+np.array((0,.35,0)); up=r.normal(size=3)-np.array((0,cae*2,0))+d*.6; k=(.75+.5*r.random()); H.pon(p,no,up,L*k,W*k,cs[int(r.integers(len(cs)))])
def tronco(x,z,h,r,c,g,ramas=(),incl=(0,0),y=0.):
    P=suave([(x,y-.1,z),(x+incl[0]*.25,y+h*.35,z+incl[1]*.25),(x+incl[0]*.7,y+h*.7,z+incl[1]*.7),(x+incl[0],y+h,z+incl[1])],4); n=len(P); tubo(P,[r*(1.55*math.exp(-9*i/n)+1.-.42*i/n) for i in range(n)],c,g,14,ang=180)
    for (dx,dy,dz,rr,y0) in ramas: a=np.array((x+incl[0]*y0,y+h*y0,z+incl[1]*y0)); tubo(suave([a,a+np.array((dx*.45,dy*.35,dz*.45)),a+np.array((dx,dy,dz))],4),[r*rr*(1-.45*i/8) for i in range(9)],c,g,9,ang=180)
def ladrillos(P0,U,h,g,c=('#b5613f','#a9563a','#c07150','#9c4e35'),bw=.235,bh=.066,j=.012,junta='#cbbba6',sal=.014,cal=None):
    """Pared de ladrillo a la vista: P0 esquina abajo, U vector a lo largo; mira hacia N = U x arriba."""
    U=np.array(U,float); Lg=np.linalg.norm(U); u=U/Lg; N=np.cross(u,(0,1,0)); P0=np.array(P0,float); o=lambda a,b,s_: tuple(P0+u*a+np.array((0,b,0))+N*s_)
    plano(o(0,0,0),o(Lg,0,0),o(Lg,h,0),o(0,h,0),junta,g); D={}
    f=0; y=j
    while y+bh<=h+1e-6:
        a=-(bw+j)/2*(f%2)
        while a<Lg:
            a0,a1=max(a,.002),min(a+bw,Lg-.002)
            if a1-a0>.03:
                cc=random.choice(c); V,F=D.setdefault(cc,([],[])); k=len(V); s_=sal*(.75+.5*rnd()); b_=.004; V+=[o(a0,y,0),o(a1,y,0),o(a1,y+bh,0),o(a0,y+bh,0),o(a0+b_,y+b_,s_),o(a1-b_,y+b_,s_),o(a1-b_,y+bh-b_,s_),o(a0+b_,y+bh-b_,s_)]; F+=[(k+4,k+5,k+6,k+7),(k,k+1,k+5,k+4),(k+1,k+2,k+6,k+5),(k+2,k+3,k+7,k+6),(k+3,k,k+4,k+7)]
            a+=bw+j
        y+=bh+j; f+=1
    for cc in D: caras(*D[cc],cc,g,.8)
def prenda(x,y,z,w,h,c,g,tipo='remera',dy=0):    # ropa colgada en la soga
    def f(u,v): return (x+(u-.5)*w*(1+.06*math.sin(v*3)),y-v*h,z+.018*math.sin(u*11+dy)*(.25+v)+.05*v*v*math.sin(u*3+dy))
    if tipo=='remera':
        superf(f,14,14,c,g,den=.8)
        for s in(1,-1): superf(lambda u,v:(x+s*(w*.46+u*w*.26),y-.01-u*h*.20-v*h*.24,z+.012*math.sin(v*7+dy)+.03*u*math.sin(dy)),6,6,c,g,den=.8)
    else: superf(f,16,16,c,g,den=.8)

VS=[('#4f8f3a','#3f7d33','#67a548','#5b9a3f'),('#5d9b3e','#6fae4a','#4d8a35','#80ba55'),('#3d7a3a','#2f6a33','#4c8c45','#5a9a50')]
def arbol(H_,x,z,h,R,cs,n=900,sem=1,rc=.13,L=.20,W=.115,ap=.86,dentro='#3f6a2c',cort='#7a5a42',g='atras'):
    r=np.random.default_rng(sem); K=[(0,h+R*.55,0,R*.95,R*ap,R*.92)]+[(R*.72*math.cos(a),h+R*(.18+.30*r.random()),R*.72*math.sin(a),R*.66,R*.58,R*.66) for a in np.linspace(0,6.283,6)[:-1]+r.random()]
    tronco(x,z,h+.25*R,rc,cort,g,[(q[0]*.8,(q[1]-h)*.8,q[2]*.8,.55,.72+.04*i) for i,q in enumerate(K[1:])],(.10*math.sin(sem*3),.08*math.cos(sem*2)))
    for i,(a,b_,c,rx,ry,rz) in enumerate(K): copa(H_,x+a,b_,z+c,rx,ry,rz,int(n*(.30 if i==0 else .14)),cs,L,W,sem*10+i,dentro)
def banco(x,z,giro,g,c='#3f7d52',c2='#33383a'):
    m=Matrix.Rotation(rad(giro),3,'Y'); q=lambda a,b_,d:(x+(m@Vector((a,0,d))).x,b_,z+(m@Vector((a,0,d))).z)
    for i in range(5): caja(1.62,.030,.075,*q(0,.44-.004*(i-2)**2,-.17+i*.088),c,g,.008,(0,giro,0))
    for i in range(4): caja(1.62,.080,.028,*q(0,.56+i*.098,-.225-.020*i),c,g,.008,(-11,giro,0))
    for s in(1,-1):
        tubo([q(s*.66,0,-.30),q(s*.66,.20,-.22),q(s*.66,.42,-.19),q(s*.66,.66,-.245),q(s*.66,.90,-.30)],[.028,.022,.022,.020,.016],c2,g,10); tubo(suave([q(s*.66,0,.24),q(s*.66,.20,.20),q(s*.66,.42,.20)],4),.022,c2,g,10); tubo([q(s*.66,.42,-.20),q(s*.66,.42,.21)],.020,c2,g,10); tubo(suave([q(s*.72,.42,.20),q(s*.72,.60,.22),q(s*.72,.645,.10),q(s*.72,.63,-.22)],5),.016,c2,g,9)
def campo(R0,R1,c,y0=-.004,sube=.0,n=72):    # el terreno mas alla de la parte detallada
    rs=[R0,R0*1.25,R0*1.6,R0*2.1,R1]; caras([(r*math.cos(2*math.pi*i/n),y0+sube*max(0,(r-R0)/(R1-R0))**2,r*math.sin(2*math.pi*i/n)) for r in rs for i in range(n)],[(k_*n+i,k_*n+(i+1)%n,(k_+1)*n+(i+1)%n,(k_+1)*n+i)[::-1] for k_ in range(len(rs)-1) for i in range(n)],c,'lejos')
def loma(ang,R,w,h,c,sem):
    def f(u,v): a=ang+(u-.5)*w; q=math.sin(math.pi*u)**.8; return (R*math.sin(a),-.4+v*h*q*(1+.18*math.sin(u*9+sem)+.10*math.sin(u*23+sem*2)),-R*math.cos(a)-(1-v)*2.5)
    superf(f,46,5,c,'lejos')
def arboleda(n,R0,R1,sem,cs=('#5a8f4c','#6b9f55','#4d8246','#78a95f'),h0=2.6,h1=2.2,salta=lambda x,z:False):
    r=np.random.default_rng(sem)
    for i in range(n):
        a=i/n*6.283+.05*r.random(); R=R0+(R1-R0)*r.random(); x,z=R*math.sin(a),-R*math.cos(a); h=h0+h1*r.random(); c=cs[i%len(cs)]
        if salta(x,z): continue
        tubo([(x,0,z),(x,h*.55,z)],[.18,.12],'#6f5a48','lejos',6)
        for q in range(3): COPAS.append((x+.8*math.cos(q*2.1+i),h*(.72+.16*q),z+.8*math.sin(q*2.1+i),1.35-.2*q,1.15-.15*q,1.35-.2*q,c,i*3+q,h*.72-1.15,h*1.04+.85,150 if n<=20 else 92))
