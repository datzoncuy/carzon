# QA and release standard

## Test philosophy
Separate tested, untested, fail, and blocked. Test on real Android phone and supported renderer; desktop play helps iteration but cannot certify mobile. Record reproducible environment, version, build hash, repro steps, expected/actual, evidence and fix. Don't publish raw device IDs or logs with private data.

## Acceptance matrix
| ID | Scenario | Expected | Applies |
| --- | --- | --- | --- |
| A01 | Install APK on reference phone | Valid installation, launch, no crash, correct orientation | P0+ |
| A02 | Touch and frame profiling | Responsive input, data captured; no sustained runaway stutters | P0+ |
| A03 | Suspend/resume/relaunch | Stable scene/UI/audio, no input stuck | P0+ |
| A04 | Drive, brake, reverse, steer | Reliable continuous movement/control, no physics explosion | P1+ |
| A05 | Hills/road corner/collision/reset | Car negotiates designed grade; recover safely; no lost control | P1+ |
| A06 | Start/checkpoints/finish/retry | Race progresses and restarts accurately | P2+ |
| A07 | Race invalid route/shortcut | No invalid completion; reset logic consistently preserves progress | P2+ |
| A08 | Garage/settings/save/reload | Available cars, profiles and progression persist and restore | P2+ |
| A09 | Audio and visual profiles | No clipping, missing textures, failed shaders; render appropriately on tier | P2+ |
| A10 | 10–20 min sustained drive/repeated race | Stable memory/thermal behavior, no OOM/ANR/crash; metrics captured | P2+ |
| A11 | Offline/network absent | Initial intended offline features work without sign-in | P2+ |
| A12 | Multi-device test | Public claim matches actual tested hardware/OS/ABI; untested devices marked | P4 |
| A13 | Release packaging | Exact APK validated, version, SHA-256 and instructions; signing status clear | P4 |
| A14 | Public repo security and license audit | No secrets/keystores/private audit or unlicensed source | every publish |

Test pure functions such as speed/gear calculations, checkpoint state/ordering, race timers and save migration; add integration harnesses for scenario loops. Unit test passing is not proof of good handling, lighting or device performance.

## Performance report
Describe device class, Android version, GPU/API and ABI as verified, profile, scene, resolution/render scale, target FPS, measured median/p95 frame time and dropped/stutter events, cold start time, APK and installed size, memory observations, test duration, thermal/power notes where available. Use supported profiler/method; do not invent missing data. Provide developer laptop measurements separately from phone.
Provisional target: 30 FPS reference device on small slice, 20 FPS floor only explicit owner approval, modern device 30–60. Report actual figures and limitations; don't reduce quality silently or mislabel profile.

## Release
- Source clean checkout can reproduce build with documented tool versions, commands and expected path.
- Review git diff/status, public license ledger and notices, ensure no unnecessary generated/binary data or credentials. No release keys in Git.
- APK debug builds clearly named and not sold as release signed; real release signed using owner-controlled key, password never included in prompt/log. APK can be installed directly; optional AAB for store if separately approved and packaging requirements verified.
- GitHub Releases publish only after owner approval. Provide release notes, target device requirements verified, known issues, checksum .sha256, build version and commit SHA. No fabricated benchmarks or unsupported device compatibility.
- Keep source and exact artifacts traceable. No APK stored in ordinary Git history. Ensure actual release link/artifact is reachable after publishing.
