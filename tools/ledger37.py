"""After review, pin new production sources separately from the immutable P36 manifest."""
import csv,hashlib,subprocess
from pathlib import Path
root=Path(__file__).resolve().parents[1]
def digest(name):
    return hashlib.sha256((root/name).read_bytes()).hexdigest()
with (root/'docs/ASSETS_P36.csv').open(encoding='utf-8-sig') as f:
    reader=csv.DictReader(f)
    fields=reader.fieldnames
    rows={r['repository_path']:r for r in reader}
changes=set(subprocess.check_output(['git','diff','--name-only','8ebe55cdcab94600f0a0bd2fcb90391dbc172633','--','argent21','cloud','tools','.github/workflows/android.yml'],cwd=root,text=True).splitlines())
changes.discard('cloud/phase37.sha256')
for name in sorted(changes):
    if name in rows or name.startswith('argent21/') or name=='tools/living_atlas.py':
        row=rows.get(name)
        if not row:
            short=Path(name).name
            row=dict(zip(fields,['P37-'+short,short,'CARZON / Project Owner with Codex','local:'+name,'','Original CARZON work','no third-party artwork','public source authorized','none external',name,'','2026-12-29','reviewed']))
            rows[name]=row
        row.update(revision_or_hash=digest(name),modifications='Living World P37, see source diff from 8ebe55c',date_checked='2026-12-29')
with (root/'docs/ASSETS_P37.csv').open('w',newline='') as f:
    w=csv.DictWriter(f,fieldnames=fields,lineterminator='\n')
    w.writeheader()
    w.writerows(rows.values())
changes.add('docs/ASSETS_P37.csv')
(root/'cloud/phase37.sha256').write_text(''.join(f'{digest(p)}  {p}\n' for p in sorted(changes)))
