"""Generate CARZON's linear RGBA lookup table for the ground shader.
No external input or image processing. X and Z are distances in metres
on a nominal 4.56 m car. B reserved. RG are straight (not premultiplied).
"""
from math import exp,hypot
from pathlib import Path
from struct import pack
from zlib import compress,crc32

W,H=128,256

def smooth(t):
    t=max(0,min(1,t))
    return t*t*(3-2*t)

def sample(x,z):
    x,z=abs(x),abs(z)
    # Distance to the perimeter of a rounded rectangle, not separate strips.
    u,v=x-.63,z-1.88
    edge=hypot(max(u,0),max(v,0))+min(max(u,v),0)-.242
    # Make the tails coincide with the contact patch instead of a quad edge.
    wash=(.61*exp(-8.3*edge**2)+.39*exp(-2.8*edge**2))*smooth((.735-edge)/.46)
    side=smooth((1.54-x)/.73)*smooth((2.96-z)/.83)
    patch=exp(-((x-.886)/.216)**2-((z-1.34)/.381)**2)
    shadow=1-(1-.48*side)*(1-.64*patch)
    lit=wash*(1-.5*patch)
    a=max(shadow,.48*lit)
    return bytes(round(255*min(1,c)) for c in (.48*lit/max(a,.001),shadow/max(a,.001),0,a))

def chunk(kind,data):
    return pack('>I',len(data))+kind+data+pack('>I',crc32(kind+data))

if __name__=='__main__':
    pixels=b''.join(b'\0'+b''.join(sample(((i+.5)/W-.5)*3.24,((j+.5)/H-.5)*6.16)
                     for i in range(W)) for j in range(H))
    png=(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',pack('>2I5B',W,H,8,6,0,0,0))
         +chunk(b'IDAT',compress(pixels,9))+chunk(b'IEND',b''))
    (Path(__file__).resolve().parents[1]/'argent21/art/footprint.png').write_bytes(png)
