#!/usr/bin/env bash
# Run inside the disposable checkout or Codex environment after setup.
set -euo pipefail
cd "$(dirname "$0")/.."
export LIBGL_ALWAYS_SOFTWARE=1 ADB_SERVER_SOCKET=disabled:offline-build
export CARZON_HOME="${CARZON_HOME:-$PWD/.tools}"
godot="$CARZON_HOME/Godot_v3.6.3-stable_x11.64"
mkdir -p build/p21/r04
python3 cloud/verify.py
mkdir -p build/sensor-test
javac -d build/sensor-test cloud/android/{SensorWorker,WorkerTest}.java
timeout 15 java -cp build/sensor-test org.carzon.lab.WorkerTest
run() { timeout 240s xvfb-run -a -s '-screen 0 1440x900x24' "$godot" --no-window --audio-driver Dummy --path "$PWD/argent21" "$@"; }
if [[ "${1:-}" != --test-only ]]; then
: "${JAVA_HOME:?JDK 17 required}"
: "${ANDROID_SDK_ROOT:?Android SDK required}"
tools="$ANDROID_SDK_ROOT/build-tools/36.1.0"
test -x "$tools/apksigner"
# Isolate the pinned Android tools from other versions on multi-SDK runners.
sdk="$CARZON_HOME/sdk"
mkdir -p "$sdk/build-tools"
for d in platform-tools platforms; do ln -s "$ANDROID_SDK_ROOT/$d" "$sdk/$d"; done
ln -s "$tools" "$sdk/build-tools/36.1.0"
export ANDROID_HOME="$sdk" ANDROID_SDK_ROOT="$sdk"
bash cloud/android/bridge.sh
python3 cloud/configure.py
fi
version="$(run --version || true)"
grep -F 3.6.3.stable.official.a3378686f <<< "$version"
# Godot 3 may end the clean scan before every texture has been imported.
# Export-pack blocks until the scan completes. Check desktop and both Android outputs.
imports_ready() {
  python3 - <<'PYIMPORT'
from pathlib import Path
import re, sys
root=Path("argent21")
paths={root/name for cfg in root.rglob("*.import") if cfg.is_file()
       for name in re.findall(r'^path[^=]*="res://([^"]+)"',cfg.read_text(),re.M)}
missing=[p for p in paths if not p.is_file() or not p.stat().st_size]
print("Godot import outputs",len(paths),"missing",len(missing),flush=True)
sys.exit(0 if paths and not missing else 1)
PYIMPORT
}
run --export-pack Android "$PWD/build/import-probe.zip"
test -s build/import-probe.zip
imports_ready
run --script res://main.gd --check-only
check() {
  local marker="$1"
  shift
  run "$@" 2>&1 | tee build/last-test.txt
  grep -F "$marker" build/last-test.txt >/dev/null
  if grep -E 'SCRIPT ERROR|SHADER ERROR|shader compilation failed' build/last-test.txt; then exit 1; fi
}
for api in GLES2 GLES3; do
  check "P21 TEST FAILURES 0" --video-driver "$api" --script res://tests/check.gd
  grep -F "CARZON_P21 READY $api " build/last-test.txt
  check "P30 FAILURES 0" --resolution 1280x720 --video-driver "$api" --script res://tests/p30.gd
  check "P31 FAILURES 0" --resolution 1280x720 --video-driver "$api" --script res://tests/p31.gd
  check "P32 FAILURES 0" --resolution 1280x640 --video-driver "$api" --script res://tests/p32.gd
  check "P321 STORE FAILURES 0" --video-driver "$api" --script res://tests/p321_store.gd
  check "P33 ZIP FAILURES 0" --video-driver "$api" --script res://tests/p33_zip.gd
  check "P34 RUNTIME FAILURES 0" --resolution 1280x640 --video-driver "$api" --script res://tests/p34_runtime.gd
  check "P35 FAILURES 0" --resolution 1280x640 --video-driver "$api" --script res://tests/p35.gd
  check "P36 FAILURES 0" --resolution 1280x640 --video-driver "$api" --script res://tests/p36.gd
  check "P37 FAILURES 0" --resolution 1280x640 --video-driver "$api" --script res://tests/p37.gd
  check "P38 FAILURES 0" --resolution 1280x640 --video-driver "$api" --script res://tests/p38.gd
  check "P39 FAILURES 0" --resolution 960x480 --video-driver "$api" --script res://tests/p39.gd
  check "P41 LOGIC CHECKS 20 FAILURES 0" --video-driver "$api" --script res://tests/p41_logic.gd
  check "P41 RUNTIME CHECKS 33 FAILURES 0" --video-driver "$api" --script res://tests/p41_runtime.gd
  check "P41 CAR CHECKS 56 FAILURES 0" --video-driver "$api" --script res://tests/p41_car_motion.gd
  check "P42 LOGIC CHECKS 168 FAILURES 0" --video-driver "$api" --script res://tests/p42_logic.gd
  check "P43 LOGIC CHECKS 192 FAILURES 0" --video-driver "$api" --script res://tests/p43_logic.gd
  check "P45 PHYSICS CHECKS 19 FAILURES 0" --video-driver "$api" --script res://tests/p45_physics_invariant.gd
  check "P44 LOGIC CHECKS" --video-driver "$api" --script res://tests/p44_logic.gd
  grep -E "P44 LOGIC CHECKS [0-9]+ FAILURES 0" build/last-test.txt
  check "P40 FAILURES 0" --resolution 960x432 --video-driver "$api" --script res://tests/p40.gd
  check "P38 FX FAILURES 0" --resolution 800x400 --video-driver "$api" --script res://tests/p38fx.gd
  check "ROUTE failures 0" --resolution 1280x640 --video-driver "$api" --script res://tests/p38district.gd
  check "P321 FAILURES 0" --resolution 1280x640 --video-driver "$api" --script res://tests/p321.gd
