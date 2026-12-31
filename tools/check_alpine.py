"""Verify shipped textures, package content, source ledger and APK hashes."""
from pathlib import Path
import csv,hashlib,struct,zipfile,argparse,subprocess,json
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument("revision")
arg=parser.parse_args()
out=root/"build"/"p21"/("r"+arg.revision)
out.mkdir(exist_ok=True,parents=True)
ledger="ASSETS_P40.csv"
with (root/"docs"/ledger).open(encoding="utf-8-sig") as stream:
    rows=list(csv.DictReader(stream))
for row in rows:
    path=root/row['repository_path']
    assert hashlib.sha256(path.read_bytes()).hexdigest()==row["revision_or_hash"],path
print("Source ledger hashes verified",len(rows))
records=[]
for edition in ("PLAYER","DEVELOPER"):
 for driver in ("GLES2","GLES3"):
    label=edition+"-"+driver
    apk=root/"build"/f"CARZON-P40-{label}-arm64-unsigned.apk"
    sha=hashlib.sha256(apk.read_bytes()).hexdigest()
    assert sha==Path(str(apk)+'.sha256').read_text().split()[0]
    with zipfile.ZipFile(apk) as z:
        assert z.testzip() is None
        files=z.namelist()
        assert any(b'org/carzon/lab/LabBridge;' in z.read(n) for n in files if n.endswith('.dex'))
        assert b'org.carzon.lab.LabBridge' in z.read('assets/project.binary')
        assert z.read('assets/district_plan.tres')==(root/'argent21/district_plan.tres').read_bytes()
        source_commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()
        assert json.loads(z.read('assets/build_info.json'))['source_commit']==source_commit
        expected_feature=b'player_edition' if edition=='PLAYER' else b'developer_edition'
        other_feature=b'developer_edition' if edition=='PLAYER' else b'player_edition'
        project_bin=z.read('assets/project.binary')
        assert expected_feature in project_bin and other_feature not in project_bin, label
        # Scene dependency discovery can miss nested shader and atlas preloads.
        for shader in (root/'argent21').glob('*.shader'):
            assert z.read('assets/'+shader.name)==shader.read_bytes(),(label,shader.name)
        for gd in (root/'argent21').glob('*.gd'):
            assert 'assets/'+gd.name+'c' in files,(label,gd.name)
        for script in ['lab','lab_ui','alpine','coach','valley','lab_store','metrics','visual_pose','lighthouse','harbor','climate','velora','rival','vehicle','race','studio','inspector_collision','inspector_store','report_zip','lightfield','pace','driver','skids']:
            assert 'assets/'+script+'.gdc' in files,script
        assert not any(p.endswith(('.pem','.key','.keystore','.jks','.p12','.env')) or p.startswith('assets/tests/') for p in files)
        assert z.read('assets/vale_route.tres')==(root/'argent21/vale_route.tres').read_bytes()
        for clip in (root/'argent21/art').glob('*.raw'):
            assert z.read('assets/art/'+clip.name)==clip.read_bytes()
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
                assert asset in ('canopy.png','cloth.png','shade.png','coast.png','plume.png','frond.png','parts.png','routes.png','footprint.png')
            if asset=="footprint.png":
                assert (w,h)==(128,256) and flags&4 and not etc,(asset,w,h,flags)
            records.append((label,asset,w,h,'ETC' if etc else 'StreamTexture',flags,hex(fmt),len(b)))
        actual={r[1] for r in records if r[0]==label and r[4]=='StreamTexture'}
        assert actual=={'coast.png','plume.png','frond.png','shade.png','cloth.png','canopy.png','parts.png','routes.png','footprint.png'},(label,actual)
        assert sum(r[4]=='ETC' and r[0]==label for r in records)==12
        print(label,sha,apk.stat().st_size)
for edition in ('PLAYER','DEVELOPER'):
    for driver in ('GLES2','GLES3'):
        label=edition+'-'+driver
        assert len([r for r in records if r[0]==label])==21,label
with (out/'apk-textures.csv').open('w',newline='') as f:
    w=csv.writer(f)
    w.writerow(("driver","asset","width","height","container","flags","format","bytes"))
    w.writerows(records)
