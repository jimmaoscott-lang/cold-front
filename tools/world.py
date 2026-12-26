from bl import *
import numpy as np
rnd=random.Random(11)
# ================= facade texture: model one 4 bay x 5 floor tile, render straight on
s=reset();W,H=12.8,19.0
st=mat('stucco',(.30,.265,.21),.9,bump=.6,bs=6);tr=mat('trim',(.36,.33,.28),.85,bump=.3,bs=8);gl=mat('glass',(.012,.015,.02),.12);fr=mat('fr',(.42,.40,.36),.6);bs_=mat('base',(.16,.15,.14),.9,bump=.5,bs=5)
# wall = grid with holes
bays,fl=4,5;bw=W/bays;z0=1.0;fh=(H-1.6)/fl
def quad(a,b,c,d,m):return add('q',[a,b,c,d],[(0,1,2,3)],m)
for b in range(bays):
    x=-W/2+b*bw
    for f in range(fl):
        z=z0+f*fh;ww,wh=1.25,2.05 if f else 2.2;xa=x+(bw-ww)/2;xb=xa+ww;za=z+.75;zb=za+wh;m=bs_ if f==0 else st;z2=z+fh
        for q in(((x,0,z),(xa,0,z),(xa,0,z2),(x,0,z2)),((xb,0,z),(x+bw,0,z),(x+bw,0,z2),(xb,0,z2)),((xa,0,z),(xb,0,z),(xb,0,za),(xa,0,za)),((xa,0,zb),(xb,0,zb),(xb,0,z2),(xa,0,z2))):quad(*q,m)
        for q in(((xa,0,za),(xa,.35,za),(xa,.35,zb),(xa,0,zb)),((xb,0,za),(xb,.35,za),(xb,.35,zb),(xb,0,zb)),((xa,0,zb),(xb,0,zb),(xb,.35,zb),(xa,.35,zb)),((xa,0,za),(xb,0,za),(xb,.35,za),(xa,.35,za))):quad(*q,tr)
        quad((xa,.30,za),(xb,.30,za),(xb,.30,zb),(xa,.30,zb),gl)
        for (cx,cz,sx,sz) in(((xa+xb)/2,(za+zb)/2,.08,wh),((xa+xb)/2,za+wh*.68,ww,.08),(xa+.04,(za+zb)/2,.08,wh),(xb-.04,(za+zb)/2,.08,wh),((xa+xb)/2,za+.04,ww,.08),((xa+xb)/2,zb-.04,ww,.08)):box((cx,.26,cz),(sx,.06,sz),fr,0)
        box(((xa+xb)/2,-.08,za-.08),(ww+.4,.28,.14),tr,.02);box(((xa+xb)/2,-.05,zb+.14),(ww+.35,.16,.2),tr,.02)
        if f in(1,2):box(((xa+xb)/2,-.12,zb+.34),(ww+.6,.34,.12),tr,.03)
        if f in(1,2,3):
            for e in(xa-.14,xb+.14):box((e,-.03,(za+zb)/2),(.16,.1,wh),tr,.02)
