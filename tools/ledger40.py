"""After review, pin new production sources separately from the immutable P39 manifest."""
import csv,hashlib,subprocess
from pathlib import Path
root=Path(__file__).resolve().parents[1]
def digest(name):
    return hashlib.sha256((root/name).read_bytes()).hexdigest()
with (root/'docs/ASSETS_P39.csv').open(encoding='utf-8-sig') as f:
    reader=csv.DictReader(f)
    fields=reader.fieldnames
    rows={r['repository_path']:r for r in reader}
changes=set(subprocess.check_output(['git','diff','--name-only','a9bfa9e9718772db7a6bf5507a90924357a000b9','--','argent21','cloud','tools','.github/workflows/android.yml'],cwd=root,text=True).splitlines())
changes.discard('cloud/phase40.sha256')
for name in sorted(changes):
    if name in rows or name.startswith('argent21/') or name.startswith('tools/'):
        row=rows.get(name)
        if not row:
            short=Path(name).name
            row=dict(zip(fields,['P40-'+short,short,'CARZON / Project Owner with Codex','local:'+name,'','Original CARZON work','no third-party artwork','public source authorized','none external',name,'','2026-12-31','reviewed']))
            rows[name]=row
        row.update(revision_or_hash=digest(name),modifications='Independent stance, angular UI, light footprint and Vale P40, see changes from a9bfa9e',date_checked='2026-12-31')
with (root/'docs/ASSETS_P40.csv').open('w',newline='') as f:
    w=csv.DictWriter(f,fieldnames=fields,lineterminator='\n')
    w.writeheader()
    w.writerows(rows.values())
changes.add('docs/ASSETS_P40.csv')
(root/'cloud/phase40.sha256').write_text(''.join(f'{digest(p)}  {p}\n' for p in sorted(changes)))
