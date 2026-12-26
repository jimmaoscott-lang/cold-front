from bl import *
import numpy as np
exec(open('/root/work/world.py').read().split('# ================= mesh builder with uv + colour')[1].split("# colour: r=kind")[0])
rnd=random.Random(5)
def setcol(o,fn):
    me=o.data;ca=me.color_attributes.get('Col') or me.color_attributes.new('Col','FLOAT_COLOR','CORNER')
    for l in me.loops:ca.data[l.index].color=fn(me.vertices[l.vertex_index].co)
def recalc(o):
    bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);bm.to_mesh(o.data);bm.free()
def fin(parts,n):
    o=join(parts,n);o.data.materials.clear();o.data.materials.append(bpy.data.materials.new('m_'+n));return o
def loft(rings,col,smooth=True):
    m=len(rings[0]);v=[p for r in rings for p in r];f=[(i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j) for i in range(len(rings)-1) for j in range(m)];f+=[tuple(range(m))[::-1],tuple(range((len(rings)-1)*m,len(rings)*m))]
    o=add('l',v,f,None,smooth);recalc(o);setcol(o,(lambda c:col) if isinstance(col,tuple) else col);return o
def af(c,t,n=9):
    up=[];lo=[]
    for i in range(n):x=.5*(1-math.cos(math.pi*i/(n-1)));y=5*t*(.2969*math.sqrt(x)-.126*x-.3516*x*x+.2843*x**3-.1015*x**4);up.append((x*c,y*c));lo.append((x*c,-y*c*.8))
    return up+lo[::-1][1:-1]
# ---------------- Yak-9 fighter. colour: r 0 paint .5 dark .9 glass
reset();P=[];PA=(0,0,0,1);DK=(.5,0,0,1);GL=(.95,0,0,1)
def el(y,w,h,z,n=20):return[(w*math.cos(2*math.pi*j/n),y,z+h*math.sin(2*math.pi*j/n)) for j in range(n)]
S=[(4.2,.10,.10,0),(4.15,.24,.24,0),(3.9,.36,.38,0),(3.2,.44,.50,0),(2.2,.46,.56,-.02),(1.0,.46,.60,-.02),(0,.46,.62,0),(-1.2,.40,.56,.03),(-2.4,.28,.42,.08),(-3.4,.16,.28,.14),(-4.2,.05,.12,.2)]
P.append(loft([el(*q) for q in S],PA));P.append(loft([el(4.2,.17,.17,0,14),el(4.5,.12,.12,0,14),el(4.75,.02,.02,0,14)],DK))
P.append(loft([el(y,w,h,z,14) for y,w,h,z in((1.25,.05,.04,.56),(.9,.30,.26,.56),(.35,.36,.38,.58),(-.4,.36,.38,.58),(-1.3,.26,.24,.52),(-2.2,.06,.06,.45))],lambda c:GL if c.y>-1.0 else PA))
P.append(loft([el(y,w,h,z,12) for y,w,h,z in((.5,.05,.03,-.6),(.3,.22,.14,-.66),(-.6,.24,.17,-.66),(-1.3,.1,.05,-.55))],PA))
for sg in(1,-1):
    P.append(loft([[(sg*x,yl-p,z+q) for p,q in af(c,t)] for x,yl,z,c,t in((.2,1.75,-.32,2.35,.15),(1.2,1.6,-.24,2.15,.14),(3.2,1.15,-.06,1.6,.12),(4.5,.72,.06,1.05,.10),(4.87,.35,.09,.5,.08))],PA))
    P.append(loft([[(sg*x,yl-p,z+q) for p,q in af(c,t)] for x,yl,z,c,t in((.05,-3.05,.32,1.15,.09),(1.2,-3.35,.32,.8,.09),(1.6,-3.6,.32,.35,.08))],PA))
