from pathlib import Path
import csv,hashlib,subprocess
paths=set(subprocess.check_output(['git','diff','--name-only','24aedef','--','argent21','cloud/android'],text=True).splitlines())
paths.update(subprocess.check_output(['git','ls-files','--others','--exclude-standard','--','argent21','cloud/android'],text=True).splitlines())
digests={p:hashlib.sha256(Path(p).read_bytes()).hexdigest() for p in sorted(paths)}
Path("cloud/phase32.sha256").write_text(''.join(f'{h}  {p}\n' for p,h in digests.items()))
rows=list(csv.reader(open('docs/ASSETS_P31.csv',encoding='utf-8-sig')))
for r in rows[1:]:
 if r[9] in digests:
  r[4]=digests.pop(r[9])
  r[10]='Phase 3.2 Harbor Rivals'
  r[11]='2026-12-28'
  r[12]='QA branch'
for p,h in digests.items():
 rows.append(['P32-'+Path(p).name,Path(p).name,'Codex with project owner','local:'+p,h,'Original CARZON work','no external assets','QA branch authorized','none external',p,'Phase 3.2 authored in Cloud','2026-12-28','QA branch'])
assert len({r[0] for r in rows})==len(rows)
with open('docs/ASSETS_P32.csv','w',encoding='utf-8',newline='') as f: csv.writer(f,lineterminator='\n').writerows(rows)
