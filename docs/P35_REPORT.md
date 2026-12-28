# CARZON 3.5 • Living City, Racing Dynamics & Performance

Candidate **0.7.0-p35 (14)** for Android ARM64. Device acceptance is open. [Uji di HP](P35_OWNER.md) · [Art and rights](P35_REFERENCES.md) · [File ledger](ASSETS_P35.csv)

## Production history

Codex examined the 14 commits from the previous Codex checkpoint 89317d0 through 7e2d47f. Dot introduced Developer Studio, separate Player and Developer identities, inspection collision and reports, bulk ZIP export, map isolation, renderer fixes, weather, surface lighting and model and shadow refinements. The verified 3.4 head, both edition branches, source branch and tag agreed at 7e2d47f041b5352805b41dca0e53ec1fbee3dc2e. Development stayed on phase-3.5-racing-city-refinement. Codex used the session's GPT-6 runtime. No other model or reasoning setting was verified.

The private production pack contributed only ten active 3.4 reports. The 38 historical reports stayed excluded. Report IDs, descriptions, original screenshots, poses and annotated comparisons remain private. The separate driving and lighting requests below were tested outside those ten cases.

| Checkpoint | Scope |
|---|---|
| d133f1d | Scope, provenance and measurement plan |
| d2892bd | Hard and Expert planning, continuous fence geometry and inspector collision |
| 6ab4d24 | City, parking, leaves, shading and beacon |
| 9daa802 | Drift, assist, target and telemetry, both editions |
| 77654cd | Explicit atlas and shader export with complete payload checks |
| 56f8c0e54ddba4864a04934d754264e3ff2399c5 | Shipping source, low-grip control and regression |

## Race investigation

Every active rival enters Race.step at 60 Hz. Visibility changes affect model presentation. There is no player-gap or camera-dependent sleep branch in the control loop. The earlier controller used differences of headings sampled at constant polar angles. These angles cover different distances around the circuit. A fixed 17 m/s ceiling applied over the whole Port sector between 1.36 and 1.70 radians. This explains a measured loss of pace. No causal claim is made about every owner-observed slowdown.

Hard and Expert cache 1,024 arc lengths and curvatures per road and a speed envelope per chassis. Two reverse passes account for braking across the lap seam. Steering aims forward by distance with lateral slew limits. Traffic conflict checks still supersede the open-road speed request. Grip, braking, gear, contact and engine limits remain in the shared vehicle model. Free Drive, Easy and Normal keep their earlier pace controller. There is no boost keyed to the player's rank.

Matching dry races used six entries. Seed 32 starts Aurex on grid for three Hard laps. Seed 55 starts Vanta 0.39 radians ahead and seed 66 starts Ravex 0.39 behind for two laps. These offsets are initial fixtures only. Simulated player tempo is 1.025 on grid or ahead and 0.87 behind. Control pairs are two laps on each map at Easy, Normal and Expert. Each trial stops at player finish. Missing AI lap times at that point denote unfinished laps.

| Hard seed 32 | 3.4 | 3.5 |
|---|---:|---:|
| Port mean first lap of five AI, s | 114.91 | 90.61 |
| Lake mean first lap of five AI, s | 32.82 | 31.88 |
| Port AI finished three laps by player finish | 0/5 | 5/5 |
| Port maximum positive player lead over any active AI, rad | 1.354 | 0.061 |
| Port straights, median target / actual km/h | 129.1 / 121.1 | 147.6 / 130.0 |
| Port bends, median target / actual km/h | 83.3 / 83.9 | 124.6 / 122.1 |
| Lake straights, median target / actual km/h | 93.6 / 93.1 | 104.1 / 98.3 |
| Lake bends, median target / actual km/h | 77.2 / 77.0 | 78.6 / 79.5 |

For the table, sample every 30 ticks after tick 300. A heading difference over 0.22 radians of route under 0.08 rad is a straight sample and over 0.32 rad a bend sample. Gaps and finishes use the full run. Old targets are reconstructed from the old control formula at the sampled position. Current targets are the actual controller request before traffic intervention. The two sets of 12 races yielded 26 → 9 total car contacts and 4 → 0 AI rail hits at player finish. No sampled AI recovery resets in either set. Skill balance is open, especially the large Hard jump in Port.

