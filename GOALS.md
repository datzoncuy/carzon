# GOALS — What CARZON must become

## Product promise
A genuinely enjoyable, original 3D racing game installed as an Android application. Smooth, tactile steering; excellent readable visual presentation; varied topography and dynamic driving atmosphere; meaningful vehicle progression; no boring flat environment. Offline-first. Rp0. Public source repository.

## Priority order when trade-offs appear
1. Install and launch on validated minimum Android reference target.
2. Reliable handling, braking, camera, controls, races, HUD and recovery.
3. Stable frame pacing, crash-free operation, memory, thermal safeguards.
4. Cohesive art quality across device profiles; prioritize lighting composition, road readability and solid vehicle silhouettes.
5. Additional content, graphical effects, realism and advanced modes.

## Release tiers
- **Technical probe (not a game):** 3D test scene, touch, camera, debug device info, minimal APK. Legacy device acceptance evidence required.
- **Prototype:** one original car, small non-flat test road, movement, brake/reverse, steering, follow camera, touch HUD, reset. Android build works.
- **Vertical slice:** two original vehicle presets/meshes, one complete scenic loop with at least one hill/climb and descent, one race mode, AI opponent(s) or time trial if validated, bite-sized garage/menu, coherent lighting/material/SFX, checkpoints, finish/results and restart. Playable repeatedly.
- **Initial release target (subject to measured budget and approval):** 6 original distinct vehicle configurations and at least 2 coherent courses/areas; Free Roam, Sprint and Time Trial; progression and unlocks; customization; player settings; tutorials; polished visuals/highest safe quality. Grow beyond 6 after proof and owner review, not by reskin inflation.
- **Expansion:** more original cars (12+ aspirational), larger segmented world, drift/drag/circuit, weather, optional day/night and advanced detail, multiplayer only later if budget and infrastructure become acceptable.

## Explicit exclusions
- Website/PWA implementation, stolen assets, copied maps or proprietary UI.
- Mandatory online login or cloud backend for initial release.
- Guaranteed identical visual effects on all GPUs, automatic "Ultra" on legacy hardware, or support claims for every phone.
- Unnecessary payment, large AI-generated assets committed blindly, zero-evidence completion.

## User experience acceptance
- From cold launch to menu and driving without hidden setup; responsive landscape controls.
- Driving has predictable weight transfer, grip, drift/slip feedback, speed impact, camera smoothing and accessible reset.
- Race has clear goal, route/checkpoints, lap/time logic where relevant, finish and retry.
- Visually consistent materials, lighting, shadows or baked alternatives, geometry and detail; roads have believable elevation and roadside landmarks.
- Audio reacts to RPM/load/speed, gear shifts, tires, impacts and environment without clipping or disruptive repetition.
- Player can choose graphics and FPS cap. Device profiling and fallbacks prevent unusable defaults.
- Save progression/settings locally; settings survive app restart; graceful pause/resume.
- All third-party dependencies/assets cleared for public source redistribution. No credential leaks.

## Metrics are provisional, not guarantees
Legacy reference target: aim for 30 FPS in the small vertical slice; provisional 20 FPS minimum median is the fallback acceptance threshold only if owner explicitly accepts it, with no persistent freezing, OOM or thermal crashes. Target modern tiers 30–60 FPS with quality variation. Report min/median/p95 frame time, memory, cold start, build size, and sustained test outcomes. Set final numeric bounds after Phase 0 device measurements. A below-floor device is unverified until tested.
