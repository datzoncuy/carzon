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
assert report['version']=='0.4.3-p321 (11)' and report['diagnostic']=='STANDAR'
assert not report['manual'] and not report['adaptive']
assert row['sensor_ms']>=row['sensor_max_ms']>=0
assert row['store_ms']>=row['store_max_ms']>=0
assert row['resolution_log']==[[0,row['render']]]
assert json.loads(record['resolution_log'])==row['resolution_log']
assert report['daytime']=='SIANG' and report['view']=='JALAN'
assert row['interpolation'] and not row['lighting']['beacon']
assert row['worker_max_ms']=='unavailable' and row['sensor_source']=='unavailable'
for key in ('resize_events','lighting','tracking','stall_trace'):
    assert json.loads(record[key])==row[key]
assert len(row['stall_trace'])==min(row['stalls'],24)
print('P321 regression exports verified')
assert report['map']=='LAKE ARGENT' and report['seed']==32 and report['racers']==6
assert len(row['rivals'])==6 and len({x['personality'] for x in row['rivals'][1:]})==5
for key in ('rivals','cameras','transitions','prior_grids','archived_weather'):
    assert json.loads(record[key])==row[key]