box((0,-.05,.5),(W,.2,1.0),bs_,0);box((0,-.12,z0+fh),(W,.35,.28),tr,0);box((0,-.25,H-.35),(W,.6,.4),tr,0);box((0,-.4,H-.08),(W,.9,.18),tr,0);box((0,-.06,z0+4*fh),(W,.18,.14),tr,0)
for i in range(16):box((-W/2+(i+.5)*W/16,-.28,H-.68),(.16,.4,.3),tr,.02)
for x in(-W/2+.0,):cyl((x+.35,-.12,0),(x+.35,-.12,H-.6),.07,bs_)
cam=bpy.data.cameras.new('c');cam.type='ORTHO';cam.ortho_scale=H;co=bpy.data.objects.new('c',cam);co.location=(0,-20,H/2);co.rotation_euler=(math.pi/2,0,0);bpy.context.collection.objects.link(co);s.camera=co
world((1,1,1),1.0);s.view_settings.view_transform='Raw' if 0 else 'Standard'
l=bpy.data.lights.new('s','SUN');l.energy=1.2;l.angle=.6;lo=bpy.data.objects.new('s',l);lo.rotation_euler=(math.radians(35),0,math.radians(-15));bpy.context.collection.objects.link(lo)
s.render.resolution_x=690;s.render.resolution_y=1024;s.cycles.samples=48;s.cycles.use_denoising=True;s.render.image_settings.file_format='PNG'
def rend(f):s.render.filepath=f;bpy.ops.render.render(write_still=True)
rend('/root/work/fac.png')
# window mask
for m in bpy.data.materials:
    if not m.node_tree:continue
    t=m.node_tree;out=[n for n in t.nodes if n.type=='OUTPUT_MATERIAL'];
    if not out:continue
    e=t.nodes.new('ShaderNodeEmission');v=1.0 if m.name=='glass' else 0.;e.inputs[0].default_value=(v,v,v,1);t.links.new(e.outputs[0],out[0].inputs[0])
world((0,0,0),0);s.cycles.samples=8;s.cycles.use_denoising=False;rend('/root/work/facm.png')
import cv2
a=cv2.imread('fac.png')[...,:3];m=cv2.imread('facm.png',0);a=cv2.resize(a,(512,1024),interpolation=cv2.INTER_AREA);m=cv2.resize(m,(512,1024),interpolation=cv2.INTER_AREA)
cv2.imwrite(OUT+'textures/facade.png',np.dstack([a,m]))
# ================= mesh builder with uv + colour
class MB:
    def __init__(s):s.v=[];s.f=[];s.uv=[];s.c=[]
    def q(s,p,uv=None,c=(1,1,1,1)):
        n=len(s.v);s.v+=[tuple(x) for x in p];s.f.append(tuple(range(n,n+len(p))));s.uv+=uv or [(0,0)]*len(p);s.c+=[c]*len(p)
    def box(s,x0,x1,y0,y1,z0,z1,c,bot=False):
        P=lambda x,y,z:(x,y,z);s.q([P(x0,y0,z0),P(x1,y0,z0),P(x1,y0,z1),P(x0,y0,z1)],None,c);s.q([P(x1,y1,z0),P(x0,y1,z0),P(x0,y1,z1),P(x1,y1,z1)],None,c);s.q([P(x1,y0,z0),P(x1,y1,z0),P(x1,y1,z1),P(x1,y0,z1)],None,c);s.q([P(x0,y1,z0),P(x0,y0,z0),P(x0,y0,z1),P(x0,y1,z1)],None,c);s.q([P(x0,y0,z1),P(x1,y0,z1),P(x1,y1,z1),P(x0,y1,z1)],None,c)
        if bot:s.q([P(x0,y1,z0),P(x1,y1,z0),P(x1,y0,z0),P(x0,y0,z0)],None,c)
    def obj(s,n):
        me=bpy.data.meshes.new(n);me.from_pydata(s.v,[],s.f);u=me.uv_layers.new(name='UVMap');ca=me.color_attributes.new('Col','FLOAT_COLOR','CORNER')
        for i,l in enumerate(me.loops):u.data[i].uv=s.uv[l.vertex_index];ca.data[i].color=s.c[l.vertex_index]
        me.color_attributes.active_color=ca;me.materials.append(bpy.data.materials.new('m_'+n));o=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(o);return o
