# Phase 3.3 integration checkpoint (not release acceptance)
Baseline documentation 223bcd0; published APK source c47455b. Owner report inventory 47 files, 24 PNG, 22 JSON, 1 TXT, 21 unique IDs (20 issues and 1 capture). Five byte-identical duplicate pairs, retained. Private report content is archived separately from public repository. Camera replay fixtures contain fictional map coordinates only.

## Changes
- Port geometry: tapered cargo hull and varied craft, bridge, cargo and deck details, warehouse types, segmented tower facades and varied window state, container bay stacks and braced cranes with lightweight moving hoist. Volumetric tunnel roof and wall shell. Inspector base sectors remain visible to avoid orphaned distant objects. Road and race route unchanged.
- Shared winter: deterministic noise/wear road coverage, separate slope-aware static material, mountain and foliage accumulation, rounded falling flakes. No physics/grip changes.
- Developer: direct relative drag on viewport, left movement and independent ascent/descent, existing three-dimensional forward vector. Location restore checks shape overlap. ZIP32 streaming on worker thread with CRC32, per-file SHA256, manifest, summary; SAF save. Reports retained.
- Player presets preserve org.carzon.game and org.carzon.compat; Developer org.carzon.dev/compat. Player menu hides inspector through export feature tags. App data is private per application ID; legacy reports do not automatically migrate. Export from old Studio before Player update. No uninstall.
- Build metadata injected from exact checked-out SHA only during export. Default editor has null source commit.
- Native model/version selector not exposed in active session; no claim of Astra activation.
## Gates
Cloud tests pending. Local pinned Godot 3.6.3 headless P321 smoke succeeded with server-renderer image warnings; not actual renderer QA. ZIP fixtures 0,1,12,17 passed standard Python ZIP reader, CRC, counts, IDs, SHA and content; native Android picker not yet tested. Before/after screenshots pending CI; no APK yet. APK signing and player/developer branch advancement gated. No claims of physical-device benchmark.

## Remediation after first CI
Both runtime regression jobs and screenshot jobs succeeded, but inspection of actual results rejected the GLES2 Ultra black captures and the unresolved floating Lake-only detail in Port. Root cause: configure() re-enabled all extra Lake mesh nodes after select_map() hid them. Now visibility checks map before enabling those meshes; new evidence test asserts every Lake-local node remains hidden in Port. GLES2 MSAA disabled due black framebuffer; FXAA GLES3 unchanged. Larger deterministic snow patches, palm accumulation, denser setback plazas, forecastle, bridge windows and ship deck equipment; new 12 actual screenshot ZIP test and nonblack frame assertion. QA on new checkpoint pending.

## Second visual audit and corrective checkpoint
Second CI appeared successful, but downloaded logs exposed Godot SHADER ERROR (global varying p redefinition by helper parameter). Visual capture confirmed original floating lake props eliminated and GLES2 Ultra framebuffer nonblank; one-click actual ZIP 12 reports / 38 entries with CRC and per-file SHA validated independently. Road shader failed (invisible road surface), so release remained gated. Corrected helper names, skip snow noise for clear weather, fix Port water inherited Lake shoreline/lantern foam rings, enforce SHADER ERROR rejection in all CI and expand snow asset viewport captures. Still requires fresh evidence and build gate.
