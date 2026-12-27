import sys;sys.path.insert(0,'/root/work')
from bl import *
import numpy as np
s=reset();world((1,1,1),1.0)
kinds={}
def mk(n,c,k,dirt=.5,wear=0):
    a=bpy.data.materials.new(n);a.use_nodes=True;t=a.node_tree;t.nodes.clear();N=t.nodes.new;L=t.links.new
    out=N('ShaderNodeOutputMaterial');em=N('ShaderNodeEmission');L(em.outputs[0],out.inputs[0]);geo=N('ShaderNodeNewGeometry');sep=N('ShaderNodeSeparateXYZ');L(geo.outputs['Position'],sep.inputs[0])
    nz=N('ShaderNodeTexNoise');nz.inputs['Scale'].default_value=2.2;nz.inputs['Detail'].default_value=8;L(geo.outputs['Position'],nz.inputs['Vector'])
    n2=N('ShaderNodeTexNoise');n2.inputs['Scale'].default_value=40;n2.inputs['Detail'].default_value=4;L(geo.outputs['Position'],n2.inputs['Vector'])
    def mix(a_,b_,f,bt='MIX'):
        m=N('ShaderNodeMix');m.data_type='RGBA';m.blend_type=bt
        for i,x in((6,a_),(7,b_)):
            if isinstance(x,tuple):m.inputs[i].default_value=(*x,1)
            else:L(x,m.inputs[i])
        if isinstance(f,(int,float)):m.inputs[0].default_value=f
        else:L(f,m.inputs[0])
        return m.outputs[2]
    def ma(op,a_,b_,cl=True):
        m=N('ShaderNodeMath');m.operation=op;m.use_clamp=cl
        for i,x in enumerate((a_,b_)):
            if isinstance(x,(int,float)):m.inputs[i].default_value=x
            else:L(x,m.inputs[i])
        return m.outputs[0]
    base=mix(tuple(q*.72 for q in c),tuple(min(1,q*1.28) for q in c),nz.outputs[0]);base=mix(base,tuple(q*.8 for q in c),ma('MULTIPLY',n2.outputs[0],.45))
    # dust from the road, thicker low down
    z=ma('MULTIPLY',ma('SUBTRACT',1.55,sep.outputs[2]),.62);d=ma('MULTIPLY',ma('MULTIPLY',z,ma('MULTIPLY',nz.outputs[0],1.7)),dirt);base=mix(base,(.23,.19,.135),d)
    if wear:
        bv=N('ShaderNodeBevel');bv.samples=8;bv.inputs[0].default_value=.018;dt=N('ShaderNodeVectorMath');dt.operation='DOT_PRODUCT';L(bv.outputs[0],dt.inputs[0]);L(geo.outputs['Normal'],dt.inputs[1]);e=ma('SUBTRACT',.97,dt.outputs['Value']);e=ma('MULTIPLY',ma('MULTIPLY',e,5),ma('SUBTRACT',ma('MULTIPLY',nz.outputs[0],3),1.1));base=mix(base,(.20,.19,.15),ma('MULTIPLY',e,wear))
    ao=N('ShaderNodeAmbientOcclusion');ao.samples=24;ao.inputs['Distance'].default_value=.55;p=ma('POWER',ao.outputs['AO'],1.25);c2=N('ShaderNodeCombineColor');[L(p,c2.inputs[i]) for i in range(3)]
    base=mix(base,c2.outputs[0],.92,'MULTIPLY');L(base,em.inputs[0]);kinds[n]=k;return a
OD=mk('paint',(.105,.105,.052),.4,.55,.5);CV=mk('canvas',(.215,.195,.112),.0,.35);RB=mk('rubber',(.028,.026,.024),.1,.75);DK=mk('dark',(.022,.022,.02),.2,.5);GL=mk('glass',(.03,.04,.045),.9,.12);LP=mk('lamp',(.75,.72,.62),.7,.05);ST=mk('star',(.62,.61,.56),.3,.25);RD=mk('red',(.35,.02,.015),.6,.1);WD=mk('wood',(.17,.125,.07),.05,.4)
P=[]
def A(o):P.append(o);return o
def B(x0,x1,y0,y1,z0,z1,m=OD,bev=.02,rot=None,seg=2):return A(box(((x0+x1)/2,(y0+y1)/2,(z0+z1)/2),(x1-x0,y1-y0,z1-z0),m,bev,rot,seg))
def S(f):
    for k in(-1,1):f(k)
