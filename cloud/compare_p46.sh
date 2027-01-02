#!/usr/bin/env bash
# Test trees and evidence are disposable. No edits to either exported project.
set -euo pipefail
base=7751e07732b5f0b5ea31d96d8d6a858457c32318
out="$PWD/build/p46"
mkdir -p "$out"
git fetch --no-tags --depth=1 https://github.com/datzoncuy/carzon.git "$base"
git worktree add --detach "$RUNNER_TEMP/p45" FETCH_HEAD
test "$(git -C "$RUNNER_TEMP/p45" rev-parse HEAD)" = "$base"
run_at() {
  local project="$1"
  shift
  timeout 600s xvfb-run -a -s '-screen 0 2560x1440x24' "$CARZON_HOME/Godot_v3.6.3-stable_x11.64" --no-window --audio-driver Dummy --path "$project" "$@"
}
# Identical import inputs. Use one scan, never share compiled scripts.
run_at "$PWD/argent21" --export-pack Android "$RUNNER_TEMP/import.zip"
cp -a argent21/.import "$RUNNER_TEMP/p45/argent21/"
for entry in baseline candidate; do
  src=$PWD/argent21
  if [[ $entry == baseline ]]; then src="$RUNNER_TEMP/p45/argent21"; fi
  mkdir -p "$RUNNER_TEMP/$entry"
  cp -a "$src" "$RUNNER_TEMP/$entry/argent21"
  if [[ $API == GLES3 ]]; then
    # Reproduce relevant Godot 3.6.3 mobile settings on software. P45
    # excludes Mali from depth prepass. This does not emulate its GPU.
    cat > "$RUNNER_TEMP/$entry/argent21/override.cfg" <<'CFG'
[rendering]
quality/depth_prepass/enable=false
quality/shading/force_vertex_shading=true
quality/shading/force_blinn_over_ggx=true
quality/shadows/filter_mode=1
CFG
  fi
done
capture() {
  local kind="$1" label="$2" fixture="$3"
  export P46_OUT="$out/$label" RESULTS="$out/$label" XDG_DATA_HOME="$RUNNER_TEMP/data-$label"
  export P46_SOURCE="$GITHUB_SHA"
  if [[ $kind == baseline ]]; then export P46_SOURCE="$base"; fi
  mkdir -p "$RESULTS" "$XDG_DATA_HOME"
  echo "$P46_SOURCE" > "$RESULTS/revision.txt"
  run_at "$RUNNER_TEMP/$kind/argent21" --resolution 2400x1080 --video-driver "$API" --script "$PWD/argent21/tests/$fixture.gd" 2>&1 | tee "$RESULTS/runtime.log"
  if grep -E 'SCRIPT ERROR|SHADER ERROR|shader compilation failed|^ERROR:' "$RESULTS/runtime.log"; then exit 1; fi
  if [[ $fixture == p46_render ]]; then
    grep -E 'P46 CHECKS [0-9]+ FAILURES 0' "$RESULTS/runtime.log"
    test "$(find "$RESULTS" -name '*.png' | wc -l)" = 63
  else
    for item in ${ROUTES//,/ }; do grep -F "END $item COMPLETE restore True" "$RESULTS/runtime.log"; done
  fi
}
if [[ $CASE == visual* ]]; then
  export P46_MAP="${CASE#visual}"
  capture baseline baseline p46_render
  capture baseline repeat p46_render
  capture candidate candidate p46_render
else
  export ROUTES="$CASE"
  if [[ $CASE == diagnostic ]]; then
    export ROUTES=90,solo,rain,ultra,dusk120
    capture baseline baseline p46_route
    capture candidate candidate p46_route
  else
    for rep in 1 2 3; do
      order='baseline candidate'
      if [[ $rep == 2 ]]; then order='candidate baseline'; fi
      for kind in $order; do capture "$kind" "$kind-$rep" p46_route; done
    done
  fi
fi
