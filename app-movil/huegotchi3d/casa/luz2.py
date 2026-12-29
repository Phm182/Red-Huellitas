from kit import *
import time
def b(v): return Vector((v[0],-v[2],v[1]))
def luces():
    S=np.array(CFG['sol'],float); S/=np.linalg.norm(S); L=bpy.data.lights.new('sol','SUN'); L.energy=CFG['solE']; L.color=CFG['solC']; L.angle=rad(1.3); o=bpy.data.objects.new('sol',L); col.objects.link(o); o.rotation_euler=(-b(S)).to_track_quat('-Z','Y').to_euler()
    w=bpy.data.worlds.new('w'); esc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(*CFG['cieloC'],1); w.node_tree.nodes['Background'].inputs[1].default_value=CFG['cieloE']
    def area(n,pos,hacia,sx,sy,e,c):
        L=bpy.data.lights.new(n,'AREA'); L.shape='RECTANGLE'; L.size=sx; L.size_y=sy; L.energy=e; L.color=c; o=bpy.data.objects.new(n,L); col.objects.link(o); o.location=b(pos); o.rotation_euler=b(np.array(hacia,float)).to_track_quat('-Z','Y').to_euler(); o.visible_camera=False; return o
    for p in CFG['portales']: area('portal',*p,1,(1,1,1)).data.cycles.is_portal=True
    for a in CFG['areas']: area('a',*a)
    for x,y,z,e_,c in LUZ:
        L=bpy.data.lights.new('l','POINT'); L.energy=e_; L.color=c; L.shadow_soft_size=.05; o=bpy.data.objects.new('l',L); col.objects.link(o); o.location=b((x,y,z))
    for o in OBJ:
        if o['g']=='emi': n=o.data.materials[0].node_tree; e=n.nodes.new('ShaderNodeEmission'); e.inputs[0].default_value=(*lin(o['c']),1); e.inputs[1].default_value=3.5; n.links.new(e.outputs[0],[k for k in n.nodes if k.type=='OUTPUT_MATERIAL'][0].inputs[0]); o.visible_shadow=False
        if o['g']=='fuera': o.visible_shadow=False; o.visible_diffuse=False
    HM={}
    for o in OBJ:     # hojas y flores dejan pasar algo de luz
        if o.get('hoja') or o['g']=='lejos':
            c=o['c']
            if c not in HM:
                m=bpy.data.materials.new('h'+c); m.use_nodes=True; n=m.node_tree; n.nodes.clear(); d=n.nodes.new('ShaderNodeBsdfDiffuse'); t=n.nodes.new('ShaderNodeBsdfTranslucent'); x=n.nodes.new('ShaderNodeMixShader'); s=n.nodes.new('ShaderNodeOutputMaterial'); d.inputs[0].default_value=t.inputs[0].default_value=(*lin(c),1); x.inputs[0].default_value=.42; n.links.new(d.outputs[0],x.inputs[1]); n.links.new(t.outputs[0],x.inputs[2]); n.links.new(x.outputs[0],s.inputs[0]); HM[c]=m
            if o.get('hoja'): o.data.materials[0]=HM[c]
    c=esc.cycles; esc.render.engine='CYCLES'; c.device='CPU'; c.max_bounces=5; c.diffuse_bounces=5; c.transmission_bounces=3; c.sample_clamp_indirect=4; c.caustics_reflective=c.caustics_refractive=False; esc.render.threads_mode='AUTO'; esc.view_settings.view_transform='AgX'; esc.view_settings.exposure=CFG.get('expo',.2)
def foto(sal,de,a,fov=50,W=420,H_=300,spp=24):
    c=bpy.data.cameras.new('c'); c.angle=rad(fov); o=bpy.data.objects.new('c',c); col.objects.link(o); esc.camera=o; o.location=b(de); o.rotation_euler=(b(a)-b(de)).to_track_quat('-Z','Y').to_euler(); r=esc.render; r.resolution_x=W; r.resolution_y=H_; r.resolution_percentage=100; esc.cycles.samples=spp; esc.cycles.use_denoising=True; r.filepath=sal; r.image_settings.file_format='PNG'; bpy.ops.render.render(write_still=True)

def previa(sal,vistas,W=420,H_=300,spp=20):
    from PIL import Image
    luces(); t=time.time(); I=[]
    for i,(de,a,f) in enumerate(vistas): foto(f'/tmp/pv{i}.png',de,a,f,W,H_,spp); I.append(Image.open(f'/tmp/pv{i}.png').convert('RGB'))
    S=Image.new('RGB',(W*len(I),H_)); [S.paste(a,(i*W,0)) for i,a in enumerate(I)]; S.save(sal,quality=90); print(len(OBJ),'obj',sum(len(o.data.polygons) for o in OBJ),'caras',round(time.time()-t,1),'s')
