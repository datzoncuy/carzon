"""After review, pin new production sources separately from the immutable P34 manifest."""
import csv,hashlib,subprocess
from pathlib import Path
root=Path(__file__).resolve().parents[1]
def digest(name):
    return hashlib.sha256((root/name).read_bytes()).hexdigest()
with (root/'docs/ASSETS_P34.csv').open(encoding='utf-8-sig') as f:
    reader=csv.DictReader(f)
    fields=reader.fieldnames
    rows={r['repository_path']:r for r in reader}
changes=set(subprocess.check_output(['git','diff','--name-only','7e2d47f041b5352805b41dca0e53ec1fbee3dc2e','--','argent21','cloud','tools','.github/workflows/android.yml'],cwd=root,text=True).splitlines())
changes.discard('cloud/phase35.sha256')
for name in sorted(changes):
    if name in rows or name.startswith('argent21/') or name=='tools/coast_atlas.py':
        row=rows.get(name)
        if not row:
            short=Path(name).name
            row=dict(zip(fields,['P35-'+short,short,'CARZON / Project Owner with Codex','local:'+name,'','Original CARZON work','no third-party artwork','public source authorized','none external',name,'','2026-12-28','reviewed']))
            rows[name]=row
        row.update(revision_or_hash=digest(name),modifications='Living City P35, see source diff from 7e2d47f',date_checked='2026-12-28')
with (root/'docs/ASSETS_P35.csv').open('w',newline='') as f:
    w=csv.DictWriter(f,fieldnames=fields,lineterminator='\n')
    w.writeheader()
    w.writerows(rows.values())
changes.add('docs/ASSETS_P35.csv')
(root/'cloud/phase35.sha256').write_text(''.join(f'{digest(p)}  {p}\n' for p in sorted(changes)))
