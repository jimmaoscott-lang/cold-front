import cv2,numpy as np,glob
D='/root/work/gt/ch/';O='/home/claude/cold-front/people/';rng=np.random.default_rng(2)
def rd(n,k):return cv2.imread(sorted(glob.glob(f'{D}{n}__*{k}*'))[0],-1)[...,:3].astype(np.float32)/255
yy,xx=np.mgrid[0:1024,0:1024]
def weave(kind,s=1):
    if kind=='knit':return .95+.045*np.sin(xx*1.05*s+1.4*np.sin(yy*.52*s))
    if kind=='tweed':n=cv2.GaussianBlur(rng.normal(size=(1024,1024)).astype(np.float32),(0,0),.8);return .97+.16*n
    if kind=='twill':return .97+.05*np.sin((xx+yy)*1.2)
    return np.ones((1024,1024),np.float32)
def plaid(c1,c2,c3,s=64):
    a=((xx%s)<s*.45).astype(np.float32);b=((yy%s)<s*.45).astype(np.float32);t=((xx%s)//3==int(s*.72)//3)|((yy%s)//3==int(s*.72)//3);m=(a+b)/2
    o=np.array(c1)[None,None]*(1-m[...,None])+np.array(c2)[None,None]*m[...,None];return np.where(t[...,None],np.array(c3)[None,None],o).astype(np.float32)
def paint(im,mask,col,kind='plain',con=1.0,clean=None):
    g=im.mean(2)
    if clean is not None:   # remove printed logos
        x0,y0,x1,y1=[int(v*1024/480) for v in clean];q=np.zeros((1024,1024),np.uint8);q[y0:y1,x0:x1]=255;g=cv2.inpaint((g*255).astype(np.uint8),q,9,cv2.INPAINT_TELEA).astype(np.float32)/255;g[y0:y1,x0:x1]+=rng.normal(size=(y1-y0,x1-x0))*.004
    lo=cv2.GaussianBlur(g,(0,0),60);mf=mask.astype(np.float32);w=cv2.GaussianBlur(mf,(0,0),60)+1e-3;lo=cv2.GaussianBlur(g*mf,(0,0),60)/w
    sh=np.clip((g/np.maximum(lo,.02))**con,.25,1.7)*weave(kind);c=col if isinstance(col,np.ndarray) else np.array(col,np.float32)[None,None]
    m=cv2.GaussianBlur(mf,(0,0),1.0)[...,None];return im*(1-m)+np.clip(c*sh[...,None],0,1)*m
def R(x0,y0,x1,y1):k=1024/480;return(xx>=x0*k)&(xx<x1*k)&(yy>=y0*k)&(yy<y1*k)
def hsv(im):return cv2.cvtColor((im*255).astype(np.uint8),cv2.COLOR_BGR2HSV)
def sv(n,im,s):cv2.imwrite(O+n+'.jpg',(cv2.resize(np.clip(im,0,1),(s,s),interpolation=cv2.INTER_AREA)*255).astype(np.uint8),[1,91])
B=lambda r,g,b:(b,g,r)
def hair(h,mul,gam=1):   # darken or lighten hair: low saturation-independent, by region of dark/yellowish pixels away from the face centre
    H=hsv(h);return h
# --- boys
b=rd('Male_Child_01','body_color');h=rd('Male_Child_01','head_color');H=hsv(b);shirt=(H[...,0]>95)&(H[...,0]<118)&(H[...,1]>120)&~R(0,0,150,205)&~R(330,0,480,205)|R(212,258,270,332);shirt=cv2.morphologyEx(shirt.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((9,9)))>0
jeans=(R(0,0,146,218)|R(334,0,480,218));shoe=R(98,335,202,480)|R(277,335,382,480);cl=(205,250,278,338)
for n,(sc,sk,pc) in dict(A=(B(.44,.38,.28),'knit',B(.25,.205,.15)),B=(plaid(B(.42,.37,.29),B(.24,.22,.20),B(.45,.16,.11)),'plain',B(.28,.25,.22)),C=(B(.24,.31,.33),'knit',B(.33,.27,.19))).items():
    im=paint(b,shirt,sc,sk,.9,cl);im=paint(im,jeans,pc,'tweed',.8);im=paint(im,shoe&~shirt&(b.max(2)>.03)&~cv2.dilate(shirt.astype(np.uint8),np.ones((5,5))).astype(bool),B(.13,.075,.04),'plain',1.0);sv('boy'+n+'_body',im,1024)
sv('boy_head',h,1024)
# --- girls
b=rd('Female_Child_01','body_color');h=rd('Female_Child_01','head_color');H=hsv(b);top=((H[...,0]>140)&(H[...,0]<160)&(H[...,1]>110)&R(155,0,325,420))|R(270,335,300,356)
sl=R(0,125,162,250)&(b.max(2)>.2)&(H[...,1]<40)|R(318,125,480,250)&(b.max(2)>.2)&(H[...,1]<40);jeans=R(0,258,162,480)|R(318,258,480,480);shoe=R(100,0,160,138)|R(320,0,382,138);trim=R(160,8,322,32)|R(160,354,322,378)
for n,(tc,tk,sc) in dict(A=(plaid(B(.50,.42,.36),B(.36,.16,.14),B(.62,.55,.46),52),'plain',B(.62,.58,.50)),B=(B(.34,.40,.47),'knit',B(.34,.40,.47)),C=(B(.44,.36,.22),'knit',B(.60,.56,.48))).items():
    im=paint(b,top|trim,tc,tk,.9,(268,333,302,358));im=paint(im,sl,sc,'knit',.8);im=paint(im,jeans,B(.20,.17,.145),'knit',.35);im=paint(im,shoe&~cv2.dilate((top|sl|trim).astype(np.uint8),np.ones((5,5))).astype(bool)&(b.max(2)>.05),B(.16,.09,.05),'plain',.8);sv('girl'+n+'_body',im,1024)
sv('girl_head',h,1024)
# --- US ground crew: olive drab
b=rd('Male_Adult_14','body_color');tr=R(0,0,146,220)|R(334,0,480,220);sh=(R(145,70,336,430)|R(0,208,146,404)|R(334,208,480,404))&(b.max(2)>.02)&~R(135,340,170,480)
im=paint(b,sh,B(.33,.31,.20),'twill',.9);im=paint(im,tr,B(.24,.235,.15),'twill',.9);sv('crew_body',im,1024);sv('crew_head',rd('Male_Adult_14','head_color'),512)
# --- Berliners
def dull(im,mul,sat=.75):g=im.mean(2,keepdims=True);return np.clip((g+(im-g)*sat)*np.array(mul,np.float32)[None,None],0,1)
for n,s,mul,sat in(('manA','Male_Adult_02',B(.62,.55,.48),.7),('manB','Business_Male_04',B(1.0,.95,.88),.8),('manC','Male_Adult_03',B(.95,.9,.85),.8),('womA','Female_Adult_02',B(.78,.68,.60),.7),('womB','Female_Adult_15',B(.85,.80,.78),.7),('womC','Business_Female_03',B(.9,.85,.8),.85)):
    b=rd(s,'body_color')
    if n=='womA':b=paint(b,R(0,248,160,365)|R(320,248,480,365)|R(130,415,350,480),B(.27,.21,.17),'tweed',.6)
    Hh=hsv(b);skin=((Hh[...,0]<14)&(Hh[...,1]>60)&(b.max(2)>.5))[...,None];sv(n+'_body',np.where(skin,b,dull(b,mul,sat)),512);sv(n+'_head',rd(s,'head_color'),512)
    f=sorted(glob.glob(f'{D}{s}__*opacity_color*'))
    if f:cv2.imwrite(O+n+'_hair.png',cv2.resize(cv2.imread(f[0],-1),(512,512),interpolation=cv2.INTER_AREA))