P.append(loft([[(q,yl-p,z) for p,q in af(c,t)] for z,yl,c,t in((.15,-2.75,1.7,.09),(.7,-3.15,1.25,.09),(1.25,-3.45,.85,.08),(1.45,-3.7,.4,.07))],PA))
export([fin(P,'yak')],'yak.glb')
# ---------------- people (metaballs -> smooth meshes). colour: rgb cloth/skin
def body(nm,H,kind,arms,coat,hat,legs=(.03,.03,.035),step=.0):
    mb=bpy.data.metaballs.new('mb');mb.resolution=.045*H/1.7;mb.threshold=.35;ob=bpy.data.objects.new('mb',mb);bpy.context.collection.objects.link(ob);k=H/1.7
    def ell(x,y,z,sx,sy,sz):e=mb.elements.new(type='ELLIPSOID');e.co=(x*k,y*k,z*k);e.size_x,e.size_y,e.size_z=sx*k,sy*k,sz*k;e.radius=1.0;e.stiffness=3
    def limb(a,b,r,n=9):
        for i in range(n):t=i/(n-1);e=mb.elements.new(type='BALL');e.co=tuple((a[j]+(b[j]-a[j])*t)*k for j in range(3));e.radius=r*k*1.22;e.stiffness=2.2
    limb((-.10,step,.06),(-.10,0,.75),.095);limb((.10,-step,.06),(.10,0,.75),.095)
    ell(0,0,1.18,.27,.19,.36);ell(0,0,.90,.29,.21,.30)
    if kind=='w' or kind=='g':ell(0,0,.66,.31,.24,.30)
    elif kind=='m':ell(0,0,.72,.28,.21,.32)
    ell(0,.01,1.60,.135,.145,.165);limb((0,0,1.40),(0,0,1.52),.07,3)
    for sg,arm in((-1,arms[0]),(1,arms[1])):
        sh=(sg*.24,0,1.40)
        if arm=='up':e_=(sg*.36,.10,1.66);h_=(sg*.33,.20,1.94)
        elif arm=='wave':e_=(sg*.45,.06,1.52);h_=(sg*.50,.12,1.82)
        elif arm=='hold':e_=(sg*.32,.04,1.12);h_=(sg*.10,.24,1.10)
        else:e_=(sg*.32,-.02,1.13);h_=(sg*.32,.06,.88)
        limb(sh,e_,.085);limb(e_,h_,.07)
    bpy.context.view_layer.objects.active=ob;ob.select_set(True);bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get();me=bpy.data.meshes.new_from_object(ob.evaluated_get(dg));bpy.data.objects.remove(ob)
    o=bpy.data.objects.new(nm,me);bpy.context.collection.objects.link(o)
    for p in me.polygons:p.use_smooth=True
    sk=(.42,.26,.18,1);co=(*coat,1);le=(*legs,1)
    def cf(c):
        z=c.z/k;x=abs(c.x)/k
        if z>1.50 and x<.18:return(.09,.06,.04,1) if(c.y/k<-.02 or z>1.70) else sk
        hz={'up':z>1.88,'wave':z>1.77,'hold':(c.y/k>.24 and .98<z<1.2),'down':z<.90 and x>.27}
        if x>.05 and any(hz.get(a) for a in arms) and (x>.2 or 'hold' in arms):return sk
        lim={'m':.44,'w':.42,'g':.46,'b':.66}[kind];return co if z>lim else(le if z>.10 else(.02,.015,.012,1))
    setcol(o,cf);Q=[o]
    if hat=='fedora':Q+=[loft([[(r*math.cos(a),r*1.12*math.sin(a)+.0,z) for a in[2*math.pi*j/18 for j in range(18)]] for r,z in((.10*k,1.665*k),(.25*k,1.67*k),(.25*k,1.685*k),(.150*k,1.70*k),(.135*k,1.80*k),(.08*k,1.82*k))],(.05,.045,.04,1))]
    if hat=='cap':Q+=[loft([[(r*math.cos(a),r*1.15*math.sin(a)+dy,z) for a in[2*math.pi*j/16 for j in range(16)]] for r,z,dy in((.14*k,1.67*k,0),(.18*k,1.70*k,.03*k),(.17*k,1.76*k,.01*k),(.05*k,1.79*k,0))],(.11,.09,.065,1))]
    if hat=='scarf':
        s=loft([el2 for el2 in[[(r*math.cos(a),r*1.08*math.sin(a)-.012*k,z) for a in[2*math.pi*j/16 for j in range(16)]] for r,z in((.12*k,1.44*k),(.165*k,1.54*k),(.172*k,1.64*k),(.14*k,1.74*k),(.05*k,1.79*k))]],(.12,.055,.045,1));bm=bmesh.new();bm.from_mesh(s.data);bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().y>.10*k and f.calc_center_median().z<1.70*k],context='FACES');bm.to_mesh(s.data);bm.free();Q.append(s)
    if hat=='hair':Q+=[loft([[(r*math.cos(a),r*1.1*math.sin(a)-.03*k,z) for a in[2*math.pi*j/14 for j in range(14)]] for r,z in((.10*k,1.36*k),(.15*k,1.50*k),(.16*k,1.62*k),(.13*k,1.73*k),(.04*k,1.775*k))],(.13,.075,.03,1))]
    return fin(Q,nm)
