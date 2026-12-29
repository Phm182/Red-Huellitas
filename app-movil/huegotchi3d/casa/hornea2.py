# hornea2.py <lugar> <ancho> <muestras>  -> h_<lugar>/{malla.npz,luz_resto.npy,luz_piso.npy,sueltos.npz}
import sys,importlib,os; L_=sys.argv[1]; W=int(sys.argv[2]); spp=int(sys.argv[3]); sys.argv=sys.argv[:1]
lug=importlib.import_module(L_); from luz2 import *; import luz2
SAL='h_'+L_+'/'; os.makedirs(SAL,exist_ok=True); EXT=CFG.get('exterior'); X0,X1,Z0,Z1=[getattr(lug,k) for k in('X0','X1','Z0','Z1')]
def sel(os_):
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in os_]; bpy.context.view_layer.objects.active=os_[0]
def hornear(o,W,spp):
    im=bpy.data.images.new('L',W,W,alpha=True,float_buffer=True)
    for m in o.data.materials:
        n=m.node_tree.nodes; t=n.new('ShaderNodeTexImage'); t.image=im; n.active=t
        for k in n: k.select=(k==t)
    sel([o]); esc.cycles.samples=spp; esc.cycles.use_denoising=False; t0=time.time(); bpy.ops.object.bake(type='DIFFUSE',pass_filter={'DIRECT','INDIRECT'},margin=6,margin_type='EXTEND',use_clear=True); a=np.empty(W*W*4,np.float32); im.pixels.foreach_get(a); print(L_,'horneado',W,spp,'spp',round(time.time()-t0,1),'s',flush=True); return a.reshape(W,W,4)[...,:3]
def por_punto(o,spp):
    m=o.data; at=m.color_attributes.new('luz','FLOAT_COLOR','POINT'); m.color_attributes.active_color=at; esc.render.bake.target='VERTEX_COLORS'; sel([o]); esc.cycles.samples=spp; esc.cycles.use_denoising=False; t0=time.time(); bpy.ops.object.bake(type='COMBINED',pass_filter={'DIRECT','INDIRECT','DIFFUSE','TRANSMISSION'},target='VERTEX_COLORS'); esc.render.bake.target='IMAGE_TEXTURES'
    a=np.empty(len(m.vertices)*4,np.float32); m.color_attributes['luz'].data.foreach_get('color',a); print(L_,'por punto',len(m.vertices),round(time.time()-t0,1),'s max',round(float(a.max()),2),flush=True); return a.reshape(-1,4)[:,:3]
luces(); 
if EXT: esc.cycles.diffuse_bounces=3; esc.cycles.max_bounces=4
# la luz se calcula del lado de la normal. Lo cerrado (esferas, floreros, perillas) mira para afuera; lo abierto y chato (acolchado, sendero, cortinas), hacia el centro
CEN=Vector((0,-.4,1.0)); nf_=0
for o in OBJ:
    if o.get('hoja') or o['g'] in('fuera','emi'): continue
    me=o.data; bm=bmesh.new(); bm.from_mesh(me)
    if any(len(e.link_faces)==1 for e in bm.edges):
        ar=sum(f.calc_area() for f in bm.faces)+1e-12; su=Vector((0,0,0))
        for f in bm.faces: su+=f.normal*f.calc_area()
        if su.length/ar>.30: s=sum(f.calc_area()*f.normal.dot((CEN-f.calc_center_median()).normalized()) for f in bm.faces)      # chato
        else:
            c=Vector((0,0,0))
            for f in bm.faces: c+=f.calc_center_median()*f.calc_area()
            c/=ar; s=sum(f.calc_area()*f.normal.dot(f.calc_center_median()-c) for f in bm.faces)
        if s<0: bmesh.ops.reverse_faces(bm,faces=bm.faces); bm.to_mesh(me); nf_+=1
    bm.free()
print(L_,'dadas vuelta',nf_,flush=True)
def de_lejos(os_):   # lo del fondo: luz por formula, sin sombras (son objetos chicos y pegados entre si)
    S_=np.array(CFG['sol'],float); S_/=np.linalg.norm(S_); sc=np.array(CFG['solC'])*CFG['solE']; ci=np.array(CFG['cieloC'])*CFG['cieloE']; VV=[];FF=[];LL=[];n=0
    for o in os_:
        m=o.data; m.calc_loop_triangles(); al=np.array(lin(o['c'])); v=np.array([x.co[:] for x in m.vertices],np.float32); v=np.c_[v[:,0],v[:,2],-v[:,1]]
        if len(m.polygons) and m.polygons[0].use_smooth: q=np.array([x.normal[:] for x in m.vertices],np.float32); q=np.c_[q[:,0],q[:,2],-q[:,1]]; f=np.array([t.vertices[:] for t in m.loop_triangles])
        else: ti=np.array([t.vertices[:] for t in m.loop_triangles]); q=np.array([t.normal[:] for t in m.loop_triangles],np.float32); q=np.repeat(np.c_[q[:,0],q[:,2],-q[:,1]],3,0); v=v[ti.ravel()]; f=np.arange(len(v)).reshape(-1,3)
        E=np.maximum(q@S_,0)[:,None]*sc/math.pi+(.60+.40*q[:,1:2])*ci+.10*np.maximum(-q[:,1:2],0)*sc/math.pi; VV.append(v); FF.append(f+n); LL.append(E*al); n+=len(v)
    for cp in COPAS:
        v,f,q,tn=copa_lejos(*cp); al=np.array(lin(cp[6])); E=np.maximum(q@S_,0)[:,None]*sc/math.pi+(.60+.40*q[:,1:2])*ci; VV.append(v); FF.append(f+n); LL.append(E*al*tn[:,None]); n+=len(v)
    return np.concatenate(VV),np.concatenate(FF),np.concatenate(LL).astype(np.float32)
