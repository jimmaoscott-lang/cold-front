import json,math,cairocffi as c,numpy as np,cv2
from shapely.geometry import shape,box,Polygon,Point,LineString
from shapely.ops import unary_union,transform
from shapely.affinity import scale
O='/home/claude/cold-front/textures/';G='geo/'
noise=cv2.imread(O+'noise.png').astype(np.float32)/255
adm=[f for f in json.load(open(G+'adm1.geojson'))['features'] if f['properties']['adm0_a3']=='DEU'];ST={f['properties']['name']:shape(f['geometry']).buffer(0) for f in adm}
ctry=[(f['properties']['ADMIN'],shape(f['geometry']).buffer(0)) for f in json.load(open(G+'c50.geojson'))['features']]
BW=ST['Baden-Württemberg'];nBW=BW.intersection(box(5,48.72,12,51));sBW=BW.difference(nBW)
Z={'US':unary_union([ST['Bayern'],ST['Hessen'],ST['Bremen'],nBW]),'UK':unary_union([ST[s] for s in('Schleswig-Holstein','Hamburg','Niedersachsen','Nordrhein-Westfalen')]),'FR':unary_union([ST['Rheinland-Pfalz'],ST['Saarland'],sBW]),'SU':unary_union([ST[s] for s in('Mecklenburg-Vorpommern','Brandenburg','Sachsen-Anhalt','Thüringen','Sachsen')])}
# Berlin sectors from boroughs
bz={f['properties']['spatial_alias']:shape(f['geometry']).buffer(0) for f in json.load(open(G+'ort.geojson'))['features']};print(list(bz))
mi=bz['Mitte'];fk=[v for k,v in bz.items() if k.startswith('Friedrichshain')][0]
line=Polygon([(13.0,52.4),(13.377,52.4),(13.377,52.531),(13.40,52.541),(13.41,52.6),(13.0,52.6)]);wM=mi.intersection(line);eM=mi.difference(wM)
kz=Polygon([(13.3,52.4),(13.6,52.4),(13.6,52.488),(13.4545,52.4945),(13.443,52.5025),(13.425,52.5075),(13.407,52.5055),(13.377,52.5075),(13.3,52.5075)]);kr=fk.intersection(kz);fr=fk.difference(kr)
tg=wM.intersection(box(13,52.4,13.5,52.531));wd=wM.difference(tg)
B={'US':unary_union([bz['Steglitz-Zehlendorf'],bz['Tempelhof-Schöneberg'],bz['Neukölln'],kr]),'UK':unary_union([bz['Charlottenburg-Wilmersdorf'],bz['Spandau'],tg]),'FR':unary_union([bz['Reinickendorf'],wd])}
B['SU']=unary_union([bz['Pankow'],bz['Treptow-Köpenick'],bz['Marzahn-Hellersdorf'],bz['Lichtenberg'],eM,fr])
WB=unary_union([B[k] for k in('US','UK','FR')]);BE=unary_union(list(B.values()))
COL={'US':(.80,.66,.36),'UK':(.77,.52,.45),'FR':(.47,.58,.64),'SU':(.66,.28,.22)};INK=(.13,.105,.08)
class Map:
    def __init__(s,W,H,ext,cosl=None):
        s.W,s.H=W,H;s.x0,s.y0,s.x1,s.y1=ext;s.S=c.ImageSurface(c.FORMAT_ARGB32,W,H);s.g=c.Context(s.S)
    def p(s,x,y):return((x-s.x0)/(s.x1-s.x0)*s.W,(s.y1-y)/(s.y1-s.y0)*s.H)
    def path(s,geo):
        for q in(geo.geoms if hasattr(geo,'geoms') else[geo]):
            if q.geom_type!='Polygon':continue
            for r in[q.exterior]+list(q.interiors):
                for i,(x,y) in enumerate([a[:2] for a in r.coords]):(s.g.move_to if i==0 else s.g.line_to)(*s.p(x,y))
                s.g.close_path()
    def fill(s,geo,col,a=1):s.path(geo);s.g.set_source_rgba(*col,a);s.g.set_fill_rule(c.FILL_RULE_EVEN_ODD);s.g.fill()
    def stroke(s,geo,col,w,a=1,dash=None):
        s.path(geo);s.g.set_source_rgba(*col,a);s.g.set_line_width(w);s.g.set_dash(dash or []);s.g.set_line_join(c.LINE_JOIN_ROUND);s.g.stroke();s.g.set_dash([])
    def txt(s,t,x,y,z,col=INK,sp=0,rot=0,bold=True,a=1,raw=False,halo=None):
        g=s.g;g.select_font_face('Barlow Condensed' if bold else 'Barlow Condensed Medium',c.FONT_SLANT_NORMAL,c.FONT_WEIGHT_BOLD if bold else c.FONT_WEIGHT_NORMAL);g.set_font_size(z)
        X,Y=(x,y) if raw else s.p(x,y);w=sum(g.text_extents(ch)[4]+sp for ch in t)-sp;g.save();g.translate(X,Y);g.rotate(rot);cx=-w/2
        for ps in((1,0) if halo else(0,)):
            cx=-w/2
            for ch in t:
                g.move_to(cx,z*.34)
                if ps:g.text_path(ch);g.set_source_rgba(*halo,.75);g.set_line_width(z*.22);g.set_line_join(c.LINE_JOIN_ROUND);g.stroke()
                else:g.set_source_rgba(*col,a);g.show_text(ch)
                cx+=g.text_extents(ch)[4]+sp
        g.restore();g.new_path()
    def arr(s):return np.frombuffer(s.S.get_data(),np.uint8).reshape(s.H,s.S.get_stride()//4,4)[:,:s.W].copy()
def paper(a,fold=(3,3),seed=0):
    H,W=a.shape[:2];n=cv2.resize(np.roll(noise,seed,0),(W,H),interpolation=cv2.INTER_CUBIC);f=np.tile(noise,(H//512+1,W//512+1,1))[:H,:W];b=a[...,:3].astype(np.float32)/255
    m=(.86+.22*n[...,1])*(.95+.1*f[...,0]);m=m[...,None]*np.array([.97-.0,1,1.0])[None,None]
    y,x=np.mgrid[0:H,0:W].astype(np.float32);e=np.minimum(np.minimum(x,W-x),np.minimum(y,H-y));m*=(1-.28*np.exp(-e/60))[...,None]
    for i in range(1,fold[0]):d=x-W*i/fold[0];m*=(1-.16*np.exp(-np.abs(d)/3)-.06*np.sign(d)*np.exp(-np.abs(d)/50))[...,None]
    for i in range(1,fold[1]):d=y-H*i/fold[1];m*=(1-.16*np.exp(-np.abs(d)/3)-.06*np.sign(d)*np.exp(-np.abs(d)/50))[...,None]
    st=np.clip((n[...,2]-.62)*4,0,1)[...,None];b=b*(1-st*np.array([.22,.14,.07]));return np.clip(b*m*255,0,255).astype(np.uint8)
LAND=(.845,.80,.70);SEA=(.60,.68,.685)
# ---------- Germany table map
E=(5.6,48.6,15.62,54.9);N=2048
m=Map(N,N,E);g=m.g;g.set_source_rgb(*SEA);g.paint()
for n,s_ in ctry:
    if s_.intersects(box(*E)):m.fill(s_,LAND);m.stroke(s_,INK,2,.55)
for k in Z:m.fill(Z[k],COL[k],.92)
for f in adm:m.stroke(shape(f['geometry']),INK,1.2,.16)
for f in json.load(open(G+'riv.geojson'))['features']:
    if not f['geometry']:continue
    s_=shape(f['geometry'])
    if not s_.intersects(box(*E)):continue
    for q in(s_.geoms if hasattr(s_,'geoms') else[s_]):
        for i,(x,y) in enumerate([a[:2] for a in q.coords]):(g.move_to if i==0 else g.line_to)(*m.p(x,y))
    g.set_source_rgba(.25,.36,.42,.7);g.set_line_width(3.2);g.stroke()
for k in Z:m.stroke(Z[k],INK,5 if k!='SU' else 9,.8)
for x in range(6,16):g.move_to(*m.p(x,40));g.line_to(*m.p(x,60))
for y in range(49,55):g.move_to(*m.p(0,y));g.line_to(*m.p(20,y))
g.set_source_rgba(*INK,.13);g.set_line_width(1.5);g.stroke()
m.fill(B['SU'],(.52,.16,.12));m.fill(WB,(.90,.80,.48));m.stroke(BE,INK,6);m.stroke(WB,INK,3)
C={'Hamburg':(9.99,53.55),'Hanover':(9.73,52.37),'Frankfurt':(8.68,50.11),'Munich':(11.57,48.8)}
ROADS=[[(10.95,52.22),(11.6,52.15),(12.2,52.25),(13.1,52.42)],[(10.75,53.45),(11.6,53.1),(12.5,52.75),(13.15,52.55)],[(10.1,50.95),(11.0,50.97),(12.0,51.35),(12.7,51.9),(13.2,52.40)],[(11.55,50.35),(12.0,51.2),(12.55,51.85),(13.25,52.40)]]
W0=[[(9.73,52.37),(10.95,52.22)],[(9.99,53.55),(10.75,53.45)],[(8.68,50.11),(10.1,50.95)],[(11.4,49.4),(11.55,50.35)]]
for r in ROADS+W0:
    for i,q in enumerate(r):(g.move_to if i==0 else g.line_to)(*m.p(*q))
g.set_source_rgba(*INK,.75);g.set_line_width(7);g.stroke_preserve();g.set_source_rgba(.93,.88,.76,1);g.set_line_width(3);g.stroke()
def city(n,x,y,z=46,dx=0,dy=-44):
    X,Y=m.p(x,y);g.arc(X,Y,11,0,7);g.set_source_rgb(*INK);g.fill();g.arc(X,Y,5,0,7);g.set_source_rgb(*LAND);g.fill();m.txt(n,X+dx,Y+dy,z,raw=True,halo=LAND)
city('Hamburg',*C['Hamburg']);city('Hanover',*C['Hanover']);city('Frankfurt',*C['Frankfurt'],dx=0,dy=46)
X,Y=m.p(13.4,52.5);m.txt('BERLIN',X,Y-104,84,raw=True,halo=(.93,.80,.70),sp=4)
m.txt('AMERICAN ZONE',11.35,49.25,78,sp=6,a=.85);m.txt('BRITISH ZONE',8.35,52.86,74,sp=6,a=.85);m.txt('FRENCH',7.35,49.75,54,sp=4,a=.85);m.txt('ZONE',7.35,49.52,54,sp=4,a=.85);m.txt('SOVIET ZONE',12.35,53.62,84,sp=8,col=(.97,.90,.80),a=.95)
m.txt('North Sea',6.6,54.35,58,bold=False,a=.6);m.txt('POLAND',15.1,51.9,54,a=.45,rot=-1.2,sp=8);m.txt('CZECHOSLOVAKIA',14.1,50.0,56,a=.45,sp=5)
g.rectangle(26,26,N-52,N-52);g.set_source_rgba(*INK,.8);g.set_line_width(5);g.stroke();g.rectangle(42,42,N-84,N-84);g.set_line_width(2);g.stroke()
g.rectangle(80,1770,560,200);g.set_source_rgb(*LAND);g.fill_preserve();g.set_source_rgb(*INK);g.set_line_width(4);g.stroke();m.txt('GERMANY',360,1825,78,raw=True,sp=8);m.txt('Zones of occupation, June 1948',360,1888,40,raw=True,bold=False)
g.rectangle(180,1925,240,12);g.fill();m.txt('100 miles',500,1931,34,raw=True,bold=False)   # 100 mi
mi100=160.9/ (111.32*math.cos(math.radians(51.75)))/(E[2]-E[0])*N;print('100 miles px',mi100)
cv2.imwrite('map_germany.png',m.arr());cv2.imwrite(O+'map_germany.jpg',paper(m.arr()),[1,90])
# overlays
def gray(fn,n=1024):
    q=Map(n,n,E);q.g.set_source_rgb(0,0,0);q.g.paint();fn(q);return q.arr()[...,1]
soviet=gray(lambda q:q.fill(Z['SU'],(1,1,1)));west=gray(lambda q:q.fill(WB,(1,1,1)))
AIR=[[(9.99,53.60),(13.25,52.53)],[(9.2,52.28),(13.25,52.50)],[(8.68,50.11),(13.25,52.46)]]
def cor(q):
    for a,b in AIR:q.g.move_to(*q.p(*a));q.g.line_to(*q.p(*b))
    q.g.set_source_rgb(1,1,1);q.g.set_line_width(32/ (111.32*math.cos(math.radians(51.75)))/(E[2]-E[0])*q.W);q.g.stroke()
band=gray(cor);yy,xx=np.mgrid[0:1024,0:1024];lon=E[0]+xx/1024*(E[2]-E[0]);prog=np.clip((lon-8.5)/(13.3-8.5),0,1)*255
def blk(q):
    q.g.set_source_rgb(.45,.45,.45);q.g.set_line_width(7);q.g.set_dash([14,8])
    for r in ROADS:
        for i,p in enumerate(r):(q.g.move_to if i==0 else q.g.line_to)(*q.p(*p))
        q.g.stroke()
    q.g.set_dash([]);q.g.set_source_rgb(1,1,1);q.g.set_line_width(13);q.g.set_line_cap(c.LINE_CAP_ROUND)
    for r in ROADS:
        x,y=q.p(*r[0]);d=21;q.g.move_to(x-d,y-d);q.g.line_to(x+d,y+d);q.g.move_to(x+d,y-d);q.g.line_to(x-d,y+d);q.g.stroke()
block=gray(blk)
zone=[gray(lambda q,k=k:q.fill(Z[k],(1,1,1))) for k in('FR','UK','US')];cv2.imwrite(O+'map_zone.png',np.dstack(zone))
def one(i):
    def f(q):
        a,b=AIR[i];q.g.move_to(*q.p(*a));q.g.line_to(*q.p(*b));q.g.set_source_rgb(1,1,1);q.g.set_line_width(32/(111.32*math.cos(math.radians(51.75)))/(E[2]-E[0])*q.W);q.g.stroke()
    return gray(f)
cv2.imwrite(O+'map_air.png',np.dstack([one(2),one(1),one(0)]))
cv2.imwrite(O+'map_ov1.png',np.dstack([prog.astype(np.uint8),west,soviet]));cv2.imwrite(O+'map_ov2.png',np.dstack([np.zeros_like(band),block,band]))
json.dump(dict(air=[[Map(1,1,E).p(*q) for q in a] for a in AIR],roads=[[Map(1,1,E).p(*q) for q in r] for r in ROADS],berlin=Map(1,1,E).p(13.38,52.5)),open('map.json','w'));print(open('map.json').read())
# ---------- Berlin sector card
x0,y0,x1,y1=BE.bounds;cx,cy=(x0+x1)/2,(y0+y1)/2-.01;h=.215;w=h/math.cos(math.radians(52.5));EB=(cx-w,cy-h,cx+w,cy+h)
m=Map(1024,1024,EB);g=m.g;g.set_source_rgb(.72,.50,.42);g.paint()
for k in B:m.fill(B[k],{'US':(.86,.72,.40),'UK':(.80,.57,.50),'FR':(.52,.63,.69),'SU':(.60,.22,.17)}[k])
for q in bz.values():m.stroke(q,INK,1.5,.25)
for k in B:m.stroke(B[k],INK,5,.8)
m.stroke(WB,(.08,.06,.05),10)
m.txt('BRITISH',13.20,52.515,50,sp=3);m.txt('FRENCH',13.30,52.592,48,sp=3);m.txt('AMERICAN',13.31,52.432,50,sp=3);m.txt('SOVIET',13.555,52.53,60,sp=5,col=(.97,.9,.8))
X,Y=m.p(13.402,52.473);g.arc(X,Y,9,0,7);g.set_source_rgb(*INK);g.fill();m.txt('Tempelhof',X,Y-26,34,raw=True,halo=(.86,.72,.40))
g.rectangle(16,16,992,992);g.set_source_rgba(*INK,.8);g.set_line_width(5);g.stroke();m.txt('BERLIN',190,86,84,raw=True,sp=8);m.txt('Sectors, 1948',190,142,38,raw=True,bold=False)
cv2.imwrite(O+'map_berlin.jpg',paper(m.arr(),(2,2),90),[1,90]);wm=Map(512,512,EB);wm.g.set_source_rgb(0,0,0);wm.g.paint();wm.fill(WB,(1,1,1));cv2.imwrite(O+'map_berlin_ov.png',wm.arr()[...,:3])
def bzk(k):q=Map(512,512,EB);q.g.set_source_rgb(0,0,0);q.g.paint();q.fill(B[k],(1,1,1));return q.arr()[...,1]
cv2.imwrite(O+'map_berlin_zone.png',np.dstack([bzk(k) for k in('FR','UK','US')]))
# ---------- North Atlantic
la0,lo0=math.radians(50),math.radians(-32)
def prj(x,y,z=None):
    x,y=np.radians(np.asarray(x)),np.radians(np.asarray(y));k=np.sqrt(2/np.maximum(1+math.sin(la0)*np.sin(y)+math.cos(la0)*np.cos(y)*np.cos(x-lo0),1e-3));return k*np.cos(y)*np.sin(x-lo0),k*(math.cos(la0)*np.sin(y)-math.sin(la0)*np.cos(y)*np.cos(x-lo0))
clip=box(-140,18,75,85);EA=(-.86,-.52,.98,.60)
m=Map(2048,1246,EA);g=m.g;g.set_source_rgb(*SEA);g.paint();NATO=['Iceland','Norway','Denmark','United Kingdom','Netherlands','Belgium','Luxembourg','France','Italy','Portugal','Canada','United States of America'];ix=Map(1024,623,EA);ix.g.set_antialias(c.ANTIALIAS_NONE);ix.g.set_source_rgb(0,0,0);ix.g.paint()
for lo in range(-140,80,15):
    P=[prj(lo,a) for a in range(18,86,3)];[(g.move_to if i==0 else g.line_to)(*m.p(*q)) for i,q in enumerate(P)]
for a in range(20,86,10):P=[prj(lo,a) for lo in range(-140,76,3)];[(g.move_to if i==0 else g.line_to)(*m.p(*q)) for i,q in enumerate(P)]
g.set_source_rgba(*INK,.14);g.set_line_width(1.5);g.stroke();EAST=['Russia','Poland','Czechia','Slovakia','Hungary','Romania','Bulgaria','Albania','Ukraine','Belarus','Lithuania','Latvia','Estonia','Moldova','Georgia','Armenia','Azerbaijan','Kazakhstan']
def d(q):return transform(lambda x,y,z=None:prj(x,y),q.segmentize(1.0))
for n,s_ in ctry:
    s_=s_.intersection(clip)
    if s_.is_empty:continue
    if n=='Germany':
        for q,col in((unary_union([Z['US'],Z['UK'],Z['FR']]),LAND),(unary_union([Z['SU'],BE]),COL['SU'])):m.fill(d(q),col);m.stroke(d(q),INK,1.6,.6)
        continue
    m.fill(d(s_),COL['SU'] if n in EAST else LAND);m.stroke(d(s_),INK,1.6,.6)
    if n in NATO:v=(NATO.index(n)+1)*20/255;ix.fill(d(s_),(v,v,v))
X,Y=m.p(*prj(13.4,52.5));g.arc(X,Y,8,0,7);g.set_source_rgb(.95,.82,.4);g.fill_preserve();g.set_source_rgb(*INK);g.set_line_width(3);g.stroke()
m.txt('SOVIET UNION',*prj(42,56),52,sp=6,col=(.97,.9,.8),rot=.5);m.txt('ATLANTIC OCEAN',*prj(-38,42),64,sp=12,a=.45);m.txt('UNITED STATES',*prj(-85,37.5),44,sp=3,rot=-.5);m.txt('CANADA',*prj(-95,56),54,sp=6,rot=-.5)
g.rectangle(24,24,2000,1198);g.set_source_rgba(*INK,.8);g.set_line_width(5);g.stroke()
cv2.imwrite(O+'map_nato.jpg',paper(m.arr(),(4,2),200),[1,90]);cv2.imwrite(O+'map_nato_ov.png',ix.arr()[...,:3])
a=cv2.imread(O+'map_germany.jpg');b=cv2.imread(O+'map_berlin.jpg');n=cv2.imread(O+'map_nato.jpg')
cv2.imwrite('maps.jpg',np.vstack([np.hstack([cv2.resize(a,(1000,1000),interpolation=3),cv2.resize(b,(1000,1000),interpolation=3)]),cv2.resize(n,(2000,1217),interpolation=3)]))
