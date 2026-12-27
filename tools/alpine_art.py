"""CARZON original atlases and mechanical SFX. Run once from a fresh output directory."""
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import random as r,math as m,struct,wave
out=Path(__file__).resolve().parents[1]/'argent21/art'
r.seed(219)
def rgb(col,k):
    return tuple(max(0,min(255,int(a*k))) for a in col)
def save(im,name):
    p=out/(name+'.png')
    if not p.exists(): im.save(p)

trees=Image.new('RGBA',(2048,1024))
for t in range(4):
    im=Image.new('RGBA',(512,1024))
    g=ImageDraw.Draw(im)
    center=256
    def trunk(y):return center+int(m.sin(y/170+t)*5)
    for y in range(35,1024):
        w=int(2+10*(y/1024)**1.56)
        x=trunk(y)
        g.line((x-w,y,x+w,y),rgb((69,49,33),r.uniform(.79,1.3)))
        g.line((x-w,y,x-w*.28,y),rgb((119,94,63),r.uniform(.78,1.25)))
    base=[(42,81,61),(68,94,68),(133,135,55),(59,88,83)][t]
    for j in reversed(range(100)):
        y=26+j*[8.4,7.6,6.6,8.6][t]+r.randrange(9)
        s=(-1)**j
        length=(.25+r.random()*.75)*[212,239,200,227][t]*((y/845)**[.89,.62,.38,.8][t])
        drop=length*[.29,.15,-.24,.57][t]
        x=trunk(y)
        g.line((x,y,x+s*length,y+drop),(77,54,36),3)
        for k in range(50):
            p=r.random()
            u=x+s*p*length
            v=y+drop*p+13*m.sin(p*3)
            b=r.uniform(13,54)*(1.25-p*.66)
            col=rgb(base,r.uniform(.48,1.23)*(.88+.38*p)*(.85 if s>0 else 1.06))
            if t==2:
                g.ellipse((u-b*.44,v-b*.46,u+b*.44,v+b*.42),col)
            for a in range(13):
                dx=r.uniform(-.68,.68)*b
                dy=r.uniform(-1,.24)*b
                if t==3:dy+=b*.62
                g.line((u,v,u+dx,v+dy),rgb(col,r.uniform(.68,1.45)),r.randint(2,7))
                if a%3==0:
                    g.line((u+dx*.7,v+dy*.7,u+dx,v+dy),rgb(col,1.52),2)
    trees.paste(im,(t*512,0))
save(trees,'canopy')

cloth=Image.new('RGB',(512,1024),'#0d2835')
g=ImageDraw.Draw(cloth)
for i in range(0,1024,8):
    g.line((0,i,512,i-230),'#163444',3)
for i in range(3):
    x=117+i*79
    g.polygon([(x,196),(x+50,196),(x+113,42),(x+63,42)],'#62f7d1')
font=ImageFont.truetype(str(out/'BarlowCondensed-BoldItalic.ttf'),139)
ribbon=Image.new('RGB',(515,154),'#0d2835')
ImageDraw.Draw(ribbon).text((25,-12),'CARZON',font=font,fill='white')
cloth.paste(ribbon.transpose(Image.Transpose.ROTATE_270),(178,240))
for i in range(3):
    g.polygon([(0,880+i*42),(512,780+i*42),(512,801+i*42),(0,901+i*42)],'#ff8152')
g.rectangle((0,1001,512,1023),'#62f7d1')
save(cloth,'cloth')
timber=Image.new('RGB',(512,512))
d=ImageDraw.Draw(timber)
for y in range(0,512,32):
    c=r.uniform(.78,1.04)
    for j in range(32):
        d.line((0,y+j,512,y+j),rgb((163,116,74),c*r.uniform(.84,1.1)*(.42 if j<2 else 1)))
    for i in range(76):
        x=r.randrange(512)
        v=y+r.randrange(4,30)
        d.line((x,v,x+r.randrange(25,163),v+r.randrange(-2,2)),rgb((149,105,66),c*r.uniform(.71,1.21)))
save(timber,'timber')
tiles=Image.new('RGB',(512,512),'#111a28')
d=ImageDraw.Draw(tiles)
for y in range(0,512,64):
    for x in range(-32 if y%128 else 0,512,64):
        d.rectangle((x+1,y+3,x+63,y+63),rgb((70,82,89),r.uniform(.8,1.2)))
        d.line((x+2,y+61,x+63,y+61),'#849098',2)
save(tiles,'slate')

for name,hz in [('vanta',82),('elara',102)]:
    pcm=bytearray()
    for i in range(44100):
        s=i/22050
        a=m.tau*s*hz+0.15*m.sin(m.tau*9*s)
        v=sum(m.sin(k*a+0.38*k*k)*gain for k,gain in [(0.5,.24),(1,.67),(2,.35),(3,.26),(4,.15),(6,.11),(8,.067),(12,.04)])
        v+=.16*m.sin(a*1.5)*m.sin(s*m.tau*2)+.05*r.uniform(-1,1)
        pcm+=struct.pack('<h',int(m.tanh(v*1.25)*23500))
    with wave.open(str(out/(name+'.raw')),'wb') as w:
        w.setparams((1,2,22050,0,'NONE',''))
        w.writeframes(pcm)
