"""Original CARZON SFX. Offline PCM, 22.05 kHz mono. No external sounds.
A cycle is two crank revolutions. Event positions simulate different header
lengths. Integer cycle counts and circular spectral filtering close the loop.
"""
from pathlib import Path
import wave
import numpy as np

RATE = 22050
ROOT = Path(__file__).resolve().parents[1] / 'argent21/art'
# Name, pulse spacing, collector Hz, induction resonance Hz, edge, boost
VOICES = [
    ('vanta', [0,.246,.501,.749], 149, 671, 1.28, 0),
    ('elara', [0,.165,.335,.50,.67,.835], 121, 435, .69, 0),
    ('nivra', [0,.21,.503,.701], 212, 832, 1.37, .48),
    ('aurex', [0,.10,.20,.30,.40,.50,.60,.70,.80,.90], 306, 1290, 1.52, 0),
    ('kairo', [0,.16,.346,.498,.66,.852], 166, 925, 1.02, .82),
    ('ravex', [0,.202,.403,.598,.8], 155, 558, .93, .64),
    ('bravon', [0,.102,.236,.396,.50,.597,.733,.899], 97, 366, 1.16, 0)
]

def write(name, x, rms=.21):
    x -= x.mean()
    x = np.tanh(x * rms / x.std())
    with wave.open(str(ROOT / (name+'.raw')), 'wb') as out:
        out.setparams((1,2,RATE,0,'NONE','NONE'))
        out.writeframes((x*32760).astype('<i2').tobytes())

def bell(f, center, spread):
    return np.exp(-.5*((f-center)/spread)**2)

def render(idx, spec, idle):
    name, positions, tube, inlet, edge, boost = spec
    cycles = 16 if idle else 54
    n = RATE*2
    rng = np.random.default_rng(idx + cycles)
    events = np.zeros(n)
    for j in range(cycles):
        for k, phase in enumerate(positions):
            when = (j+phase+rng.normal()*(.003 if idle else .00085)) * n/cycles
            weight = (1+.12*rng.normal())*(1 if k%2==0 else (.50 if idx in (2,6) else .86))
            events[round(when)%n] += weight
    t = np.arange(n)/RATE
    f = np.fft.rfftfreq(n,1/RATE)
    hiss = np.fft.rfft(rng.normal(size=n))/np.sqrt(n)
    excite = np.fft.rfft(events)
    manifold = 1/(1+1j*f/tube)**2 + .54*bell(f,tube,.42*tube)
    intake = bell(f,inlet,.36*inlet) + .34*bell(f,2.3*inlet,.52*inlet)
    # Reflected pressure and filtered combustion noise.
    exhaust = manifold*(1+.38*np.exp(-2j*np.pi*f*(.002+.00031*idx)))
    y = (excite+.88*hiss)*(exhaust+intake*edge*(.08 if idle else .28))
    y += hiss*bell(f,1610+idx*94,330)*boost*.54
    signal = np.fft.irfft(y*(1-bell(f,0,28))*np.exp(-(f/4400)**4))
    signal *= 1+.064*np.sin(2*np.pi*3.5*t)+.029*np.sin(2*np.pi*9*t)
    write(('idle_' if idle else 'drive_')+name,signal,.25)

def effects():
    n = 2*RATE
    rng = np.random.default_rng(39)
    f = np.fft.rfftfreq(n,1/RATE)
    t = np.arange(n)/RATE
    def band(c,w):
        a=np.fft.irfft(np.fft.rfft(rng.normal(size=n))*bell(f,c,w))
        return a/a.std()
    scrub = .42*band(875,63)+.22*band(1710,105)+.19*band(490,132)
    # Stick-slip howl with small speed variations over a bed of tread noise.
    phase=2*np.pi*(826*t+2*np.sin(2*np.pi*4*t)+.18*np.cos(2*np.pi*19*t))
    write('scrub',scrub+.44*np.sin(phase)+.13*np.cos(phase*2))
    write('tread',.62*band(186,81)+.31*band(1149,436)+.21*band(3050,376))
    for name,center,tau in [('snap',151,.046),('dog',492,.022)]:
        blast = band(center,center*.44)+.53*band(1410,610)+.25*band(2960,900)
        blast += 1.17*np.sin(2*np.pi*center*t*(1-.49*t))
        tail = np.exp(-t/tau)*(1-np.exp(-t*1600))
        write(name,(blast*tail)[:RATE//3],.117)

if __name__=='__main__':
    for i,voice in enumerate(VOICES):
        for cold in [True,False]: render(i,voice,cold)
    effects()
