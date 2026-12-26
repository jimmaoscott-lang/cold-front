from bl import *
import numpy as np
rnd=random.Random(11)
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
export([city],'city.glb')
