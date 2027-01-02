# CARZON 4.6 • Android rendering and frame pacing

Baseline v0.17.0-p45 at 7751e07732b5f0b5ea31d96d8d6a858457c32318. Isolate changes on phase-4.6-device-performance. Target fixed MAX 60, optionally 90 on suitable devices. No visual or simulation tradeoffs.

1. Recompute private P45 process intervals. Probe GPU workload with fixed scenes in isolation. Timing on Mesa cannot establish Android presentation or GPU time.
2. Remove redundant fragment work and overdraw without changing coverage, effect inputs or scale. Extend opt-in Lab timing. Revert any change outside ordinary baseline variation.
3. Compare fixed poses and moving sequences with baseline repeats on GLES2 and GLES3. Verify menus, camera and race transitions, Inspector, performance, device-independent regressions, assets and saves.
4. Validate four ARM64 exports from one revision. Require original signer, identical non-signature payloads and original 35 JPEGs per signed package before prerelease. Retain installed data and all old refs. If blocked, hold publication and archive private evidence. Never uninstall or force a downgrade. Physical acceptance stays with the owner.
