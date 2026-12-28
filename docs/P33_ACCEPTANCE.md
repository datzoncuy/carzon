# P33 technical acceptance — release candidate

Runtime source tested: 92a83b659343ca5e20c7c9fcf804c6532e8da5ab. No runtime changes in the build preparation commit; only build validation/workflow, docs, ledger/hash updates.

## Evidence
- Original audit: 47 files, 24 PNG, 22 JSON, 1 TXT, 21 unique report IDs (20 issue records and one reference capture), five exact duplicates. All owner screenshots inspected; all metadata extracted. Private audit stays in owner's Drive.
- [Regression GLES2/GLES3](https://github.com/datzoncuy/carzon/actions/runs/52222009168) PASS (actual public CI) with shader error gate.
- [Visual evidence GLES2/GLES3](https://github.com/datzoncuy/carzon/actions/runs/52222009298) PASS (actual viewport); 58 PNG screenshot captures, 42 owner-camera matched views, 16 weather/asset views. Both runtimes print P33 EVIDENCE FAILURES 0; logs no SCRIPT ERROR/SHADER ERROR. Artifact ZIP verified SHA-256 97c0cfe67b1862e3886cee8e6efe8a9f3b721cace432568b15148f504f86cb31, CRC, no blank/black frames. All reviewed visually.
- Both renderers show remodeled and tapered hull and deck/superstructure, differing small boats, modular tower and warehouse profiles/windows, denser roadside urban lots, stacked container yards, braced cranes, and thicker tunnel shell. Floating unrelated Lake Argent props disappeared in corresponding Port view. Port foam circle from Lake shader removed. Road visible with correct markings. Snow irregular patches, environment/roofs/lighthouse/nearly horizontal structures/ship/containers visibly snowy; clear weather restored on both maps. Snow shader now compiles.
- ZIP actual: single command in runtime exported 12 unique actual screenshot reports, 38 ZIP entries incl. manifest and SUMMARY, CRC and individual SHA match, PNG/JSON/TXT originals preserved. Synthetic cases 0,1,12,17 passed. Device picker/share not tested on physical Android.
- Developer touch roles simultaneously, release, return to safe report location/FOV, and map isolation tested in CI. Camera-relative movement reused. Godot 3.6.3 pinned Linux software rendering, not phone FPS proof.

## Limits
A visual improvement is not a claim of photorealism or Owner approval. Stylized low-poly materials and some faceted cliff snow remain; open functional driving space retained; crane hoist visualization is lightweight, not full port physics. No broad new asset dependencies. Additional art polish and physical performance contingent on owner review. Night/fog reference captured, not a defect. Device test, save-data retention on Android update, picker, and performance remain pending. Physical Owner review is still pending. See release verification below.


## Release artifact validation
APK source: d61d25b1f28e30d3558442c03a79a9d80fefde0f. [Android build run](https://github.com/datzoncuy/carzon/actions/runs/52223164742) produced four complete APKs, but failed at the final aggregate texture-count check because records contain edition-driver labels and the check compared only driver labels. Both artifact ZIPs were retrieved with exact CI digests, CRC verified, and the full checker rerun with a correct 15-texture count per edition/driver (12 ETC per APK); all four passed, along with 110 source ledger hashes, feature exclusivity, build metadata, scripts, audio and licenses. The checker is corrected in this documentation-only/tooling checkpoint; no change to exported runtime and no APK rebuild.

All four package IDs verified with aapt2: org.carzon.game, org.carzon.compat, org.carzon.dev, org.carzon.dev.compat. Version name 0.5.0-p33, code 12, min SDK 21, target 36, ARM64 only, no added permissions or debuggable flag. Existing permanent signing certificate matches Phase 3.2.1: ab3e59dabff8ba3134adbf2c427290f2fb57c375b26647e97d6cb6e58df2d7a7. V1/V2/V3, zipalign 16K, CRC and all 197 non-META-INF payload entries verified unchanged for each APK.

Player and Developer branches share the same source core, with mutually exclusive export feature tags and independent package IDs. Release tag targets exact APK-source SHA, not this subsequent documentation/checker checkpoint. No main merge. Phone testing, physical update and save retention, SAF/share, frame pacing and subjective visual acceptance remain OWNER VALIDATION REQUIRED.
