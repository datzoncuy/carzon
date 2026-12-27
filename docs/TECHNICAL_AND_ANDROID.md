# Technical design and Android compatibility

## Development baseline from owner audit
Windows x64, i5-13420H, RTX 2050 4 GB dedicated VRAM, RAM 8 GB. Reported 84 GiB free on C: and 35 GiB on D:. Git available. JDK 17/21/25 reported, active 21. Android SDK + ADB reported; ADB not on PATH; no known Blender/Unity/Godot installation. Recheck actual versions using local tools rather than hardcode paths. Reserve meaningful OS free space and engine caches. Choose one editor first; avoid unnecessary simultaneous IDEs and large packages. Do not include full hardware audit in public commits.

## Engine gate: no premature lock-in
- Candidate: Godot 3.6 GLES2. Its documentation distinguishes GLES2 on mobile from GLES3 and notes legacy driver issues. Verify current official distribution, exact version and Android template matching, SDK/JDK/API requirements. Use installed JDK 17 only if the chosen version requires it; avoid changing global Java config unnecessarily.
- If actual target device supports required newer API/ABI and tests pass, compare modern Godot compatibility/mobile options and Unity built-in/URP only where supported. Evaluate licensing/cost, Android export, memory, rendering capabilities, LOD, audio, asset import, testing and the workstation constraints. No feature promise beyond renderer/device evidence.
- If the selected route cannot support legacy GLES2 or the actual phone OS/ABI, do not paper over it: present alternate legacy renderer/engine, revised supported floor, or reduced probe scope. Owner decides.
- Document selected version, export template, toolchain versions and reproducible invocation after Phase 0. No engine forks unless clearly necessary.

## Device facts to verify with owner consent
Exact model, Android API/OS, RAM classification, supported CPU ABI(s), graphics capabilities/driver/GLES version, screen resolution, free storage, thermal/battery behavior during test. Use privacy-safe manual settings or minimal diagnostic APK. If using ADB, ask user to enable USB debugging and authorize the connection; use only required non-sensitive properties, do not collect serials, IMEI, advertising ID, account data/private files or full unredacted dumps. Do not enable debugging remotely or alter security settings. Use official platform tools and explicit consent to install test APK.

## Proposed source modules (engine-agnostic)
- App/bootstrap: state machine, scene transitions, error reporting, settings.
- Input: touch, optional gyro/keyboard for desktop test, deadzone/sensitivity; normalize actions.
- Vehicle: data/config, controller/physics, powertrain, steering/grip/suspension, visual/audio feedback separate from simulated state.
- Camera: chase follow, collision avoidance, smooth zoom/offset; no motion jitter.
- Race: checkpoints, progression, timer, ranking/result, reset/pause.
- AI: graph/following, difficulty, collision/recovery; capped count.
- World: route descriptors, chunk/scene management when needed, environment data, collision simplified.
- UI: menu/garage/race HUD/settings/tutorial, device orientation/scaling.
- Audio: mixer, randomized original SFX variants, runtime parameters with caps.
- Save: local versioned data, basic corruption recovery, atomic write if feasible, no secrets.
- Quality: renderer-specific capability checks and profiles, safe fallback, adjustable settings.
- Tests: deterministic pure-logic tests where possible; manual scenario matrix for physics/graphics/touch.

Avoid engine-specific scaffolding until selected. Keep asset sources, converted runtime assets, docs, tests and build output separate. Keep private/generated caches and APKs outside ordinary Git commit history. Use actual engine conventions/metadata, never ignore required source or scene metadata.

## Legacy profile design
Provisional floor = actual verified Infinix Hot 6 first, not arbitrary OS or every lower phone. Investigate GLES2 and 32-bit ARM compatibility as required; include valid ABI(s) after proof. Avoid Vulkan/GLES3-only shaders/effects, high dynamic lighting counts, expensive post-processing, excessive overdraw, large transparent foliage and unbounded AI. Use simple shaders, baked vertex/lightmap illumination, static sky/gradients or low-cost cubemaps; fallback to blob/contact shadows. Cap render scale, profile-specific texture dimensions and geometry detail. Dynamic resolution and frame caps if supported; never make HUD unreadable.
For capable devices increase shadow range, texture detail, particles, lighting and draw distances only within renderer/measured budget. Do not assume hardware ray tracing is available on Android just because laptop GPU has RTX branding.

## Early budgets (hypotheses, revise after Phase 0)
- Legacy target 30 FPS with optional 20 FPS fallback only approved after steady play test. Frame budget ~33.3 ms at 30 FPS, ~50 ms at 20 FPS; capture median + p95 and stutters; sustained performance more important than desktop peak.
- Test tiny route and 1 vehicle first, increase visible opponent count only after profiling.
- Favor 256/512px reusable maps on legacy, 1K/2K selectively on stronger profiles; compressed supported format with verified fallback. Avoid shipping 8K raw downloads.
- Keep initial APK project build/asset footprint small; establish measured compressed APK size and installed footprint after probe. Do not commit large raw binary assets without owner and storage/quota review.
- Measure memory/resident use at startup and race; if low-memory kill, trim textures, particles, scene residency, mesh buffers, audio and AI before adding content.
- Profile physics step and AI, draw calls, shader variants, overdraw, CPU/GPU timing where tool/device supports. Log only aggregate non-identifying metrics.

## Verification on Android
ABI and API support checked before install, launch, landscape/touch, race/reset, suspend/resume, offline, volume, settings/save, 10–20 minute soak once gameplay exists, repeated loads. Real device evidence and tool logs needed. APK tested on desktop/emulator is not a proof for the reference phone. Do not claim all entry-level compatibility until tested matrix exists.

## Reference documentation
- Godot 3.6 renderer guidance: https://docs.godotengine.org/en/3.6/tutorials/platform/mobile_rendering_limitations.html
- Godot 3.6 Android export: https://docs.godotengine.org/en/3.6/tutorials/export/exporting_for_android.html
- Android tools: https://developer.android.com/studio
- Confirm current exact requirements independently before tool installation/build.
