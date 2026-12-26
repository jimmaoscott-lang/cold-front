from bl import *
import numpy as np,cv2
s=reset();RES=1536
wood=mat('wood',(.10,.045,.02),.35,bump=.1,bs=60);brass=mat('brass',(.55,.36,.12),.28,1);blk=mat('blk',(.014,.014,.015),.22);grn=mat('grnglass',(.01,.10,.045),.15,e=(.05,.55,.22),ek=.35);shin=mat('shin',(.9,.8,.6),.5,e=(1,.78,.48),ek=9);man=mat('manila',(.50,.36,.19),.75,bump=.1,bs=40);pap=mat('pap',(.68,.64,.55),.8);red=mat('redp',(.42,.03,.025),.4);wht=mat('china',(.62,.60,.55),.2);cof=mat('cof',(.02,.009,.004),.08);gls=mat('gls',(.10,.11,.11),.08,.3);lea=mat('leather',(.035,.018,.012),.45,bump=.3,bs=90)
O=[]
# table 3.6 x 2.6, top at z=0. map covers (-1.0..1.0), berlin card at right
def T(x,y,w,d,rot,h,m):O.append(box((x,y,h/2+.0),(w,d,h),m,.002,M.Rotation(rot,4,'Z')))
# lamp
O+=[cyl((-1.42,.92,0),(-1.42,.92,.03),.13,brass,seg=32),cyl((-1.42,.92,.03),(-1.42,.92,.44),.014,brass),torus((-1.42,.92,.035),.115,.014,brass,axis='z') if 0 else cyl((-1.42,.92,.03),(-1.42,.92,.06),.10,brass,.05,32)]
v=[];f=[];n=24
for i,(hh,rr) in enumerate(((0,.115),(.05,.105),(.085,.07),(.10,.02))):
    for sx in(-1,1):pass
prof=[(-.10,0),(-.095,.045),(-.06,.085),(0,.10),(.06,.085),(.095,.045),(.10,0)]
for ix in range(9):
    x=-.23+ix*.0575
    for y,z in prof:v.append((-1.42+x,.92+y*1.05,.42+z))
k=len(prof)
for i in range(8):
    for j in range(k-1):f.append((i*k+j,i*k+j+1,(i+1)*k+j+1,(i+1)*k+j))