# colour: r=kind(0 facade,.25 plain wall,.5 roof,.75 brick) g=random b=ruin a=1
reset();C=MB()
# frame: runway threshold at y=0, plane flies +y (forward). approach from y=-2200
def building(cx,cy,w,d,rot,fl=5,ruin=0):
    r=rnd.random();h=19*(fl/5);ca,sa=math.cos(rot),math.sin(rot);T=lambda x,y,z:(cx+x*ca-y*sa,cy+x*sa+y*ca,z)
    u=round(w/12.8*4)/4;ud=max(.5,round(d/12.8*4)/4);v0=1-fl/5 if 0 else 0;k=(0,r,ruin,1)
    # front/back facades: uv v 0..1 (whole tile); sides plain or facade
    C.q([T(-w/2,-d/2,0),T(w/2,-d/2,0),T(w/2,-d/2,h),T(-w/2,-d/2,h)],[(0,0),(u,0),(u,1),(0,1)],k)
    C.q([T(w/2,d/2,0),T(-w/2,d/2,0),T(-w/2,d/2,h),T(w/2,d/2,h)],[(0,0),(u,0),(u,1),(0,1)],k)
    sk=(.25 if rnd.random()<.6 else 0,r,ruin,1)
    for sx in(1,-1):C.q([T(sx*w/2,-sx*d/2,0),T(sx*w/2,sx*d/2,0),T(sx*w/2,sx*d/2,h),T(sx*w/2,-sx*d/2,h)],[(0,0),(ud,0),(ud,1),(0,1)],sk)
    if ruin:
        # rubble pile inside and stub walls
        for i in range(3):
            x=(rnd.random()-.5)*w*.8;C.q([T(x-.3,-d/2,0),T(x-.3,d/2,0),T(x-.3,d/2,h*rnd.uniform(.4,.9)),T(x-.3,-d/2,h*rnd.uniform(.3,.8))],[(0,0),(ud,0),(ud,1),(0,1)],(.75,r,1,1))
        for i in range(5):
            x=(rnd.random()-.5)*w;y=(rnd.random()-.5)*d*1.8;a=rnd.uniform(3,6);C.q([T(x-a,y-a,0),T(x+a,y-a,0),T(x,y,rnd.uniform(1.5,3.5))],None,(.75,r,0,1));C.q([T(x+a,y+a,0),T(x-a,y+a,0),T(x,y,3)],None,(.75,r,0,1));C.q([T(x+a,y-a,0),T(x+a,y+a,0),T(x,y,3)],None,(.75,r,0,1));C.q([T(x-a,y+a,0),T(x-a,y-a,0),T(x,y,3)],None,(.75,r,0,1))
        return
    rk=(.5,r,0,1);i=d*.22;zt=h+3.6;zr=h+5
    # mansard: steep lower + shallow top
    for sy in(1,-1):
        A=[T(-w/2*sy*-1,-sy*d/2,h),T(w/2*sy*-1*-1 if 0 else (w/2)*sy,-sy*d/2,h),T((w/2)*sy,-sy*(d/2-i),zt),T(-(w/2)*sy,-sy*(d/2-i),zt)]
        A[0]=T(-(w/2)*sy,-sy*d/2,h);C.q(A,[(0,0),(w/4,0),(w/4,1),(0,1)],rk)
        C.q([T(-(w/2)*sy,-sy*(d/2-i),zt),T((w/2)*sy,-sy*(d/2-i),zt),T((w/2)*sy,0,zr),T(-(w/2)*sy,0,zr)],[(0,0),(w/4,0),(w/4,1),(0,1)],rk)
        for dx in range(int(w/6.4)):   # dormers
            x=-w/2+3.2+dx*6.4;y0=d/2-.5;C.q([T(x-.8,-sy*y0,h+.6),T(x+.8,-sy*y0,h+.6),T(x+.8,-sy*y0,h+2.7),T(x-.8,-sy*y0,h+2.7)][::sy],[(.04,.30),(.2,.30),(.2,.42),(.04,.42)],(0,r,0,1));C.q([T(x-1,-sy*(y0+.2),h+2.7),T(x+1,-sy*(y0+.2),h+2.7),T(x+1,-sy*(y0-2.2),h+3),T(x-1,-sy*(y0-2.2),h+3)],None,rk)
    for sx in(1,-1):C.q([T(sx*w/2,-sx*d/2,h),T(sx*w/2,sx*d/2,h),T(sx*w/2,sx*(d/2-i),zt),T(sx*w/2,0,zr),T(sx*w/2,-sx*(d/2-i),zt)],None,(.25,r,0,1))
    for c in range(rnd.randint(2,4)):
        x=(rnd.random()-.5)*w*.85;y=(rnd.random()-.5)*2;p=[T(x+a,y+b,z) for z in(zt,zr+rnd.uniform(1.2,2.2)) for a,b in((-.9,-.4),(.9,-.4),(.9,.4),(-.9,.4))]
        for q in((0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7)):C.q([p[j] for j in q],None,(.75,r,0,1))
