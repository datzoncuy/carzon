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
run --editor --quit
run --script res://main.gd --check-only
check() {
  local marker="$1"
  shift
  run "$@" 2>&1 | tee build/last-test.txt
  grep -F "$marker" build/last-test.txt >/dev/null
  if grep -E 'SCRIPT ERROR|shader compilation failed' build/last-test.txt; then exit 1; fi
}
for api in GLES2 GLES3; do
  check "P21 TEST FAILURES 0" --video-driver "$api" --script res://tests/check.gd
  grep -F "CARZON_P21 READY $api " build/last-test.txt
  check "P30 FAILURES 0" --resolution 1280x720 --video-driver "$api" --script res://tests/p30.gd
  check "P31 FAILURES 0" --resolution 1280x720 --video-driver "$api" --script res://tests/p31.gd
  check "P32 FAILURES 0" --resolution 1280x640 --video-driver "$api" --script res://tests/p32.gd
  check "P321 STORE FAILURES 0" --video-driver "$api" --script res://tests/p321_store.gd
  check "P321 FAILURES 0" --resolution 1280x640 --video-driver "$api" --script res://tests/p321.gd
done
check "HANDLING FAILURES 0" --video-driver GLES3 --script res://tests/handling.gd
check "errors 0" --video-driver GLES3 --script res://tests/viewport.gd
check "LAB PATH FAILURES 0" --resolution 1024x768 --video-driver GLES2 --script res://tests/lab_paths.gd
check "LAB FAILURES 0" --video-driver GLES3 --script res://tests/lab.gd
python3 cloud/check_report.py
if [[ "${1:-}" == --test-only ]]; then exit 0; fi
for api in GLES2 GLES3; do
  preset=Android; package=org.carzon.compat
  if [[ $api == GLES3 ]]; then preset=Compare; package=org.carzon.game; fi
  target="$PWD/build/CARZON-P321-$api-arm64-unsigned.apk"
  test ! -e "$target"
  run --export "$preset" "$CARZON_HOME/$api.apk"
  "$tools/zipalign" -P 16 4 "$CARZON_HOME/$api.apk" "$target"
  "$tools/zipalign" -c -P 16 4 "$target"
  "$tools/aapt2" dump badging "$target" > "build/$api.manifest"
  grep -F "package: name='$package' versionCode='11' versionName='0.4.3-p321'" "build/$api.manifest"
  grep -Ex "(minSdkVersion|sdkVersion):'21'" "build/$api.manifest"
  grep -Fx "targetSdkVersion:'36'" "build/$api.manifest"
  grep -E "^native-code: 'arm64-v8a' *$" "build/$api.manifest"
  if grep -E "uses-permission|application-debuggable" "build/$api.manifest"; then exit 1; fi
  (cd build && sha256sum "$(basename "$target")") | tee "$target.sha256"
done
python3 tools/check_alpine.py 04
git diff --exit-code -- argent21
