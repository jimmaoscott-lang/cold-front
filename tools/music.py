import numpy as np,soundfile as sf,subprocess
from scipy.signal import butter,sosfilt,fftconvolve
R=32000;rng=np.random.default_rng(8);A='/home/claude/cold-front/audio/'
f=lambda m:440*2**((m-69)/12)
def lp(x,c,o=2):return sosfilt(butter(o,c,fs=R,output='sos'),x)
def bp(x,a,b):return sosfilt(butter(2,[a,b],'band',fs=R,output='sos'),x)
def strings(m,d,br=1400,at=.9,rl=1.2):
    n=int((d+rl)*R);t=np.arange(n)/R;o=np.zeros((2,n))
    for k in range(6):
        fr=f(m)*(1+rng.uniform(-.0035,.0035));vib=.003*np.sin(2*np.pi*rng.uniform(4.6,5.6)*t+k)*np.minimum(t/1.5,1);ph=np.cumsum(fr*(1+vib))/R+rng.random();s=2*(ph%1)-1;p=k/5;o[0]+=s*(1-p*.7);o[1]+=s*(.3+p*.7)
    e=np.minimum(t/at,1)*np.clip((d+rl-t)/rl,0,1);return np.stack([lp(q,min(br,f(m)*7)) for q in o])*e/6
def piano(m,d=3.5,v=1):
    n=int(d*R);t=np.arange(n)/R;s=sum(np.sin(2*np.pi*f(m)*h*(1+.0004*h*h)*t)*(1/h**1.35)*np.exp(-t*(1.1+h*.75)) for h in range(1,9));s+=bp(rng.normal(size=n),300,2500)*np.exp(-t*90)*.25;p=(m-40)/50;return np.stack([s*(1-p*.5),s*(.5+p*.5)])*v
def drum(d=1.6,fr=62,v=1):
    n=int(d*R);t=np.arange(n)/R;s=np.sin(2*np.pi*(fr*t+6*(1-np.exp(-t*22))))*np.exp(-t*3.2)+lp(rng.normal(size=n),500)*np.exp(-t*30)*.8;return np.stack([s,s])*v
def put(b,x,t):
    i=int(t*R)%b.shape[1];n=x.shape[1];k=0
    while k<n:q=min(n-k,b.shape[1]-i);b[:,i:i+q]+=x[:,k:k+q];k+=q;i=0
def verb(b,w=.35,T=2.8):
    n=int(T*R);t=np.arange(n)/R;o=[]
    for c in range(2):ir=lp(rng.normal(size=n),3800)*np.exp(-t*2.6);ir/=np.sqrt((ir**2).sum());y=fftconvolve(np.tile(b[c],2),ir)[b.shape[1]:2*b.shape[1]];o.append(b[c]+w*y)
    return np.stack(o)
def save(n,b,p=.7):b=b/np.abs(b).max()*p;sf.write(f'sfx/{n}.wav',b.T,R);subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f'sfx/{n}.wav','-c:a','libvorbis','-q:a','2',A+n+'.ogg'],check=True)
# tension: D minor, slow
L=32;b=np.zeros((2,L*R))
for i,ch in enumerate([(38,50,57,62,65),(34,50,58,62,65),(43,50,55,58,62),(45,49,52,57,64)]):
    for m in ch:put(b,strings(m,7.6,1000 if m<50 else 1500)*(1.1 if m<46 else .55),i*8)
    for k,m in enumerate((74,77,76,69) if i%2==0 else(74,70,69,65)):put(b,piano(m,4,.20),i*8+k*2)
    put(b,drum(2,48,.5),i*8);put(b,drum(1.6,48,.3),i*8+.7)
save('m_tension',verb(b))
# action: driving low strings
bpm=112;q=60/bpm;L=32*q;b=np.zeros((2,int(L*R)))
for bar,(rt,ch) in enumerate([(38,(62,65,69)),(38,(62,65,69)),(34,(62,65,70)),(36,(60,64,67)),(38,(62,65,69)),(41,(60,65,69)),(43,(62,67,70)),(45,(61,64,69))]):
    for k in range(8):
        m=rt+(12 if k in(3,6) else 0);put(b,strings(m,.16,1300,.012,.10)*(1.5 if k%4==0 else .95),bar*4*q+k*q/2)
    for m in ch:put(b,strings(m,4*q-.3,1800,.35,.6)*.42,bar*4*q)
    for t_,v in((0,1),(1.5,.55),(2,.8),(3.5,.5)):put(b,drum(1,58,v*.75),(bar*4+t_)*q)
save('m_action',verb(b,.22,1.8))
# hope: F major
L=32;b=np.zeros((2,L*R))
for i,ch in enumerate([(41,53,60,65,69),(38,53,57,62,69),(46,53,58,62,70),(36,52,60,64,67)]):
    for m in ch:put(b,strings(m,7.5,1700)*(.85 if m<46 else .48),i*8)
    for k,m in enumerate([(77,76,72,69),(77,81,79,74),(82,81,77,74),(79,76,72,76)][i]):put(b,piano(m,4,.26),i*8+k*2);put(b,piano(m-12,3,.13),i*8+k*2+1)
save('m_hope',verb(b,.42))
# effects
def eff(n,x,p=.8):x=np.atleast_2d(x);x=x/np.abs(x).max()*p;sf.write(f'sfx/{n}.wav',x.T,R);subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f'sfx/{n}.wav','-ac','1','-c:a','libvorbis','-q:a','3',A+n+'.ogg'],check=True)
n=int(3.4*R);t=np.arange(n)/R-1.6;v=150.;c_=343.;d=np.sqrt(14**2+(v*t)**2);dop=1/(1+(v*v*t/d)/c_);ph=np.cumsum(92*dop)/R;s=sum(np.sin(2*np.pi*ph*h+h)*h**-.55 for h in range(1,22));s+=bp(rng.normal(size=n),250,3500)*1.6;eff('flyby',np.tanh(s*.25*(14/d)**.85*2.2)*np.clip((1.8-t)/.6,0,1),.95)
n=int(.5*R);t=np.arange(n)/R;eff('thud',lp(rng.normal(size=n),700)*np.exp(-t*20)+np.sin(2*np.pi*82*t)*np.exp(-t*14)*.8,.8)
n=int(.12*R);t=np.arange(n)/R;eff('click',bp(rng.normal(size=n),900,5000)*np.exp(-t*90),.45)
n=int(.9*R);t=np.arange(n)/R;eff('chime',sum(np.sin(2*np.pi*q_*t)*np.exp(-t*5)*np.clip((t-o)*99,0,1) for q_,o in((784,0),(1175,.09))),.45)
n=int(1.1*R);t=np.arange(n)/R;eff('whoosh',bp(rng.normal(size=n),300,2200)*np.sin(np.pi*np.clip(t/1.1,0,1))**2,.5)
