# exporta_m.py [items...|todos] -> soc/muebles/<id>.json : malla, colores por indice, clase de material, oclusion horneada y sombra de apoyo
import sys; ARG=sys.argv[1:]; sys.argv=sys.argv[:1]
from muebles import *; import muebles,time,io,gzip,base64,os
from PIL import Image,ImageFilter
CL=['ma','te','ce','me','ho','pa','es','hj']; PARED={'cuadro_huella','cuadro_hueso','cuadro_paisaje','espejo_pared','reloj','estante','guirnalda','banderines','repisa_copas','ventana'}; SIN=lambda n:n.startswith('g_') or n in('x_tabla','x_bambu','x_varita','x_brazo','x_lanza','x_guitarra','x_tapa','x_almohada')
D='/home/claude/g3d/soc/muebles/'; os.makedirs(D,exist_ok=True)
esc.render.engine='CYCLES'; esc.cycles.device='CPU'; esc.cycles.use_denoising=False; w=bpy.data.worlds.new('w'); esc.world=w; esc.render.threads_mode='AUTO'
def sel(L):
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in L]; bpy.context.view_layer.objects.active=L[0]
def imagen(o,W,spp,dist):
    im=bpy.data.images.new('AO',W,W,alpha=True,float_buffer=True)
    for m in o.data.materials:
        n=m.node_tree.nodes; t=n.get('ao') or n.new('ShaderNodeTexImage'); t.name='ao'; t.image=im; n.active=t
        for k in n: k.select=(k==t)
    w.light_settings.distance=dist; sel([o]); esc.cycles.samples=spp; bpy.ops.object.bake(type='AO',margin=4,margin_type='EXTEND',use_clear=True); a=np.empty(W*W*4,np.float32); im.pixels.foreach_get(a); bpy.data.images.remove(im); return a.reshape(W,W,4)
