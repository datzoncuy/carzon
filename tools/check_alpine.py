"""Verify shipped textures, package content, source ledger and APK hashes."""
from pathlib import Path
import csv,hashlib,struct,zipfile,argparse,subprocess,json
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument("revision")
parser.add_argument("--apk-dir", type=Path, default=root/"build")
parser.add_argument("--source-commit", default=None, help="Exact existing APK source revision; defaults to current HEAD")
arg=parser.parse_args()
out=root/"build"/"p21"/("r"+arg.revision)
out.mkdir(exist_ok=True,parents=True)
ledger="ASSETS_P42.csv"
def source_bytes(relative):
    if arg.source_commit:
        return subprocess.check_output(['git','show',arg.source_commit+':'+relative],cwd=root)
    return (root/relative).read_bytes()
rows=list(csv.DictReader(source_bytes('docs/'+ledger).decode('utf-8-sig').splitlines()))
for row in rows:
    path=root/row['repository_path']
    assert hashlib.sha256(source_bytes(row["repository_path"])).hexdigest()==row["revision_or_hash"],path
print("Source ledger hashes verified",len(rows))
records=[]
loading={f.name for f in (root/'argent21/art/p41/loading').glob('race-*.jpg')}
assert loading=={f'race-{m}-{i}.jpg' for m,n in [(0,2),(1,2),(2,3)] for i in range(n)}
non_etc={'coast.png','plume.png','frond.png','shade.png','cloth.png','canopy.png','parts.png','routes.png','footprint.png','icon.svg'} | loading
for edition in ("PLAYER","DEVELOPER"):
 for driver in ("GLES2","GLES3"):
    label=edition+"-"+driver
    apk=arg.apk_dir/f"CARZON-P42-{label}-arm64-unsigned.apk"
    sha=hashlib.sha256(apk.read_bytes()).hexdigest()
    assert sha==Path(str(apk)+'.sha256').read_text().split()[0]
    with zipfile.ZipFile(apk) as z:
        assert z.testzip() is None
        files=z.namelist()
        assert any(b'org/carzon/lab/LabBridge;' in z.read(n) for n in files if n.endswith('.dex'))
        assert b'org.carzon.lab.LabBridge' in z.read('assets/project.binary')
        assert z.read('assets/district_plan.tres')==(root/'argent21/district_plan.tres').read_bytes()
        source_commit=arg.source_commit or subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()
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
        assert b'boot.tscn' in project_bin and 'assets/boot.tscn' in files
        import re
        for item in ['art/p41/cow.glb']+['art/p41/loading/'+x for x in sorted(loading)]:
            cfg=z.read('assets/'+item+'.import').decode()
            paths=re.findall(r'^path[^=]*="res://([^"]+)"', cfg, re.M)
            assert paths and all('assets/'+x in files and z.getinfo('assets/'+x).file_size>0 for x in paths),(label,item,paths)
        assert any(x.startswith('assets/.import/cow.glb-') and x.endswith('.scn') for x in files)
        for media in (root/'argent21/art/p42/loading').glob('*.raw'):
            assert z.read('assets/art/p42/loading/'+media.name)==media.read_bytes(),(label,media.name)
        assert len([n for n in files if n.startswith('assets/art/p42/loading/') and n.endswith('.raw')])==24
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
                assert asset in non_etc,asset
                if asset in loading: assert (w,h)==(960,432) and flags&4, (asset,w,h,flags)
                if asset=='icon.svg': assert (w,h)==(432,432) and flags&4, (asset,w,h,flags)
            if asset=="footprint.png":
                assert (w,h)==(128,256) and flags&4 and not etc,(asset,w,h,flags)
            records.append((label,asset,w,h,'ETC' if etc else 'StreamTexture',flags,hex(fmt),len(b)))
        actual={r[1] for r in records if r[0]==label and r[4]=='StreamTexture'}
        assert actual==non_etc,(label,actual)
        assert sum(r[4]=='ETC' and r[0]==label for r in records)==12
        print(label,sha,apk.stat().st_size)
for edition in ('PLAYER','DEVELOPER'):
    for driver in ('GLES2','GLES3'):
        label=edition+'-'+driver
        assert len([r for r in records if r[0]==label])==12+len(non_etc),label
with (out/'apk-textures.csv').open('w',newline='') as f:
    w=csv.writer(f)
    w.writerow(("driver","asset","width","height","container","flags","format","bytes"))
    w.writerows(records)