Additional two-lap Port trials with a Kairo starting 0.42 rad ahead revealed six rail strikes by an AI Bravon on snow at seed 87 before the final adjustment. Aggressive throttle on the shoulder consumed lateral grip. Hard and Expert now coast when wide or recovering, leave more grip in reserve and scale lane slew with traction squared on slippery Port roads. All eight runs across heavy rain and snow at seeds 32, 55, 66 and 87 reached 28 gates for all six entries. Zero AI rail strikes in the half-second samples. Car-to-car touches remain possible. A dedicated regression checks all five AI after 2,700 ticks of the snow fixture. These samples do not establish safety for every seed.

## Driver, city and lighting

- Human steering, transmission and brake inputs feed the existing 60 Hz model. DRIFT above 5 m/s builds rear slip with steering, traction, mass and chassis balance. Countersteer decays it. Motion integrates along the slipped heading inside the swept containment checks. Skid marks share a 72-instance ring and dust reuses existing emitters. Legacy skips the skid draw. The seven controlled drift tests at 18 m/s reached 7.82° to 20.95° with zero rail hits and returned below 0.055 radians. The Kairo video peaked at 22.41°.
- Auto Gas defaults off. The other targets are 60%, 82% and 100%. Steering correction is limited to 18.5% and yields to steering input, drift and invalid guidance. The service road and junction bypass steering aid. Brake blocks gas. Forward input clears the reverse latch after returning to rest. A driver must brake, steer and avoid obstacles.
- The four fence reports share a generator defect. Straight warehouse runs now follow the angular parcel offset at −13.52 m with height samples and short joins. The reported clearance proxy measures the rail centre relative to the 8.5 m radial road boundary. The old reconstruction reached −3.217 m. For the new 489 spans, 10,269 samples gave a minimum of +5.009 m with zero forbidden-path violations. All 19 sampled Inspector rays hit. This is separate from the continuous vehicle boundary.
- Static parking takes 14 body stations per side from each of seven selectable Coach profiles and builds lower-detail batches with paint, glazing, wheels and lamps. No parked driver simulation. Seed 32 gave 75 parked vehicles with seven profiles, a minimum centre spacing of 2.75 m and no centre on a driveable path. P34 tests cover seeded occupancy and site lamps. This does not exhaustively prove every possible rotated bounding box.
- Port uses 32 districts, near Street groups with distance hysteresis, bounded shadow casters and distance-limited foliage and light shafts. The material pass adds stone and pavement breakup, varied pane reflection and warmth, atmospheric depth, surface light and weather. The coastal atlas uses cutout leaves with mipmaps. Near fixture shafts use translucent geometry. Bridge accents use shaded gradients. These are mobile approximations. Some repeated facade modules, foliage aliasing, light transitions and contact-shadow placement still merit close inspection.
- Lake Argent tracks only an eligible race leader in the interval 4.18–5.53 radians at dusk or night. Smoothing limits rotation, aims just above the surface with 58 ms motion prediction, uses a six-second cooldown and an 18-second timeout. Free Drive and inspection use the independent sweep. Reset, invalid route, reversal and exit release tracking. The previous test for an independent sweep during a pass was replaced with axis, sustained following and bounded handoff checks. Control and lit runs still compare checkpoint and finish timing.
- In the 270-frame silent replay, the first five seconds show Kairo with 82% assist, then Lake at night. Frames 115, 154 and 216 mark player lock, handoff to rival 1 and exit. All 101 active target IDs matched first place. Median distance of aim from the leader's centre was 1.14 m including acquisition and handoff. Rendered at 15 fps from four 60 Hz steps per frame, with explicit test inputs and camera. The fixed-rate replay cannot measure throughput.

## Performance evidence

Godot 3.6.3 stable a3378686f, X11, llvmpipe, dummy audio. Ten Ultra Port inspection poses at 2000 × 900 on each renderer include the two intentional duplicate pairs. Full-resolution matched originals, route views, two extra distances for eight distinct poses, and six weather presets per map are in the private folder. The near/far set uses GLES3. Art and camera code are identical between the recorded candidate and release source. Later changes affect packaging and wet Hard/Expert AI.

| Workload | 3.4 | 3.5 |
|---|---:|---:|
| Inspection GLES3 median / max vertices | 612,597 / 738,222 | 482,325 / 595,134 |
| Inspection GLES2 median / max vertices | 487,260 / 671,532 | 376,290 / 506,394 |
| Inspection GLES3 / GLES2 median draws | 88 / 78 | 92 / 82 |
| Inspection texture monitor, bytes | 33,497,080 | 34,895,180 |
| Scripted High GLES3 median vertices / draws | 534,906 / 51 | 428,592 / 55 |
| Scripted High GLES2 median vertices / draws | 264,000 / 36 | 205,740 / 40 |
| Scripted median elapsed ms GLES3 / GLES2 | 64.14 / 35.56 | 54.44 / 35.91 |
| Start call ms GLES3 / GLES2 | 1,709 / 1,554 | 1,727 / 1,654 |

