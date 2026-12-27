# CARZON • Phase 0 runbook

The owner's reference device is the **Infinix HOT 60 Pro**. This replaces the original Hot 6 assumption. The package is an offline technical test, not a racing prototype. No gameplay, accounts, audio or external assets. No store release or publication.

## Reproduce on Windows x64

1. Use the [official Godot Standard 3.6.3 release](https://github.com/godotengine/godot-builds/releases/tag/3.6.3-stable). Verify both archives with `Get-FileHash -Algorithm SHA512` against the release's SHA512-SUMS.txt before extracting anything. Preserve a clean portable folder outside Git. The editor must report `3.6.3.stable.official.a3378686f`.
2. Put the Standard Windows executable beside an empty `_sc_` marker. Install matching Standard templates under `editor_data/templates/3.6.3.stable/` (files directly under this directory). Use the Java 17 and Android SDK paths in this portable editor only. Set a dedicated debug keystore, alias and password outside the project in local Android export editor settings. Do not use a production key. No custom build, NDK compile, editor plugins or global PATH changes.
3. Use PowerShell 7 from the repository root. Provide local folder arguments if different from this workstation. The build script expects Java 17, Android SDK Platform 36 and Build-Tools 36.1.0. Godot may locate a different installed apksigner during export. Verification explicitly uses 36.1.0. Device discovery is disabled for this process. Use a new revision for each export.

```powershell
pwsh -NoProfile -File tools/build-probe.ps1 -Revision 02
```

The script tests the scene and statistics before exporting to `build/CARZON-P0-arm64-debug-02.apk`. It checks the signature and manifest and produces a SHA-256 sidecar. Use 03 or higher if 02 already exists. A rebuild with a different debug key or timestamp need not be byte-identical. Keep all generated output outside Git. The engine license and notices are under `probe/licenses/` and included in the package. See [Godot license](https://godotengine.org/license/) and [engine Android settings](https://github.com/godotengine/godot/blob/3.6.3-stable/platform/android/java/app/config.gradle).

## Manual device procedure

Use only the owner-approved device. Never collect IMEI, serial, account details, full logcat or OS screenshots. Check only model, Android API, compatible ABI, available memory class, screen resolution, GPU/API and free space. A wired USB connection affects power and temperature. Record that condition. No automatic grants, OS changes or uninstall.

- **A01.** Verify the APK digest and install the debug APK. Open CARZON Probe. Record first launch time and observe the landscape camera, hills, trees, sun and road markings. No missing geometry or permanent blank screen.
- **A02.** Tap JEDA, LANJUT and KAMERA. Confirm scene movement and view change. Test starting and cancelling UJI. Start a clean run on the standard view. Leave it in the foreground for five seconds of warmup plus 300 seconds. The result stays visible. The app saves only its own startup viewport and last complete aggregate result under app-private storage. For a new run, require fresh completion evidence. An old saved result is insufficient.
- **A03.** Before the clean run, background the app while measuring, then return. It should be paused with an invalidated run. Resume, confirm controls, close and relaunch. Do not interact during the timed run. A view change, focus loss, cancellation or manual pause interrupts the test. A new run resets the camera and samples.
- Record total process PSS separately from engine counters, battery temperature separately from chip temperature, installed footprint if obtainable, and thermal state when available. Log unavailable fields. Compare frame times to 33.33 ms (30 FPS) and 16.67 ms (60 FPS), without applying a 20 FPS fallback automatically.

## Measurement contract

The benchmark caps rendering at 60 FPS, with a fixed 864 × 486, 16:9 viewport. Letterboxing is intentional for the baseline. The camera follows the same 40-second path with a 100 ms motion-step limit. Frame measurements use uncapped elapsed monotonic wall time between successive GDScript process callbacks, not physics delta, GPU times or display presentation timestamps. The first post-warmup callback establishes the baseline. Stop on the first complete interval reaching 300 seconds. Retain at most 24,000 intervals, aborting on overflow or invalid timing.

Mean FPS = interval count / elapsed seconds. Median uses the two central samples for even counts. P95 uses nearest rank. Count intervals strictly greater than 50 ms. The median-equivalent FPS is 1000 / median milliseconds. It differs from mean throughput. Engine memory numbers from Windows are not Android PSS. No raw telemetry leaves the device over the network. App-only aggregate messages use the prefix CARZON_P0. Any USB readback requires explicit permission.

Desktop-only rerun with the same editor and a pre-existing build directory:

```powershell
& $editor --path probe --no-window --audio-driver Dummy --script res://tests/verify.gd
& $editor --path probe --no-window --audio-driver Dummy --script res://tests/desktop_soak.gd
```

The tests use synthetic intervals to verify calculations. Only real-time runs count as benchmarks. No desktop pass closes the phone gate.