# rows of blocks lining the approach, streets between
y=-2300
while y<-330:
    L=rnd.uniform(44,70)
    for side in(-1,1):
        for col in range(5):
            x0=side*(37+col*60)
            # block facing the corridor: 3 buildings lengthwise
            yy=y
            while yy<y+L-10:
                w=rnd.choice([12.8,16,19.2,22.4]);w=min(w,y+L-yy)
                rr=rnd.random();building(x0+side*rnd.uniform(-.6,.6),yy+w/2,w-.05,12.5,math.pi/2,5,1 if rr<.22 else 0);yy+=w
            if col<4 and rnd.random()<.7:building(x0+side*28,y+7,30,11,0,5,1 if rnd.random()<.25 else 0)
    if y<-900 and rnd.random()<.8:building(0+rnd.uniform(-6,6),y+L/2,38,13,0,4,1 if rnd.random()<.4 else 0)
    y+=L+rnd.uniform(14,20)
city=C.obj('city');print('city faces',len(C.f))
# ================= airfield
A=MB();F=(0,.5,0,1)
# terminal: big arc right and ahead. centre at (520,900) radius
def arcp(a,R):return(250+R*math.cos(a),760+R*math.sin(a))
n=56;a0,a1=math.radians(-62),math.radians(62)
T_=MB()
for i in range(n):
    q0=a0+(a1-a0)*i/n;q1=a0+(a1-a0)*(i+1)/n
    b=lambda R:(arcp(q0,R),arcp(q1,R));(p0,p1),(r0,r1),(s0,s1)=b(330),b(372),b(392)
    # uv.x= bay, kind r: 0 back wall lit hangar, .25 canopy roof, .5 underside, .75 office block
    T_.q([(*r1,0),(*r0,0),(*r0,12),(*r1,12)],[(i+1,0),(i,0),(i,1),(i+1,1)],(0,0,0,1))
    T_.q([(*p0,12.5),(*p1,12.5),(*r1,12),(*r0,12)],[(i,0),(i+1,0),(i+1,1),(i,1)],(.5,0,0,1))
    T_.q([(*p1,12.5),(*p0,12.5),(*p0,15),(*p1,15)],[(i+1,0),(i,0),(i,1),(i+1,1)],(.25,0,0,1))
    T_.q([(*p0,15),(*r0,17),(*r1,17),(*p1,15)][::-1],None,(.25,0,0,1))
    T_.q([(*r1,17),(*r0,17),(*r0,27),(*r1,27)],[(i+1,0),(i,0),(i,1),(i+1,1)],(.75,0,0,1))
    T_.q([(*r1,27),(*r0,27),(*s0,27),(*s1,27)],None,(.25,0,0,1))
    if i%7==0:
        x,y_=arcp(q0,376)
        for (u,v),(u2,v2) in(((-5,-5),(5,-5)),((5,-5),(5,5)),((5,5),(-5,5)),((-5,5),(-5,-5))):T_.q([(x+u,y_+v,17),(x+u2,y_+v2,17),(x+u2,y_+v2,33),(x+u,y_+v,33)],[(0,0),(1,0),(1,1.5),(0,1.5)],(.75,0,0,1))
