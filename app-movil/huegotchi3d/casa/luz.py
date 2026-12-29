from casa import *
import time
SOL=np.array((-1.,.60,.36)); SOL/=np.linalg.norm(SOL)
def b(v): return Vector((v[0],-v[2],v[1]))
def luces():
    L=bpy.data.lights.new('sol','SUN'); L.energy=6.5; L.color=(1,.84,.64); L.angle=rad(1.3); o=bpy.data.objects.new('sol',L); col.objects.link(o); o.rotation_euler=(-b(SOL)).to_track_quat('-Z','Y').to_euler()
    w=bpy.data.worlds.new('w'); esc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.80,1,1); w.node_tree.nodes['Background'].inputs[1].default_value=2.6
    def area(n,pos,hacia,sx,sy,e,c):
        L=bpy.data.lights.new(n,'AREA'); L.shape='RECTANGLE'; L.size=sx; L.size_y=sy; L.energy=e; L.color=c; o=bpy.data.objects.new(n,L); col.objects.link(o); o.location=b(pos); o.rotation_euler=b(np.array(hacia,float)).to_track_quat('-Z','Y').to_euler(); o.visible_camera=False; return o
    p=area('portal',(X0-.2,1.16,.75),(1,0,0),2.6,2.3,1,(1,1,1)); p.data.cycles.is_portal=True
    area('cielo',(X0-.25,1.2,.75),(1,-.12,0),2.5,2.2,62,(.80,.90,1)); area('techo',(.2,H-.06,.7),(0,-1,0),3.2,3.0,46,(1,.93,.82))
    for x,y,z in LUZ:
        L=bpy.data.lights.new('l','POINT'); L.energy=7; L.color=(1,.72,.42); L.shadow_soft_size=.05; o=bpy.data.objects.new('l',L); col.objects.link(o); o.location=b((x,y+.09,z))
    for o in OBJ:
        if o['g']=='emi': n=o.data.materials[0].node_tree; e=n.nodes.new('ShaderNodeEmission'); e.inputs[0].default_value=(1,.78,.5,1); e.inputs[1].default_value=3.5; n.links.new(e.outputs[0],[k for k in n.nodes if k.type=='OUTPUT_MATERIAL'][0].inputs[0]); o.visible_shadow=False
        if o['g']=='fuera': o.visible_shadow=False; o.visible_diffuse=False
    c=esc.cycles; esc.render.engine='CYCLES'; c.device='CPU'; c.max_bounces=5; c.diffuse_bounces=5; c.sample_clamp_indirect=4; c.caustics_reflective=c.caustics_refractive=False; esc.render.threads_mode='AUTO'; esc.view_settings.view_transform='AgX'; esc.view_settings.exposure=.2
def foto(sal,de,a,fov=50,W=420,H_=300,spp=24):
    c=bpy.data.cameras.new('c'); c.angle=rad(fov); o=bpy.data.objects.new('c',c); col.objects.link(o); esc.camera=o; o.location=b(de); o.rotation_euler=(b(a)-b(de)).to_track_quat('-Z','Y').to_euler(); r=esc.render; r.resolution_x=W; r.resolution_y=H_; r.resolution_percentage=100; esc.cycles.samples=spp; esc.cycles.use_denoising=True; r.filepath=sal; r.image_settings.file_format='PNG'; bpy.ops.render.render(write_still=True)
if __name__=='__main__':
    luces(); t=time.time(); foto('/tmp/v1.png',(1.6,1.15,3.0),(-.45,.55,-1.2),58); print('1',time.time()-t); foto('/tmp/v2.png',(-1.5,1.3,-1.1),(1.7,.6,1.3),62); print('2',time.time()-t); foto('/tmp/v3.png',(1.9,1.0,.3),(-3,.9,.4),62); print('3',time.time()-t)
    from PIL import Image
    I=[Image.open(f'/tmp/v{i}.png').convert('RGB') for i in(1,2,3)]; S=Image.new('RGB',(I[0].width*3,I[0].height)); [S.paste(a,(i*a.width,0)) for i,a in enumerate(I)]; S.save('prev.jpg',quality=90)
