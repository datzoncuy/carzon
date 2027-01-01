"""Enforce the immutable, owner-approved P43 gallery in source and actual APKs."""
import argparse, hashlib, json, pathlib, zipfile
root=pathlib.Path(__file__).resolve().parents[1]
lock=json.loads((root/'docs/P44_GALLERY_LOCK_SHA256.json').read_text())
parser=argparse.ArgumentParser()
parser.add_argument('apks',nargs='*',type=pathlib.Path)
parser.add_argument('--out',type=pathlib.Path)
args=parser.parse_args()
expected={x["path"]:x for x in lock["files"]}
assert len(expected)==lock["count"]==35
assert sum(x["bytes"] for x in expected.values())==lock["total_bytes"]==39576825
actual={str(x.relative_to(root)) for x in (root/'argent21/art/p42/loading').glob('*.jpg.raw')}
assert actual==set(expected),(actual^set(expected))
def digest(data,item):
    sha=hashlib.sha256(data).hexdigest()
    gitsha=hashlib.sha1(b'blob '+str(len(data)).encode()+b'\x00'+data).hexdigest()
    assert (len(data),sha,gitsha)==(item['bytes'],item['sha256'],item['git_blob_sha1']),item["path"]
    return sha
source=[dict(x,verified_sha256=digest((root/x['path']).read_bytes(),x)) for x in expected.values()]
report={'baseline':'2a0234801add7b784cd94b231db8ee1dce88324e','count':35,'total_bytes':39576825,'source':source,'apk_payloads':[]}
for path in args.apks:
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None,path
        entries=[n for n in z.namelist() if n.startswith('assets/art/p42/loading/') and n.endswith('.jpg.raw')]
        assert len(entries)==35 and set(entries)=={'assets/'+n.removeprefix('argent21/') for n in expected}
        rows=[]
        for item in expected.values():
            name='assets/'+item['path'].removeprefix('argent21/')
            rows.append({'path':name,'sha256':digest(z.read(name),item),'bytes':z.getinfo(name).file_size})
        report['apk_payloads'].append({'apk':path.name,'apk_sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'files':rows})
report['status']='PASS'
if args.out: args.out.write_text(json.dumps(report,indent=2)+'\n')
print('P44 GALLERY LOCK PASS source 35/35, APKs',len(args.apks),'actual payloads',len(args.apks)*35)
