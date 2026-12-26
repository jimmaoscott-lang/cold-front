import os,subprocess
from kokoro_onnx import Kokoro
import soundfile as sf
k=Kokoro('/root/dl/kokoro-v1.0.onnx','/root/dl/voices-v1.0.bin')
print([v for v in k.get_voices() if v[:2] in('am','bm','af')])
L=[
('n1','bm_george',.95,'Berlin. November, nineteen forty-eight. The Soviets have cut every road and rail line into the western half of the city.'),
('n2','bm_george',.95,'Two million people are living on what you can carry.'),
('g1','am_michael',1.08,'Big Easy four five, this is Tempelhof Radar. Ceiling two hundred feet. Do not acknowledge further transmissions.'),
('c1','am_fenrir',1.05,"Ten tons of coal in the back. Let's get it down in one piece."),
('g2','am_michael',1.08,'You are approaching the glide path. Begin your descent.'),
('left','am_michael',1.1,'You are drifting right. Come left.'),
('right','am_michael',1.1,'You are drifting left. Come right.'),
('high','am_michael',1.1,'Going above glide path. Increase your descent.'),
('low','am_michael',1.1,'Dropping below glide path. Ease it up.'),
('good','am_michael',1.08,'On course. On glide path.'),
('g3','am_michael',1.08,'One mile from touchdown. Apartment buildings on both sides of you.'),
('c2','am_fenrir',1.1,"I can't see a thing. Trust the radar."),
('c3','am_fenrir',1.12,'Lights! I have the lights! Dead ahead!'),
('g4','am_michael',1.1,'Over the approach lights. Take over and land visually.'),
('c4','am_fenrir',1.0,"We're down. Nice work. The trucks are already rolling."),
('ga','am_michael',1.1,'Too far off the approach. Climb out, and return to base.'),
('c5','am_fenrir',1.0,"No second tries. The next plane is three minutes behind us. The coal goes back with us."),
]
for n,v,s,t in L:
    a,r=k.create(t,voice=v,speed=s,lang='en-gb' if v[0]=='b' else 'en-us')
    sf.write(f'vo/{n}.wav',a,r)
    if n[0]=='n': f='highpass=f=70,loudnorm=I=-17:TP=-2'
    elif n[0]=='c': f='highpass=f=180,lowpass=f=5500,acompressor=threshold=0.1:ratio=4,loudnorm=I=-16:TP=-2'
    else: f='highpass=f=420,lowpass=f=2900,acompressor=threshold=0.05:ratio=9:makeup=3,volume=6dB,asoftclip=type=tanh,highpass=f=380,lowpass=f=3200,loudnorm=I=-17:TP=-2'
    if n[0] in 'nc': subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f'vo/{n}.wav','-af',f,'-ar','32000','-c:a','libvorbis','-q:a','3',f'/home/claude/cold-front/audio/{n}.ogg'],check=True)
    else: subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f'vo/{n}.wav','-f','lavfi','-i','anoisesrc=c=pink:a=0.035:r=32000','-filter_complex',f'[0]{f},aresample=32000,adelay=120,apad=pad_dur=0.15[v];[1]highpass=f=500,lowpass=f=3000[z];[v][z]amix=inputs=2:duration=first:normalize=0','-ar','32000','-c:a','libvorbis','-q:a','3',f'/home/claude/cold-front/audio/{n}.ogg'],check=True)
    print(n,round(len(a)/r,2),v)