def sheet(prof,xs,m,th=.0,smooth=True):   # profile of (y,z) swept through the x list
    v=[(x,y,z) for x in xs for y,z in prof];n=len(prof);f=[(i*n+j,i*n+j+1,(i+1)*n+j+1,(i+1)*n+j) for i in range(len(xs)-1) for j in range(n-1)];o=add('sh',v,f,m,smooth)
    if th:
        md=o.modifiers.new('s','SOLIDIFY');md.thickness=th;md.offset=0;bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.modifier_apply(modifier='s')
    return A(o)
def loft(R,m,cap=True):
    n=len(R[0]);v=[p for r in R for p in r];f=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(R)-1) for j in range(n)]
    if cap:f+=[tuple(range(n)),tuple(range((len(R)-1)*n,len(R)*n))]
    return A(add('lf',v,f,m,True))
# ---- wheels
def wheel(x,y,sd,m=1):
    r=.44;w=.115;n=26;pr=[(-w*.75,.235),(-w,.29),(-w*1.04,.36),(-w*.9,.415),(-w*.72,r-.008),(0,r),(w*.72,r-.008),(w*.9,.415),(w*1.04,.36),(w,.29),(w*.75,.235)];v=[];f=[]
    for i in range(n):
        a=2*math.pi*i/n
        for a_,q in pr:v.append((x+a_,y+q*math.cos(a),.44+q*math.sin(a)))
    k=len(pr);f=[(i*k+j,i*k+j+1,((i+1)%n)*k+j+1,((i+1)%n)*k+j) for i in range(n) for j in range(k-1)];A(add('t',v,f,RB,True))
    for i in range(n):  # tread lugs, staggered left and right
        for sg in(-1,1):
            a=2*math.pi*(i+(.25 if sg>0 else -.25))/n;c=V((x+sg*w*.50,y+(r+.004)*math.cos(a),.44+(r+.004)*math.sin(a)));A(box(c,(w*.98,.052,.032),RB,0,M.Rotation(a-math.pi/2,4,'X')@M.Rotation(sg*.35,4,'Z')))
    # dished steel rim with lug nuts
    R=[(sd*(-w*.7),.245),(sd*(w*.55),.245),(sd*(w*.72),.225),(sd*(w*.25),.205),(sd*(w*.10),.135),(sd*(w*.55),.10),(sd*(w*.75),.085),(sd*(w*.78),.0)]
    if m<0:R=[(sd*(-w*.7),.245),(sd*(w*.55),.245),(sd*(w*.75),.225),(sd*(-w*.35),.205),(sd*(-w*.45),.12),(sd*(w*.45),.105),(sd*(w*.62),.09),(sd*(w*.65),0)]
    n=18;v=[];
    for a_,q in R:v+=[(x+a_,y+q*math.cos(2*math.pi*i/n),.44+q*math.sin(2*math.pi*i/n)) for i in range(n)]
    A(add('r',v,[(j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i) for j in range(len(R)-1) for i in range(n)],OD,True))
    bx=x+sd*(w*(.14 if m>0 else -.40))
    for i in range(6):a=math.pi/3*i;A(cyl((bx,y+.165*math.cos(a),.44+.165*math.sin(a)),(bx+sd*.028,y+.165*math.cos(a),.44+.165*math.sin(a)),.014,DK,seg=6))
FY,R1,R2=2.12,-1.18,-2.30
S(lambda k:wheel(k*.80,FY,k))
for y in(R1,R2):S(lambda k:(wheel(k*.93,y,k,-1),wheel(k*.675,y,k,-1)))
for y in(FY,R1,R2):A(cyl((-.8,y,.44),(.8,y,.44),.05,DK,seg=10));A(sph((.06,y,.44),.17,DK,(1,.9,1),12))
A(cyl((0,1.6,.62),(.06,R1,.46),.035,DK,seg=8));A(cyl((.06,R1,.46),(.06,R2,.46),.035,DK,seg=8))
S(lambda k:B(k*.40-.035,k*.40+.035,-3.25,3.0,.66,.82,DK,.01))
for y in(-3.1,-1.74,.2,1.2):B(-.4,.4,y-.04,y+.04,.68,.79,DK,0)
S(lambda k:[A(beam((k*.52,R1-.15,.55-.0),(k*.52,R2+.15,.55),.07,.03,DK,0)),A(beam((k*.52,R1-.05,.60),(k*.52,R2+.05,.60),.07,.03,DK,0))])
# ---- hood and nose
def hoodring(y,w,zt,zb,n=11):
    p=[(-w,y,zb)]
    for i in range(n):
        a=math.pi-math.pi*i/(n-1);q=.55;c=math.cos(a);d=math.sin(a);p.append((w*math.copysign(abs(c)**.42,c),y,zt-.17+.17*d**.72))
    return p+[(w,y,zb)]
