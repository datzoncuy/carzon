"""Reconstruct only original in-game SFX from the fixed-rate Godot capture."""
import sys
import csv
import math
import struct
import wave
from pathlib import Path

base = Path(__file__).resolve().parents[1]
out = base / ("build/p21/r04" if "--phone" in sys.argv else "build/p21/r04/desktop")
with (out / "video-telemetry.csv").open(encoding="utf8") as f:
    rows = list(csv.DictReader(f))
assert rows[-1]["state"] == "results"
device="--phone" in sys.argv
fps=20 if device else 30
if device:
    assert (out/"drive2104.frames").read_bytes().count(b"\x89PNG\r\n\x1a\n")==len(rows)
else:
    assert len(rows)==len(list((out/"frames").glob("[0-9][0-9][0-9][0-9].png")))

def source(name):
    with wave.open(str(base/"argent21/art"/(name+".raw")), "rb") as f:
        assert (f.getnchannels(), f.getsampwidth(), f.getframerate(), f.getnframes()) == (1, 2, 22050, 44100)
        return struct.unpack("<44100h", f.readframes(44100))

def gain(db):
    return 10**(db/20)

motor, wind, tire, bump = map(source, ["elara", "wind", "gravel", "bump"])
buf = bytearray()
pos = level = peak = shift = 0
pitch = 1
gear = 1
sfx = 0
cue = 4200
for frame, row in enumerate(rows):
    rpm, speed, throttle, slip = (float(row[k]) for k in ("rpm", "speed", "gas", "slip"))
    if float(row["cue"]):
        sfx = float(row["cue"])
        cue = 0
    playing = row["state"] in ("play", "count")
    if gear != int(row["gear"]):
        gear = int(row["gear"])
        shift = 1
    shift = max(0, shift-0.10)
    target = min(2.74, max(0.43, rpm/3050))*(1-.11*shift)
    nxt = pitch + (target-pitch)*0.13 if playing else pitch
    engine = gain(-22+throttle*8+min(abs(speed),32)*0.072-shift*8) if playing else 0
    air = gain(-40+min(24,abs(speed)*0.92)) if playing else 0
    scrub = gain(-52+36*slip) if playing else 0
    assert int(row["hits"]) == 0
    start=round(frame*22050/fps)
    size=round((frame+1)*22050/fps)-start
    for i in range(size):
        alpha=i/size
        at = int(pos)
        sample = motor[at]+(motor[(at+1)%44100]-motor[at])*(pos-at)
        j = (start+i)%44100
        sig = sample*(level+(engine-level)*alpha)+wind[j]*air+tire[j]*scrub
        if cue < 4200:
            sig += math.sin(math.tau*840*cue/22050)*math.exp(-cue/1310)*19500*gain(-16)
            cue += sfx
        val = round(sig*1.7)
        peak = max(abs(val),peak)
        assert abs(val)<32767, "Mix overload"
        buf.extend(struct.pack("<h",val))
        pos = (pos+pitch+(nxt-pitch)*alpha)%44100
    pitch, level = nxt, engine
with wave.open(str(out/"motor-demo.wav"),"wb") as f:
    f.setparams((1,2,22050,0,"NONE",""))
    f.writeframes(buf)
print("Frames", len(rows), "Peak", peak, "dBFS", round(20*math.log10(peak/32768),2))