done
check "AUDIO39 FAILURES 0" --video-driver GLES2 --script res://tests/audio39.gd
check "HANDLING FAILURES 0" --video-driver GLES3 --script res://tests/handling.gd
check "errors 0" --video-driver GLES3 --script res://tests/viewport.gd
check "LAB PATH FAILURES 0" --resolution 1024x768 --video-driver GLES2 --script res://tests/lab_paths.gd
check "LAB FAILURES 0" --video-driver GLES3 --script res://tests/lab.gd
python3 cloud/check_report.py
if [[ "${1:-}" == --test-only ]]; then exit 0; fi
printf '{"source_commit":"%s"}\n' "$(git rev-parse HEAD)" > argent21/build_info.json
for edition in PLAYER DEVELOPER; do
for api in GLES2 GLES3; do
  preset=Android; package=org.carzon.compat
  if [[ $api == GLES3 ]]; then preset=Compare; package=org.carzon.game; fi
  if [[ $edition == DEVELOPER ]]; then
    preset=DeveloperCompat; package=org.carzon.dev.compat
    if [[ $api == GLES3 ]]; then preset=Developer; package=org.carzon.dev; fi
  fi
  target="$PWD/build/CARZON-P46-$edition-$api-arm64-unsigned.apk"
  test ! -e "$target"
  run --export "$preset" "$CARZON_HOME/$edition-$api.apk"
  "$tools/zipalign" -P 16 4 "$CARZON_HOME/$edition-$api.apk" "$target"
  "$tools/zipalign" -c -P 16 4 "$target"
  "$tools/aapt2" dump badging "$target" > "build/$edition-$api.manifest"
  grep -F "package: name='$package' versionCode='25' versionName='0.18.0-p46'" "build/$edition-$api.manifest"
  grep -Ex "(minSdkVersion|sdkVersion):'21'" "build/$edition-$api.manifest"
  grep -Fx "targetSdkVersion:'36'" "build/$edition-$api.manifest"
  grep -E "^native-code: 'arm64-v8a' *$" "build/$edition-$api.manifest"
  if grep -E "uses-permission|application-debuggable" "build/$edition-$api.manifest"; then exit 1; fi
  (cd build && sha256sum "$(basename "$target")") | tee "$target.sha256"
done
done
rm -f argent21/build_info.json
python3 tools/check_alpine.py 04
python3 cloud/check_export_dependencies_p44.py build/CARZON-P46-*-unsigned.apk
python3 cloud/check_gallery_p44.py build/CARZON-P46-*-unsigned.apk --out build/P46_GALLERY_APK_VERIFICATION.json
git diff --exit-code -- argent21
