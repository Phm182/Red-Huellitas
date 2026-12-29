import ctypes,numpy as np,math
from PIL import Image
L=ctypes.CDLL('/home/claude/g3d/taller/libesc.so'); fp=ctypes.POINTER(ctypes.c_float)
def F(a): a=np.ascontiguousarray(a,np.float32); return a,a.ctypes.data_as(fp)
NP=40
def rot(rx=0,ry=0,rz=0):
    x,y,z=[math.radians(v) for v in(rx,ry,rz)]
    X=np.array([[1,0,0],[0,math.cos(x),-math.sin(x)],[0,math.sin(x),math.cos(x)]]); Y=np.array([[math.cos(y),0,math.sin(y)],[0,1,0],[-math.sin(y),0,math.cos(y)]]); Z=np.array([[math.cos(z),-math.sin(z),0],[math.sin(z),math.cos(z),0],[0,0,1]])
    return Y@X@Z
class Esc:
    """Junta primitivas. Las piezas de a pares se cargan del lado izquierdo (x>0) y se espejan."""
    def __init__(s): s.P=[]; s.g={}; s.hu=[]; s.ojos=[]; s.T=(np.eye(3),np.zeros(3),1.)
    def marco(s,o=(0,0,0),R=(0,0,0),e=1.): s.T=(rot(*R) if len(np.shape(R))==1 else np.array(R),np.array(o,float),e)
    def w(s,v): return s.T[1]+s.T[2]*(s.T[0]@np.array(v,float))
    def grupo(s,n,k=0.,on=1,col=(.80,.74,.66)):
        if n not in s.g: s.g[n]=[len(s.g),k,on,col]
        return s.g[n][0]
    def hueso(s,h):
        if h not in s.hu: s.hu.append(h)
        return s.hu.index(h)
    def _p(s,t,op,k,g,h,c,r,R,ex=()):
        M0,_,e0=s.T; c=s.w(c); R=M0@np.asarray(R); k*=e0
        if t==1: ex=[*(np.array(ex[:6])*e0),ex[6]*e0,ex[7]*e0]
        else: r=np.array(r)*e0
        q=np.zeros(NP,np.float32); q[0]=t;q[1]=op;q[2]=k;q[3]=s.g[g][0];q[4]=s.hueso(h);q[5:8]=c;q[8:11]=r;q[11:20]=np.asarray(R).T.reshape(-1); q[20:20+len(ex)]=ex
        # esfera que contiene la pieza, para saltearla cuando esta lejos
        M=np.asarray(R); r_=np.array(r,float)
        if t==1:
            A=np.array(c)+M@(np.array(ex[0:3])*r_); B=np.array(c)+M@(np.array(ex[3:6])*r_); q[30:33]=(A+B)/2; q[33]=np.linalg.norm(A-B)/2+max(ex[6],ex[7])*max(r_)
        else: q[30:33]=c; q[33]=max(r_)*(1. if t==0 else 1.4)
        s.P.append(q)
    def el(s,g,h,c,r,R=(0,0,0),k=2.,op=0): s._p(0,op,k,g,h,c,r,rot(*R))
    def se(s,g,h,c,r,e=2.6,R=(0,0,0),k=2.,op=0): s._p(2,op,k,g,h,c,r,rot(*R),[0]*6+[e])
    def co(s,g,h,a,b,r1,r2,k=2.,op=0,esc=(1,1,1),R=(0,0,0)):
        a,b=np.array(a,float),np.array(b,float); M=rot(*R); loc=lambda v:(M.T@(v-a))/np.array(esc)
        s._p(1,op,k,g,h,a,esc,M,[*loc(a),*loc(b),r1,r2])
    def tubo(s,g,h,pts,rs,k=1.5,n=6,esc=(1,1,1),op=0):
        """Tubo por una curva suave que pasa por los puntos."""
        pts=np.array(pts,float); rs=np.array(rs,float); m=len(pts); T=np.linspace(0,m-1,(m-1)*n+1)
        def cr(A,t):
            i=min(int(t),m-2); u=t-i; p0=A[max(i-1,0)];p1=A[i];p2=A[i+1];p3=A[min(i+2,m-1)]
            return .5*((2*p1)+(-p0+p2)*u+(2*p0-5*p1+4*p2-p3)*u*u+(-p0+3*p1-3*p2+p3)*u**3)
        Q=[cr(pts,t) for t in T]; W=[float(cr(rs,t)) for t in T]
        for i in range(len(Q)-1): s.co(g,h if isinstance(h,str) else h[min(int(T[i]),len(h)-1)],Q[i],Q[i+1],W[i],W[i+1],k if i==0 else .3,op,esc)
    def par(s,f): f(1); f(-1)
    def arr(s):
        pr=np.array(s.P,np.float32); G=sorted(s.g.values()); gj=np.array([[g[1],g[2]] for g in G],np.float32); gc=np.array([g[3] for g in G],np.float32); return pr,gj,gc
    def ver(s,az,el,d,at,fov=26,W=480,H=420,ns=1):
        pr,gj,gc=s.arr(); a,e=math.radians(az),math.radians(el); at=np.array(at,np.float32); eye=at+d*np.array([math.sin(a)*math.cos(e),math.sin(e),math.cos(a)*math.cos(e)])
        img=np.zeros((H,W,3),np.uint8); o=np.array(s.ojos,np.float32).reshape(-1,8)
        L.ver(F(pr)[1],len(pr),F(gj)[1],len(gj),F(gc)[1],F(o)[1],len(o),F(eye)[1],F(at)[1],ctypes.c_float(fov),W,H,img.ctypes.data_as(ctypes.POINTER(ctypes.c_ubyte)),ns); return Image.fromarray(img)
    def d(s,pts,grupos=False):
        pr,gj,_=s.arr(); pts=np.ascontiguousarray(pts,np.float32); m=len(pts); o=np.zeros(m,np.float32); og=np.zeros((m,len(gj)),np.float32) if grupos else None
        L.evaluar(F(pr)[1],len(pr),F(gj)[1],len(gj),pts.ctypes.data_as(fp),ctypes.c_long(m),o.ctypes.data_as(fp),og.ctypes.data_as(fp) if grupos else None); return (o,og) if grupos else o
    def sup(s,o,dir,maxt=40):
        o=np.array(o,float); dir=np.array(dir,float); dir/=np.linalg.norm(dir); t=0
        for _ in range(80):
            d=float(s.d([o+dir*t])[0]); t+=d*.9
            if d<.01 or t>maxt: break
        return o+dir*t
    def nor(s,pts,e=.05):
        pr,gj,_=s.arr(); pts=np.ascontiguousarray(pts,np.float32); m=len(pts); o=np.zeros((m,3),np.float32)
        L.normales(F(pr)[1],len(pr),F(gj)[1],len(gj),pts.ctypes.data_as(fp),ctypes.c_long(m),ctypes.c_float(e),o.ctypes.data_as(fp)); return o
    def porprim(s,pts):
        pr,_,_=s.arr(); pts=np.ascontiguousarray(pts,np.float32); m=len(pts); o=np.zeros((m,len(pr)),np.float32); L.porprim(F(pr)[1],len(pr),pts.ctypes.data_as(fp),ctypes.c_long(m),o.ctypes.data_as(fp)); return o
def hoja(I,n,out):
    w,h=I[0].size; S=Image.new('RGB',(w*n,h*math.ceil(len(I)/n)))
    for i,a in enumerate(I): S.paste(a,(i%n*w,i//n*h))
    S.save(out,quality=90)
