"""Bake original CARZON frond and smoke opacity fields. Python 3 + Pillow."""
import math
import random
from pathlib import Path
from PIL import Image, ImageDraw
out = Path(__file__).resolve().parents[1] / 'argent21/art'
rng = random.Random(36061)
def frond():
    tex = Image.new('RGBA', (768,1536))
    draw = ImageDraw.Draw(tex)
    for s in (-1,1):
        for j in range(81):
            a = .06+j*.0108+rng.uniform(-.003,.003)
            base = complex(384,a*1536)
            span = math.sin(math.pi*a)**.63
            end = complex(s*span*rng.uniform(270,372),rng.uniform(80,215)*(1-a*.45))
            bend = complex(18*s,-42)*span
            width = rng.uniform(6,15)*span**.44
            points = [base+end*t+bend*math.sin(math.pi*t) for t in (0,.25,.6,1)]
            tone = rng.uniform(.67,1.13)*(.87+.23*a)
            for side in (-1,1):
                poly = points+[points[2]+side*1j*width*.67,points[1]+side*1j*width,base]
                draw.polygon([(z.real,z.imag) for z in poly],
                             tuple(int(c*tone*(.74 if side<0 else 1)) for c in (132,180,75)))
    draw.polygon([(366,0),(401,0),(384,1525)], (119,141,53))
    draw.polygon([(373,0),(384,0),(384,1495)], (191,183,89))
    tex.resize((256,512), Image.Resampling.LANCZOS).save(out/'frond.png')
def cloud():
    fields=[]
    for n in (5,9,18,36,72):
        noise=Image.frombytes('L',(n,n),rng.randbytes(n*n))
        fields.append(noise.resize((128,128),Image.Resampling.BICUBIC))
    tex=Image.new('RGBA',(128,128))
    for y in range(128):
        for x in range(128):
            r=math.hypot(x-63.5,y-63.5)/63.5
            f=sum(i.getpixel((x,y))*w for i,w in zip(fields,(.39,.29,.18,.10,.04)))/255
            dens=max(0,min(1,(1-r+(.5-f)*.72)*1.18))*max(0,min(1,(1-r)*6))
            v=int(213+42*f)
            tex.putpixel((x,y),(v,v,v,int(255*dens**1.33)))
    tex.save(out/'plume.png')
if __name__=='__main__':
    frond()
    cloud()
