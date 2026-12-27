from pathlib import Path
import hashlib,csv,json
from PIL import Image,ImageStat
base=Path('build/p21')
for rev in ('r03','r04'):
 data=json.loads((base/rev/'GLES3-profiles.json').read_text(encoding='utf-8-sig'))
 assert len(data)==5 and [r["tier"] for r in data]==[0,1,2,3,4]
 for i,r in enumerate(data):
  assert r["seconds"]>=36 and r["laps"]>=1 and r["pose_tick"]==150
  p=base/rev/f'GLES3-{i}.png'
  with Image.open(p) as im:
   assert im.size==(2400,1080)
   im.verify()
  with Image.open(p) as im:
   # Unoccluded road between car and right shoulder at fixed tick.
   patch=im.crop((1460,780,1720,930)).convert('L')
   test=ImageStat.Stat(patch)
   print(rev,i,'luma',round(test.mean[0],1),'std',round(test.stddev[0],1), 'fps',round(r["fps"],2))