term=T_.obj('terminal')
# trucks (GMC 2.5 ton)
K=MB();ol=(.5,.3,0,1);bk=(.5,.05,0,1)
K.box(-1.1,1.1,-3.2,.6,1.05,1.3,ol);K.box(-1.12,1.12,-3.2,.55,1.3,2.9,(.5,.42,0,1));K.box(-1,1,.7,1.9,.8,2.2,ol);K.box(-.55,.55,1.9,3.2,.8,1.6,ol);K.box(-1,1,1.9,3.1,.85,1.1,ol);K.box(-1,1,3.2,3.35,.6,.8,bk)
K.box(-.9,.9,1.88,1.92,1.6,2.1,bk)
for y_ in(-2.6,-1.6,2.4):
    for sx in(-1,1):
        m=10;c=[(sx*1.02,y_+.5*math.cos(t),.5+.5*math.sin(t)) for t in[2*math.pi*j/m for j in range(m)]];K.q(c if sx<0 else c[::-1],None,bk)
        for j in range(m):p,q=c[j],c[(j+1)%m];K.q([p,q,(q[0]-sx*.3,q[1],q[2]),(p[0]-sx*.3,p[1],p[2])],None,bk)
truck=K.obj('truck')
# approach light tower
W_=MB()
for sx in(-1,1):
    W_.box(sx*.6-.05,sx*.6+.05,-.05,.05,0,1,(.5,.2,0,1))
W_.box(-1.6,1.6,-.12,.12,.97,1.0,(.5,.2,0,1),True);tower=W_.obj('tower')
export([city],'city.glb');export([term],'terminal.glb');export([truck],'truck.glb')
# ================= C-54
reset()
def loft(rings,uvv=None,cap=True,col=(0,0,0,1)):
    m=len(rings[0]);v=[p for r in rings for p in r];f=[]
    for i in range(len(rings)-1):
        for j in range(m):f.append((i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j))
    if cap:f.append(tuple(range(m))[::-1]);f.append(tuple(range((len(rings)-1)*m,len(rings)*m)))
    return v,f
parts=[]
def part(v,f,col,smooth=True):
    o=add('p',v,f,None,smooth);ca=o.data.color_attributes.new('Col','FLOAT_COLOR','CORNER')
    for d in ca.data:d.color=col
    bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);bm.to_mesh(o.data);bm.free();parts.append(o);return o
# col: r=1 emissive window, g=dark glass/rubber, b=prop
ME=(0,0,0,1)
S=[(14.3,.05,-.35),(14.1,.35,-.33),(13.6,.68,-.28),(12.8,1.03,-.18),(11.6,1.36,-.05),(10,1.56,0),(8,1.6,0),(4,1.6,0),(0,1.6,0),(-3,1.58,.02),(-6,1.42,.16),(-9,1.05,.45),(-12,.55,.85),(-13.8,.2,1.08),(-14.3,.03,1.12)]
def ring(y,r,z,n=28,sx=1,sz=1):return[(r*sx*math.cos(2*math.pi*j/n),y,z+r*sz*math.sin(2*math.pi*j/n)) for j in range(n)]
# finer interpolation
import numpy as np
ys=np.linspace(14.3,-14.3,60);SA=np.array(S)[::-1];rs=np.interp(ys,SA[:,0],SA[:,1]);zs=np.interp(ys,SA[:,0],SA[:,2])
rs=np.convolve(np.pad(rs,1,'edge'),[.25,.5,.25],'valid');zs=np.convolve(np.pad(zs,1,'edge'),[.25,.5,.25],'valid')
part(*loft([ring(y,max(r,.02),z) for y,r,z in zip(ys,rs,zs)]),ME)
# canopy bump
part(*loft([ring(y,r,z,18) for y,r,z in((13.2,.1,.55),(12.6,.62,.62),(11.8,.92,.68),(10.8,.95,.68),(9.4,.7,.70),(8,.15,.9))]),ME)
def af(c,t,n=11):
    up=[];lo=[]
    for i in range(n):
        x=.5*(1-math.cos(math.pi*i/(n-1)));y=5*t*(.2969*math.sqrt(x)-.126*x-.3516*x*x+.2843*x**3-.1015*x**4);up.append((x*c,y*c*1.15));lo.append((x*c,-y*c*.75))
    return up+lo[::-1][1:-1]
def wing(st,vert=False,mirror=True,col=ME):
    for sg in((1,-1) if mirror else(1,)):
        R=[]
        for x,yl,z,c,t in st:R.append([((z,yl-p,x+q) if 0 else ((sg*x,yl-p,z+q) if not vert else (q,yl-p,x))) for p,q in af(c,t)])
        part(*loft(R),col)
