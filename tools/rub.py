import sys;sys.path.insert(0,'/root/work')
from bl import *
import numpy as np, mathutils.noise as mn, json
s=reset();world((1,1,1),1);rng=np.random.default_rng(12);random.seed(12)
KIDS=[(-3.3,1.0),(-1.95,.25),(-.65,-.35),(.75,.35),(2.15,-.1),(3.6,.9),(-5.0,1.9),(5.3,1.7),(-2.6,2.7),(1.6,2.5),(4.3,3.0),(-.4,2.1)]
def sm(a,b,x):t=max(0,min(1,(x-a)/(b-a)));return t*t*(3-2*t)
def h0(x,z):
    r=math.hypot(x/7.6,(z-1.0)/5.4);m=1.75*(1-sm(.12,1.15,r))
    m+=.75*(1-sm(.0,1,math.hypot((x-9.5)/5,(z-3.5)/4)))+.95*(1-sm(0,1,math.hypot((x+10)/5.5,(z-4.5)/4.5)))+.35*(1-sm(0,1,math.hypot((x-3)/5,(z+5.5)/2.6)))
    e=1-sm(16,22,max(abs(x),abs(z)));n=mn.noise(V((x*.45,z*.45,3)))*.32+mn.noise(V((x*1.3,z*1.3,7)))*.13+mn.noise(V((x*3.7,z*3.7,1)))*.045
    return (m+n*(.25+.75*min(1,m*1.2+.12)))*e+.03*e-.06*(1-e)
HK=[h0(*k)+.03 for k in KIDS]
def h(x,z):
    v=h0(x,z)
    for (a,b),q in zip(KIDS,HK):
        d=math.hypot(x-a,z-b)
        if d<.75:t=1-sm(.26,.75,d);v=v*(1-t)+q*t
    return v
def nrm(x,z):e=.08;return V((h(x-e,z)-h(x+e,z),2*e,h(x,z-e)-h(x,z+e))).normalized()
VV=[];FF=[];CC=[];SM=[]     # godot coordinates; colour: kind, random, -, tone
def mesh(v,f,kind,rnd,smooth=False):
    o=len(VV);VV.extend(v);FF.extend([tuple(o+i for i in q) for q in f]);CC.extend([(kind,rnd)]*len(f));SM.extend([smooth]*len(f))
