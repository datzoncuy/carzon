# Phase 0 • Compatibility and toolchain probe

**Final technical gate: PASS on Infinix HOT 60 Pro, 2026-12-26.** The earlier USB block below was resolved. [Device report and actual benchmark](DEVICE_TEST.md) · [Engine recommendation](ENGINE_DECISION.md). Owner review pending. Phase 1 has not started.

## Authorized plan

Build a standalone offline Android diagnostic in `probe/` with Godot 3.6.3 Standard, GLES2 and the matching prebuilt template. Use the existing JDK 17 and Android SDK, with private debug signing outside the checkout. Budget Rp0. No driving mechanics or Phase 1 work.

- Verify the official downloads, isolated configuration and minimal project. Test statistics and scene behavior on desktop. Verify the resulting APK signature, ABIs, manifest, permissions and digest.
- Owner correction on 2026-12-26 supersedes all Hot 6 references in the archived pack. A01–A03 use the owner's **Infinix HOT 60 Pro**, with explicit USB test permission. Confirm non-identifying capabilities, launch, landscape, touch, suspend/resume and a five-minute uninterrupted pass. No desktop result certifies the phone.
- Risks include legacy GPU drivers, low memory, OS ABI and frame pacing. If blocked, retain evidence, stop the gate and propose a smaller probe or revised target.
- Rollback by closing the portable editor and returning to the original process environment. The editor, generated files and debug signing material are isolated. Only remove the diagnostic app or local files with owner approval.

## Change record • 2026-12-26

