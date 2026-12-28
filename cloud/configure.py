"""Godot 3.6.3 requires a disposable debug key to validate any preset. Release export is unsigned."""
from pathlib import Path
import json, os, secrets, subprocess, sys
base=Path(__file__).resolve().parents[1]
home=Path(os.environ.get('CARZON_HOME',base/'.tools')).resolve()
config=home/'editor_data'
sdk=Path(os.environ['ANDROID_SDK_ROOT']).resolve()
jdk=Path(os.environ['JAVA_HOME']).resolve()
key=config/'ci-debug.p12'
settings=config/'editor_settings-3.tres'
if not (home/'_sc_').is_file() or key.exists() or settings.exists():
    sys.exit('Use a fresh dedicated portable editor directory')
os.umask(0o077)
password=secrets.token_hex(18)
alias='androiddebugkey'
subprocess.run([str(jdk/'bin'/('keytool.exe' if os.name=='nt' else 'keytool')),
    '-genkeypair','-keystore',str(key),'-storetype','PKCS12','-storepass:env','CARZON_TEMP_PASS',
    '-alias',alias,'-keyalg','RSA','-keysize','2048','-validity','365',
    '-dname','CN=Temporary Android Debug,O=CARZON,C=ID','-noprompt'],
    env={**os.environ,'CARZON_TEMP_PASS':password},check=True)
opts={'java_sdk_path':jdk.as_posix(),'android_sdk_path':sdk.as_posix(),
      'debug_keystore':key.as_posix(),'debug_keystore_user':alias,'debug_keystore_pass':password,
      'shutdown_adb_on_exit':False}
with settings.open('x',encoding='utf-8') as f:
    f.write('[gd_resource type="EditorSettings" format=2]\n\n[resource]\n')
    for k,v in opts.items(): f.write('export/android/'+k+' = '+json.dumps(v)+'\n')
