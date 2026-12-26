import numpy as np, soundfile as sf, subprocess
from scipy.signal import butter,sosfilt
R=32000; rng=np.random.default_rng(3); A='/home/claude/cold-front/audio/'
def save(n,x,p=.8,q=3):
    x=x/np.abs(x).max()*p; sf.write(f'sfx/{n}.wav',x,R); subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f'sfx/{n}.wav','-c:a','libvorbis','-q:a',str(q),A+n+'.ogg'],check=True)
def bp(x,a,b): return sosfilt(butter(2,[a,b],'band',fs=R,output='sos'),x)
def loop(x,n,f=8000):
    w=np.linspace(0,1,f); y=x[:n].copy(); y[:f]=x[:f]*np.sqrt(w)+x[n:n+f]*np.sqrt(1-w); return y
n=R*8; t=np.arange(n+8000)/R
e=np.zeros_like(t)
for k,f0 in enumerate([28.0,28.5,29.125,27.625]):      # four engines, slightly out of sync
    for h in range(1,26):
        e+=np.sin(2*np.pi*f0*h*t+rng.uniform(0,6.28)+.25*np.sin(2*np.pi*.5*t+k))*(1/h**.85)*(1.6 if h%3==0 else .8)*np.exp(-h/16)
nz=bp(rng.normal(size=len(t)),60,900); am=.6+.4*np.sin(2*np.pi*28*t)
e=e/e.std()+nz/nz.std()*.8*am; save('engine',loop(np.tanh(e*.5),n),.75)
w=bp(rng.normal(size=len(t)),250,2600); g=1+.35*np.sin(2*np.pi*.25*t)+.2*np.sin(2*np.pi*.625*t+1)
rain=rng.normal(size=len(t))*(rng.random(len(t))>.997); rain=bp(rain,1500,7000)
save('wind',loop(w/w.std()*.5*g+rain/rain.std()*.35,n),.6)
m=int(R*2.6);t=np.arange(m)/R
sq=np.zeros(m)
for at in(.0,.34):
    i=int(at*R);u=t[:m-i];s=(np.sin(2*np.pi*(1150-500*u)*u)+.6*np.sin(2*np.pi*(1730-700*u)*u)+bp(rng.normal(size=len(u)),900,3500)*2.5)*np.exp(-u*9);sq[i:]+=s
    sq[i:]+=3*np.sin(2*np.pi*48*u)*np.exp(-u*7)
sq+=bp(rng.normal(size=m),40,240)*3*np.exp(-t*1.2); save('touchdown',sq,.9)
rl=np.arange(n+8000)/R; r=bp(rng.normal(size=n+8000),30,220); th=((rl*7)%1<.06)*bp(rng.normal(size=n+8000),40,160)
save('roll',loop(r/r.std()+th/th.std()*.7,n),.7)