loft([hoodring(1.22,.585,1.615,.86),hoodring(1.9,.50,1.575,.86),hoodring(2.55,.425,1.53,.86),hoodring(2.68,.415,1.515,.86),hoodring(2.73,.385,1.475,.88)],OD)
A(cyl((0,1.25,1.622),(0,2.68,1.523),.011,OD,seg=6))
S(lambda k:[B(k*(.535-.035*i/2-.0)-.012+k*.02,k*(.535-.035*i/2)+.012+k*.02,1.42+.13*i,1.45+.13*i,1.10,1.33,OD,.006,None,1) for i in range(8)])
S(lambda k:(A(cyl((k*.572,1.33,1.38),(k*.585,1.33,1.44),.012,DK,seg=6)),A(cyl((k*.435,2.48,1.36),(k*.45,2.48,1.42),.012,DK,seg=6))))
B(-.36,.36,2.70,2.735,.92,1.44,DK,.01)
for i in range(9):   # vertical slats
    x=-.32+.08*i;B(x-.012,x+.012,2.725,2.775,.93,1.43-.05*abs(i-4)/4,OD,.005,None,1)
B(-.375,.375,2.72,2.785,.895,.945,OD,.015);B(-.12,.12,2.735,2.76,1.455,1.50,OD,.01)
# brush guard and bumper
B(-1.03,1.03,2.98,3.05,.60,.80,OD,.02);S(lambda k:(B(k*.40-.05,k*.40+.05,2.85,3.0,.63,.79,DK,.01),A(cyl((k*.62,3.05,.70),(k*.62,3.10,.70),.028,DK,seg=8)),A(torus((k*.62,3.13,.70),.045,.013,DK,n=12,k=5,axis='y'))))
for i in range(7):x=-.36+.12*i;A(beam((x,3.0,.79),(x,2.93,1.30),.03,.012,OD,0))
A(beam((-.40,2.93,1.31),(.40,2.93,1.31),.035,.03,OD,.004));A(beam((-.40,2.965,1.05),(.40,2.965,1.05),.03,.015,OD,0))
S(lambda k:A(beam((k*.40,2.93,1.31),(k*.40,2.74,1.36),.02,.012,OD,0)))
# ---- front fenders: one swept sheet, with a rolled outer edge
pr=[(2.98,.86),(2.96,.97),(2.89,1.06),(2.76,1.125),(2.55,1.155),(2.2,1.155),(1.95,1.135),(1.72,1.06),(1.53,.93),(1.40,.76),(1.32,.62),(1.24,.575),(.05,.575)]
def fend(k):
    sheet(pr,[k*.40,k*.70,k*.98,k*1.03,k*1.05],OD,.014)
    n=len(pr);edge=[(k*1.05,y,z) for y,z in pr[:11]];
    v=[];
    for x,y,z in edge:v+=[(x,y,z),(x+k*.002,y,z-.075)]
    A(add('lip',v,[(2*i,2*i+1,2*i+3,2*i+2) for i in range(len(edge)-1)],OD,True))
    B(*sorted((k*.62,k*1.06)),.05,1.26,.545,.60,OD,.012);[A(beam((k*.66,.14+.09*i,.607),(k*1.02,.14+.09*i,.607),.012,.012,DK,0)) for i in range(12)]
    # headlamp in its bucket, with a guard ring
    c=(k*.565,2.70,1.25);A(sph((c[0],c[1]-.03,c[2]),.115,OD,(1,1.15,1),16));A(cyl((c[0],c[1],c[2]),(c[0],c[1]+.065,c[2]),.118,OD,seg=20));A(cyl((c[0],c[1]+.06,c[2]),(c[0],c[1]+.082,c[2]),.102,LP,.085,20));A(cyl((k*.565,2.66,1.13),(k*.565,2.66,1.19),.03,DK,seg=8))
    A(sph((k*.90,2.60,1.20),.038,OD,(1,1.5,1),10));A(cyl((k*.90,2.65,1.20),(k*.90,2.665,1.20),.028,LP,seg=10))
