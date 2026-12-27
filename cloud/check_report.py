"""Check measured intervals and all owner-facing file formats after lab.gd."""
import csv, json, math
from pathlib import Path
base=Path("build")
report=json.loads((base/"sample.json").read_text())
assert report['status']=='COMPLETE' and not report['partial']
row,=report['rows']
assert row['seconds']>=report['requested_s'] and row['n']>0
assert math.isclose(row['fps'],row['n']/row['seconds'],rel_tol=1e-5)
assert row['min_ms']<=row['median_ms']<=row['p95_ms']<=row['p99_ms']<=row['max_ms']
assert row['over_100']<=row['stalls']<=row['over_33_33']<=row['over_16_67']<=row['n']
assert row['engine_peak_bytes']>0 and row['pss_peak_kib']=='unavailable'
assert json.loads((base/'sample.txt').read_text().split('\n\n',1)[1])==report
with (base/'sample.csv').open(newline='') as f:
    record,=csv.DictReader(f)
    assert math.isclose(float(record['fps']),row['fps'],rel_tol=1e-4)
    assert json.loads(record['sensors'])==row['sensors']
assert (base/'sample.png').read_bytes().startswith(b'\x89PNG')
print('Lab exports verified')
