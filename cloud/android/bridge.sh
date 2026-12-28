#!/bin/bash
# Compile against the public 3.6.3 SingletonBase contract. Never package the stub.
set -euo pipefail
work=$(mktemp -d)
mkdir "$work/classes" "$work/dex"
cat > "$work/Godot.java" <<'JAVA'
package org.godotengine.godot;
public class Godot {
 public static class SingletonBase {
  protected void registerClass(String name,String[] methods) {}
  protected void onMainActivityResult(int code,int result,android.content.Intent data) {}
 }
}
JAVA
jar="${ANDROID_JAR:-$ANDROID_SDK_ROOT/platforms/android-36/android.jar}"
javac -source 8 -target 8 -cp "$jar" -d "$work/classes" "$work/Godot.java" cloud/android/LabBridge.java cloud/android/SensorWorker.java
"${D8:-$ANDROID_SDK_ROOT/build-tools/36.1.0/d8}" --lib "$jar" --classpath "$work/classes" --min-api 21 --output "$work/dex" "$work"/classes/org/carzon/lab/*.class
python3 - "$work/dex/classes.dex" "$CARZON_HOME/editor_data/templates/3.6.3.stable/android_release.apk" <<'PY'
import hashlib,json,sys,zipfile
from pathlib import Path
dex,apk=map(Path,sys.argv[1:])
assert hashlib.sha256(apk.read_bytes()).hexdigest()==json.load(open('cloud/dependencies.json'))['sha256']['templates/android_release.apk']
with zipfile.ZipFile(apk,'a') as z:
    files=[n for n in z.namelist() if n.startswith('classes') and n.endswith('.dex')]
    assert any(b'Godot$SingletonBase;' in z.read(n) for n in files)
    z.write(dex,'classes%d.dex'%(len(files)+1),zipfile.ZIP_DEFLATED)
PY