S(fend)
# ---- cab
def cabring(z,w,y0,y1,r=.07,n=4):
    p=[]
    for cx,cy,a0 in((w-r,y1-r,0),(-w+r,y1-r,90),(-w+r,y0+r,180),(w-r,y0+r,270)):
        for i in range(n+1):a=math.radians(a0+90*i/n);p.append((cx+r*math.cos(a),cy+r*math.sin(a),z))
    return p
loft([cabring(.72,.80,.06,1.24),cabring(1.0,.84,.05,1.26),cabring(1.55,.85,.04,1.25),cabring(1.63,.835,.04,1.235)],OD)
loft([cabring(1.62,.80,.075,1.16),cabring(2.16,.765,.095,1.035)],DK,False)   # dark inside
loft([cabring(2.13,.80,.05,1.075),cabring(2.20,.805,.045,1.09,.10),cabring(2.27,.77,.08,1.04,.16),cabring(2.305,.62,.20,.90,.2),cabring(2.315,.30,.42,.7,.12)],OD)
S(lambda k:[A(beam((k*.80,1.205,1.60),(k*.765,1.05,2.17),.06,.055,OD,.01)),A(beam((k*.815,.09,1.60),(k*.78,.09,2.17),.05,.10,OD,.01)),A(beam((k*.83,.62,1.60),(k*.795,.62,2.17),.022,.022,OD,0))])
A(beam((0,1.225,1.60),(0,1.065,2.16),.035,.03,OD,.005));A(beam((-.79,1.215,1.635),(.79,1.215,1.635),.06,.05,OD,.01));A(beam((-.76,1.07,2.125),(.76,1.07,2.125),.05,.04,OD,.01))
def pane(p):A(add('g',p,[(0,1,2,3)],GL))
S(lambda k:pane([(k*.03,1.212,1.655),(k*.76,1.200,1.655),(k*.735,1.075,2.11),(k*.03,1.085,2.11)][::k]))
S(lambda k:(pane([(k*.838,.13,1.62),(k*.838,1.15,1.62),(k*.803,1.02,2.14),(k*.803,.14,2.14)])))
pane([(-.45,.035,1.72),(.45,.035,1.72),(.45,.06,2.08),(-.45,.06,2.08)]);B(-.50,.50,.02,.06,1.66,1.72,OD,.005);B(-.50,.50,.035,.075,2.08,2.14,OD,.005)
S(lambda k:[A(cyl((k*.40,1.205,1.68),(k*.17,1.13,1.98),.008,DK,seg=5))])
def door(k):   # raised door skin, hinges, handle
    B(*sorted((k*.842,k*.862)),.13,1.12,.80,1.56,OD,.03);[B(*sorted((k*.86,k*.885)),1.06,1.17,z,z+.045,OD,.008,None,1) for z in(.95,1.40)];A(cyl((k*.885,.17,1.42),(k*.885,.32,1.42),.013,DK,seg=6))
    A(cyl((k*.80,1.17,1.72),(k*1.10,1.24,1.80),.010,DK,seg=5));A(cyl((k*1.10,1.235,1.86),(k*1.10,1.255,1.86),.095,DK,seg=14));A(cyl((k*1.10,1.232,1.86),(k*1.10,1.236,1.86),.085,GL,seg=14))
S(door)
def star(c,r,n,up,m=ST):   # five point star laid flat on a panel
    n=V(n).normalized();u=V(up);r_=n.cross(u).normalized();c=V(c)+n*.004;p=[]
    for i in range(10):a=math.pi/2+math.pi*i/5;q=r if i%2==0 else r*.382;p.append(c+(r_*math.cos(a)+u*math.sin(a))*q)
    p.append(c);A(add('st',[tuple(x) for x in p],[(10,i,(i+1)%10) for i in range(10)],m))
