from bl import *
import numpy as np
s=reset();random.seed(4)
blk=mat('black',(.018,.019,.021),.55,bump=.5,bs=900);grn=mat('green',(.085,.105,.075),.6,bump=.25,bs=400);gry=mat('grey',(.07,.075,.08),.5,.2,bump=.2)
alu=mat('alu',(.35,.35,.34),.38,.9);rub=mat('rubber',(.012,.012,.013),.8);red=mat('red',(.35,.02,.015),.35);wht=mat('white',(.5,.48,.42),.4);yel=mat('yel',(.5,.33,.03),.45);lea=mat('leather',(.10,.055,.03),.55,bump=.4,bs=120)
yb=mat('yoke_b',(.02,.02,.022),.35);ya=mat('yoke_a',(.3,.3,.3),.4,.9);yw=mat('yoke_w',(.55,.53,.47),.4)
O=[];D=[]
Y=.80
O+=[box((.5,Y+.015,-.55),(2.3,.03,.72),blk,.004)]
# recessed sub panels
for x,w in((-.02,.62),(.5,.40),(1.02,.62)):O.append(box((x,Y-.004,-.47),(w,.018,.44),gry,.006))
# glareshield, curved lip
n=24;vs=[];fs=[]
pr=[(.97,-.185),(.62,-.178),(.585,-.187),(.58,-.202),(.6,-.212),(.97,-.216)]
for i in range(n+1):
    x=-.66+2.32*i/n;h=.016*math.cos((x+0)*7)*0+.012*(1-((x-.5)/1.16)**4)
    for y,z in pr:vs.append((x,y,z+h))
k=len(pr)
for i in range(n):
    for j in range(k):fs.append((i*k+j,i*k+(j+1)%k,(i+1)*k+(j+1)%k,(i+1)*k+j))
