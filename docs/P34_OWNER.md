# CARZON 0.6.0-p34 — Owner testing
Install the correct signed edition as an UPDATE, without uninstalling old Player or Developer. Existing Player org.carzon.game (GLES3) / org.carzon.compat (GLES2) and Developer org.carzon.dev / org.carzon.dev.compat (code 13). Keep Player and Developer installed side by side. Separate Android package IDs retain separate private app storage. Export any old reports before updating; preserve your original files.

1. Verify previous player saves and vehicle modifications after update; run Race and Free Drive, AI, all cameras and transmission modes.
2. On Developer, choose Lake Argent or Port Velora, Ultra for visual comparison. Use left flight joystick, swipe empty viewport to look, up/down buttons. Test collision and returning to a saved report position.
3. Inspect original 38 issue locations (archive has exact poses). Check both ports and lake: new ships, bridge pier links, building/yard details, tree form variation and placement, randomized parked cars (map session seed), snow on surfaces and road patch variation.
4. Night: look for actual light pools on road, pavement, docks, building entries, bridge, tunnel and gondola, not just glowing fixtures. Test rotating lighthouse beam from several angles and lead-race accent. Compare clear and fog at same position; evaluate driveable near visibility. Test transitions and both maps in snow.
5. Inspect with screenshot and category/description, gallery, Return to location, Export All Reports (.ZIP). Verify 38 PNG/JSON/TXT reports, manifest and checksum, share via Android file picker/Share.
6. Performance Lab: High and Ultra on both maps, Standard vs Adaptive where useful. Save both raw JSONs and note FPS, stutter and temperature; report issues with actual camera/screenshot. Cloud software renderer lacks reference Mali-G57 GPU and cannot certify physical performance.
7. If GLES3 has device-specific trouble, compatibility GLES2 is a different package; do not uninstall a working edition or clear your save.

Phase 3.4 is for Owner review. No Phase 3.5 without a new directive.