def orientar(o,pared):
    if o.get('hoja'): return      # las hojitas ya miran para afuera
    me=o.data; bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    if o.get('mira') or o.get('desde'):
        if o.get('mira'): x,y,z=o['mira']; k=sum(f.calc_area()*f.normal.dot(Vector((x,-z,y))) for f in bm.faces)
        else: x,y,z=o['desde']; k=sum(f.calc_area()*f.normal.dot(f.calc_center_median()-Vector((x,-z,y))) for f in bm.faces)
        if k<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
        bm.to_mesh(me); bm.free(); return
    if any(len(e.link_faces)==1 for e in bm.edges):
        ar=sum(f.calc_area() for f in bm.faces)+1e-12; su=Vector((0,0,0))
        for f in bm.faces: su+=f.normal*f.calc_area()
        if su.length/ar>.55 and not o.get('hoja'):
            a=Vector((0,-1,.15)) if pared else Vector((0,-.55,.83))
            if su.dot(a)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
        elif not o.get('hoja'):     # tubos y campanas: que miren para afuera
            c=Vector((0,0,0))
            for f in bm.faces: c+=f.calc_center_median()*f.calc_area()
            c/=ar
            if sum(f.calc_area()*f.normal.dot(f.calc_center_median()-c) for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    if o.get('dentro'): bmesh.ops.reverse_faces(bm,faces=bm.faces)
    bm.to_mesh(me); bm.free()
def tri(L):   # vidrio y lo que brilla: solo puntos, normales y color
    V=[];F=[];C=[];N=[];n=0
    for o in L:
        m=o.data; m.calc_loop_triangles(); v=np.array([x.co[:] for x in m.vertices],np.float32); q=np.array([x.normal[:] for x in m.vertices],np.float32); f=np.array([t.vertices[:] for t in m.loop_triangles]); V.append(np.c_[v[:,0],v[:,2],-v[:,1]]); N.append(np.c_[q[:,0],q[:,2],-q[:,1]]); F.append(f+n); C+=[o['c']]*len(v); n+=len(v)
    return np.concatenate(V),np.concatenate(F),np.concatenate(N),C
def webp(a,q): b=io.BytesIO(); Image.fromarray(a).save(b,'WEBP',quality=q,method=6); return base64.b64encode(b.getvalue()).decode()
def uno(n):
    t0=time.time(); random.seed(11); [bpy.data.objects.remove(o) for o in list(bpy.data.objects)]; OBJ.clear(); muebles.I[n](); pared=n in PARED
    for o in OBJ: orientar(o,pared)
    G={}
    for o in OBJ: G.setdefault(o['g'],[]).append(o)
    P0=[o for g in CL for o in G.get(g,[])]; bs=b''; J={}
    def mete(k,x):
        nonlocal bs
        x=np.ascontiguousarray(x); J[k]=[len(bs),x.size]; bs+=x.tobytes(); bs+=b'\0'*((-len(bs))%4)
    for o in P0: a=o.data.attributes.new('cla','INT','FACE'); a.data.foreach_set('value',[7 if o['g']=='ho' and (o.get('hoja') or o.get('lam')) else CL.index(o['g'])]*len(o.data.polygons))
    for g in('vi','em'):
        for o in G.get(g,[]): o.hide_render=True; o.visible_shadow=False
    sel(P0); bpy.ops.object.join(); C=bpy.context.view_layer.objects.active; me=C.data
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode='OBJECT'); me.uv_layers.new(name='l'); me.uv_layers.active_index=0
    co=np.empty(len(me.vertices)*3,np.float32); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); nl=len(me.loops); vi=np.empty(nl,np.int32); me.loops.foreach_get('vertex_index',vi); T3=co[vi].reshape(-1,3,3); area=float(np.linalg.norm(np.cross(T3[:,1]-T3[:,0],T3[:,2]-T3[:,0]),axis=1).sum()/2); W=192 if area<.35 or SIN(n) else 256 if area<2.6 else 384
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=rad(62),island_margin=0.0,area_weight=.5); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,scale=True,margin_method='FRACTION',margin=1.6/W); bpy.ops.object.mode_set(mode='OBJECT')
    uv=np.empty(nl*2,np.float32); me.uv_layers[0].uv.foreach_get('vector',uv); uv=np.clip(uv.reshape(-1,2),0,1); mi=np.empty(len(me.polygons),np.int32); me.polygons.foreach_get('material_index',mi); cl=np.empty(len(me.polygons),np.int32); me.attributes['cla'].data.foreach_get('value',cl); no=np.array([x.vector[:] for x in me.corner_normals],np.float32); no=np.c_[no[:,0],no[:,2],-no[:,1]]; PP=np.c_[co[:,0],co[:,2],-co[:,1]][vi]
    mn,mx=PP.min(0),PP.max(0); k=.24; piso=None; hoja_=len(G.get('ho',[]))>0
    if not SIN(n):
        x0,x1=mn[0]-k,mx[0]+k; a0,a1=(mn[2]-k,mx[2]+k) if not pared else (mn[1]-k,mx[1]+k); q=[(x0,-a1,-.0008),(x1,-a1,-.0008),(x1,-a0,-.0008),(x0,-a0,-.0008)] if not pared else [(x0,.0008,a0),(x1,.0008,a0),(x1,.0008,a1),(x0,.0008,a1)]
        pm=bpy.data.meshes.new('pi'); pm.from_pydata(q,[],[(0,1,2,3)]); pm.update(); piso=bpy.data.objects.new('pi',pm); col.objects.link(piso); pm.materials.append(mat('#808080')); pm.uv_layers.new(name='l'); pm.uv_layers[0].uv.foreach_set('vector',np.array([0,0,1,0,1,1,0,1],np.float32))
    A=imagen(C,W,72,.60)[...,0]; A=.5+.5*A if SIN(n) else A; h=Image.fromarray((np.clip(A,0,1)*255+.5).astype(np.uint8)[::-1]); h=h.filter(ImageFilter.MedianFilter(3)).filter(ImageFilter.GaussianBlur(.55)); d=dict(v=1,ao=webp(np.array(h),82),W=W)
    if piso:
        S=imagen(piso,96,128,.45)[...,0]; S=Image.fromarray((np.clip(1-S,0,1)*255+.5).astype(np.uint8)[::-1]).filter(ImageFilter.GaussianBlur(.8)); d['sp']=[round(float(v),4) for v in(x0,x1,a0,a1)]; from orillas import orilla; d['so']=orilla(webp(np.array(S),95),d['sp']); d['sf']=1
    cols=[]; mp=[]; 
    for m in me.materials:
        c=m.name.split('.')[0]; cols.append(c) if c not in cols else None; mp.append(cols.index(c))
    mp=np.array(mp); E=float(np.abs(PP).max())*1.0001; q=np.c_[np.round(PP/E*32767).astype(np.int32),np.round(uv*65535).astype(np.int32),np.round(np.clip(no,-1,1)*127).astype(np.int32),np.repeat(mp[mi],3)[:,None],np.repeat(cl,3)[:,None]]; u,inv=np.unique(q,axis=0,return_inverse=True); f=inv.ravel(); _,pri=np.unique(f,return_index=True); vj=f[np.sort(pri)]; nu=np.empty(len(u),np.int64); nu[vj]=np.arange(len(vj)); inv=nu[f]; u=u[vj]; assert len(u)<65536,(n,len(u))
    mete('pos',u[:,:3].astype('i2')); mete('uv',u[:,3:5].astype('u2')); mete('nor',np.c_[u[:,5:8],np.zeros(len(u),int)].astype('i1')); mete('cc',u[:,8:10].astype('u1')); mete('idx',np.diff(inv,prepend=0).astype('i4'))
    for g in('vi','em'):
        if g in G:
            V,F,N,Cc=tri(G[g]); cs=list(dict.fromkeys(Cc)); mete(g+'P',np.round(V/E*32767).clip(-32767,32767).astype('i2')); mete(g+'N',np.c_[np.round(N*127),np.zeros(len(N))].astype('i1')); mete(g+'C',np.array([cs.index(c) for c in Cc],'u1')); mete(g+'I',F.astype('u2')); d[g]=cs
    d.update(q=J,E=E,cols=cols,caja=[round(float(x),4) for x in(*mn,*mx)],bin=base64.b64encode(gzip.compress(bs,9)).decode()); s=json.dumps(d,separators=(',',':')); open(D+n+'.json','w').write(s); print(f'{n:15} pts {len(u):6} tri {len(inv)//3:6} area {area:.2f} W{W} {len(s)//1024:4} KB  {time.time()-t0:.1f}s  caja {d["caja"]}',flush=True)
L=list(muebles.I) if ARG==['todos'] else ARG
if ARG==['conhojas']:
    L=[]
    for n in muebles.I:
        [bpy.data.objects.remove(o) for o in list(bpy.data.objects)]; OBJ.clear(); random.seed(11); muebles.I[n]()
        if any(o['g']=='ho' and (o.get('hoja') or o.get('lam')) for o in OBJ): L.append(n)
    print('con hojas:',L,flush=True)
for n in L:
    try: uno(n)
    except Exception as e: import traceback; print('FALLA',n,repr(e)[:300]); traceback.print_exc(limit=3)