O.append(add('glare',vs,fs,rub,True))
for i in range(27):O.append(sph((-.6+i*.0846,.60,-.186+.011),.0045,alu,seg=6))
def dial(x,z,r,c):
    O.append(torus((x,Y-.016,z),r*1.08,r*.13,blk,n=32));O.append(torus((x,Y-.012,z),r*1.0,r*.05,alu,n=32,k=6))
    for a in range(4):
        q=math.radians(45+90*a);O.append(cyl((x+r*1.3*math.cos(q),Y-.010,z+r*1.3*math.sin(q)),(x+r*1.3*math.cos(q),Y-.017,z+r*1.3*math.sin(q)),r*.085,alu,seg=8))
    # face disc w/ atlas uv
    m=28;v=[(x,Y-.0135,z)]+[(x+r*math.cos(t),Y-.0135,z+r*math.sin(t)) for t in[2*math.pi*i/m for i in range(m)]];f=[(0,i+1,(i+1)%m+1) for i in range(m)]
    o=add('dial',v,f,None);u=o.data.uv_layers.new(name='UVMap')
    for l in o.data.loops:
        p=v[l.vertex_index];u.data[l.index].uv=((c%4+.5+(p[0]-x)/r*.485)/4,1-(c//4+.5-(p[2]-z)/r*.485)/4)
    D.append(o)
    O.append(box((x,Y-.014,z-r*1.52),(r*.9,.003,r*.16),wht if 0 else alu,.001))
R=.062
P=[(-.24,-.325,1),(-.08,-.325,13),(.08,-.325,0),(-.24,-.49,6),(-.08,-.49,3),(.08,-.49,4),(.22,-.325,5),(.22,-.49,12)]
for x,z,c in P:dial(x-.02,z,R,c)
for i in range(3):
    for j,cc in enumerate([(7,7,8),(8,9,9),(10,10,11)]):dial(.385+i*.115,-.305-j*.118,.043,cc[i])
for x,z,c in P:dial(1.04+(x+.02)*.98,z,R,c)
# switches row under dials + placards + warning lamps
for i in range(30):
    x=-.3+i*.055
    if .3<x<.72:continue
    O.append(cyl((x,Y-.012,-.635),(x,Y-.022,-.635),.009,alu,seg=8));O.append(cyl((x,Y-.02,-.635),(x,Y-.05,-.622 if i%3 else -.65),.0035,alu,r2=.005,seg=8))
lamp=mat('lampr',(.4,.02,.01),.2,e=(1,.12,.03),ek=5);lampg=mat('lampg',(.02,.3,.05),.2,e=(.1,1,.3),ek=2.5)
for i in range(3):O.append(sph((.40+i*.05,Y-.012,-.225),.009,lampg));O.append(torus((.40+i*.05,Y-.012,-.225),.011,.003,alu,n=12,k=5))
O.append(sph((.60,Y-.012,-.225),.009,lamp));O.append(torus((.60,Y-.012,-.225),.011,.003,alu,n=12,k=5))
# windshield frame (mirrored about x=.5)
def mir(p):return(1-p[0],p[1],p[2])
B0=(.5,.97,-.19);T0=(.5,.64,.40);B1=(-.50,.80,-.19);T1=(-.36,.47,.40);B2=(-.70,.25,-.19);T2=(-.56,.10,.40);B3=(-.74,-.7,-.19);T3=(-.60,-.7,.40)
O.append(beam(B0,T0,.060,.045,grn,.012));O.append(beam((.5,.93,-.19),(.5,.60,.40),.022,.05,alu,.006))
for f in(lambda p:p,mir):
    b=[f(p) for p in(B0,B1,B2,B3)];t=[f(p) for p in(T0,T1,T2,T3)]
    O.append(beam(b[1],t[1],.062,.05,grn,.012));O.append(beam(b[2],t[2],.055,.05,grn,.012))
    for i in range(3):
        O.append(beam(b[i],b[i+1],.05,.05,grn,.012));O.append(beam(t[i],t[i+1],.055,.07,grn,.014))
        # rivets and inner rubber seal
        for (p,q) in((b[i],b[i+1]),(t[i],t[i+1])):
            p,q=V(p),V(q);L=(q-p).length
            if i<2:
                for r in range(int(L/.055)):
                    c=p+(q-p)*((r+.5)/int(L/.055));c=c+(V((.5 if i==0 else c.x,0,.1))-c).normalized()*.027;O.append(sph(c,.0055,alu,seg=6))
    for i in(1,2):
        for r in range(9):
            c=V(b[i]).lerp(V(t[i]),(r+.5)/9);d=(V((.0 if f(B1)[0]<.5 else 1.0,0,.1))-c).normalized();O.append(sph(c+d*.028,.0055,alu,seg=6))
    # side wall
    x=f((-.76,0,0))[0];O.append(box((x,0,-.6),(.03,1.8,.8),grn,.004));O.append(box((f((-.66,0,0))[0],.2,-.27),(.16,.9,.03),grn,.01))
    for y in(-.1,.15,.4):O.append(box((f((-.735,0,0))[0],y,-.6),(.03,.025,.75),grn,.005))
    O.append(cyl(f((-.70,-.6,-.33)),f((-.70,.7,-.33)),.012,alu));O.append(cyl(f((-.70,-.6,-.37)),f((-.70,.7,-.37)),.008,rub))
    # cockpit flood lamp on wall
    a=f((-.60,.45,-.235));O.append(cyl(a,(a[0]+(.5-a[0])*.05,a[1]+.05,a[2]-.02),.022,rub,seg=14))
# roof + overhead panel
O.append(box((.5,-.1,.50),(2.3,1.5,.06),grn,.01))
O.append(box((.5,.40,.455),(.62,.34,.09),blk,.012,M.Rotation(math.radians(-14),4,'X')))
for r in range(3):
    for i in range(11):
        x=.25+i*.05;y=.29+r*.085;z=.405+.0*(y);z=.4145+(y-.40)*-.249
        O.append(cyl((x,y,z),(x,y+.002,z-.008),.008,alu,seg=8));O.append(cyl((x,y,z-.004),(x,y+.012*(1 if (i*7+r)%3 else -1),z-.032),.003,wht if r==1 else alu,r2=.0045,seg=6))
O.append(box((.5,.235,.413),(.5,.012,.03),red,.004))
# compass on centre post
O.append(sph((.5,.565,.265),.045,blk,(1,.9,.85)));O.append(box((.5,.523,.265),(.055,.006,.028),wht,.004));O.append(cyl((.5,.565,.30),(.5,.60,.37),.008,alu))
# pedestal
O.append(box((.5,.60,-.74),(.34,.50,.50),grn,.02));O.append(box((.5,.56,-.485),(.32,.36,.02),blk,.006,M.Rotation(math.radians(14),4,'X')))
for i in range(4):
    for x0,mm,yy,hh in((.375,wht,.52,.13),(.535,red,.55,.10)):
        x=x0+i*.030;a=(x,yy,-.50);b=(x,yy-.045+.004*((i*3)%4),-.50+hh);O.append(beam(a,b,.007,.016,alu,.002));O.append(sph(b,.0145,mm,(.9,1,1),12))
for x in(.36,.5,.64):O.append(box((x,.56,-.478),(.006,.30,.012),alu,.002,M.Rotation(math.radians(14),4,'X')))
O.append(torus((.31,.55,-.68),.09,.012,rub));O.append(cyl((.33,.55,-.68),(.30,.55,-.68),.02,alu))
# yokes
for X in(0,1.0):
    C=(X,.50,-.47);O.append(cyl((X,.66,-1.1),(X,.58,-.50),.026,ya));O.append(cyl((X,.60,-.47),(X,.49,-.47),.028,ya,seg=20));O.append(sph((X,.487,-.47),.030,yb,(1,.45,1)))
    for a0,a1 in((-62,38),(142,242)):
        O.append(torus((X,.50,-.47),.168,.0155,yb,a0,a1,24,10))
        for a in(a0,a1):q=math.radians(a);O.append(sph((X+.168*math.cos(q),.5,-.47+.168*math.sin(q)),.0165,yb))
    for sx in(-1,1):O.append(beam((X,.5,-.47),(X+sx*.163,.5,-.485),.016,.034,ya,.006));O.append(cyl((X+sx*.165,.483,-.395),(X+sx*.165,.477,-.395),.007,yw,seg=10))
o=join(O,'cockpit');print('polys',len(o.data.polygons))
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT')
o.data.uv_layers.new(name='UVMap') if not o.data.uv_layers else None
bpy.ops.uv.smart_project(angle_limit=1.15,island_margin=.0012);bpy.ops.object.mode_set(mode='OBJECT')
d=join(D,'dials')
RES=2048
img=bpy.data.images.new('bake',RES,RES,float_buffer=True)
for m in o.data.materials:
    t=m.node_tree;n=t.nodes.new('ShaderNodeTexImage');n.image=img;t.nodes.active=n
def light(kind,loc,to,c,e,size=.1,spot=100):
    l=bpy.data.lights.new('l',kind);l.color=c;l.energy=e
    if kind=='AREA':l.size=size
    if kind=='SPOT':l.spot_size=math.radians(spot);l.spot_blend=.8;l.shadow_soft_size=size
    if kind=='POINT':l.shadow_soft_size=size
    b=bpy.data.objects.new('l',l);b.location=loc;b.rotation_euler=(V(to)-V(loc)).to_track_quat('-Z','Y').to_euler();bpy.context.collection.objects.link(b);return b
def bake(f,spp,gain):
    s.cycles.samples=spp;s.render.bake.margin=6;s.cycles.max_bounces=3
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    bpy.ops.object.bake(type='COMBINED');a=np.array(img.pixels[:],dtype=np.float32).reshape(RES,RES,4)[::-1,:,:3];np.save(f,a);print(f,a.mean(),np.percentile(a,99))
d.hide_render=True
# A: interior lamps. dim red floods + soft white dial wash
world((0,0,0),0)
L=[light('SPOT',(-.55,.35,-.20),(.0,.8,-.5),(1,.16,.06),5,.03,95),light('SPOT',(1.55,.35,-.20),(1,.8,-.5),(1,.16,.06),5,.03,95),light('SPOT',(.5,.28,.36),(.5,.62,-.5),(1,.30,.12),6,.03,70)]
for x in(-.02,.5,1.02):L.append(light('AREA',(x,.70,-.225),(x,.80,-.6),(1,.72,.42),.55,.2))
L.append(light('POINT',(.5,-.5,.2),(0,0,0),(1,.45,.2),.7,.2))
bake('bakeA.npy',72,1)
for l in L:bpy.data.objects.remove(l)
# B: outside light through the glass (sky)
gl=light('AREA',(.5,1.6,.55),(.5,.0,-.1),(1,1,1),30,1.6);g2=light('AREA',(-1.6,.4,.5),(0,.2,-.3),(1,1,1),9,.9);g3=light('AREA',(2.6,.4,.5),(1,.2,-.3),(1,1,1),9,.9)
bake('bakeB.npy',72,1)
# split yoke faces
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='DESELECT');bpy.ops.object.mode_set(mode='OBJECT')
ids=[i for i,m in enumerate(o.data.materials) if m.name.startswith('yoke')]
for p in o.data.polygons:p.select=p.material_index in ids
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.separate(type='SELECTED');bpy.ops.object.mode_set(mode='OBJECT')
yk=[x for x in bpy.context.selected_objects if x is not o][0];yk.name='yokes'
for q in(o,yk,d):q.data.materials.clear();q.data.materials.append(bpy.data.materials.new('m_'+q.name))
export([o,yk,d],'cockpit.glb')
