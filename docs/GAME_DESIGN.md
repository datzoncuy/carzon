# Game design — CARZON (proposal)

## Experience and art identity
Original open-road simcade racing, with satisfying handling and scenic driving rather than a replica of any existing game. Tone: vibrant daylight, cinematic golden light, legible roads, distinct vehicle looks, mountain-to-town views. Native landscape Android. Offline-first, no required signup, free to play in early build.

## Core loop
Menu -> garage/vehicle select -> choose race or free roam -> drive/finish -> results/rewards -> improve or unlock -> retry or choose next. Fast, reversible navigation. Player always understands current objective and action. Avoid mandatory loading/screens with meaningless text. 
- Free Roam: explore contained designed area, recover if off road.
- Time Trial: timer, valid checkpoints, best per route locally; clear retry.
- Sprint: start, ordered checkpoints, finish, placement/time; AI only after reliable baseline.
- Circuit, drift, drag and multiplayer are later optional gates, not MVP dependency.

## Driving
Treat controls as first-class: left/right buttons or steering area, throttle/brake/reverse, pause/reset; optional sensitivity, steering assists and gyro only if supported. Camera chase/look-ahead, optional hood/cockpit once tested. HUD: speed, gear, time/progress, position when relevant, mini-route only if readable and useful. Buttons separated from driving area; avoid tiny text. Pause from incoming call/app background and resume safely.

Vehicle behavior: original car archetypes, not manufacturer clones. Target garage roles (progressive):
1. Balanced starter coupe (predictable steering, forgiving grip).
2. Lightweight street car (agile, lower top speed).
3. Muscle-inspired original (torque, rear slip).
4. Grand touring original (stable high speed).
5. Purpose-built drift car (tunable slip, controllable countersteer).
6. Exotic performance original (high-speed stability; advanced unlock).
Distinct silhouettes, handling and sounds; paint color variations alone do not count as distinct vehicles. Use real-world physics-inspired parameters, not copied proprietary values. Vehicle data: mass, power/torque curve, ratios, steering response, grip, brake bias, suspension, aero drag, assist configuration. Safe default range envelopes (not hardcoded exact numbers) and tuning screen when tested.

## World and route
Start small: scenic ridge with uphill and downhill sections, forest, town-side landmark and one safe recovery point. Road generated/edited with clear centerline/spline; normalized elevation and banking; drivable width and sensible turns; collision meshes simplified independently. Use readable signage and fictional landmarks. Terrain is not flat, but slopes must be traversable. Separate decorative scenery from collision. 
MVP proposed routes: Ridge Loop and later Valley Sprint (names provisional). Expand connected free-roam area only after memory and loading prove viable. Add buildings, vegetation, barriers, surface changes with explicit performance budgets, not procedural clutter everywhere.

## AI and race correctness
Use route graph/waypoints plus look-ahead steering, throttle/brake based on curvature, simple avoidance and recovery; fixed-step simulation with explicit count limit per profile. Difficulty should adjust skill, not secretly teleport or change player physics. Racers complete ordered checkpoints; invalid shortcuts flagged; results computed consistently. No invisible road resets near competitors; visibly reset safely if stuck.

## Progression, customization and UI
Offline vehicle unlocks and cosmetic progression after core racing proven, save versioning and reset confirmation. No lootbox monetization or economy server for initial release. Cosmetics are original paint, wheels and trims. Performance upgrades optional and balanced; make their effect visible. Accessible high-contrast menu, responsive layouts, clear states; no forced onboarding tutorial on every launch. Prioritize one coherent experience before content inflation.
