import sys,json,math,numpy as np,ctypes,time
from esc import *
import pymeshlab as pm, xatlas
from skimage import measure
T=ctypes.CDLL('/home/claude/g3d/taller/libtex.so'); ip=ctypes.POINTER(ctypes.c_int)
def proyecta(s,V,n=4):
    for _ in range(n): d=s.d(V); V=V-s.nor(V)*d[:,None]*.9
    return V
def mallar(s,h=.36,fino=.37,boca=.62,cab=1.12,cuerpo=2.15,verbose=0):
    pr,_,_=s.arr(); c=pr[:,30:33]; r=pr[:,33:34]; lo=(c-r).min(0)-1; hi=(c+r).max(0)+1; lo[1]=max(lo[1],-1)
    n=np.ceil((hi-lo)/h).astype(int)+1; ax=[lo[i]+h*np.arange(n[i]) for i in range(3)]
    G=np.stack(np.meshgrid(*ax,indexing='ij'),-1).reshape(-1,3).astype(np.float32); D=s.d(G).reshape(n)
    V,Fa,_,_=measure.marching_cubes(D,0,spacing=(h,)*3); V=V+lo; Fa=Fa[:,::-1]
    # sin pedazos sueltos de adentro
    ms=pm.MeshSet(verbose=False); ms.add_mesh(pm.Mesh(V.astype(float),Fa.astype(np.int32)))
    ms.meshing_remove_connected_component_by_diameter(mincomponentdiag=pm.PercentageValue(.8)) 
    M0=s.Tcab; o=M0[1]; R=M0[0]; e=M0[2]
    def zona(V):
        q=((V-o)@R)/e; oj=np.min([np.linalg.norm(V-np.array(w[:3]),axis=1)/w[3] for w in s.ojos],0)
        zt=s.ztrufa; fina=(oj<1.6)|((q[:,2]>zt-2.0)&(q[:,1]>-2.2)&(q[:,1]<3.6)); bo=(np.abs(q[:,0])<5)&(q[:,1]<-2.4)&(q[:,1]>-10.5)&(q[:,2]>8.5)&(q[:,2]<zt+3)
        _,gd=s.d(V.astype(np.float32),True); ce=lambda *n:np.min([gd[:,s.g[k][0]] for k in n if k in s.g],0)<.35
        return np.where(fina|ce('dientes'),3,np.where(bo|(V[:,1]<5.2)|ce('unas'),2,np.where(ce('cola','orI','orD')|((q[:,2]>-3.5)&(np.linalg.norm(q-(0,0,8),axis=1)<20)),1,0)))
    def pasada(l,cond,it=6):
        m=ms.current_mesh(); v=m.vertex_matrix(); f=m.face_matrix(); z=zona(v[f].mean(1)); 
        ms.clear(); m2=pm.Mesh(v,f,f_scalar_array=np.isin(z,cond).astype(float)); ms.add_mesh(m2)
        ms.compute_selection_by_condition_per_face(condselect='fq>0.5')
        ms.meshing_isotropic_explicit_remeshing(iterations=it,targetlen=pm.PureValue(l),selectedonly=True,checksurfdist=False)
        m=ms.current_mesh(); v=proyecta(s,m.vertex_matrix().astype(np.float32),2); f=m.face_matrix(); ms.clear(); ms.add_mesh(pm.Mesh(v.astype(float),f))
    pasada(fino,[3]); pasada(boca,[2]); pasada(cab,[1]); pasada(cuerpo,[0],8)
    m=ms.current_mesh(); V=proyecta(s,m.vertex_matrix().astype(np.float32),4); Fa=m.face_matrix().astype(np.int32); N=s.nor(V)
    fn=np.cross(V[Fa[:,1]]-V[Fa[:,0]],V[Fa[:,2]]-V[Fa[:,0]]); 
    if (np.einsum('ij,ij->i',fn,N[Fa].mean(1))>0).mean()<.5: Fa=Fa[:,::-1]
    if verbose: print('malla',len(V),'verts',len(Fa),'tris')
    return V,Fa.copy(),N
