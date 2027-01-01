"""Offline source and attribution checks. Run before import."""
from pathlib import Path
import csv, hashlib, json, re, sys
base=Path(__file__).resolve().parents[1]
def verify(path, sha):
    f=base/path
    if not f.resolve().is_relative_to(base) or hashlib.sha256(f.read_bytes()).hexdigest()!=sha:
        sys.exit('Digest mismatch: '+path)
pack=json.loads((base/'MANIFEST.json').read_text())['files']
for path,sha in pack.items():
    verify('docs/AGENTS_PACK_V1.original.md' if path=='AGENTS.md' else path,sha)
with (base/'docs/ASSETS_P43.csv').open(encoding='utf-8-sig') as f:
    assets=list(csv.DictReader(f))
for entry in assets:
    verify(entry['repository_path'],entry['revision_or_hash'])
digests={}
for manifest in ('baseline','phase22','phase30','phase31','phase32','phase321','phase33','phase34','phase35','phase36','phase37','phase38','phase39','phase40','phase41','phase42','phase43','phase43','phase43','phase43','phase43','phase43'):
    for line in (base/('cloud/'+manifest+'.sha256')).read_text().splitlines():
        sha,name=line.split('  ',1)
        digests[name]=sha
for name,sha in digests.items():
    verify(name,sha)
for f in (base/'argent21').rglob('*'):
    if f.suffix in ('.gd','.tscn','.godot'):
        for res in re.findall(r'"res://([^"]+)"',f.read_text(encoding='utf-8')):
            if not res.startswith('../') and res!='build_info.json' and not (base/'argent21'/res).exists():
                sys.exit(f'Unresolved reference {res}')
print('Verified',len(assets),'ledger entries and',len(pack),'Master Pack files')
