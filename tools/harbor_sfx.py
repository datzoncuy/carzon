"""CARZON original SFX. Integer cycles per two-second loop. No music or external samples."""
from math import pi,sin,tanh
from pathlib import Path
import wave,random,struct
root=Path(__file__).resolve().parents[1]/"argent21/art"
def save(name,values):
    with wave.open(str(root/(name+'.raw')),'wb') as w:
        w.setparams((1,2,22050,len(values),'NONE',''))
        w.writeframes(struct.pack('<44100h',*(int(21800*tanh(x)) for x in values)))
rng=random.Random(237)
for name,frequency,amps,whistle in [
 ("aurex",151,[.24,.42,.25,.15,.08,.17,.1,.085,.068],0),
 ("kairo",87,[.48,.22,.14,.24,.11,.098,.02],792),
 ("ravex",105,[.34,.47,.07,.12,.21,.064,.1],568),
 ("bravon",63,[.64,.44,.26,.22,.13,.07,.042],0)]:
    data=[]
    for i in range(44100):
        t=i*pi/11025
        p=frequency*t+.072*sin(17*t)+.04*sin(9*t)
        f=sum(a*sin(p*(k+1)+.63*k) for k,a in enumerate(amps))
        f*=1+(.34 if name=='bravon' else .095)*sin(21*t)
        data.append(f+.11*sin(frequency*t*.5)+.056*sin(t*whistle+.2*sin(t*2))+rng.uniform(-.065,.065))
    save(name,data)
for kind in ['surf','rain','turbo']:
    data=[]
    smooth=0
    for i in range(44100):
        t=i*pi/22050
        n=rng.uniform(-1,1)
        smooth=.85*smooth+.15*n
        if kind=='surf': a=(smooth*2+.06*sin(238*t))*(.6+.36*sin(t))
        elif kind=='turbo': a=(n-smooth)*.35+.08*sin(t*1514)
        else: a=.33*n+smooth+.12*rng.random()*sin(t*2811)
        data.append(a)
    save(kind,data)