def pesos(s,V,F_,tau=1.5,it=10):
    pr,_,_=s.arr(); D=s.porprim(V); nb=len(s.hu); W=np.full((len(V),nb),1e3,np.float32)
    for j in range(len(pr)):
        if pr[j,1]<.5: b=int(pr[j,4]); W[:,b]=np.minimum(W[:,b],D[:,j])
    _,gd=s.d(V,True); im=s.g['mand'][0]; il=s.g['lengua'][0]; b1=s.hu.index('mandibula'); b2=s.hu.index('lengua'); lejos=lambda b,g: np.where(gd[:,g]>.25,3.,0.); W[:,b1]+=lejos(b1,im); W[:,b2]=np.where(gd[:,il]<.12,-9,W[:,b2]+9)
    W=W-W.min(1,keepdims=True); W=np.exp(-W/tau); W/=W.sum(1,keepdims=True)
    import scipy.sparse as sp
    e=np.concatenate([F_[:,[0,1]],F_[:,[1,2]],F_[:,[2,0]]]); n=len(V); A=sp.coo_matrix((np.ones(len(e)*2),(np.r_[e[:,0],e[:,1]],np.r_[e[:,1],e[:,0]])),shape=(n,n)).tocsr(); A.data[:]=1; A=sp.diags(1/np.maximum(A.sum(1).A1 if hasattr(A.sum(1),'A1') else np.asarray(A.sum(1)).ravel(),1))@A
    for _ in range(it): W=.5*W+.5*(A@W)
    I=np.argsort(-W,1)[:,:4]; w=np.take_along_axis(W,I,1); w/=w.sum(1,keepdims=True); return I.astype(np.uint16),w.astype(np.float32),W
def atlas(V,Fa,N,W=1024,Vd=None):
    at=xatlas.Atlas(); at.add_mesh((V if Vd is None else Vd).astype(np.float32),Fa.astype(np.uint32),N.astype(np.float32)); co=xatlas.ChartOptions(); co.max_iterations=2; co.normal_deviation_weight=1.2; co.max_cost=6.; po=xatlas.PackOptions(); po.resolution=W; po.padding=3; po.bilinear=True; at.generate(co,po)
    vm,fi,uv=at[0]; 0 and print('atlas',at.width,at.height,'islas',at.chart_count,'uso',round(at.utilization if not hasattr(at.utilization,'__len__') else at.utilization[0],2)); k=max(at.width,at.height)
    return vm,fi.astype(np.int32),uv.astype(np.float32)*np.array([at.width/k,at.height/k],np.float32)
def texeles(V,Fa,N,uv,W):
    id_=np.zeros(W*W,np.int32); bar=np.zeros((W*W,3),np.float32); T.raster(F(uv)[1],Fa.ctypes.data_as(ip),len(Fa),W,id_.ctypes.data_as(ip),bar.ctypes.data_as(fp)); ok=np.nonzero(id_>=0)[0]; f=Fa[id_[ok]]; b=bar[ok]; mezcla=lambda A:(A[f]*b[:,:,None]).sum(1) if A.ndim==2 else (A[f]*b).sum(1); mezcla.tri=id_[ok]; return ok,mezcla
def pelos(P,D,L_,frec,pasos=10,sem=1):
    o=np.zeros(len(P),np.float32); a=F(P);b=F(D);c=F(L_); T.pelos(a[1],b[1],c[1],ctypes.c_long(len(P)),ctypes.c_float(frec),pasos,sem,o.ctypes.data_as(fp)); return o
def ruido(P,frec,oct=3,sem=1):
    o=np.zeros(len(P),np.float32); a=F(P); T.ruido(a[1],ctypes.c_long(len(P)),ctypes.c_float(frec),oct,sem,o.ctypes.data_as(fp)); return o