The scripted sample uses 120 submissions after 14 warm-up frames, three fixed physics ticks each, without visual interpolation. Engine vertex counters reflect submitted work and passes. The elapsed time includes waiting and CPU work. It does not isolate GPU time. Texture memory grew by 1.33 MiB. Extra draws, cutout overdraw and shader cost matter despite a 21.3% reduction in median GLES3 inspection vertices. Hardware overdraw, GPU timings, process PSS and thermals remain unavailable here.

The independent real-time Quick Standard runs used Port Velora, Aurex X1, High 1120 × 560 fixed, FXAA, target 60, seed 32, Normal, six cars, Chase, clear day. First pair ran new then old, second pair old then new. Five-second warm-up followed by about 20 seconds. Intervals over 50 ms are retained.

| Version and window | Frames | FPS | P95 / P99 ms | 1% low | >50 ms |
|---|---:|---:|---:|---:|---:|
| 3.4 first | 322 | 16.06 | 75.95 / 89.68 | 10.86 | 307 |
| 3.5 first | 309 | 15.39 | 84.42 / 91.18 | 10.59 | 278 |
| 3.4 repeat | 305 | 15.23 | 87.64 / 107.40 | 8.56 | 304 |
| 3.5 repeat | 274 | 13.68 | 91.24 / 103.00 | 7.70 | 274 |

**PARTIAL.** Both real-time cloud comparisons had lower average FPS and worse P95. A shorter scripted segment improved on GLES3. Two windows on shared software rendering cannot assign cause or predict Mali performance. The informal 45+ Ultra observation has no matching device JSON. First obtain matched device data. If the regression persists, isolate the cost of glazing and coverage of the new foliage separately, then compare shadow and street visibility budgets without silently lowering resolution.

Target selection uses the existing profile cap by default or an explicit 30, 60, 90 or 120. API 23+ can request a compatible high-refresh mode at the same physical dimensions. Android can decline the window preference. Display readings are cached on the UI thread. The Medium Hard custom run exported cap 120, physics 60 Hz, display unavailable, measured 18.43 FPS on llvmpipe. At all four requested caps, a simulated eight-second schedule on each route ended at identical race progress with 480 steps per active AI. Hardware refresh, frame pacing, touch and sustained 60/90/120 remain **PENDING**.

## Regression and acceptance

| Gate | Status | Coverage or remaining evidence |
|---|---|---|
| History and asset integrity | PASS | Production work from the verified 3.4 head. 121 ledger entries and 16 Master Pack files verified. Original source edits and audited dependencies only. |
| Matched inspection | PASS for evidence | 10/10 on GLES3 and 10/10 fallback pairs. Two pairs share a pose but retain independent IDs. Unselected objects are attributed to the generator, never assigned fabricated object IDs. |
| Aesthetic approval | PENDING | Owner inspection of the ten cases, distant LOD, reflections, street density and shadow transitions on the phone. |
| Race, weather and free exploration | PASS for fixtures | Prior game, Lab, route, weather and save checks plus dry and reduced-grip grids. Car contacts remain a balancing consideration. |
| Beacon, drift, assistance | PASS for fixtures | Tests in p31.gd, p34_runtime.gd and p35.gd, sampled replay and separate internal HUD test. Reverse latch, brake priority, input override, low speed, reset, pause, junctions, old defaults and 60 Hz schedules. |
| UI and controls | PASS for simulated paths | Two renderers at 1200 × 540, three control settings, simultaneous steering and drift, gear change, four cameras, Inspector swipe and forward climb in camera space. Desktop tilt falls back to buttons. |
| Save and gallery | PASS for files | Prior profile schema with kit, plate, height, paint, records and best time retained through new settings save. Restored ten old poses. Original PNG/TXT/JSON hashes identical in the new bulk export. CRC and 30 manifest entries per ZIP verified on real desktop captures of each version as well. |
| Reporting | PASS for offline paths | TXT/CSV/JSON from five complete windows. Thermal readings, real refresh and PSS are unavailable on X11. The optional version-only gallery filter is deferred. Export All keeps the entire history. |
| Performance | PARTIAL | Fewer vertices but higher draw counts and worse real-time cloud P95. No assertion of improvement in mobile FPS. |
| Android acceptance | PENDING | In-place installation, retained real saves and old reports, capacitive multitouch, accelerometer, screen mode grants, native file sharing, audio, thermal protection under load and sustained Mali performance. |

