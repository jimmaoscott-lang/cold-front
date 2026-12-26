import subprocess,json,os
from kokoro_onnx import Kokoro
import soundfile as sf
k=Kokoro('/root/dl/kokoro-v1.0.onnx','/root/dl/voices-v1.0.bin')
V={'n':('bm_george',.95),'a':('am_onyx',1.0),'o':('am_eric',1.03),'p':('am_fenrir',1.06),'k':('af_sky',1.04),'q':('bm_george',1.0)}
L=dict(
b1='n|June twenty-fourth, nineteen forty-eight. World War Two is over, and the winners have split Germany into four zones.',
b2='n|The Soviets control the east. Berlin sits deep inside their zone, about a hundred miles from help.',
b3='n|The city is split too. The Americans, British, and French hold the western half.',
b4='n|Now the Soviets want them out. They block every road, every rail line, and every canal into West Berlin.',
b5='a|Mister President, more than two million people are cut off. They have only a few weeks of food and coal left. We see three choices.',
lv1='a|If we leave, the Soviets take the whole city. Every ally in Europe will wonder if we would leave them too.',
lv2='n|The American plan was called containment. It meant stopping Soviet control from spreading. Leaving would fail that test.',
tr1='a|If we send armed trucks and the Soviets shoot back, we could be in World War Three by morning.',
tr2='n|Some American commanders wanted to try it. Truman would not risk a war.',
fl1='a|There are three air routes into the city, each twenty miles wide. The Soviets agreed to them in writing.',
fl2='a|If they want to stop us, they will have to shoot first.',
fl3='n|Truman chose to stay, and to do it without starting a war. The Berlin Airlift began.',
l1='o|Welcome to Rhine Mine Air Base. Your plane carries ten tons. You decide what goes on it.',
l2='o|Coal for heat and power. Flour for bread. Medicine for the hospitals.',
l3='o|That is ten tons. Close her up and get in line.',
l4='n|In the real airlift, about two thirds of the weight was coal.',
v1="p|We're in the corridor. It's twenty miles wide, and the Soviets are watching. Keep us in the middle.",
v2="p|Fighters! Two of them, coming in fast!",
v3="p|They're trying to scare us out of the lane. Hold her steady.",
v4="p|Here he comes again. Straight at us!",
vh="p|He broke off! He blinked first.",
vd="p|We're sliding out of the corridor! Get us back in, or they can force us down.",
vt="p|If we turn back, the city goes hungry tonight. No. Bring her around. We keep going.",
v5='n|Soviet pilots buzzed the airlift again and again. But neither side wanted to fire the first shot.',
v6="p|There it is. Berlin.",
k1="p|See those kids by the fence? They watch us land all day. They never beg.",
k2="p|I've got some gum and candy bars. We could tie them to handkerchiefs, like little parachutes.",
k3="p|It's against the rules, though. Your call.",
k4="p|Wiggle the wings, so they know it's us!",
k5="k|Look! Look! He's wiggling his wings!",
k6="n|You were not alone. A pilot named Gail Halvorsen did this first. His boss was angry, until the newspapers loved it.",
k6b="n|You followed orders. But a pilot named Gail Halvorsen did it anyway. His boss was angry, until the newspapers loved it.",
k7="n|Soon it was official. Crews dropped more than twenty tons of candy, and many Berliners began to see old enemies as friends.",
w1="n|Now it is November. Winter is coming, and so is the fog. The planes cannot stop.",
s1="n|That night, your cargo goes to work.",
sc1="n|Your coal keeps the power on. Windows light up across the neighborhood.",
sc0="n|You did not bring much coal. Most of these windows stay dark tonight.",
sf1="n|Your flour will be bread by morning.",
sf0="n|The bread line is long, and there is not enough for everyone.",
sm1="n|Your medicine has already reached the hospital.",
sm0="n|The hospital is still waiting for medicine.",
s2="n|No single plane could save the city. More than two hundred seventy thousand flights did.",
e1="n|May twelfth, nineteen forty-nine. The Soviets give up. The roads into West Berlin open again.",
e2="n|A month earlier, twelve countries had signed a promise. An attack on one would be an attack on all. They called it NATO.",
e3="n|West Berlin stayed free. Containment had passed a major test, and nobody started a war.",
q0="q|What should Truman do? Leave Berlin. Send armed trucks. Or, fly in supplies.",
q1="q|How did the airlift fit the policy of containment? One. It kept Soviet control from spreading to West Berlin. Two. It forced Soviet troops out of East Germany. Three. It traded West Berlin to the Soviets for peace. Four. It kept American troops out of Europe.",
q2="q|What did the countries that formed NATO promise? One. An attack on one member is an attack on all. Two. Every member would share one army and one president. Three. No member would ever trade with the Soviets. Four. Germany would stay split into four zones.",
qv="q|What do you do? Hold your course. Dodge. Or, turn back.",
qk="q|What do you do? Drop the candy. Or, follow the rules.",
)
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