wing([(0,3.4,-1.05,6.0,.18),(1.5,3.4,-1.0,6.0,.18),(6,2.6,-.55,5.1,.16),(12,1.5,.15,3.4,.13),(16.8,.6,.72,2.0,.11),(17.8,.15,.84,1.2,.09),(17.95,-.3,.86,.4,.08)])
wing([(0,-9.6,1.05,3.3,.12),(3,-10.1,1.12,2.7,.11),(5.4,-10.6,1.2,1.7,.10),(6.0,-11.2,1.22,.7,.08)])
wing([(1.0,-7.2,0,6.2,.09),(2.2,-8.8,0,4.6,.10),(4,-9.6,0,3.8,.10),(6.0,-10.6,0,2.6,.10),(6.7,-11.4,0,1.5,.08),(6.9,-12.0,0,.6,.06)],vert=True,mirror=False)
props=[]
for x,yl,z in((4.75,2.8,-.70),(9.6,1.9,-.15)):
    for sg in(1,-1):
        N=[(yl+2.75,.50),(yl+2.7,.66),(yl+2.4,.74),(yl+1.9,.76),(yl+.6,.72),(yl-1,.62),(yl-2.6,.42),(yl-3.6,.1)]
        part(*loft([ring(y,r,z-.12+(.12 if y<yl else 0),20) for y,r in N]),ME)
        o=part(*loft([[(p[0]+sg*x,p[1],p[2]) for p in ring(yl+2.77,.48,z-.12,20)],[(p[0]+sg*x,p[1],p[2]) for p in ring(yl+2.78,.02,z-.12,20)]]),(0,1,0,1))
        for v in parts[-2].data.vertices:v.co.x+=sg*x
        part(*loft([[(p[0]+sg*x,p[1],p[2]) for p in ring(yl+q,r,z-.12,12)] for q,r in((2.75,.2),(3.0,.19),(3.3,.02))]),ME)
        props.append((sg*x,yl+2.95,z-.12))
        for e in(-1,1):part(*loft([[(p[0]+sg*x+e*.5,p[1],p[2]) for p in ring(yy,.09,z-.6,8)] for yy in(yl+.6,yl-.4)]),(0,1,0,1))
# windows
def pane(P,col):part([tuple(p) for p in P],[tuple(range(len(P)))],col,False)
for sg in(1,-1):
    for i in range(8):
        y=6.6-i*1.5;t0,t1=.16,.42;R=1.615;pane([(sg*R*math.cos(a),y+dy,R*math.sin(a)) for a,dy in((t0,.2),(t1,.2),(t1,-.2),(t0,-.2))],(.25,0,0,1))
    # cockpit panes wrapped on canopy
    for a0,a1,y0,y1 in((.18,.62,11.9,11.0),(.18,.62,12.65,12.0)):
        def cp(a,y):
            r=np.interp(y,[8,9.4,10.8,11.8,12.6,13.2],[.15,.7,.95,.92,.62,.1])+.012;zc=np.interp(y,[8,9.4,10.8,11.8,12.6,13.2],[.9,.7,.68,.68,.62,.55]);return(sg*r*math.cos(a),y,zc+r*math.sin(a))
        pane([cp(a0,y0),cp(a1,y0),cp(a1,y1),cp(a0,y1)],(1,0,0,1))
    pane([(sg*.06,12.72,.62+.53),(sg*.46,12.62,.62+.42),(sg*.52,12.62,.62+.18),(sg*.06,12.98,.62+.20)] if 0 else [(sg*(.04+0),12.35,1.38),(sg*.46,12.3,1.22),(sg*.60,12.62,.86),(sg*.04,12.92,.98)],(1,0,0,1))
bpy.ops.object.select_all(action='DESELECT');pl=join(parts,'c54');pl.data.materials.clear();pl.data.materials.append(bpy.data.materials.new('m_c54'))
export([pl],'c54.glb');print('props',props,'polys',len(pl.data.polygons))
