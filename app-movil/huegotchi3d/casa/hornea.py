from luz import *
import gzip,base64,io,os
from PIL import Image as Im
import pyoidn
def sel(os_):
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in os_]; bpy.context.view_layer.objects.active=os_[0]
def limpia(a):
    from pyoidn import denoise
    return a
def oidn(rgb):
    import pyoidn as P
    d=P.Device(); d.commit(); h,w=rgb.shape[:2]; f=P.Filter(d,'RTLightmap'); s=np.ascontiguousarray(rgb.astype(np.float32)); o=np.zeros_like(s)
    f.set_image(P.OIDN_IMAGE_COLOR,s,P.OIDN_FORMAT_FLOAT3,w,h); f.set_image(P.OIDN_IMAGE_OUTPUT,o,P.OIDN_FORMAT_FLOAT3,w,h); f.commit(); f.execute(); return o
def hornear(o,W,spp):
    im=bpy.data.images.new('L',W,W,alpha=True,float_buffer=True)
    for m in o.data.materials:
        n=m.node_tree.nodes; t=n.new('ShaderNodeTexImage'); t.image=im; n.active=t
        for k in n: k.select=(k==t)
    sel([o]); esc.cycles.samples=spp; esc.cycles.use_denoising=False; t0=time.time(); bpy.ops.object.bake(type='DIFFUSE',pass_filter={'DIRECT','INDIRECT'},margin=6,margin_type='EXTEND',use_clear=True); a=np.empty(W*W*4,np.float32); im.pixels.foreach_get(a); print('horneado',W,spp,'spp',round(time.time()-t0,1),'s',flush=True); return a.reshape(W,W,4)[...,:3]
if __name__=='__main__':
    luces(); G={g:[o for o in OBJ if o['g']==g] for g in('atras','izq','der','frente','techo','piso','alfombra','emi','fuera')}
    # une todo lo quieto en una malla con su color y su pared
    T=sum((G[g] for g in('atras','izq','der','frente')),[]); sello=[]
    for o in T:
        n=len(o.data.polygons); a=o.data.attributes.new('grupo','INT','FACE'); a.data.foreach_set('value',[('atras','izq','der','frente').index(o['g'])]*n); a=o.data.attributes.new('den','FLOAT','FACE'); a.data.foreach_set('value',[o['den']]*n)
    sel(T); bpy.ops.object.join(); C=bpy.context.view_layer.objects.active; me=C.data; print('unido',len(me.polygons),flush=True)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode='OBJECT'); me.uv_layers.new(name='luz'); me.uv_layers.active_index=0
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=rad(58),island_margin=0.0,area_weight=.6); bpy.ops.object.mode_set(mode='OBJECT')
    nl=len(me.loops); uv=np.empty(nl*2,np.float32); me.uv_layers[0].uv.foreach_get('vector',uv); uv=uv.reshape(-1,2); nf=len(me.polygons); den=np.empty(nf,np.float32); me.attributes['den'].data.foreach_get('value',den); tot=np.empty(nf,np.int32); me.polygons.foreach_get('loop_total',tot); assert (tot==3).all(); uv*=np.repeat(den,3)[:,None]; me.uv_layers[0].uv.foreach_set('vector',uv.ravel())
    W=int(sys.argv[1]) if len(sys.argv)>1 else 1024; spp=int(sys.argv[2]) if len(sys.argv)>2 else 32
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,scale=True,margin_method='FRACTION',margin=3.2/W); bpy.ops.object.mode_set(mode='OBJECT')
    me.uv_layers[0].uv.foreach_get('vector',uv.ravel()) ; u2=np.empty(nl*2,np.float32); me.uv_layers[0].uv.foreach_get('vector',u2); uv=u2.reshape(-1,2)
    P=np.empty(len(me.vertices)*3,np.float32); me.vertices.foreach_get('co',P); P=P.reshape(-1,3); P=np.c_[P[:,0],P[:,2],-P[:,1]]; vi=np.empty(nl,np.int32); me.loops.foreach_get('vertex_index',vi); mi=np.empty(nf,np.int32); me.polygons.foreach_get('material_index',mi); gr=np.empty(nf,np.int32); me.attributes['grupo'].data.foreach_get('value',gr)
    cols=np.array([[int(m.name[1:][i:i+2],16) for i in(0,2,4)] for m in me.materials],np.uint8)
    # area usada de la textura
    e1=uv[1::3]-uv[0::3]; e2=uv[2::3]-uv[0::3]; print('uso del atlas',round(float(np.abs(e1[:,0]*e2[:,1]-e1[:,1]*e2[:,0]).sum()/2),3),flush=True)
    np.savez_compressed('malla.npz',P=P,vi=vi,uv=uv,mi=mi,gr=gr,cols=cols)
    L=hornear(C,W,spp); np.save('luz_resto.npy',L.astype(np.float16))
    # piso: proyeccion directa, sin la alfombra encima
    for o in G['alfombra']: o.hide_render=True
    pi=G['piso'][0]; m=pi.data; m.uv_layers.new(name='luz'); V=np.array([m.vertices[l.vertex_index].co[:] for l in m.loops]); q=np.c_[(V[:,0]-(X0-.02))/(X1-X0+.02),1-((-V[:,1])-Z0)/(Z1-Z0)].astype(np.float32); m.uv_layers[0].uv.foreach_set('vector',q.ravel()); L=hornear(pi,1024,int(spp*1.5)); np.save('luz_piso.npy',L.astype(np.float16))
    # sueltos: pantalla de la lampara y jardin
    S={}
    for g in('emi','fuera'):
        VV=[];FF=[];CC=[];n=0
        for o in G[g]:
            m=o.data; m.calc_loop_triangles(); v=np.array([x.co[:] for x in m.vertices],np.float32); v=np.c_[v[:,0],v[:,2],-v[:,1]]; f=np.array([t.vertices[:] for t in m.loop_triangles]); VV.append(v); FF.append(f+n); CC.append(np.repeat([[int(o['c'][1:][i:i+2],16) for i in(0,2,4)]],len(v),0)); n+=len(v)
        S[g+'V'],S[g+'F'],S[g+'C']=np.concatenate(VV),np.concatenate(FF),np.concatenate(CC)
    np.savez_compressed('sueltos.npz',**S)