f+=[tuple(range(k)),tuple(range(8*k,9*k))[::-1]];O.append(add('shade',v,f,grn,True));O.append(box((-1.42,.92,.425),(.40,.13,.012),shin,0))
# telephone
O+=[box((1.36,.86,.05),(.24,.20,.10),blk,.03,seg=4),box((1.36,.88,.12),(.12,.10,.08),blk,.03,seg=4),cyl((1.25,.89,.185),(1.47,.89,.185),.021,blk),sph((1.245,.89,.172),.044,blk,(.8,1,1)),sph((1.475,.89,.172),.044,blk,(.8,1,1)),cyl((1.36,.765,.060),(1.36,.742,.068),.058,wht,seg=28),cyl((1.36,.744,.0675),(1.36,.740,.0688),.020,blk,seg=20)]
for i in range(10):a=math.radians(20+i*31);cx_=1.36+.040*math.cos(a);q_=.040*math.sin(a);O.append(cyl((cx_,.744+q_*.33,.0675+q_*.94),(cx_,.740+q_*.33,.0688+q_*.94),.0075,blk,seg=10))
# folders, papers
T(-1.42,.05,.32,.44,.18,.012,man);O.append(box((-1.40,.06,.020),(.31,.43,.010),man,.002,M.Rotation(.05,4,'Z')));O.append(box((-1.40,.16,.0262),(.19,.045,.0015),red,0,M.Rotation(.05,4,'Z')));O.append(box((-1.44,-.60,.003),(.30,.40,.004),pap,0,M.Rotation(-.14,4,'Z')));O.append(box((-1.39,-.58,.007),(.30,.40,.003),pap,0,M.Rotation(.09,4,'Z')))
for i in range(12):O.append(box((-1.385+.0*i+(i%3)*.004,-.44-i*.023,.0092),(.20-(i%4)*.022,.005,.0006),blk,0,M.Rotation(.09,4,'Z')))
# mug, ashtray, pencils, magnifier
O+=[cyl((1.50,-.86,0),(1.50,-.86,.10),.045,wht,seg=28),cyl((1.50,-.86,.0985),(1.50,-.86,.1005),.040,cof,seg=28),torus((1.555,-.86,.05),.028,.007,wht),cyl((1.50,-.86,0),(1.50,-.86,.008),.08,wht,seg=28)]
O+=[cyl((-1.20,-1.03,0),(-1.20,-1.03,.03),.085,gls,.10,28),cyl((-1.20,-1.03,.028),(-1.20,-1.03,.031),.075,blk,seg=24)]
for a,b,m_ in(((-.62,-1.13,.008),(-.40,-1.08,.008),red),((-.30,-1.12,.008),(-.10,-1.16,.008),mat('yel',(.55,.33,.03),.4))):O.append(cyl(a,b,.0075,m_,seg=6));d=(V(b)-V(a)).normalized();O.append(cyl(b,tuple(V(b)+d*.022),.0075,man,.0015,6))
O.append(torus((1.18,-.62,.012),.075,.008,brass));
for vv in O[-1].data.vertices:c=vv.co;vv.co=(c.x,-.62+(c.z-.012),.012+(c.y+.62))
O.append(cyl((1.235,-.675,.012),(1.36,-.80,.012),.011,blk));O.append(cyl((1.18,-.62,.010),(1.18,-.62,.014),.073,gls,seg=28))
# table edge, chairs behind
O.append(box((0,0,-.045),(3.60,2.62,.08),wood,.02));
for x in(-.9,0,.9):O.append(box((x,1.95,-.02),(.62,.12,.85),lea,.05,seg=3));O.append(box((x,1.62,-.42),(.62,.6,.14),lea,.05,seg=3))
for vv in []:pass
o=join(O,'room');bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=1.15,island_margin=.002);bpy.ops.object.mode_set(mode='OBJECT')
pl=add('top',[(-1.8,-1.31,.0012),(1.8,-1.31,.0012),(1.8,1.31,.0012),(-1.8,1.31,.0012)],[(0,1,2,3)],mat('white',(.8,.8,.8),.95));u=pl.data.uv_layers.new(name='UVMap')
for i,q in enumerate(((0,0),(1,0),(1,1),(0,1))):u.data[i].uv=q
world((.012,.016,.03),1)
def light(kind,loc,to,c,e,size,spot=100):
    l=bpy.data.lights.new('l',kind);l.color=c;l.energy=e
    if kind=='AREA':l.size=size
    else:l.shadow_soft_size=size
    if kind=='SPOT':l.spot_size=math.radians(spot);l.spot_blend=1
    b=bpy.data.objects.new('l',l);b.location=loc;b.rotation_euler=(V(to)-V(loc)).to_track_quat('-Z','Y').to_euler();bpy.context.collection.objects.link(b)
light('AREA',(0,.15,1.75),(0,0,0),(1,.80,.52),34,.55);light('AREA',(-1.42,.92,.415),(-1.35,.6,0),(1,.76,.44),4.5,.22);light('AREA',(2.6,-1.6,1.6),(0,0,0),(.35,.5,1),9,1.2)
def bake(ob,res,spp,f):
    img=bpy.data.images.new('b'+f,res,res,float_buffer=True)
    for m in ob.data.materials:t=m.node_tree;n=t.nodes.new('ShaderNodeTexImage');n.image=img;t.nodes.active=n
    s.cycles.samples=spp;s.cycles.max_bounces=3;s.render.bake.margin=5;bpy.ops.object.select_all(action='DESELECT');ob.select_set(True);bpy.context.view_layer.objects.active=ob;bpy.ops.object.bake(type='COMBINED')
    a=np.array(img.pixels[:],dtype=np.float32).reshape(res,res,4)[::-1,:,:3];k=np.percentile(a,97);print(f,k);b=(np.sqrt(np.clip(a/k/1.8,0,1))*255).astype(np.uint8);b=cv2.bilateralFilter(cv2.medianBlur(b,3),7,14,4);cv2.imwrite(OUT+'textures/'+f+'.jpg',b[:,:,::-1],[1,93])
bake(pl,640,96,'room_light');bake(o,RES,56,'room')
o.data.materials.clear();o.data.materials.append(bpy.data.materials.new('m_room'));export([o],'room.glb')
