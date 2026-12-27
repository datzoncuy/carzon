# Asset, license and budget policy — PUBLIC repository, Rp0

## Default source order
1. Original authored geometry, materials, textures, environment, UI and sounds.
2. Free assets with express permission for use and **raw/source redistribution** in public Git repository (prefer CC0 or other compatible permissive license), after verifying source and each asset license. Always retain required attribution/notice.
3. An external lawful dependency/download step if asset permits that workflow but not redistribution, only with explicit owner review. Do not add files whose raw source cannot be redistributed.
4. Never purchase without authorization; reject assets with unclear license, noncommercial restrictions if distribution/commercial use intended, stolen/ripped files, watermark removal, or recognizable copied protected game material.

## Sources to investigate, not blanket permissions
- Poly Haven license/source: https://polyhaven.com/license (CC0 assets; resize and optimize before importing).
- Godot/Blender official resources and their own licenses; check each plugin/add-on and asset.
- CC0/permissive asset catalogs and original synthesized/recorded SFX: verify each individual listing, validity of license and redistribution terms.
Do not assume "free download", "editor store free", "royalty-free", a GitHub repo being public, or marketplace purchase automatically grants source redistribution.

## Ledger (mandatory)
Use templates/ASSET_LEDGER.csv. For every sourced asset, include unique ID, exact title, author, exact source URL/version or hash, license identifier and text/URL, whether raw public redistribution allowed, attribution requirement, file path, modifications, date, reviewer. Store required license text and credits in a dedicated licenses/ directory with the actual game. Generated/custom assets: log who/tool created it and actual rights/terms, and any external inputs. No fake provenance or external attribution.
If content isn't cleared, leave it out of public source and release, replace with an original asset, or ask owner before an alternative. Do not assume other game assets available by extraction or download.

## Storage, confidentiality and releases
Version source that is actually needed to reproduce the project and has redistribution rights. Exclude generated import/cache files and temporary build output based on chosen engine docs. Assess owner GitHub quota before LFS (large binaries may have quota/cost). Store approved APK release assets in Releases; no huge binaries in normal Git history. Keep private keys, keystores, credentials, exact device identifiers and personal data outside repo. Audit before every commit and publish.
