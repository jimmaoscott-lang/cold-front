import subprocess,json,os
from kokoro_onnx import Kokoro
import soundfile as sf
k=Kokoro('/root/dl/kokoro-v1.0.onnx','/root/dl/voices-v1.0.bin')
V={'n':('bm_george',.95),'a':('am_onyx',1.0),'o':('am_eric',1.03),'p':('am_fenrir',1.06),'k':('af_sky',1.04),'q':('bm_george',1.0)}
L=dict(l1="o|Captain Scott here. Welcome to Rhine Mine Air Base. Your plane carries ten tons. You decide what goes on it.",k3="p|It's against the rules, though. Captain Scott would have a fit. Your call.",r1="o|Good flying. Now put your name on that report, and turn it in.")
O='/home/claude/cold-front/audio/'
for n,x in L.items():
    w,t=x.split('|',1);v,s=V[w];a,r=k.create(t,voice=v,speed=s,lang='en-gb' if v[0]=='b' else 'en-us');sf.write(f'vo/{n}.wav',a,r)
    f='highpass=f=70,loudnorm=I=-17:TP=-2'
    if w=='p':f='highpass=f=180,lowpass=f=5500,acompressor=threshold=0.1:ratio=4,loudnorm=I=-16:TP=-2'
    if w=='k':f='asetrate=24000*1.13,aresample=24000,atempo=0.93,highpass=f=150,aecho=0.8:0.5:60:0.18,loudnorm=I=-17:TP=-2'
    if w=='a':f='highpass=f=70,aecho=0.8:0.6:28:0.14,loudnorm=I=-17:TP=-2'
    if w=='o':f='highpass=f=140,lowpass=f=7000,loudnorm=I=-17:TP=-2'
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f'vo/{n}.wav','-af',f,'-ar','32000','-ac','1',f'vo/{n}_.wav'],check=True);subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f'vo/{n}_.wav','-c:a','libvorbis','-q:a','2.5',O+n+'.ogg'],check=True)
print(len(L),'lines',sum(sf.info(f'vo/{n}_.wav').duration for n in L))