S(lambda k:star((k*.864,.63,1.17),.19,(k,0,0),(0,0,1)))
star((0,1.95,1.578),.23,(0,.062,1),(0,1,-.062))
# fuel tank, tool box, spare, jerry can
A(cyl((.70,-.52,.68),(.70,-.02,.68),.19,OD,seg=20));[A(cyl((.70,y,.68),(.70,y+.03,.68),.197,DK,seg=20)) for y in(-.42,-.15)]
B(-.90,-.52,-.52,-.02,.55,.84,OD,.02);B(-.915,-.90,-.30,-.24,.70,.76,DK,.005);
# ---- cargo bed
B(-1.08,1.08,-3.35,-.10,1.00,1.07,WD,.01);[B(-1.0,1.0,y-.04,y+.04,.82,1.0,DK,0) for y in(-.35,-1.1,-1.85,-2.6,-3.2)]
S(lambda k:B(*sorted((k*1.05,k*1.10)),-3.37,-.08,.93,1.07,OD,.01));B(-1.10,1.10,-3.40,-3.35,.93,1.07,OD,.01)
S(lambda k:(B(*sorted((k*1.06,k*1.085)),-3.35,-.10,1.07,1.42,OD,.008),[B(*sorted((k*1.065,k*1.095)),-3.33,-.12,z,z+.13,WD,.008,None,1) for z in(1.47,1.66)],[B(*sorted((k*1.08,k*1.125)),y-.035,y+.035,.95,1.80,OD,.008,None,1) for y in(-3.28,-2.62,-1.96,-1.30,-.64,-.17)]))
B(-1.08,1.08,-.115,-.09,1.07,1.80,OD,.01);B(-1.06,1.06,-3.385,-3.36,1.07,1.44,OD,.012)
[B(x-.03,x+.03,-3.41,-3.38,.96,1.46,OD,.005,None,1) for x in(-.95,-.45,.45,.95)];star((0,-3.386,1.255),.15,(0,-1,0),(0,0,1))
S(lambda k:(B(*sorted((k*.76,k*.92)),-3.41,-3.39,.84,.92,DK,.004),A(cyl((k*.80,-3.41,.88),(k*.80,-3.425,.88),.028,RD,seg=10)),B(*sorted((k*.62,k*1.03)),-2.86,-2.845,.34,.93,RB,.004)))
A(torus((0,-3.46,.74),.06,.018,DK,n=12,k=5))
# canvas: bows push it up, cloth sags between them
bow=[-3.36,-2.71,-2.06,-1.41,-.76,-.10];N=41;K=33;v=[];f=[]
import mathutils.noise as mn
for i in range(N):
    y=-3.38+(3.30)*i/(N-1);d=min(abs(y-b) for b in bow);sg=min(1,d/.325);sag=.045*(1-(1-sg)**2)
    for j in range(K):
        a=math.pi*j/(K-1);c=math.cos(a);q=math.sin(a);x=1.10*math.copysign(min(1,abs(c)**.38),c);z=1.98+.66*q**.55
        if j in(0,K-1):z=1.62
        if j in(1,K-2):z=1.80;x=1.105*math.copysign(1,c)
        k=1-.6*sag*(1 if abs(c)>.75 else .15);z2=z-sag*q**.6*.9;wr=mn.noise(V((y*3.1,j*.35,2)))*.018+mn.noise(V((y*8,z*5,x*2)))*.008
        if j<=1 or j>=K-2:wr=mn.noise(V((y*9,j,7)))*.02;z2+=.03*math.cos(2*math.pi*(y+3.36)/.65) if j in(0,K-1) else 0
        v.append((x*k+wr*(c),y,z2+wr*q))
f=[(i*K+j,i*K+j+1,(i+1)*K+j+1,(i+1)*K+j) for i in range(N-1) for j in range(K-1)];cv=add('cv',v,f,CV,True);P.append(cv)
cvv=v
for b in bow:   # seams over the bows, laid on the cloth itself
    i=min(range(1,N-1),key=lambda q:abs(cvv[q*K][1]-b));vv=[]
    for j in range(K):
        c=math.cos(math.pi*j/(K-1));q=math.sin(math.pi*j/(K-1))
        for d in(-1,1):p=V(cvv[(i+d)*K+j]).lerp(V(cvv[i*K+j]),.55);vv.append((p.x*1.006,p.y,p.z+.008*q))
    A(add('sm',vv,[(2*i_,2*i_+1,2*i_+3,2*i_+2) for i_ in range(K-1)],CV,True))
# front curtain, rear flaps tied back
vv=[(1.085*math.copysign(min(1,abs(math.cos(math.pi*j/(K-1)))**.38),math.cos(math.pi*j/(K-1))),-.095,1.965+.645*math.sin(math.pi*j/(K-1))**.55) for j in range(K)];A(add('fc',vv+[(-1.085,-.095,1.72),(1.085,-.095,1.72)],[tuple(range(K+2))],CV))
def flap(k):
    v=[];n=9;m=9
    for i in range(n):
        for j in range(m):
            u=i/(n-1);w=j/(m-1);wd=.42-.24*math.sin(math.pi*min(1,w*1.05)*.5+0)*1.0;x=k*(1.07-u*(wd+.12*(1-w)));zt=1.98+.62*min(1,(1-min(1,abs(x)/1.1)**2.6)+.0)**.5;v.append((x,-3.37-.05*math.sin(u*9)*(.3+w),zt+(1.46-zt)*w))
    A(add('fl',v,[(i*m+j,i*m+j+1,(i+1)*m+j+1,(i+1)*m+j) for i in range(n-1) for j in range(m-1)],CV,True))
