import cv2,numpy as np,glob
K='/root/dl/kit/environment/ground-textures/ambientcg/';O='/home/claude/cold-front/textures/';rng=np.random.default_rng(1)
def g(n,k='Color'):
    f=[x for x in glob.glob(K+n+'_2K*/*',recursive=True) if k.lower()+'.jpg' in x.lower() and x.endswith(('jpg','png'))];print(f[:1]);return cv2.resize(cv2.imread(f[0]),(1024,1024),interpolation=cv2.INTER_AREA)
gr=g('Ground037');gs=g('Grass004');co=g('Concrete012');nm=g('Ground037','NormalGL');cv2.imwrite(O+'t_ground.jpg',gr,[1,86]);cv2.imwrite(O+'t_grass.jpg',gs,[1,86]);cv2.imwrite(O+'t_concrete.jpg',co,[1,86]);cv2.imwrite(O+'t_ground_n.jpg',nm,[1,88])
# brick wall made from the concrete photo: 8 bricks across, 24 courses
S=1024;yy,xx=np.mgrid[0:S,0:S].astype(np.float32);u=xx/S*8;v=yy/S*24;row=np.floor(v);u=u+.5*(row%2);col=np.floor(u)%8;fx=(u%1);fy=(v%1);wob=cv2.GaussianBlur(np.tile(rng.normal(size=(S,S)).astype(np.float32),(3,3)),(0,0),6)[S:2*S,S:2*S];wob/=wob.std()
ex=np.minimum(fx,1-fx)*128;ey=np.minimum(fy,1-fy)*42.7;m=np.clip((np.minimum(ex,ey)+wob*.9-3.0)/2.2,0,1);R=rng.random((24,8,3));q=R[row.astype(int),col.astype(int)]
det=co.astype(np.float32).mean(2)/255;det=det/det.mean();d2=np.roll(np.rot90(det),211,0);base=np.stack([.115+.05*q[...,1],.175+.075*q[...,0],.40+.19*q[...,0]-.05*q[...,1]],-1);dark=(q[...,2]>.86)[...,None];base=np.where(dark,base*.55,base);b=base*(det**1.6)[...,None]*(.75+.5*(d2>0.97)[...,None]*.4+.1*wob[...,None])
sh=np.clip(1-.35*np.clip((fy-.8)/.2,0,1),0,1)[...,None];mo=np.array([.44,.50,.53])*(d2**1.4)[...,None]*.85;w=b*sh*m[...,None]+mo*(1-m[...,None])*.8;cv2.imwrite(O+'t_brick.jpg',(np.clip(w,0,1)*255).astype(np.uint8),[1,86])
cv2.imwrite(O+'t_asphalt.jpg',cv2.resize(g('Asphalt021'),(512,512)),[1,85]);cv2.imwrite('/root/work/txs.jpg',np.hstack([cv2.resize(i,(480,480)) for i in(gr,gs,co,(np.clip(w,0,1)*255).astype(np.uint8))]))