- The local working tree was empty. Extracted the authorized 17 entries directly to the root. All 16 hashes listed by the manifest match after extraction. This phase report is an addendum to the frozen PLANS and AI_DEVELOPMENT pack files. The device correction also applies to follow-up phases.
- The user authorized a Phase 0 diagnostic build and USB checks. GitHub confirmed public visibility and the original owner. Local branch main has no initial commit, no SHA, no tag and no publication. No commit/push permission. Cost Rp0. Private keys and local settings stay outside Git. The working files include the unmodified handoff package, ignore rules, probe source, tests, notices, build helper, ledger and phase documents.
- Development provenance: Codex, GPT-6 base per runtime instructions. No finer model revision verified. Owner provided the pack, corrected the model, connected the phone and authorized testing. Programmatic scene, UI and diagnostic harness created for this phase. No paid or externally sourced art, audio or vehicle models. See [ledger](ASSET_LEDGER.csv). Upstream license and copyright blobs verified before export.
- Windows x64 with 8 GiB installed RAM and RTX 2050 4 GiB. Storage at start about 86.8 GiB free on system volume. Godot portable editor + templates outside Git, OpenJDK 17.0.18, SDK Platform 36, signature check with Build-Tools 36.1.0, ADB 1.0.41 (37.0.0). The packaged CLI runs in a new PowerShell process. No system Java/PATH or phone settings changed by the agent.
- Reproduction and test protocol: [PROBE_RUNBOOK.md](PROBE_RUNBOOK.md). The Context7 connector could not authenticate. Checked the [release](https://godotengine.org/download/archive/3.6.3-stable/), [versioned export source](https://github.com/godotengine/godot/blob/3.6.3-stable/platform/android/export/export_plugin.cpp) and [Godot 3.6 documentation](https://docs.godotengine.org/en/3.6/tutorials/export/exporting_for_android.html) directly. Use the specific tag's API 36 settings in preference to the generic 3.6 page's API 34 example.

## Desktop evidence (does not certify Android)

18 checks passed, including closed rising/falling path, GLES2, screenshot creation, simulated tap handling, lifecycle interrupts, strict stutter threshold, median, nearest-rank p95, warmup exclusion and a synthetic 300-second sequence. No simulated samples enter either real benchmark.

Windows real-time soak with hidden window, dummy audio, GLES2, 1152 × 648 output, 864 × 486 internal resolution. The run preceded the Android-only capture and summary logging change. The scene and timing formula were unchanged and the 18 checks were repeated afterward.

| Elapsed | Intervals | Mean FPS | Min ms | Median ms | P95 ms | Max ms | >50 ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| 300.012132 s | 18001 | 60.001 | 0.296 | 16.694 | 17.554 | 55.989 | 2 |

Godot static allocation counter 19,993,541 to 20,519,965 bytes. Not process PSS. Local evidence in ignored build/desktop-soak.log and build/desktop-result.png. No desktop run can establish phone performance.

## Reference device

Owner-reported HOT 60 Pro. Targeted USB reads confirmed Infinix HOT 60 Pro, MT6789, Android 16 / API 36, only arm64-v8a in the advertised ABI list, ARM Mali-G57 MC2, OpenGL ES 3.2, physical 1080 × 2400 panel, 4 KiB memory page size. Kernel MemTotal 7,872,276 KiB (about 7.51 GiB usable, not a retail RAM claim). Available data storage at first probe 86,237,952 KiB. No personal identifiers requested. The app is built specifically for ARM64. Actual renderer selected in the application is distinct from the highest API advertised by the OS.

## Export and packaging evidence

The portable directory occupied 1,358.83 MiB including both archives at initial setup. The official release's SHA512-SUMS.txt matched both files. The local template directory contains 24 files, version 3.6.3.stable. No paid tools or SDK downloads.

| File | SHA-512 |
|---|---|
| Godot_v3.6.3-stable_win64.exe.zip | `7fb78669da1ed2e4b113c09463f83246e24997b8e1394f7ed56a218b85a7dd2ce248486b7b4a22cf32435864ca7f68566222dabfa60df054ef1a6e7efea63ce7` |
| Godot_v3.6.3-stable_export_templates.tpz | `a01cd60bfb31bdca55a6252fbf69df8baf1c20c57a85de0822fb101a63262ac0a7a83fee4ee85a45520453627519a9c62e9a49270fe8c4676ba6fe812cfc254f` |

The first export required ETC support for GLES2. Enabled project-local ETC import. The next attempt produced an APK with a missing icon warning and failed our checker because AAPT2 reports minSdkVersion instead of sdkVersion. Added an original icon, recognized both labels and required GLES2, landscape and alignment. Revision 01 is superseded and was never installed. Revision 02 passed the full build script.

- Command: `pwsh -NoProfile -File tools/build-probe.ps1 -Revision 02`. Use a new suffix for any subsequent build to preserve tested revision 02.
- Artifact: `build/CARZON-P0-arm64-debug-02.apk`, **14,335,484 bytes**. SHA-256 `5e05467305b89231db41c68f31e39f5dcbbf9fa2dfcdbb9d76135d70f3d83de1`. This is a local debug build only.
- AAPT2 reports package `org.carzon.probe` version 0.1.0-p0 (code 1), launch activity com.godot.game.GodotApp, min 21 / target 36, arm64-v8a only, GLES 2.0, landscape. No uses-permission declarations reported. No release signing, cloud backend, telemetry upload or remote debugger required.
- apksigner verify --verbose passed v1/v2/v3 with one local debug signer. zipalign -c -P 16 4 passed. License notices and scene present. Tests, keys and build caches are excluded from the packaged code. The ABI and SDK declarations alone do not prove compatibility with all Android versions.
- Initial installation attempt stopped before transfer because ADB reported no connected USB device. No blind reinstall or device reset.

## Engine decision criteria

The owner-approved engine for this probe is Godot 3.6.3 Standard / GLES2. It uses the existing Java and SDK components, has an MIT license and a compact portable setup, and supports an inexpensive fixed-resolution baseline. This workload has only one static mesh plus an overlay, no driving physics, no opponents and no dynamic lighting. It cannot predict frame times for a race or high graphics settings.

The HOT 60 Pro's Android 16 and advertised ES 3.2 also meet the basic Android/graphics requirements to investigate [Godot 4.8 Compatibility](https://docs.godotengine.org/en/4.8/about/system_requirements.html). The incorrectly assumed GLES2-only legacy floor is no longer a reason to prefer 3.x. Modern rendering and maintenance should be weighed against actual memory, startup, export reliability and frame pacing on the same device. No Godot 4, Vulkan, Unity, ARMv7 or second phone trial was authorized or executed. Do not assume a modern renderer is faster or equivalent. No change of engine or phase without owner review.

## Earlier USB interruption • resolved

Pre-install USB diagnostic reads succeeded. The USB device disconnected before installation. After a local ADB server restart, reconnection and USB authorization, the same approved HOT 60 Pro returned. Installation succeeded without rebuilding or changing phone settings. A generic intent did not resolve. Using the explicit activity succeeded. The first focus check also had to be corrected to query the full window service filtered exclusively for the probe before allowing test input.

## Final gate • PASS

| Check | Expected evidence | Outcome |
|---|---|---|
| P0-01 / P0-02 | Debug export, manifest, signature, ABI, 18 scene/statistics checks | PASS |
| A01 / P0-03 | USB installation on HOT 60 Pro | PASS — installed APK hash matches local APK |
| A01 / P0-04–05 | Cold launch, landscape, visible road and camera | PASS — 1066 ms initial, 712 ms second cold launch, Android viewport reviewed |
| A02 / P0-06–07 | Touch response and orientation on device | PASS — touch events, pause, camera, start/cancel, 2400 × 1080 landscape |
| A03 / P0-08 | Suspend, resume and relaunch | PASS — interrupted run invalidated, 136 ms hot return, fresh start |
| A02 / P0-09–10 | Sustained frame intervals, PSS, thermal behavior | PASS — 300.003 s, 60.00 FPS mean, 18.407 ms p95, no intervals >50 ms |

Godot 3.6.3 Standard / GLES2 is the recommended baseline for the next authorized prototype. The decision is limited to this phone and diagnostic workload. One five-minute run cannot establish race performance, full-resolution 60 FPS, long-term thermals or broad Android support. No owner approval for Phase 1, commit, push or release has been assumed.
