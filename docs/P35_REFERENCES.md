# Art direction and rights • 3.5

The following photographs were studied as real-world reference on 28 December 2026. Each Commons link identifies the original file, photographer and its individual terms. No reference pixels, geometry, logos or photo derivatives are redistributed. The models, shaders and atlas are original CARZON work.

| Reference | Shape or material cue | Implementation in argent21 |
|---|---|---|
| [Stone pine](https://commons.wikimedia.org/wiki/File:Pinus_pinea_in_dunes_Do%C3%B1ana.jpg) | Forked taper, uneven umbrella crown and visible gaps | coastal_tree, spray |
| [Canary palm](https://commons.wikimedia.org/wiki/File:Phoenix_canariensis_%28Puntallana%29_01.jpg) | Curved hanging fronds from a single crown, multiple leaflet lengths | coastal_tree, palm |
| [Street furniture](https://commons.wikimedia.org/wiki/File:Street_furniture%2C_Warminster_-_geograph.org.uk_-_1282544.jpg) | Rail posts, walking clearance, dark painted structural frames | yard_fence, street_lot |
| [Garden bench](https://commons.wikimedia.org/wiki/File:Garden_bench_001.jpg) | Seat slats supported by cross frames, separate back and feet | street_lot |
| [Glazed buildings](https://commons.wikimedia.org/wiki/File:Partially_completed_buildings_in_Wuhan.jpg) | Facade rhythm, recessed entry, variable reflected sky, vertical breaks | tower, port.shader |
| [Loading dock](https://commons.wikimedia.org/wiki/File:Modern_loading_dock.jpg) | Recessed bays, steel shutter ribs, canopies and essential access gaps | warehouse, yard_fence |
| [Boardwalk](https://commons.wikimedia.org/wiki/File:Atlantic_City_Boardwalk_view_north_from_Caesars_Atlantic_City_by_Silveira_Neto_June_24_2012.jpg) | Clusters of shade, seating and planting set back from movement lanes | street_lot, urban_lot |
| [Cable-stayed bridge](https://commons.wikimedia.org/wiki/File:Changtai_Yangtze_River_Bridge1.JPG) | Highlight vertical portal faces and top beam against a dark background | build, port.shader |
| [Street lamp](https://commons.wikimedia.org/wiki/File:Lamp_in_Paris.jpg) | Tapered shaft aligned with the pool under the bracket | fixture, cone.shader |
| [Lighthouse](https://commons.wikimedia.org/wiki/File:Aerial_photograph_60D_2012_05_13_8760_DxO_retusche.jpg) | Lantern as optical origin, gentle sweep with controlled rotation | lighthouse.gd, beacon.shader |

## Reproducible sources

- The editable district batches live in `harbor.gd`. They reuse `coach.gd` sections and existing audited surface inputs. The first mesh is named Architecture inside each DistrictNN. Street is the near group. Pools use the existing world-space light texture. Tree and pavement detailing uses UV ranges and procedural variation.
- `tools/coast_atlas.py` builds the original alpha atlas using Python and Pillow. The Godot import uses mipmaps and alpha-border repair. No downloaded models, new external textures, fonts, audio or connected services were added. All earlier credits and Godot and Barlow notices remain.
- `ASSETS_P35.csv` is the file-level origin and checksum register. Run `python3 cloud/verify.py` against the tagged source. Review changes before updating any hash. `cloud/phase35.sha256` pins the branch-specific sources. The P34 manifest is retained for historical recovery.
- Desktop captures use the game renderer. The private review HTML contains smaller JPEG previews. Its source PNGs are in the matched archives. Photos and mockups are excluded from the rendering evidence.
