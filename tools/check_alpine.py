"""Verify shipped textures, package content, source ledger and APK hashes."""
from pathlib import Path
import csv,hashlib,struct,zipfile,argparse
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument("revision")
arg=parser.parse_args()
out=root/"build"/"p21"/("r"+arg.revision)
out.mkdir(exist_ok=True,parents=True)
ledger="ASSETS_P321.csv"
with (root/"docs"/ledger).open(encoding="utf-8-sig") as stream:
    rows=list(csv.DictReader(stream))
for row in rows:
    path=root/row['repository_path']
    assert hashlib.sha256(path.read_bytes()).hexdigest()==row["revision_or_hash"],path
print("Source ledger hashes verified",len(rows))
records=[]
for driver in ("GLES2","GLES3"):
    apk=root/"build"/f"CARZON-P321-{driver}-arm64-unsigned.apk"
    sha=hashlib.sha256(apk.read_bytes()).hexdigest()
    assert sha==Path(str(apk)+'.sha256').read_text().split()[0]
    with zipfile.ZipFile(apk) as z:
        assert z.testzip() is None
        files=z.namelist()
        assert any(b'org/carzon/lab/LabBridge;' in z.read(n) for n in files if n.endswith('.dex'))
        assert b'org.carzon.lab.LabBridge' in z.read('assets/project.binary')
        for script in ['lab','lab_ui','alpine','coach','valley','lab_store','metrics','visual_pose','lighthouse','harbor','climate','velora','rival','vehicle','race','studio','inspector_collision','inspector_store']:
            assert 'assets/'+script+'.gdc' in files,script
        assert not any(p.endswith(('.pem','.key','.keystore','.jks','.p12','.env')) or p.startswith('assets/tests/') for p in files)
        for name in ('elara','vanta','nivra','wind','gravel','bump','motor','aurex','kairo','ravex','bravon','surf','rain','turbo'):
            assert z.read('assets/art/'+name+'.raw')==(root/'argent21/art'/(name+'.raw')).read_bytes()
        for name in ('Godot-LICENSE.txt','Godot-COPYRIGHT.txt','Barlow-OFL.txt'):
            assert z.read('assets/licenses/'+name)==(root/'argent21/licenses'/name).read_bytes()
        for name in sorted(p for p in files if p.endswith('.stex')):
            b=z.read(name)
            magic,w,ow,h,oh,flags,fmt=struct.unpack_from('<4sHHHHII',b)
            assert magic==b'GDST' and ow in (0,w) and oh in (0,h)
            asset=name.split('/')[-1].rsplit('-',1)[0]
            etc=name.endswith('.etc.stex')
            if etc:
                assert fmt&255==29 and flags&1 and flags&4,asset
                size=0
                x,y=w,h
                while True:
                    size+=8*((x+3)//4)*((y+3)//4)
                    if x==1 and y==1:break
                    x,y=max(1,x//2),max(1,y//2)
                assert len(b)==20+size,(asset,len(b),size)
            else:
                assert asset in ('canopy.png','cloth.png','shade.png')
            records.append((driver,asset,w,h,'ETC' if etc else 'StreamTexture',flags,hex(fmt),len(b)))
        assert sum(r[4]=='ETC' and r[0]==driver for r in records)==12
        print(driver,sha,apk.stat().st_size)
for driver in ('GLES2','GLES3'):
    assert len([r for r in records if r[0]==driver])==15
with (out/'apk-textures.csv').open('w',newline='') as f:
    w=csv.writer(f)
    w.writerow(("driver","asset","width","height","container","flags","format","bytes"))
    w.writerows(records)
