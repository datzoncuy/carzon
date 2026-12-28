"""Original two-second pulse train for Nivra S. No sampled audio or music."""
from pathlib import Path
import math, random, struct, wave

rng = random.Random(843)
samples = []
for i in range(44100):
    t = i / 22050
    crank = t * 45 * math.tau
    # Three firing events per two rotations, resonators and shaped intake hiss.
    pulses = 0
    for bank, gain in enumerate((1, .91, .86)):
        phase = (.5 * crank - bank * math.tau / 3) % math.tau
        pulses += gain * math.exp(-phase * 2.4) * (math.sin(phase * 4) + .55*math.sin(phase * 11))
    whine = .028*math.sin(14*crank+.65*math.sin(2*crank))
    samples.append(pulses + whine + .047*rng.uniform(-1,1)*abs(pulses))
mean = sum(samples)/len(samples)
peak = max(abs(x-mean) for x in samples)
with wave.open(str(Path(__file__).resolve().parents[1]/"argent21/art/nivra.raw"), "wb") as out:
    out.setparams((1,2,22050,0,"NONE",""))
    out.writeframes(struct.pack('<44100h',*(round((x-mean)*25800/peak) for x in samples)))
