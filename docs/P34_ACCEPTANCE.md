# Phase 3.4 — runtime release gate for Owner testing

Runtime commit: 0b6c5225bed1da02f748f9068f2c3bf417863952 (R4).
R4 regression CI 52242404877 and actual viewport CI 52242404900 both succeeded.
Baseline cloud evidence 52235893672. Original owner archive: 38 unique IDs, 29 Port/9 Lake, each PNG/JSON/TXT and manifest digest verified privately. Baseline and final actual runtime captures at 38 matched poses, each of GLES2 and GLES3, 2000×900; all visually reviewed, no blank screens. Final visual artifact ZIP SHA256 69aa17a5c836bffd48f06ffc0936b283247899997914acdb460af2fe1b135019, CRC 107 members (104 PNG, two logs and actual report ZIP verification JSON). No private Owner descriptions/screenshots committed publicly.

| Gate | Cloud evidence / status |
|---|---|
| G0 baseline | PASS — P33 integration checkpoint f0e2ff1, old source d61d25b; prior published signed four APK identities and public signing report checked. |
| G1 completeness | PASS — 38/38 IDs mapped and matched before/after in both renderers, duplicates retained, blank #13 is related terrain view. |
| G2 terrain | PASS for reported/sampled views — continuous quay profiles, retaining wall, connected moorings, bridge channel retained. Full map geometric collision not exhaustive. |
| G3 ships | PARTIAL aesthetic — shaped multi-ring hull, deck/rigging, cabin, sail, lighting and observed improvements. Stylized mobile models, not photorealistic. |
| G4 trees | PARTIAL aesthetic — observed new palm/umbrella/feather forms, connected trunks, Lake atlas foliage. |
| G5 urban/industrial | PARTIAL aesthetic — facade detail, bays, mixed parks/props appear in matched scenes. |
| G6 bridge | PASS sampled — girders, anchor/cables, illumination and route regression. |
| G7 parking | PASS runtime — bounded 0–3 per authored group, seeded variety, multiple occupied, lamp state equals occupancy; no change to AI lane. |
| G8 coverage | PASS sampled — actual night lights illuminate road, quay, warehouse, cranes, ship, bridge and tunnel. Analytic receiver field, not ray tracing. |
| G9 shadow/material | PARTIAL — bounded directional near shadow, existing textured materials/weather variation; no global physically correct shadow/occlusion. |
| G10 lighthouse | PASS — four actual successive sweep frames per renderer, first-pass leader accent, cooldown, continuous independent sweep, Studio. |
| G11 fog | PASS functional / PARTIAL aesthetic — clear vs fog paired captures on both maps and runtime transition; distant haze silhouette remains simplified. |
| G12 snow | PASS sampled / PARTIAL aesthetic — road irregular mask, varied ground/trees/rock/roofs/materials, both maps; physical accumulation approximated. |
| G13 life | PASS tested — retained animated crane and gondola, parking logic and route independent. |
| G14 Studio | PASS cloud — previous P321 and P33 Studio/ZIP tests, actual 38 distinct screenshot records Export All ZIP (116 entries, member SHA + CRC, originals preserved). Source commit injected at release export. Android physical share and touch pending. |
| G15 regression | PASS cloud — 0 failures P21, P30, P31, P32, P321 Store/runtime, P33 ZIP, P34 Runtime in GLES2/GLES3, handling, viewport, Lab Path and Lab. |
| G16 optimization | PARTIAL — geometry optimized after R3 measurement, see performance below. Actual reference-device FPS/thermal unavailable. |
| G17/G18 build and release | PENDING at this runtime gate; build, permanent signing, package/ABI/CRC/asset SHA and branch updates must be verified independently before pre-release. |
| G19 Owner device | OWNER_PENDING — HP update-in-place, save retention, actual OLED/display appearance, touch, Android sharing, frame pacing and aesthetics. |
| G20 native | PASS — direct native Dot, no Codex/subagent/external implementation, standard public GitHub CI only. Rp0 additional cost. Root model/effort not independently verifiable. |

## Matched static render load (not game FPS)
| Map / renderer | Draw calls median P33→R4 | Vertices median P33→R3→R4 | Worst vertices P33→R4 |
|---|---:|---:|---:|
| Lake GLES2 | 90→94 | 258468→266736→266736 | 322626→332280 |
| Lake GLES3 | 117→121 | 334362→344292→344292 | 440490→450672 |
| Port GLES2 | 49→47 | 238464→362814→327342 | 346278→578370 |
| Port GLES3 | 49→47 | 238464→472578→379572 | 346278→689160 |

Optimized single-face glazing retains the exact exterior pane and emissive window pattern; separate detailed balcony/trim geometry remains. Port day shadow casting bounded to 72 m nearby sectors. Port GLES3 median submitted vertices about 19.7% lower than R3, but still +59.2% vs baseline, and max about +99.0%. GLES2 median ~9.8% lower than R3, still +37.3% vs baseline. Shared texture monitor 28,778,488→33,497,080 bytes. These are static inspection pose workload counters in software rendering, not frame-rates, fixed route benchmark or phone performance. Recommend High before Ultra on reference Android. Retain Performance Lab and Owner review. No claim of 60FPS.
