import sys;sys.path.insert(0,'/root/work')
from bl import *
import numpy as np,cv2
s=reset();world((.75,.85,1),.9);rng=np.random.default_rng(3)
lm=bpy.data.materials.new('leaf');lm.use_nodes=True;t=lm.node_tree;t.nodes.clear();o=t.nodes.new('ShaderNodeOutputMaterial');d=t.nodes.new('ShaderNodeBsdfDiffuse');tr=t.nodes.new('ShaderNodeBsdfTranslucent');mx=t.nodes.new('ShaderNodeMixShader');mx.inputs[0].default_value=.4;oi=t.nodes.new('ShaderNodeNewGeometry');cr=t.nodes.new('ShaderNodeValToRGB');cr.color_ramp.elements[0].color=(.040,.075,.016,1);cr.color_ramp.elements[1].color=(.105,.145,.030,1);t.links.new(oi.outputs['Random Per Island'],cr.inputs[0]);t.links.new(cr.outputs[0],d.inputs[0]);t.links.new(cr.outputs[0],tr.inputs[0]);t.links.new(d.outputs[0],mx.inputs[1]);t.links.new(tr.outputs[0],mx.inputs[2]);t.links.new(mx.outputs[0],o.inputs[0])
bk=mat('bark',(.065,.05,.038),.9)
def tree(seed,H,sp):
    r=np.random.default_rng(seed);tips=[];ob=[]
    def grow(p,d,L,R,lv):
        q=p
        for i in range(4):
            d=(d+V(r.normal(0,.13,3))+V((0,0,.06))).normalized();e=q+d*L/4;ob.append(cyl(q,e,R*(1-i*.14),bk,R*(1-(i+1)*.14),6));q=e
            if lv>=2:tips.append(q.copy())
            if lv<4 and i>0:
                for _ in range(2 if lv else 3):
                    a=r.uniform(0,6.28);u=d.orthogonal().normalized();w=d.cross(u);k=sp*r.uniform(.6,1.1);grow(q,(d+(u*math.cos(a)+w*math.sin(a))*k).normalized(),L*r.uniform(.48,.7),R*.5,lv+1) if r.random()<(1,.85,.6,.45)[lv] else None
    grow(V((0,0,0)),V((0,0,1)),H*.55,H*.022,0)
    v=[];f=[]
    for p in tips:
        for _ in range(int(26000/len(tips))+1):
            c=p+V(r.normal(0,.30,3));a=V(r.normal(0,1,3)).normalized();b=a.orthogonal().normalized();z=r.uniform(.06,.11);i=len(v);v+=[tuple(c-a*z),tuple(c+b*z*.5),tuple(c+a*z),tuple(c-b*z*.5)];f.append((i,i+1,i+2,i+3))
    ob.append(add('lv',v,f,lm));return ob
L=bpy.data.lights.new('s','SUN');L.energy=2.2;L.angle=.05;lo=bpy.data.objects.new('s',L);lo.rotation_euler=(.55,.5,0);bpy.context.collection.objects.link(lo)
s.render.film_transparent=True;s.render.resolution_x=s.render.resolution_y=640;s.cycles.samples=24;s.view_settings.view_transform='Standard'
c=bpy.data.cameras.new('c');c.type='ORTHO';co=bpy.data.objects.new('c',c);bpy.context.collection.objects.link(co);s.camera=co;T=[]
for i,(sd,H,sp) in enumerate([(1,7,.75),(5,8.5,.55),(9,6.5,.95)]):
    ob=tree(sd,H,sp);top=max((o.matrix_world@V(b)).z for o in ob for b in o.bound_box);xs=[(o.matrix_world@V(b)).x for o in ob for b in o.bound_box];w=max(top,2*max(map(abs,xs)))*1.02;c.ortho_scale=w;co.location=(0,-30,w/2);co.rotation_euler=(math.pi/2,0,0);s.render.filepath=f'/root/work/tree{i}.png';bpy.ops.render.render(write_still=True);T.append(cv2.imread(s.render.filepath,-1));print('tree',i,round(top,1),round(w,1))
    for o in ob:bpy.data.objects.remove(o)
I=np.hstack(T).astype(np.float32);a=I[...,3:]/255;rgb=I[...,:3]
# spread leaf colour into the empty part so edges do not go dark
k=a[...,0];b=cv2.GaussianBlur(rgb*(k[...,None]>.5),(0,0),9);w=cv2.GaussianBlur((k>.5).astype(np.float32),(0,0),9)[...,None];rgb=np.where(k[...,None]>.5,rgb,b/(w+1e-3));I=np.dstack([np.clip(rgb,0,255),I[...,3]]).astype(np.uint8);I=cv2.resize(I,(1536,512),interpolation=cv2.INTER_AREA);cv2.imwrite(OUT+'textures/leafy.png',I)
bg=np.full((512,1536,3),(200,150,110),np.float32);q=I[...,3:]/255.;cv2.imwrite('/root/work/leafy.jpg',bg*(1-q)+I[...,:3]*q)