S(flap)
S(lambda k:star((k*1.12,-1.735,2.10),.0001,(k,0,0),(0,0,1)))
# white serial numbers on hood sides
S(lambda k:[B(*sorted((k*.553-.0,k*.556)),1.0,1.0001,0,.0001,ST,0)] if 0 else None)
for o in P:
    me=o.data;kv=kinds[me.materials[0].name];at=me.color_attributes.new('Col','FLOAT_COLOR','CORNER');n=len(at.data);at.data.foreach_set('color',np.tile(np.array([kv,1,1,1],np.float32),n));
t=join(P,'truck');bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.dissolve_degenerate(threshold=.0003);bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.uv.smart_project(angle_limit=1.15,island_margin=.0025,area_weight=.0,scale_to_bounds=False);bpy.ops.object.mode_set(mode='OBJECT')
tri=sum(len(p.vertices)-2 for p in t.data.polygons);print('TRUCK tris',tri)
bpy.ops.object.select_all(action='DESELECT');t.select_set(True);bpy.context.view_layer.objects.active=t
im=bpy.data.images.new('b',2048,2048);
for m in t.data.materials:n=m.node_tree.nodes.new('ShaderNodeTexImage');n.image=im;m.node_tree.nodes.active=n
g=A(add('gnd',[(-9,-9,0),(9,-9,0),(9,9,0),(-9,9,0)],[(0,1,2,3)],DK));bpy.ops.object.select_all(action='DESELECT');t.select_set(True);bpy.context.view_layer.objects.active=t
s.cycles.samples=12;s.view_settings.view_transform='Standard';bpy.ops.object.bake(type='EMIT',margin=6);im.filepath_raw='/root/work/truck_bake.png';im.file_format='PNG';im.save()
import cv2;q=cv2.imread('/root/work/truck_bake.png');q=cv2.resize(q,(1024,1024),interpolation=cv2.INTER_AREA);cv2.imwrite(OUT+'textures/truck.jpg',q,[1,92])
export([t],'truck.glb')
# toy-size and far version
d=t.copy();d.data=t.data.copy();bpy.context.collection.objects.link(d);t.hide_render=True;md=d.modifiers.new('d','DECIMATE');md.ratio=.22;bpy.context.view_layer.objects.active=d;bpy.ops.object.modifier_apply(modifier='d');d.name='truck';t.name='old';export([d],'truck_far.glb');d.hide_render=True;t.hide_render=False
# quick look
for m in t.data.materials:
    tr=m.node_tree;em=[n for n in tr.nodes if n.type=='EMISSION'][0];ti=[n for n in tr.nodes if n.type=='TEX_IMAGE'][0];b=tr.nodes.new('ShaderNodeBsdfPrincipled');b.inputs['Roughness'].default_value=.2 if m.name.startswith('glass') else .6;tr.links.new(ti.outputs[0],b.inputs['Base Color']);o=[n for n in tr.nodes if n.type=='OUTPUT_MATERIAL'][0];tr.links.new(b.outputs[0],o.inputs[0])
g.data.materials.clear();g.data.materials.append(bpy.data.materials.new('gg'));world((.6,.75,1),.7);L=bpy.data.lights.new('s','SUN');L.energy=4;L.angle=.02;lo=bpy.data.objects.new('s',L);lo.rotation_euler=(.8,.3,.5);bpy.context.collection.objects.link(lo)
c=bpy.data.cameras.new('c');co=bpy.data.objects.new('c',c);bpy.context.collection.objects.link(co);s.camera=co;c.lens=38;s.render.resolution_x=960;s.render.resolution_y=600;s.cycles.samples=20
for i,(p,l) in enumerate([((4.6,6.6,2.0),(0,.3,1.15)),((-5.2,-6.2,2.6),(0,-.3,1.2))]):
    co.location=p;co.rotation_euler=(V(l)-V(p)).to_track_quat('-Z','Y').to_euler();s.render.filepath=f'/root/work/tk{i}.png';bpy.ops.render.render(write_still=True)
a=cv2.imread('/root/work/tk0.png');b=cv2.imread('/root/work/tk1.png');cv2.imwrite('/root/work/tk.jpg',np.vstack([a,b]))