BF=[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
def box3(c,R,sz,kind,rnd,jit=.006):
    v=[]
    for a in(-1,1):
        for b in(-1,1):
            for d in(-1,1):p=V((a*sz[0]/2,b*sz[1]/2,d*sz[2]/2))+V(rng.normal(0,jit,3)*(1 if jit else 0));v.append(tuple(V(c)+R@p))
    mesh(v,BF,kind,rnd)
def rot(n=None,tilt=.4):
    y=V(n) if n is not None else V((0,1,0));q=V((0,1,0)).rotation_difference(y).to_matrix();return q@M.Rotation(rng.uniform(0,6.283),3,'Y')@M.Rotation(rng.normal(0,tilt),3,'X')@M.Rotation(rng.normal(0,tilt),3,'Z')
def clear(x,z,r):return all(math.hypot(x-a,z-b)>r for a,b in KIDS)
# ground, finer near the middle
n=120;ax=[22*math.copysign(abs(t)**1.45,t) for t in np.linspace(-1,1,n)];v=[(x,h(x,z),z+.5) for x in ax for z in ax];v=[(x,h(x,z),z) for x in ax for z in ax]
mesh(v,[(i*n+j,i*n+j+1,(i+1)*n+j+1,(i+1)*n+j) for i in range(n-1) for j in range(n-1)],0,.5,True)
# loose bricks: thick on the mound, scattered around it
BR=(.24,.068,.115);cnt=0
while cnt<3300:
    x=rng.normal(0,5.6);z=rng.normal(.2,4.4)
    if abs(x)>17 or abs(z)>15:continue
    dn=.5+.5*mn.noise(V((x*.55,z*.55,20)))
    if rng.random()>dn**1.6*1.6*(.25+min(1,h(x,z)/1.1)) or not clear(x,z,.24):continue
    N_=nrm(x,z);br=rng.random()<.35;sz=(BR[0]*(rng.uniform(.35,.8) if br else 1),BR[1],BR[2]);box3((x,h(x,z)+rng.uniform(-.015,.055),z),rot(N_,.33),sz,.2,rng.random(),.005);cnt+=1
for _ in range(2600):    # chips and gravel
    x=rng.normal(0,5.5);z=rng.normal(-.3,4.5)
    if abs(x)<17 and abs(z)<15:q=rng.uniform(.018,.06);box3((x,h(x,z)+q*.15,z),rot(None,1),(q*1.5,q,q),.2 if rng.random()<.5 else .4,rng.random(),q*.16)
def chunk(c,R,nx,ny,nz=1,keep=.86,kind=.2):   # a lump of wall that fell in one piece
    for j in range(ny):
        for i in range(nx):
            for k in range(nz):
                ed=min(i,nx-1-i,ny-1-j)
                if rng.random()>(keep if ed>0 else .55):continue
                p=V(((i-nx/2+(.5 if j%2 else 0))*.252,(j-ny/2)*.08,(k-(nz-1)/2)*.127));box3(V(c)+R@p,R,BR,.2,rng.random(),.003)
    m=.8;box3(V(c),R,(nx*.252*m,ny*.08*m,nz*.127*.9),.4,.5,.01)
for x,z,nx,ny,nz in[(-6.4,-1.6,6,8,2),(5.4,-2.2,5,7,2),(1.9,-3.4,4,6,2),(-1.6,-2.3,3,5,2),(8.3,2.2,7,9,2),(-9.2,2.4,6,10,2),(-3.4,-4.6,3,4,2),(10.8,-1.8,4,6,2),(6.6,-5.0,3,4,2),(-12,-1.5,5,6,2),(2.9,4.6,5,6,2),(-5,5,6,7,2)]:
    if clear(x,z,.7):chunk((x,h(x,z)+.10,z),rot(nrm(x,z),.55),nx,ny,nz)
def slab(x,z,sx,sz,th):   # broken concrete with a jagged outline and steel bars
    m=11;R=rot(nrm(x,z),.38);c=V((x,h(x,z)+.08,z));o=[];
    for i in range(m):a=2*math.pi*i/m;r=rng.uniform(.72,1.12);o.append((sx/2*math.copysign(abs(math.cos(a))**.6,math.cos(a))*r,sz/2*math.copysign(abs(math.sin(a))**.6,math.sin(a))*r))
    v=[tuple(c+R@V((a,th/2,b))) for a,b in o]+[tuple(c+R@V((a*rng.uniform(.9,1.03),-th/2,b*rng.uniform(.9,1.03)))) for a,b in o];mesh(v,[tuple(range(m-1,-1,-1)),tuple(range(m,2*m))]+[(i,(i+1)%m,m+(i+1)%m,m+i) for i in range(m)],.4,rng.random())
    for i in range(3):
        p=c+R@V((sx*.42,0,(i-1)*sz*.25));q=p+R@V((rng.uniform(.2,.6),rng.uniform(-.05,.35),rng.uniform(-.1,.1)));rod(p,q,.008,.8)
def rod(a,b,r,kind):
    a=V(a);b=V(b);d=(b-a).normalized();u=d.orthogonal().normalized();w=d.cross(u);v=[tuple(p+(u*math.cos(t)+w*math.sin(t))*r) for p in(a,b) for t in(0,1.571,3.142,4.712)];mesh(v,[(i,(i+1)%4,4+(i+1)%4,4+i) for i in range(4)],kind,.5)
for x,z in[(-4.4,-2.6),(3.9,-4.0),(7.2,.2),(-7.6,.6),(-.3,-5.4),(9.4,-3.6),(-10.4,-3.8),(0.6,4.2),(6.0,4.4),(-3.2,-.9),(12.5,1.5),(-13.5,2.5)]:slab(x,z,rng.uniform(.7,1.6),rng.uniform(.5,1.1),rng.uniform(.10,.17))
def wood(x,z,L,w=.13,t=.09,yaw=None,pit=.15,up=.12):
    R=M.Rotation(yaw if yaw is not None else rng.uniform(0,6.28),3,'Y')@M.Rotation(pit,3,'Z')@M.Rotation(rng.uniform(-.5,.5),3,'X');box3((x,h(x,z)+up,z),R,(L,t,w),.6,rng.random(),.006)
for a in[(-5.8,-.9,2.8,.15,.12,.5,.42,.55),(6.3,-.6,3.2,.15,.12,2.4,.38,.6),(1.2,-2.2,1.8,.11,.05,.3,.08,.10),(-2.5,-3.4,2.2,.14,.10,2.7,.12,.12),(4.6,-3.0,1.5,.2,.03,1.2,.1,.1),(-8,3.4,3.4,.16,.14,1.0,.5,.7),(9.4,4.4,3.0,.16,.14,2.0,.45,.6),(3.1,3.4,2.0,.14,.1,.2,.1,.1),(-1.0,-4.2,1.2,.16,.03,1.9,.1,.07)]:wood(*a)
for _ in range(26):
    x=rng.normal(0,6);z=rng.normal(0,4)
    if clear(x,z,.8):wood(x,z,rng.uniform(.4,1.3),rng.uniform(.05,.14),rng.uniform(.02,.05),None,rng.normal(0,.2),.05)
def ibeam(p0,p1,p2,w=.14):   # bent steel girder
    P=[];
    for i in range(9):t=i/8;P.append(V(p0)*(1-t)**2+V(p1)*2*t*(1-t)+V(p2)*t*t)
    pr=[(-.5,-.7,.5,-.62),(-.5,.62,.5,.7),(-.06,-.7,.06,.7)]
    for a0,b0,a1,b1 in pr:
        v=[]
        for i,p in enumerate(P):
            d=(P[min(8,i+1)]-P[max(0,i-1)]).normalized();u=d.cross(V((0,1,0))).normalized();q=u.cross(d)
            for a,b in((a0,b0),(a1,b0),(a1,b1),(a0,b1)):v.append(tuple(p+u*a*w+q*b*w))
        mesh(v,[(i*4+j,i*4+(j+1)%4,(i+1)*4+(j+1)%4,(i+1)*4+j) for i in range(8) for j in range(4)],.8,.4)
ibeam((-7.2,.7,3.2),(-6.4,3.2,2.6),(-4.0,3.1,3.9));ibeam((8.6,.6,1.2),(8.2,2.4,.6),(10.6,2.9,1.6));ibeam((3.4,.35,-2.4),(5.0,.95,-2.9),(6.6,.45,-2.6),.10)
# bits of wall still standing, with a window hole
def wall(ox,oz,yaw,nx,ny,top,win=None):
    R=M.Rotation(yaw,3,'Y')
    for j in range(ny):
        for i in range(nx):
            x=(i-nx/2+(.5 if j%2 else 0))*.252;y=j*.08+.04
            if y>top(x)+rng.uniform(-.08,.08):continue
            if win and abs(x-win[0])<win[2] and win[1]<y<win[1]+win[3]-.35*(abs(x-win[0])/win[2])**2:continue
            p=V((ox,h(ox,oz)-.25,oz));box3(p+R@V((x+rng.normal(0,.003),y,rng.normal(0,.004))),R,(.238,.07,.24),.2,rng.random(),.002)
    # mortar core
    m=nx//2
    for i in range(nx*2):
        x=(i-nx+.5)*.126;t=max(0,min(top(x-.13),top(x+.13),ny*.08)-.16)
        sp=[(0,t)]
        if win and abs(x-win[0])<win[2]+.10:sp=[(0,min(t,win[1]-.02)),(win[1]+win[3]+.04,t)]
        for a,b in sp:
            if b>a+.05:box3(V((ox,h(ox,oz)-.25,oz))+R@V((x,(a+b)/2,0)),R,(.126,b-a,.225),.4,.55,0)
wall(-9.8,5.4,.55,26,52,lambda x:2.2+1.5*mn.noise(V((x*.8,1,0)))+.5*x*.6,(.2,1.25,.55,1.35))
wall(10.6,4.6,-.75,24,46,lambda x:1.7+1.4*mn.noise(V((x*.9,5,0)))-.55*x*.7,(-1.1,1.2,.5,1.25))
wall(-8.2,-3.2,1.25,9,14,lambda x:.55+.6*mn.noise(V((x*1.6,9,0))))
# ---- to blender, bake shade into the corners
v=[(x,-z,y) for x,y,z in VV];me=bpy.data.meshes.new('rubble');me.from_pydata(v,[],FF);me.validate();o=bpy.data.objects.new('rubble',me);bpy.context.collection.objects.link(o);me.materials.append(mat('m',(.8,.8,.8)))
print('tris',sum(len(p.vertices)-2 for p in me.polygons),len(me.polygons),len(FF))
bm=bmesh.new();bm.from_mesh(me);bm.free();me.polygons.foreach_set('use_smooth',SM)
at=me.color_attributes.new('Col','FLOAT_COLOR','CORNER');me.color_attributes.active_color=at;bpy.context.view_layer.objects.active=o;o.select_set(True);s.cycles.samples=40;s.world.light_settings.distance=1.1
s.render.bake.target='VERTEX_COLORS';bpy.ops.object.bake(type='AO')
n=len(at.data);c=np.empty(n*4,np.float32);at.data.foreach_get('color',c);c=c.reshape(-1,4);ao=c[:,0].copy();print('ao',ao.min(),ao.mean(),ao.max())
lt=np.empty(len(me.polygons),np.int32);me.polygons.foreach_get('loop_total',lt);k=np.repeat(np.array(CC,np.float32),lt,axis=0);c[:,0]=k[:,0];c[:,1]=k[:,1];c[:,2]=ao;c[:,3]=1;at.data.foreach_set('color',c.ravel())
export([o],'rubble.glb',export_vertex_color='ACTIVE',export_all_vertex_colors=False)
json.dump(dict(kids=[[a,q-.0,b] for (a,b),q in zip(KIDS,[h(*k) for k in KIDS])],
 grass=[[x,h(x,z),z] for x,z in((rng.normal(0,9),rng.normal(-1,8)) for _ in range(5200)) if abs(x)<21 and abs(z)<21 and h(x,z)<.55+.5*rng.random() and mn.noise(V((x*.35,z*.35,40)))>-.12 and clear(x,z,.3)][:1700]),open('/root/work/rub.json','w'))
