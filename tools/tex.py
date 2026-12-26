import cairocffi as c, math, numpy as np, cv2
O='/home/claude/cold-front/textures/'
# ---- dial atlas 4x4, 256 each
S=c.ImageSurface(c.FORMAT_ARGB32,1024,1024);g=c.Context(S);g.set_source_rgb(.012,.014,.016);g.paint()
G=(.62,.95,.72)
def txt(s,x,y,z,b=True,col=G,a=1):
    g.new_path()
    g.select_font_face('DejaVu Sans',c.FONT_SLANT_NORMAL,c.FONT_WEIGHT_BOLD if b else c.FONT_WEIGHT_NORMAL);g.set_font_size(z);e=g.text_extents(s);g.set_source_rgba(*col,a);g.move_to(x-e[2]/2-e[0],y-e[3]/2-e[1]);g.show_text(s);g.new_path()
def cell(i):
    g.identity_matrix();g.reset_clip();g.translate((i%4)*256+128,(i//4)*256+128);g.arc(0,0,126,0,7);g.clip()
    p=c.RadialGradient(-20,-30,10,0,0,126);p.add_color_stop_rgb(0,.05,.055,.06);p.add_color_stop_rgb(1,.012,.014,.016);g.set_source(p);g.paint()
def ticks(n,a0,a1,r0,r1,w,sub=1,col=G):
    for k in range(n*sub+1):
        a=math.radians(a0+(a1-a0)*k/(n*sub)-90);M=k%sub==0;r=r0 if M else r0+(r1-r0)*.45
        g.set_line_width(w if M else w*.5);g.set_source_rgb(*col);g.move_to(r*math.cos(a),r*math.sin(a));g.line_to(r1*math.cos(a),r1*math.sin(a));g.stroke()
def nums(L,a0,a1,r,z):
    for k,s in enumerate(L):
        a=math.radians(a0+(a1-a0)*k/(len(L)-1)-90);txt(s,r*math.cos(a),r*math.sin(a),z)
def needle(deg,l,w=7,tail=26):
    g.new_path();g.save();g.rotate(math.radians(deg));g.set_source_rgb(*G);g.move_to(-w/2,tail);g.line_to(-w*.7,-l*.6);g.line_to(0,-l);g.line_to(w*.7,-l*.6);g.line_to(w/2,tail);g.close_path();g.fill();g.arc(0,0,10,0,7);g.set_source_rgb(.06,.06,.06);g.fill();g.restore()
def arc(a0,a1,r,w,col):
    g.new_path()
    g.set_line_width(w);g.set_source_rgb(*col);g.arc(0,0,r,math.radians(a0-90),math.radians(a1-90));g.stroke()
cell(0);ticks(10,0,360,92,114,5,5);nums(list('0123456789')+['0'],0,360,74,30);txt('ALT',0,38,15);txt('1000 FEET',0,-36,11)      # altimeter (live needle)
cell(1);ticks(9,20,340,92,114,5,2);nums(['40','60','80','100','120','140','160','180','200','220'],20,340,72,21);txt('MPH',0,40,16)     # airspeed (live)
cell(2);  # horizon face
cell(3);ticks(12,0,360,90,114,5,6);nums(['N','3','6','E','12','15','S','21','24','W','30','33','N'],0,360,70,25);txt('GYRO',0,0,14)
g.set_source_rgb(*G);g.set_line_width(5);g.move_to(0,-60);g.line_to(0,52);g.stroke()
cell(4);ticks(4,-180,0,92,114,5,2);ticks(4,0,180,92,114,5,2);txt('UP',-46,-40,16);txt('DOWN',-42,42,14);txt('0',-78,0,24);txt('CLIMB',30,0,13);needle(-112,92)
cell(5);txt('TURN',0,-66,16);g.set_source_rgb(*G);g.rectangle(-5,-52,10,70);g.fill();g.set_line_width(3);g.arc(0,-40,110,.35*math.pi,.65*math.pi);g.stroke();g.arc(0,-24,110,.36*math.pi,.64*math.pi);g.stroke();g.arc(0,78,9,0,7);g.fill()
cell(6);g.new_path();txt('L',-84,0,24);txt('R',84,0,24);txt('GLIDE PATH',0,92,14);[ (g.arc(x,0,4,0,7),g.set_source_rgb(*G),g.fill()) for x in(-60,-40,-20,20,40,60)];[ (g.arc(0,y,4,0,7),g.set_source_rgb(*G),g.fill()) for y in(-60,-40,-20,20,40,60)]
cell(7);ticks(8,-135,135,92,114,5,5);nums(['10','15','20','25','30','35','40','45','50'],-135,135,72,19);arc(20,80,118,7,(.1,.6,.2));arc(100,135,118,7,(.7,.1,.05));txt('M.P.',0,48,17);needle(35,88);needle(29,88)
cell(8);ticks(7,-135,135,92,114,5,5);nums(['0','5','10','15','20','25','30','35'],-135,135,70,20);arc(30,85,118,7,(.1,.6,.2));txt('RPM',0,48,17);txt('x100',0,68,12);needle(62,88);needle(57,88)
cell(9);ticks(5,-120,120,88,112,5,4);nums(['0','50','100','150','200','250'],-120,120,66,18);arc(0,60,117,7,(.1,.6,.2));txt('OIL',0,48,17);txt('PSI',0,68,13);needle(22,84)
cell(10);ticks(5,-120,120,88,112,5,4);nums(['0','20','40','60','80','100'],-120,120,66,18);arc(20,75,117,7,(.6,.45,.05));txt('CYL',0,46,16);txt('TEMP °C',0,66,13);needle(48,84)
cell(11);ticks(4,-120,120,88,112,5,5);nums(['E','¼','½','¾','F'],-120,120,66,22);txt('FUEL',0,50,17);needle(-20,84)
cell(12);ticks(12,0,360,92,114,6,5);nums(['12','1','2','3','4','5','6','7','8','9','10','11','12'],0,360,74,22);txt('8 DAYS',0,34,11);needle(172,60,8);needle(80,86,6)
cell(13);  # attitude ball (rolls behind)
g.set_source_rgb(.10,.17,.24);g.rectangle(-128,-128,256,128);g.fill();g.set_source_rgb(.09,.06,.035);g.rectangle(-128,0,256,128);g.fill();g.set_source_rgb(*G);g.set_line_width(5);g.move_to(-128,0);g.line_to(128,0);g.stroke()
for y in(-50,-25,25,50):g.set_line_width(3);g.move_to(-22,y);g.line_to(22,y);g.stroke()
cell(14);needle(0,96,9,30)
cell(15);g.set_source_rgb(1,1,1);g.paint()
S.write_to_png('dials.png');im=cv2.imread('dials.png',-1);im=im if im.shape[2]==4 else cv2.cvtColor(im,cv2.COLOR_BGR2BGRA)
# needle cell: black -> alpha
y,x=np.mgrid[0:256,0:256];n=im[768:1024,512:768];lum=n[...,:3].max(2).astype(float);n[...,3]=np.clip((lum-40)*4,0,255)
cv2.imwrite(O+'dials.png',im)
# ---- star and bar
S=c.ImageSurface(c.FORMAT_ARGB32,512,256);g=c.Context(S);bl=(.02,.05,.16);w=(.75,.77,.78)
g.set_source_rgb(*bl);g.rectangle(8,84,496,88);g.fill();g.set_source_rgb(*w);g.rectangle(18,94,476,68);g.fill();g.set_source_rgb(.45,.03,.03);g.rectangle(18,117,476,22);g.fill()
g.arc(256,128,112,0,7);g.set_source_rgb(*bl);g.fill();g.set_source_rgb(*w)
for k in range(5):
    for r,o in((104,0),(40,36)):
        a=math.radians(k*72+o-90);(g.line_to)(256+r*math.cos(a),128+r*math.sin(a))
g.fill();S.write_to_png(O+'star.png')
# ---- tiling noise: r fbm, g fbm2, b fine, a white
rng=np.random.default_rng(5)
def fb(n,o,s,p=.5):
    a=np.zeros((n,n));w=1
    for k in range(o):
        q=rng.random((s,s)).astype(np.float32);q=np.pad(q,2,mode='wrap');b=cv2.resize(q,None,fx=n/s,fy=n/s,interpolation=cv2.INTER_CUBIC);m=int(2*n/s);a+=w*b[m:m+n,m:m+n];w*=p;s*=2
        if s>n//2:break
    a-=a.min();return a/a.max()
N=np.dstack([fb(512,3,64),fb(512,7,8,.6),fb(512,7,4,.55)]);cv2.imwrite(O+'noise.png',(N*255).astype(np.uint8))
# ---- cloud puffs 2x2
P=np.zeros((512,512),np.float32);yy,xx=np.mgrid[-1:1:256j,-1:1:256j]
for i in range(4):
    f=fb(256,6,4,.55);r=np.sqrt(xx**2+yy**2);a=np.clip((f*1.5-.15)-r*1.05,0,1);a=a*np.clip((1-r)*3,0,1);P[(i//2)*256:(i//2+1)*256,(i%2)*256:(i%2+1)*256]=a**1.1
rgba=np.full((512,512,4),255,np.uint8);rgba[...,3]=np.clip(P*255,0,255);cv2.imwrite(O+'puffs.png',rgba)

# ---- bare winter trees, 4 across
import random
random.seed(3);S=c.ImageSurface(c.FORMAT_ARGB32,1024,256);g=c.Context(S);g.set_source_rgb(.05,.055,.05);g.set_line_cap(c.LINE_CAP_ROUND)
def br(x,y,a,l,w):
    x2=x+l*math.cos(a);y2=y+l*math.sin(a);g.set_line_width(max(w,.9));g.move_to(x,y);g.line_to(x2,y2);g.stroke()
    if l<5:return
    for k in range(random.choice([2,3,3])):br(x2,y2,a+random.uniform(-.44,.44)+(-math.pi/2-a)*.10,l*random.uniform(.66,.86),w*.66)
def tree(x,y):
    a=-math.pi/2;w=9;n=10
    for i in range(n):
        l=26*(1-i*.035);x2=x+l*math.cos(a);y2=y+l*math.sin(a);g.set_line_width(max(w,1));g.move_to(x,y);g.line_to(x2,y2);g.stroke();x,y=x2,y2;w*=.80;a=-math.pi/2+random.uniform(-.16,.16)
        if i>=2:
            for s in(-1,1):br(x,y,-math.pi/2+s*random.uniform(.55,1.05),(34 if i<5 else 34-(i-4)*5)*random.uniform(.75,1.05),w*.62)
def _old(i):(lambda *k:0)(i*256+128,256,-math.pi/2,random.uniform(52,62),8)
for i in range(4):g.reset_clip();g.rectangle(i*256,0,256,256);g.clip();tree(i*256+128,256)
S.write_to_png('t.png');t=cv2.imread('t.png',-1);t[...,:3]=(26,28,27);cv2.imwrite(O+'trees.png',t)
