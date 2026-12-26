import bpy,bmesh,math,random,sys,os
from mathutils import Vector as V, Matrix as M
OUT='/home/claude/cold-front/'
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True);s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.device='CPU';s.cycles.samples=48;s.world=bpy.data.worlds.new('w');s.world.use_nodes=True;return s
def world(c,k):
    b=[n for n in bpy.context.scene.world.node_tree.nodes if n.type=='BACKGROUND'][0];b.inputs[0].default_value=(*c,1);b.inputs[1].default_value=k
def mat(n,c,r=.6,m=0,e=None,ek=0,bump=0,bs=300):
    a=bpy.data.materials.get(n)
    if a:return a
    a=bpy.data.materials.new(n);a.use_nodes=True;t=a.node_tree;p=[x for x in t.nodes if x.type=='BSDF_PRINCIPLED'][0];p.inputs['Base Color'].default_value=(*c,1);p.inputs['Roughness'].default_value=r;p.inputs['Metallic'].default_value=m
    if e:p.inputs['Emission Color'].default_value=(*e,1);p.inputs['Emission Strength'].default_value=ek
    if bump:
        nz=t.nodes.new('ShaderNodeTexNoise');nz.inputs['Scale'].default_value=bs;bu=t.nodes.new('ShaderNodeBump');bu.inputs['Strength'].default_value=bump;bu.inputs['Distance'].default_value=.002;co=t.nodes.new('ShaderNodeTexCoord');t.links.new(co.outputs['Object'],nz.inputs['Vector']);t.links.new(nz.outputs[0],bu.inputs['Height']);t.links.new(bu.outputs[0],p.inputs['Normal'])
        n2=t.nodes.new('ShaderNodeTexNoise');n2.inputs['Scale'].default_value=9;n2.inputs['Detail'].default_value=8;mx=t.nodes.new('ShaderNodeMix');mx.data_type='RGBA';mx.inputs[6].default_value=(*[q*.55 for q in c],1);mx.inputs[7].default_value=(*[min(1,q*1.5) for q in c],1);t.links.new(co.outputs['Object'],n2.inputs['Vector']);t.links.new(n2.outputs[0],mx.inputs[0]);t.links.new(mx.outputs[2],p.inputs['Base Color'])
    return a
def add(n,vs,fs,m,smooth=False):
    me=bpy.data.meshes.new(n);me.from_pydata(vs,[],fs);me.update();o=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(o)
    if m:me.materials.append(m)
    if smooth:
        for p in me.polygons:p.use_smooth=True
    return o
def bm_obj(n,bm,m,smooth=True):
    me=bpy.data.meshes.new(n);bm.to_mesh(me);bm.free();o=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(o);me.materials.append(m)
    if smooth:
        for p in me.polygons:p.use_smooth=True
    return o
def box(c,s,m,bev=.004,rot=None,seg=2):
    bm=bmesh.new();bmesh.ops.create_cube(bm,size=1);bmesh.ops.scale(bm,vec=s,verts=bm.verts)
    if bev:bmesh.ops.bevel(bm,geom=bm.edges[:],offset=min(bev,min(s)*.45),segments=seg,affect='EDGES')
    if rot:bmesh.ops.transform(bm,matrix=rot,verts=bm.verts)
    bmesh.ops.translate(bm,vec=c,verts=bm.verts);return bm_obj('box',bm,m,False)
def align(a,b):
    d=(V(b)-V(a));return d.length,d.to_track_quat('Z','Y').to_matrix().to_4x4()
def beam(a,b,w,h,m,bev=.008):
    L,R=align(a,b);return box((V(a)+V(b))/2,(w,h,L),m,bev,R)
def cyl(a,b,r,m,r2=None,seg=16):
    L,R=align(a,b);bm=bmesh.new();bmesh.ops.create_cone(bm,cap_ends=True,segments=seg,radius1=r,radius2=r if r2 is None else r2,depth=L);bmesh.ops.transform(bm,matrix=M.Translation((V(a)+V(b))/2)@R,verts=bm.verts);o=bm_obj('cyl',bm,m)
    for p in o.data.polygons:p.use_smooth=len(p.vertices)==4
    return o
def sph(c,r,m,s=(1,1,1),seg=16):
    bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=seg,v_segments=seg//2,radius=r);bmesh.ops.scale(bm,vec=s,verts=bm.verts);bmesh.ops.translate(bm,vec=c,verts=bm.verts);return bm_obj('sph',bm,m)
def torus(c,R,r,m,a0=0,a1=360,n=32,k=8,axis='y'):
    vs=[];fs=[];full=abs(a1-a0)>=360;N=n if full else n+1
    for i in range(N):
        a=math.radians(a0+(a1-a0)*i/n)
        for j in range(k):
            b=2*math.pi*j/k;q=R+r*math.cos(b);vs.append((c[0]+q*math.cos(a),c[1]+r*math.sin(b),c[2]+q*math.sin(a)))
    for i in range(n):
        for j in range(k):fs.append((i*k+j,i*k+(j+1)%k,((i+1)%N)*k+(j+1)%k,((i+1)%N)*k+j))
    return add('tor',vs,fs,m,True)
def join(objs,n):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0];
    if len(objs)>1:bpy.ops.object.join()
    o=bpy.context.view_layer.objects.active;o.name=n;return o
def export(objs,f,**k):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=OUT+'models/'+f,use_selection=True,export_yup=True,export_materials='PLACEHOLDER',**k)
