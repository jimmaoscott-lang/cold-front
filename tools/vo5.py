# Slower voices with a real pause between sentences. Also works out WHEN key words are said (cues.json),
# so the map can light up on the word.
import subprocess,json,re,numpy as np,soundfile as sf
from kokoro_onnx import Kokoro
k=Kokoro('/root/dl/kokoro-v1.0.onnx','/root/dl/voices-v1.0.bin')
V={'n':('bm_george',.95,.22),'a':('am_onyx',.88,.34),'o':('am_eric',.88,.36),'p':('am_fenrir',.90,.32),'k':('af_sky',.96,.25),'r':('am_michael',.92,.36)}
src={}
exec(re.search(r"L=dict\(.*?\n\)",open('vo2.py').read(),re.S).group(0));src.update(L)
for f in('vo3.py','vo4.py'):exec(re.search(r"L=dict\(.*\)\n",open(f).read()).group(0));src.update(L)
for n,v,s,t in re.findall(r"\('(\w+)','(\w+)',([\d.]+),(?:'|\")(.*)(?:'|\")\),",open('vo.py').read()):
    if n[0]=='c':src[n]='p|'+t
    elif n[0]!='n' and n!='g2':src[n]='r|'+t
import sys
for n in('l1','l2','l3','r1'):src.pop(n)      # Mr. Scott's own recordings: never overwrite them
src['k3']="p|It's against the rules, though. Mister Scott would have a fit. Your call."
src['b1']='n|June twenty-fourth, nineteen forty-eight. World War Two is over. The winners have split Germany into four zones: American, British, French, and Soviet.'
# words that trigger a highlight, in order
CUE=dict(b1=['American, British','British, French','French, and','Soviet.'],b2=['Soviets control','Berlin sits','about a hundred'],b3=['Americans, British','British, and','French hold','western half'],b4=['every road','every rail','every canal','into West'],lv1=['the Soviets take'],
 fl1=['three air','air routes','into the city','each twenty'],e2=['twelve countries','An attack on one','attack on all','They called'])
O='/home/claude/cold-front/audio/';R=24000;out={}
SP={}
def syn(w,t,s=None):
    v,s0,_=V[w];s=s or SP.get('now',s0);a,r=k.create(t,voice=v,speed=s,lang='en-gb' if v[0]=='b' else 'en-us')
    i=np.where(np.abs(a)>.012)[0];return a[max(0,i[0]-480):i[-1]+1400] if len(i) else a
def trimlen(w,t):return len(syn(w,t))/R
keep=[n for n in src if src[n][0] not in 'nq' or n=='b1' or n in CUE]
if len(sys.argv)>1:keep=[n for n in keep if n in sys.argv[1:]]
for n in keep:
    w,t=src[n].split('|',1);old=w=='n' and n!='b1'
    S=re.findall(r'[^.!?]+[.!?]+',t);S=[x.strip() for x in S];gap=V[w][2];parts=[];off=[];p=0
    SP.pop('now',None)
    if old:   # narrator audio stays exactly as it was: measure words by the length of the text before them
        tot=sf.info(f'vo/{n}_.wav').duration;whole=trimlen(w,t)
        out[n]=[round(max(0,(trimlen(w,t[:t.index(c)].rstrip(' ,'))-.05)*tot/whole if t.index(c)>3 else 0),2) for c in CUE[n]];continue
    SP.pop('now',None)
    if w!='n':      # pace: aim for a steady words-per-minute, like the narrator
        base=V[w][1];d=sum(len(syn(w,x,base))/R for x in S);wpm=len(re.findall(r"[\w'-]+",t))/d*60;goal={'a':158,'o':155,'p':168,'k':160,'r':158}[w];q=float(np.clip(base*goal/wpm,.74,1.0));d=sum(len(syn(w,x,q))/R for x in S);wpm=len(re.findall(r"[\w'-]+",t))/d*60;SP['now']=float(np.clip(q*goal/wpm,.76,.98))
    for x in S:a=syn(w,x);off.append(p);parts+=[a,np.zeros(int(gap*R),np.float32)];p+=(len(a)/R)+gap
    a=np.concatenate(parts[:-1]);sf.write(f'vo/{n}.wav',a,R);lead=.12 if w=='r' else 0
    if n in CUE:
        q=[]
        for c in CUE[n]:
            i=next(j for j,x in enumerate(S) if c in x);pre=S[i][:S[i].index(c)].rstrip(' ,:');q.append(round(off[i]+(trimlen(w,pre)-.05 if len(pre)>1 else 0)+lead,2))
        out[n]=q
    f={'n':'highpass=f=70,loudnorm=I=-17:TP=-2','a':'highpass=f=70,aecho=0.8:0.6:28:0.14,loudnorm=I=-17:TP=-2','o':'highpass=f=140,lowpass=f=7000,loudnorm=I=-17:TP=-2','p':'highpass=f=180,lowpass=f=5500,acompressor=threshold=0.1:ratio=4,loudnorm=I=-16:TP=-2','k':'asetrate=24000*1.13,aresample=24000,atempo=0.90,highpass=f=150,aecho=0.8:0.5:60:0.18,loudnorm=I=-17:TP=-2',
       'r':'highpass=f=420,lowpass=f=2900,acompressor=threshold=0.05:ratio=9:makeup=3,volume=6dB,asoftclip=type=tanh,highpass=f=380,lowpass=f=3200,loudnorm=I=-17:TP=-2'}[w]
    if w=='r':
        subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f'vo/{n}.wav','-af',f+',aresample=32000,adelay=120,apad=pad_dur=0.15','-ac','1','-ar','32000','/tmp/v.wav'],check=True);b,_=sf.read('/tmp/v.wav');z=np.random.default_rng(1).normal(size=len(b));from scipy.signal import butter,sosfilt;z=sosfilt(butter(2,[500,3000],'band',fs=32000,output='sos'),z);sf.write(f'vo/{n}_.wav',np.clip(b+z/z.std()*.006,-1,1),32000)
    else:subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f'vo/{n}.wav','-af',f,'-ar','32000','-ac','1',f'vo/{n}_.wav'],check=True)
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f'vo/{n}_.wav','-c:a','libvorbis','-q:a','2.5',O+n+'.ogg'],check=True);print(n,round(sf.info(f'vo/{n}_.wav').duration,1),'speed',round(SP.get('now',1),2),end='; ')
len(sys.argv)>1 or json.dump(out,open('cues.json','w'));print();print(json.dumps(out))
