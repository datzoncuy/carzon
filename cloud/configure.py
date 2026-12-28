"""Prepare only an isolated, portable editor with a release export without signing."""
from pathlib import Path
import json, os, sys
base=Path(__file__).resolve().parents[1]
home=Path(os.environ.get('CARZON_HOME',base/'.tools')).resolve()
config=home/'editor_data'
sdk=Path(os.environ['ANDROID_SDK_ROOT']).resolve()
jdk=Path(os.environ['JAVA_HOME']).resolve()
settings=config/'editor_settings-3.tres'
if not (home/'_sc_').is_file(): sys.exit('Expected portable editor')
opts={'java_sdk_path':jdk.as_posix(),'android_sdk_path':sdk.as_posix(),
      'shutdown_adb_on_exit':False}
with settings.open('x',encoding='utf-8') as f:
    f.write('[gd_resource type="EditorSettings" format=2]\n\n[resource]\n')
    for k,v in opts.items(): f.write('export/android/'+k+' = '+json.dumps(v)+'\n')