## Build process

1. [First CI](https://github.com/datzoncuy/carzon/actions/runs/52276961169) stopped on missing atlas. A scene export and direct inspection of its Player archive confirmed omitted coast.png and port, port_leaf and cone shaders. The 16-texture gate was retained. Explicit inclusion and byte checks for every shader were added across the four presets.
2. [Packaging correction](https://github.com/datzoncuy/carzon/actions/runs/52278033697) passed. Artifacts stayed unsigned after the separate low-grip finding.
3. [Shipping CI](https://github.com/datzoncuy/carzon/actions/runs/52279092415) targets the updated controller and snow test. Only signed binaries from this revision qualify for publication. Use the exact source SHA for reproduction. The branch later receives documents and release metadata only.

The repository remains public. Permanent signing is isolated from GitHub runners. Do not transfer private owner signing material to a checkout, release, log, public folder or report. A release with the same package and signer and increasing version code is eligible for Android update. Other editions do not share a storage sandbox. No automatic data migration between package IDs is attempted.

## Published pre-release and recovery

[Shipping CI](https://github.com/datzoncuy/carzon/actions/runs/52279092415) and [isolated upload](https://github.com/datzoncuy/carzon/actions/runs/52288787666) **PASS**. [GitHub pre-release v0.7.0-p35](https://github.com/datzoncuy/carzon/releases/tag/v0.7.0-p35) points to 56f8c0e54ddba4864a04934d754264e3ff2399c5, also on player/stable, developer/inspection and release-source/v0.7.0-p35.

The CI editor import emitted a resource-path diagnostic for aerial_grass_rock-Diffuse.jpg. The required 1024 × 1024 ETC mip chain was present in each APK and the game rendered the terrain on both desktop renderers. No runtime script or shader errors occurred in the release suite. The editor diagnostic remains open for follow-up. Existing Vector2.clamped deprecation messages also remain.

The final build has two deflated ARM64 libraries per APK with Android native extraction enabled. ZIP alignment applies to uncompressed entries. All ELF load segment alignments were checked as 16 KiB. There were 233 unchanged payload entries per binary after signing. The only extra ZIP entries are the three standard signing files. The manifests specify API 21 minimum, API 36 target, zero requested permissions and no debuggable flag. Each edition has exactly one intended feature flag. Developer Studio is hidden in Player. Shared exported code includes the inspection scripts in both packages.

Signatures v1, v2 and v3 verified with one signer each. The certificate SHA-256 matches the independently checked 3.4 Player GLES3 package and the historical owner fingerprint.

`ab3e59dabff8ba3134adbf2c427290f2fb57c375b26647e97d6cb6e58df2d7a7`

| Package | Edition | SHA-256 of public APK |
|---|---|---|
| org.carzon.game | Player GLES3 | `555552ec82a23dc44479128773adfdd386ead0a04c10b1de49f14f03fa648797` |
| org.carzon.compat | Player GLES2 | `868845a965f01091790ccb9baf7d99707d2681b40ba5fcd606fd5eada665f7c1` |
| org.carzon.dev | Developer GLES3 | `87ab1ecccac31025ed531fcd915431699d67bc9efe5e6d81a8a78ac741d99895` |
| org.carzon.dev.compat | Developer GLES2 | `35f9b858a7ddeaacfda485ee4f8d386628a8a74f20563b9699f59417951abd41` |

Direct upload returned HTTP 401. The isolated standard Linux job at b00aef6 used a checksum-pinned public delta of the already signed packages. The job read immutable artifacts, rebuilt the exact signed bytes, verified SHA-256, certificate and zipalign, and uploaded only to the matching draft. It had no checkout and no private signing material. The notes were restored and the six public asset hashes checked before publication. All six direct downloads subsequently passed a full unauthenticated byte and SHA-256 check. The one-use job was retired into docs/stage-p35.yml.example.

**Ready for owner review.** Do not promote until physical testing and explicit acceptance. The previous release, source branches and main remain available. An Android downgrade may be blocked. Preserve installed data and use a forward fix with a higher version code if required.