G={}
for o in OBJ: G.setdefault(o['g'],[]).append(o)
GR=[g for g in('atras','izq','der','frente') if g in G]; T=sum((G[g] for g in GR),[])
for o in T:
    n=len(o.data.polygons); a=o.data.attributes.new('grupo','INT','FACE'); a.data.foreach_set('value',[GR.index(o['g'])]*n); a=o.data.attributes.new('den','FLOAT','FACE'); a.data.foreach_set('value',[o['den']]*n)
sel(T); bpy.ops.object.join(); C=bpy.context.view_layer.objects.active; me=C.data; print(L_,'unido',len(me.polygons),flush=True)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode='OBJECT'); me.uv_layers.new(name='luz'); me.uv_layers.active_index=0
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=rad(58),island_margin=0.0,area_weight=.6); bpy.ops.object.mode_set(mode='OBJECT')
nl=len(me.loops); uv=np.empty(nl*2,np.float32); me.uv_layers[0].uv.foreach_get('vector',uv); uv=uv.reshape(-1,2); nf=len(me.polygons); den=np.empty(nf,np.float32); me.attributes['den'].data.foreach_get('value',den); tot=np.empty(nf,np.int32); me.polygons.foreach_get('loop_total',tot); assert (tot==3).all(); uv*=np.repeat(den,3)[:,None]
if EXT:   # en la plaza y el parque, lo que esta lejos no necesita tanta resolucion
    P=np.empty(len(me.vertices)*3,np.float32); me.vertices.foreach_get('co',P); P=P.reshape(-1,3); vi=np.empty(nl,np.int32); me.loops.foreach_get('vertex_index',vi); d=np.hypot(P[vi,0],P[vi,1]).reshape(-1,3).mean(1)
me.uv_layers[0].uv.foreach_set('vector',uv.ravel())
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,scale=True,margin_method='FRACTION',margin=2.6/W); bpy.ops.object.mode_set(mode='OBJECT')
u2=np.empty(nl*2,np.float32); me.uv_layers[0].uv.foreach_get('vector',u2); uv=u2.reshape(-1,2)
P=np.empty(len(me.vertices)*3,np.float32); me.vertices.foreach_get('co',P); P=P.reshape(-1,3); P=np.c_[P[:,0],P[:,2],-P[:,1]]; vi=np.empty(nl,np.int32); me.loops.foreach_get('vertex_index',vi); mi=np.empty(nf,np.int32); me.polygons.foreach_get('material_index',mi); gr=np.empty(nf,np.int32); me.attributes['grupo'].data.foreach_get('value',gr)
cols=np.array([[int(m.name[1:][i:i+2],16) for i in(0,2,4)] for m in me.materials],np.uint8)
e1=uv[1::3]-uv[0::3]; e2=uv[2::3]-uv[0::3]; print(L_,'uso del atlas',round(float(np.abs(e1[:,0]*e2[:,1]-e1[:,1]*e2[:,0]).sum()/2),3),flush=True)
np.savez_compressed(SAL+'malla.npz',P=P,vi=vi,uv=uv,mi=mi,gr=gr,cols=cols,grupos=np.array(GR))
LU=hornear(C,W,spp); np.save(SAL+'luz_resto.npy',LU.astype(np.float16))
S={}
def tri(o): m=o.data; m.calc_loop_triangles(); v=np.empty(len(m.vertices)*3,np.float32); m.vertices.foreach_get('co',v); v=v.reshape(-1,3); f=np.empty(len(m.loop_triangles)*3,np.int32); m.loop_triangles.foreach_get('vertices',f); return np.c_[v[:,0],v[:,2],-v[:,1]],f.reshape(-1,3)
if 'lejos' in G: S['lejosV'],S['lejosF'],S['lejosL']=de_lejos(G['lejos'])
for g in [g for g in G if g.startswith('h_')]:
    sel(G[g]); 
    if len(G[g])>1: bpy.ops.object.join()
    o=bpy.context.view_layer.objects.active; S[g+'L']=por_punto(o,40); S[g+'V'],S[g+'F']=tri(o)
for o in G.get('alfombra',[]): o.hide_render=True
pi=G['piso'][0]; m=pi.data; m.uv_layers.new(name='luz'); V=np.array([m.vertices[l.vertex_index].co[:] for l in m.loops]); m.uv_layers[0].uv.foreach_set('vector',np.c_[(V[:,0]-(X0-.02))/(X1-X0+.02),1-((-V[:,1])-Z0)/(Z1-Z0)].astype(np.float32).ravel()); LU=hornear(pi,1536 if EXT and X1>5 else 1024,int(spp*1.5)); np.save(SAL+'luz_piso.npy',LU.astype(np.float16))
for g in('emi','fuera'):
    VV=[];FF=[];CC=[];n=0
    for o in G.get(g,[]): v,f=tri(o); VV.append(v); FF.append(f+n); CC.append(np.repeat([[int(o['c'][1:][i:i+2],16) for i in(0,2,4)]],len(v),0)); n+=len(v)
    if VV: S[g+'V'],S[g+'F'],S[g+'C']=np.concatenate(VV),np.concatenate(FF),np.concatenate(CC)
np.savez_compressed(SAL+'sueltos.npz',**S); import json; json.dump(dict(X0=X0-.02,AX=X1-X0+.02,Z0=Z0,AZ=Z1-Z0,sol=list(CFG['sol']),ext=int(bool(EXT))),open(SAL+'datos.json','w')); print(L_,'LISTO',flush=True)
