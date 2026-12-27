# PLANS — Staged production and hard gates

## Phase 0 — compatibility, toolchain and budget validation
Read the owner's reported baseline. Inspect existing repo/workspace, no private audit details committed. Ask user to connect phone only if they agree; obtain model/RAM/Android version/ABI/GLES capability without serial, tokens, location or other PII. If ADB unavailable, use user screenshots and manual installation; keep the direct test gate open until measured.

Candidate engine: Godot 3.6 GLES2 for older devices. Verify exact stable compatible version, export templates, SDK/JDK requirements and Android OS/ABI support in official documentation. Compare with a newer compatibility renderer or Unity only if real minimum hardware supports required graphics API and tools. Don't choose solely by editor visuals. Check disk and memory budgets; propose install plan and wait for explicit permission before downloads/installations. Do not install all engines. No purchases.

Minimal probe (only after owner approves tool setup): build a native APK with a small sloped 3D road, simple geometry, one light/baked visual, camera, touch input, FPS and basic capability display, no licensed assets. Verify generated APK ABI/min SDK, install, launch, orientation, input, pause/resume and 5–10 minute basic performance on the actual phone. Measure/review not solely on emulator. No secret APK signing data in Git.

Gate P0: Report device facts and unresolved fields, chosen engine/version/renderer and rationale, compiled/installed APK evidence, performance and memory observations, test coverage, storage plan, risks. If phone unavailable, report blocked/unverified; no permanent engine commitment as if proven. Owner approves engine and Phase 1.

## Phase 1 — foundation prototype
Create clean project with source layout, input service, physics simulation, vehicle controller and parameters, camera, test terrain with elevation/camber, pause/reset, simple touch UI, build script/presets and basic tests. No large world. 
Gate P1: APK builds; drive/brake/reverse/steering and reset work; no tunneling or input lock; normal pause/resume; 10-min device test; record FPS/frame times/memory. Basic placeholder clearly marked. Owner approves before content production.

## Phase 2 — polished vertical slice
Two meaningfully different vehicle setups, compact finished route, a complete race/time trial loop, simple AI if within budget, menu/garage, settings, SFX, coherent materials/lighting and progressive LOD. Focus on readability and fun. Author original meshes rather than recognizable imported game content. Build/measure tiers; fix graphical and gameplay regressions.
Gate P2: Evidence for playable start-to-finish/retry, settings and save, all assets licensed, several device runs incl. legacy profile, screenshots/video across tiers, performance budget, no release-blocking bugs. Owner signs vertical slice.

## Phase 3 — content expansion
From proven data-driven systems, add distinct original cars and courses/areas according to GOALS. Create progression, customization, more modes with tests. World-streaming only when profile proves need. Maintain performance while content grows.
Gate P3: All scoped content selectable/reachable, progression works offline, all tracks have valid checkpoints and recovery, repeat race tests, asset ledger complete, legacy budget remains met.

## Phase 4 — release readiness
Remove leftover placeholder/fake UI/fake metrics and debug-only menus. Final device matrix, profiling, soak tests, accessibility, settings persistence, upgrade/install and offline tests, licensing, source/reproducibility check. Review repository for credentials. Create release notes and hashes; build signed release APK only with owner-controlled key. If no release key, provide clearly labelled debug APK, do not mislabel it production signed. Optional AAB when applicable.
Gate P4: Owner approves exact tag/artifacts before publishing in GitHub Releases. No private signing key or passwords in repo. Release target remains public.

## Ongoing discipline
- Use implementation branches if feasible; first documentation commit can establish main after owner approval; never push changes on a mistaken remote.
- Every phase includes a report and acceptance evidence; keep changes traceable through Git commits.
- Pause for owner choice on actual device floor, engine, permission to install, scope/budget expansion, public release and signing.
- Never let the quest for "perfect" graphics stall an otherwise demonstrably good build; prioritize measurable fixes.
