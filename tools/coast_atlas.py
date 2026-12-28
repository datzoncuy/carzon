"""CARZON original coastal leaf atlas. Offline asset authoring only, Python 3 + Pillow."""
import math,random
from pathlib import Path
from PIL import Image,ImageDraw
def atlas():
    result=Image.new("RGBA",(512,512))
    for species in range(4):
        rng=random.Random(5219+species)
        tile=Image.new("RGBA",(512,512))
        draw=ImageDraw.Draw(tile)
        for branch in range(17):
            az=branch*2.4
            dx=math.sin(az)*rng.uniform(34,161)
            dy=math.cos(az)*rng.uniform(42,167)
            center=complex(256+dx,232+dy)
            draw.line([(251,399),(248+dx*.32,314+dy*.62),(center.real,center.imag)],(74,67,41),width=3)
            for i in range(86):
                a=rng.random()*math.tau
                r=rng.uniform(5,93)
                origin=center+complex(r*math.cos(a),.78*r*math.sin(a))
                hue=rng.uniform(.56,.86)+.2*(branch/17)-.00045*origin.imag
                col=tuple(int(c*hue) for c in [(162,200,98),(125,174,113),(185,201,83),(122,175,132)][species])
                v=complex(math.cos(a),math.sin(a)+.27)*rng.uniform(9,21)
                ortho=v*1j*[.42,.28,.54,.33][species]
                for sign in [-1,1]:
                    poly=[origin-v,origin+sign*ortho,origin+v,origin+v*.3]
                    draw.polygon([(z.real,z.imag) for z in poly],fill=tuple(int(c*(1 if sign>0 else .78)) for c in col))
        result.paste(tile.resize((256,256),Image.Resampling.LANCZOS),(species%2*256,species//2*256))
    result.save(Path(__file__).resolve().parents[1]/"argent21/art/coast.png")
if __name__=='__main__': atlas()
