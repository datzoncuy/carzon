# CARZON Phase 3.2.1 — QA and release gate

**Status: PARTIAL: core implementation and unsigned CI builds completed; signing, remaining acceptance checks and phone review pending.** Native Dot execution, no Codex session, external development delegation or paid service used. Baseline `89317d0ec029af45aea72c8413892098fdbc40b3`; APK source `c47455b638eaa294f6b826001944883d923ef704`. Evidence-only commit `f6e5f4cd9e682e4fb463071fa105f47e4596a480` changes tests, workflow and integrity metadata only; no APK runtime code changes. Main and Phase 3.2 branch retained. Version 0.4.3-p321 (11).

## Executed evidence

- Native editor and headless Godot 3.6.3 Stable a3378686f, SHA checked against pinned dependency manifest and official release asset digest, respectively. Native `p321_store` 0 assertions failed; `p321` 0 assertions failed (no actual headless viewport capture). Native X virtual display init failed; actual renderer tests ran on authorized repository CI, not a separate AI.
- [Android ARM64 CI](https://github.com/datzoncuy/carzon/actions/runs/52207732991) completed success. GLES2 and GLES3 each passed P21, P30, P31, P32, P321 Store and P321 runtime with 0 failures, plus handling, viewport, Lab Paths, Lab and report exports. Both unsigned APKs validated by aapt2, zipalign, and archive checks; ARM64, min SDK 21, target 36, package/name/version retained; no INTERNET or dangerous storage permissions. 102 ledger entries, 16 Master Pack files.
- [Targeted GLES3 evidence CI](https://github.com/datzoncuy/carzon/actions/runs/52208884540) completed success: `P321 EVIDENCE FAILURES 0`. Both maps: actual renderer camera HUD/clean viewport PNG (1280×640), actual road mesh pick (lake-batch-004 / port-sector-00/3), actual swept sphere collision with road, three simultaneous simulated touch roles and touch release, linked PNG/JSON/TXT. Four actual PNGs visually inspected: upright, readable controls, no vehicles/race HUD; clean PNGs contain no controls. Port nighttime remains dark and existing boxy geometry remains unchanged; Phase 3.3 not in scope. Both jobs show one editor resource asset loading diagnostic concerning unchanged for aerial_grass_rock-Diffuse.jpg; runtime/regression checks emitted no SCRIPT ERROR or shader compilation failure. No physical-device FPS claims.
- [Unsigned CI artifact archived in Drive](https://drive.google.com/file/d/1wtnHhrvkWNjUOvzPmRDm_cFzpNOY85st/view) 59,265,695 bytes, SHA-256 `1586e97a861644e388138e7f1f9f061a26254a6a95892ef0aaa5a50737cb6e33`; local ZIP CRC, member hashes, ARM64 and new compiled scripts inspected, Drive metadata matched exact SHA/size.
- [Actual inspector evidence archive](https://drive.google.com/file/d/1MAtJjYkfYwQqFASQOgHh5Xmpil9JQun8/view) 3,680,116 bytes, SHA-256 `fd38b3f466842090a227cb715d135f7946ee6e4129e2697668e4e4ef741a392e`; exact Drive readback. Reports intentionally use area (selected object null) after reset; pick events independently verified in runtime log. PNG and metadata preserved.

## Acceptance matrix

PASS = asserted runtime or directly inspected evidence; PARTIAL = implementation exists, only part of scope actually tested; OWNER VALIDATION REQUIRED = physical Android input/installation needed.

| ID | Status | Check |
|---|---|---|
| DS-01 | PASS | Menu action opens Studio; HUD entry linked. |
| DS-02 / DS-03 | PASS | Both map selections resolved on enter. |
| DS-04 / DS-05 | PASS | Actual Valley/Port generator active, all cars and markers hidden; no race physics. |
| DS-06 | PASS | Exit returns garage and restores options. |
| CAM-01 / CAM-02 | PARTIAL | Forward movement executed; strafe/back mapping implemented, not individually measured in CI. |
| CAM-03 | PARTIAL | Ascend executes; descent mapping and independent downward collision verified; physical controls pending. |
| CAM-04 / CAM-05 | PASS | Yaw/pitch and no-gravity camera lifecycle tested. |
| CAM-06 | OWNER VALIDATION REQUIRED | Three simulated touch indices and release verified; Android physical multitouch, interruption and keyboard still pending. |
| CAM-07 | PARTIAL | Speed presets wired; all speeds not individually benchmarked. |
| CAM-08 / CAM-09 | PASS | FOV change and reset tested. |
| CAM-10 | PARTIAL | Actual solid road sweep both maps passed; whole-map terrain/building/ship geometry not exhaustively tested. |
| CAM-11 | PARTIAL | Inspector does not apply analytical race envelope; actual flight past race-only limits and boundaries must be verified on phone. |
| ENV-01 / ENV-02 / ENV-03 | PASS | Existing time, weather and graphics setters used/tested. |
| ENV-04 | PASS | Actual day/high and night/high labels inspected in HUD + JSON. |
| INS-01 / INS-02 | PASS | Actual batch ray hit, stable traversal locator and hit point verified both maps. |
| INS-03 / INS-04 | PASS | Actual camera coordinates/orientation HUD/JSON. |
| INS-05 | PASS | Area report with null selection captured, retained and readable. |
| REP-01 / REP-02 | PASS | Actual landscape PNGs both maps, HUD absent, dimensions and orientation checked. |
| REP-03 / REP-04 | PARTIAL | Category/priority controls implemented; default values saved, all choices not individually exercised. |
| REP-05 | PARTIAL | Description stored in actual report; Android keyboard requires owner check. |
| REP-06 / REP-07 | PASS | JSON parsed and PNG filename linked, two actual captures read back. |
| REP-08 | PARTIAL | Independent store instance reload verified; actual app process restart on Android pending. |
| REP-09 | PARTIAL | Gallery and per-report preview implemented; actual report re-read valid; owner complete navigation pending. |
| REP-10 | OWNER VALIDATION REQUIRED | TXT/JSON/PNG persist; Android document picker and Sharesheet text not physically tested. |
| REG-01 / REG-02 | PASS | Both existing mode entry and Phase 3.2 regressions passed. |
| REG-03 / REG-04 / REG-05 | PASS | Existing seven cars/config persistence/AI P32 regression passed; installed-user save retention pending. |
| REG-06 / REG-07 / REG-08 | PASS | Existing camera, weather, Performance Lab regression passed. |
| REG-09 / REG-10 | PASS | Return to garage/settings verified; scoped diff, baseline/manifests preserved; no changes to gameplay/asset generators. |
| REL-01 / REL-02 | PASS | Both **unsigned** APKs build and structural verification passed; not installable as update. |
| REL-03 / REL-04 | PASS | org.carzon.game / org.carzon.compat, code 11, 0.4.3-p321. |
| REL-05 | BLOCKED | Existing permanent signer required; encrypted backup and separate offline access secret not available together in trusted native environment. No substitution. |
| REL-06 | PASS | Unsigned SHA-256 verified separately. |
| REL-07 | PARTIAL | Draft release notes and owner guide complete; signing gate not met. |
| REL-08 | BLOCKED | No published installable pre-release. Unsigned build archive durable on Drive. |
| REL-09 | PARTIAL | Package and version verified; certificate not applied, therefore not update-compatible yet. |
| REL-10 | OWNER VALIDATION REQUIRED | Physical phone installation, retained saves, performance, visual audit, sharing, haptics not inferred from CI. |

## Build outputs (unsigned, do not install)

| Driver | Bytes | SHA-256 |
|---|---:|---|
| GLES3 ARM64 | 29,631,140 | 997d21133ce0a3dd70f6a074c661252ebc01581720e16d6f6271a5d5cc396583 |
| GLES2 ARM64 | 29,631,705 | f3f3bf17a266ad224737875f3461044ed19b1adc0914976701c7bbf515de939b |

Prior permanent certificate SHA-256 `ab3e59dabff8ba3134adbf2c427290f2fb57c375b26647e97d6cb6e58df2d7a7`. Preserve exact existing signer; use trusted private signing procedure, never send secret to chat or CI, and verify signed bytes before pre-release. Version code already increased 10→11. Source unchanged by evidence-only tests. No release/tag/merge created. Do not uninstall previous app, use debug signature or start Phase 3.3. Optional return-to-location and ZIP multi-report export deferred. Existing visual feedback remains backlog.
