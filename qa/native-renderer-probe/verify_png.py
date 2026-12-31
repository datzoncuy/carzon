"""Dependency-free PNG decode and pixel delta checks; no generated images."""
from pathlib import Path
import hashlib, json, struct, sys, zlib
def png(path):
    b=path.read_bytes()
    assert b[:8]==b"\x89PNG\r\n\x1a\n",path
    i=8; payload=[]
    while i<len(b):
        n,tag=struct.unpack(">I4s",b[i:i+8]);d=b[i+8:i+8+n]
        assert zlib.crc32(tag+d)&0xffffffff==struct.unpack(">I",b[i+8+n:i+12+n])[0]
        i+=12+n
        if tag==b"IHDR":
            w,h,depth,color,comp,filt,inter=struct.unpack(">IIBBBBB",d)
        elif tag==b"IDAT": payload.append(d)
        elif tag==b"IEND": break
    assert (w,h)==(960,540) and depth==8 and color in (2,6) and inter==0,(path,w,h,depth,color,inter)
    cpp=3 if color==2 else 4; stride=w*cpp; raw=zlib.decompress(b''.join(payload))
    assert len(raw)==h*(stride+1)
    def paeth(a,b,c):
        p=a+b-c; da,db,dc=abs(p-a),abs(p-b),abs(p-c)
        return a if da<=db and da<=dc else b if db<=dc else c
    prev=bytearray(stride); out=bytearray()
    for y in range(h):
        pos=y*(stride+1); f=raw[pos]; row=bytearray(raw[pos+1:pos+1+stride])
        assert f<=4
        if f:
            for j in range(stride):
                l=row[j-cpp] if j>=cpp else 0; u=prev[j]; ul=prev[j-cpp] if j>=cpp else 0
                v=l if f==1 else u if f==2 else (l+u)//2 if f==3 else paeth(l,u,ul)
                row[j]=(row[j]+v)&255
        if cpp==3:out.extend(row)
        else:
            for j in range(0,stride,4):out.extend(row[j:j+3])
        prev=row
    assert max(out)-min(out)>40 and len(set(out))>20,(path,"flat frame")
    return out,{"sha256":hashlib.sha256(b).hexdigest(),"bytes":len(b),"width":w,"height":h}
def compare(a,b):
    delta=bright=0
    for i in range(0,len(a),3):
        if max(abs(a[i+j]-b[i+j]) for j in range(3))>=8:delta+=1
        if sum(b[i:i+3])-sum(a[i:i+3])>=24:bright+=1
    return {"changed_pixels":delta,"brighter_pixels":bright}
root=Path(sys.argv[1]); report={}
for api in ("GLES2","GLES3"):
    d=root/api; frames={}; meta={}
    for name in ("shadow_on","shadow_off","light_off"):frames[name],meta[name]=png(d/(name+".png"))
    shadow=compare(frames["shadow_on"],frames["shadow_off"])
    lighting=compare(frames["light_off"],frames["shadow_off"])
    assert shadow["changed_pixels"]>=100 and shadow["brighter_pixels"]>=100,(api,shadow)
    assert lighting["changed_pixels"]>=1000 and lighting["brighter_pixels"]>=1000,(api,lighting)
    log=(d/"runtime.log").read_text()
    assert "OpenGL ES "+("2.0" if api=="GLES2" else "3.0")+" Renderer:" in log,api
    assert "PROBE_CHECKS 10 FAILURES 0" in log,api
    report[api]={"frames":meta,"shadow_delta":shadow,"lighting_delta":lighting}
(root/"pixel-proof.json").write_text(json.dumps(report,indent=2)+"\n")
print(json.dumps(report,indent=2))
print("RENDERER PROBE PASS")
