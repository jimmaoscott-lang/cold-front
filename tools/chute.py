import sys;sys.path.insert(0,'/root/work')
from bl import *
import numpy as np
reset();v=[];uv=[];f=[];n=25;m=bpy.data.materials.new('cloth')
def P(u,w):
    r=max(abs(u),abs(w));d=math.hypot(u,w);a=math.atan2(w,u);co=abs(math.sin(2*a))**3*r   # corners pulled in and down by the strings
    x=u*.205*(1-.10*d*d);y=w*.205*(1-.10*d*d);z=.40+.145*(1-min(1.6,d*d))**1 - .055*co*d; z+=.010*math.sin(a*8)*r**3*(1-co)+.016*(1-co)*r**6
    return(x,y,z)
for i in range(n):
    for j in range(n):u=i/(n-1)*2-1;w=j/(n-1)*2-1;v.append(P(u,w));uv.append((i/(n-1),j/(n-1)))
f=[(i*n+j,i*n+j+1,(i+1)*n+j+1,(i+1)*n+j) for i in range(n-1) for j in range(n-1)]
o=add('chute',v,f,m,True);u=o.data.uv_layers.new(name='UV')
for l in o.data.loops:u.data[l.index].uv=uv[l.vertex_index]
def tag(o,c):
    a=o.data.color_attributes.new('Col','FLOAT_COLOR','CORNER')
    for d in a.data:d.color=(c,1,1,1)
tag(o,0);Q=[o];st=bpy.data.materials.new('s')
for a in(-1,1):
    for b in(-1,1):q=cyl(P(a*.985,b*.985),(a*.012,b*.03,.040),.0016,m,.0016,4);q.data.uv_layers.new(name='UV');tag(q,.35);Q.append(q)
def bar(sx,sy,sz,c,cz):
    b=box((0,0,cz),(sx,sy,sz),m,.004,None,2);u=b.data.uv_layers.new(name='UV')
    for p in b.data.polygons:
        for l in p.loop_indices:q=b.data.vertices[b.data.loops[l].vertex_index].co;u.data[l].uv=(q.y/.13+.5,(q.x/.055+.5) if abs(p.normal.x)<.7 else (q.z-cz)/.055+.5)
    b.data.transform(M.Translation((0,0,.030))@M.Rotation(1.0,4,'Y')@M.Scale(1.25,4)@M.Translation((0,0,-.030)));tag(b,c);Q.append(b)
bar(.050,.118,.013,.7,.030);bar(.044,.134,.007,1.0,.030)
r=join(Q,'chute');export([r],'chute.glb')