reset();pp=[body('boy_up',1.32,'b',('up','up'),(.075,.085,.105),'cap',(.10,.085,.06)),body('girl_up',1.25,'g',('up','wave'),(.13,.045,.040),'hair',(.35,.26,.2)),body('boy_down',1.42,'b',('down','wave'),(.10,.08,.05),'none',(.05,.05,.06)),body('girl_down',1.18,'g',('down','down'),(.07,.10,.125),'hair',(.35,.26,.2)),
 body('man',1.76,'m',('down','down'),(.055,.05,.05),'fedora',step=.05),body('woman',1.66,'w',('hold','hold'),(.12,.10,.09),'scarf'),body('woman2',1.62,'w',('down','hold'),(.08,.11,.10),'scarf'),body('man2',1.74,'m',('hold','down'),(.13,.10,.07),'cap',step=.06)]
print('people',[len(o.data.polygons) for o in pp]);export(pp,'people.glb')
# ---------------- props: sack, crate, flour, parachute, gear
reset()
def sack(nm,sx,sy,sz,sd):
    r=random.Random(sd);bm=bmesh.new();bmesh.ops.create_cube(bm,size=1);bmesh.ops.subdivide_edges(bm,edges=bm.edges[:],cuts=7,use_grid_fill=True);uvl=bm.loops.layers.uv.new('UVMap')
    from mathutils import noise as mn
    for f in bm.faces:
        for l in f.loops:
            c=l.vert.co;l[uvl].uv=(c.x+.5,c.y+.5) if abs(f.normal.z)>.7 else(((c.x if f.normal.y<0 else -c.x)+.5,c.z+.5) if abs(f.normal.y)>.7 else((c.y if f.normal.x>0 else -c.y)+.5,c.z+.5))
    for v in bm.verts:
        c=v.co*2;q=V((c.x*math.sqrt(1-c.y*c.y/2-c.z*c.z/2+c.y*c.y*c.z*c.z/3),c.y*math.sqrt(1-c.z*c.z/2-c.x*c.x/2+c.z*c.z*c.x*c.x/3),c.z*math.sqrt(1-c.x*c.x/2-c.y*c.y/2+c.x*c.x*c.y*c.y/3)));q=c*.52+q*.48;e=abs(c.x)**4*.35;q.z*=1-e;q+=V((0,0,1))*mn.noise(q*3+V((sd,0,0)))*.13+q.normalized()*mn.noise(q*7+V((0,sd,0)))*.045
        v.co=(q.x*sx/2,q.y*sy/2,max(q.z,-.82)*sz/2+sz*.41)
    o=bm_obj(nm,bm,mat('m',(1,1,1)));setcol(o,lambda c:(.0,min(1,.35+c.z/sz*.8),0,1));return o
def crate(nm,sx,sy,sz):
    M_=MB()
    def b(x0,x1,y0,y1,z0,z1,k):
        n=len(M_.uv);M_.box(x0,x1,y0,y1,z0,z1,(k,1,0,1),True)
        for i in range(n,len(M_.v)):
            x,y,z=M_.v[i];f=(i-n)//4;M_.uv[i]=(((x if f in(0,4,5) else -x if f==1 else y if f==2 else -y)+sx/2)/sx,(z/sz if f<4 else(y+sy/2)/sy))
    b(-sx/2,sx/2,-sy/2,sy/2,0,sz,1.0);w=.07
    for x in(-sx/2,sx/2-w):
        for y in(-sy/2-.02,sy/2):b(x,x+w,y,y+.02,0,sz,.6)
    for z in(0,sz-w):
        for y in(-sy/2-.02,sy/2):b(-sx/2,sx/2,y,y+.02,z,z+w,.6)
    return M_.obj(nm)
props=[sack('coal',.95,.55,.42,1),sack('flour',.80,.50,.30,4),crate('med',.80,.55,.5)]
v=[];f=[];n=20
for i in range(7):
    a=i/6*1.25
    for j in range(n):t=2*math.pi*j/n;sc=1+.05*math.cos(t*4)*(i/6);v.append((.42*math.sin(a)*math.cos(t)*sc,.42*math.sin(a)*math.sin(t)*sc,.42*math.cos(a)*.8+.75))
for i in range(6):
    for j in range(n):f.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
