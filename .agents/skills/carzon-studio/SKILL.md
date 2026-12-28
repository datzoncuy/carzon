---
name: carzon-studio
description: CARZON Production Skills v2.0 companion for Harbor Rivals, covering procedural art, gameplay, testing and delivery under Godot 3.6.3.
---
# CARZON Production Skills v2.0

Read the original carzon-production gate, current owner directive and latest CARZON_RECOVERY.md. Keep v1 in the signed-off pack unchanged. Check the remote tip before touching a working tree. Record milestones on the authorized branch. Never bring credentials into a checkout.

## Art to simulation
* Model in metres, +Y up, −Z forward. In coach.gd sample the arch and belt curves at both LODs. Inspect front, rear three-quarter and cockpit views before tuning roughness. Ensure glass never hides the road. Hide interior details with far LOD. Align rotors to ±1.34 m and check full steering lock with both suspension extremes. Keep cosmetics independent of vehicle collision dimensions. Round-trip every field and reset a single vehicle.
* Derive geometry, lane targets, minimap, progress and barriers from the same road coordinate. Integrate segment distances, inspect the wrap seam, test a missed gate, reverse and five laps. Walk every exit between race and free modes. Place props in sector batches outside the drivable envelope. Test tunnel entry, changing sun and wet road at identical poses.
* Prefer native SurfaceTool indexing with explicit normals and preserved UV splits. Test shader transfer with OUTPUT_IS_SRGB on both drivers. Inspect night highlights and dawn silhouettes before increasing shadow distance. Compare draw calls at a fixed pose and actual frame percentiles with matching seed, cap, weather and scale. Vary one parameter per run.
* Author SFX as original mono loop PCM with phase closure. Inspect waveform peaks and headroom, compare load, coast and shift, repeat inside a tunnel. Test silence on pause and speaker balance with five cars on the phone.
## Racing and release
* Separate skill from personality. Feed identical actuators at 60 Hz. Choose a lane at reaction cadence then re-evaluate front and rear clearance until clear. Force a closing gap, log cancel, delay, retry and completed pass, and compare with another seed. Never score a reset as a pass.
* Run cloud/verify.py and cloud/build.sh --test-only in the pinned editor. Capture real gameplay and interrupted reports. Use docs/P32_SIGNING.md for controlled signing and release. Test update in place with prior preferences and saved kit before declaring support. Keep artifacts and test intermediates outside Git.

## Reference audit
README review only, no imports or third-party scripts. Spectral GT RS demonstrates panel separation and cockpit hierarchy but uses +X. arjun988/blender-skills suggests geometry tiers, UV checks and camera comparison. pbzona/godot-skills targets 4, retain steering math only. Godot demo projects 3.x use the appropriate engine generation. TheDuckCow road generator godot3 still needs custom AI. meshoptimizer C++ introduces an extra toolchain here. Material Maker baking is optional for new texture work. No new external assets required. See docs/P32_PLAN.md.
