# P33 technical acceptance, pre-build checkpoint

Runtime source tested: 92a83b659343ca5e20c7c9fcf804c6532e8da5ab. No runtime changes in the build preparation commit; only build validation/workflow, docs, ledger/hash updates.

## Evidence
- Original audit: 47 files, 24 PNG, 22 JSON, 1 TXT, 21 unique report IDs (20 issue records and one reference capture), five exact duplicates. All owner screenshots inspected; all metadata extracted. Private audit stays in owner's Drive.
- [Regression GLES2/GLES3](https://github.com/datzoncuy/carzon/actions/runs/52222009168) PASS (actual public CI) with shader error gate.
- [Visual evidence GLES2/GLES3](https://github.com/datzoncuy/carzon/actions/runs/52222009298) PASS (actual viewport); 58 PNG screenshot captures, 42 owner-camera matched views, 16 weather/asset views. Both runtimes print P33 EVIDENCE FAILURES 0; logs no SCRIPT ERROR/SHADER ERROR. Artifact ZIP verified SHA-256 97c0cfe67b1862e3886cee8e6efe8a9f3b721cace432568b15148f504f86cb31, CRC, no blank/black frames. All reviewed visually.
- Both renderers show remodeled and tapered hull and deck/superstructure, differing small boats, modular tower and warehouse profiles/windows, denser roadside urban lots, stacked container yards, braced cranes, and thicker tunnel shell. Floating unrelated Lake Argent props disappeared in corresponding Port view. Port foam circle from Lake shader removed. Road visible with correct markings. Snow irregular patches, environment/roofs/lighthouse/nearly horizontal structures/ship/containers visibly snowy; clear weather restored on both maps. Snow shader now compiles.
- ZIP actual: single command in runtime exported 12 unique actual screenshot reports, 38 ZIP entries incl. manifest and SUMMARY, CRC and individual SHA match, PNG/JSON/TXT originals preserved. Synthetic cases 0,1,12,17 passed. Device picker/share not tested on physical Android.
- Developer touch roles simultaneously, release, return to safe report location/FOV, and map isolation tested in CI. Camera-relative movement reused. Godot 3.6.3 pinned Linux software rendering, not phone FPS proof.

## Limits
A visual improvement is not a claim of photorealism or Owner approval. Stylized low-poly materials and some faceted cliff snow remain; open functional driving space retained; crane hoist visualization is lightweight, not full port physics. No broad new asset dependencies. Additional art polish and physical performance contingent on owner review. Night/fog reference captured, not a defect. Device test, save-data retention on Android update, picker, and performance remain pending. Build, permanent signature, release and branch gate are not yet tested at this checkpoint.