ch=add('c',v,f,mat('m',(1,1,1)),True);setcol(ch,lambda c:(.3,1,0,1));q=[ch]
for j in range(4):
    t=math.pi/4+j*math.pi/2;s_=cyl((.39*math.cos(t),.39*math.sin(t),.86),(0,0,.07),.006,mat('m',(1,1,1)),seg=4);setcol(s_,lambda c:(.3,.4,0,1));q.append(s_)
bx=box((0,0,.03),(.15,.09,.05),mat('m',(1,1,1)),0);setcol(bx,lambda c:(.45,1,0,1));q.append(bx);props.append(join(q,'chute'))
export(props,'props.glb')
reset();g=[];m0=mat('m',(1,1,1))
for x,y,wz in((4.75,1.0,.58),(-4.75,1.0,.58),(0,11.2,.42)):
    top=-.9 if x else -1.0;gz=-3.4
    s_=cyl((x,y,top),(x,y,gz+wz),.11 if x else .08,m0,seg=10);setcol(s_,lambda c:(.12,0,0,1));g.append(s_);d=cyl((x,y-.9,top),(x,y,gz+wz+.6),.05,m0,seg=8);setcol(d,lambda c:(.12,0,0,1));g.append(d)
    for sg in(-1,1):
        off=.36 if x else .18;w=torus((0,0,0),wz*.66,wz*.34,m0,n=20,k=8,axis='y')
        for vv in w.data.vertices:c=vv.co.copy();vv.co=(x+sg*off+c.y*.62,y+c.x,gz+wz+c.z)
        setcol(w,lambda c:(0,1,0,1));g.append(w);h=cyl((x+sg*off-.1,y,gz+wz),(x+sg*off+.1,y,gz+wz),wz*.4,m0,seg=12);setcol(h,lambda c:(.12,0,0,1));g.append(h)
export([fin(g,'gear')],'gear.glb')
# ---------------- street + rubble (same builder as the city)
src=open('/root/work/city.py').read();reset();C=MB();rnd=random.Random(23);exec(src.split('# frame: runway')[1].split('# rows of blocks')[0].split('\n',1)[1])
y=-10
for side,rr in((-1,(0,0,0,0,0,0)),(1,(0,0,0,0,0,0))):
    y=0
    for i in range(6):
        w=[19.2,22.4,16,19.2,22.4,19.2][(i+(side>0)*2)%6];building(side*15.2,y+w/2,w-.04,12.5,math.pi/2,5,rr[i]);y+=w
building(0,132,38.4,13,0,5,0);building(-36,132,30,13,0,5,0);building(36,132,30,13,0,5,0)
for sx in(-1,1):
    a,b=(-8.95,-6.2) if sx<0 else(6.2,8.95);C.box(a,b,-20,124,0,.16,(.25,.3,0,1))
st=C.obj('street');export([st],'street.glb')
C=MB()
def heap(cx,cy,R,H,seed):
    from mathutils import noise as mn
    n=26
    def P(i,j):x=(i/n*2-1);y=(j/n*2-1);r=math.hypot(x,y);h=max(0,1-r)**.8*H;q=mn.noise(V((x*3+seed,y*3,0)))*.35+mn.noise(V((x*9+seed,y*9,2)))*.16;return(cx+x*R*1.7,cy+y*R,max(-.05,h*(1+q)+q*.3*(r<.95)))
    for i in range(n):
        for j in range(n):C.q([P(i,j),P(i+1,j),P(i+1,j+1),P(i,j+1)],None,(.25,.45+.25*rnd.random(),0,1))
    for k in range(260):
        a=rnd.uniform(0,6.28);r=rnd.random()**.6;x=cx+math.cos(a)*r*R*1.6;y=cy+math.sin(a)*r*R*.95;s=rnd.uniform(.09,.30);z=max(0,1-r)**.8*H;C.box(x-s,x+s,y-s*.6,y+s*.6,z-.1,z+s*.7,(.75 if rnd.random()<.7 else .25,rnd.random(),0,1))
heap(0,0,6.5,2.3,1);heap(-15,2,5,1.6,9);heap(14,1.5,6,1.9,15)
for i in range(-14,15):C.box(i*2.6-.05,i*2.6+.05,9.95,10.05,0,2.4,(.5,.2,0,1))
for z in(.5,1.1,1.7,2.3):C.box(-37,37,9.99,10.01,z-.012,z+.012,(.5,.2,0,1))
export([C.obj('rubble')],'rubble.glb')
