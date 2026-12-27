# Phase 3.1 • laporan validasi

**READY FOR OWNER VISUAL & DEVICE REVIEW** · 0.4.1-p31 (9) · 27 Desember 2026 UTC

Codex (GPT-6), Codex Cloud dan GitHub Actions standar pada repositori publik, tambahan Rp0. Lingkup hanya Lake Argent, tiga mobil yang ada, pencahayaan dan stabilitas. [Branch](https://github.com/datzoncuy/carzon/tree/phase-3.1-lighting-performance) dari b2317cba44e93a7db1cc15a3d48e7d8dfbdb7dbe, input game basis identik dengan dc6b56e. [PR #2](https://github.com/datzoncuy/carzon/pull/2) draft ke phase-3.0-argent. Main tetap b36a949. Tidak ada merge atau rilis.

## APK dan pemeriksaan independen

[Run 52183552323](https://github.com/datzoncuy/carzon/actions/runs/52183552323) PASS pada [c9818788fbb8cefbe1893e557b9c2f6fd21b3eb2](https://github.com/datzoncuy/carzon/commit/c9818788fbb8cefbe1893e557b9c2f6fd21b3eb2). Perubahan sesudahnya hanya dokumentasi dan checkpoint. Arsip Actions 18006255677, retensi 1 hari, 59.578.176 byte. SHA-256 sesuai GitHub, df957663dc91c6c09ab7a5a71ad0cb73afcde50deba9444caa16d0784b96f54d.

| Berkas | Package | SHA-256 |
|---|---|---|
| CARZON-P31-GLES3-arm64-qa.apk | org.carzon.beamqa3 | 50306d9606f264652e4f28b10a77328f76f482fe25b074a62e54f90fb8169aef |
| CARZON-P31-GLES2-arm64-qa.apk | org.carzon.beamqa2 | 17bf0c4085cafc93573b7483d51c05304e0c5df664a468d21c96f33834f7005e |

Kedua APK masing-masing 29.787.698 byte. Sidik jari SHA-256 sertifikat debug sementara 84f62b3c9db2cae569d8fd0a10f74445cfcf6a2268f48c43ee80052f4413ad7f. Rebuild dengan kunci berbeda dapat mengubah sidik jari dan hash. Jangan memasang di atas aplikasi lama. APK tidak disimpan di riwayat Git.

## Matriks penerimaan

Godot 3.6.3.stable.official.a3378686f, Xvfb dan llvmpipe LLVM 19.1.7 lokal, LLVM 20.1.2 pada runner Ubuntu 24.04. Audio desktop Dummy. Tidak ada akses ADB.

| Pemeriksaan | Hasil dan batas cakupan |
|---|---|
| Integritas | PASS. python3 cloud/verify.py memeriksa 16 berkas Master Pack, referensi dan hash sumber berlapis hingga P31. Sebanyak 76 entri [ledger](ASSETS_P31.csv) cocok. |
| Tiga mobil, input, garasi, lima profil, reset, pause, AI dan finis | PASS pada GLES2 dan GLES3. tests/check.gd, p30.gd, p31.gd masing-masing nol kegagalan. Input sintetis. |
| Collision dan progres | PASS. tests/handling.gd memeriksa 160 skenario guardrail per mobil, kontak dua mobil, arah terbalik, keluar jalur, reset CP3 dan penalti. Waktu simulasi finis setelah reset 37,083333 / 36,083333 / 37,600000 detik, cocok dengan P30 untuk Vanta R, Elara GT, Nivra S. |
| Kamera dan interpolasi | PASS. Titik tengah tanpa menggeser simulasi, wrap sudut roda dan yaw, benturan, teleportasi, reset, kamera, resume dan restart. Quick Ultra adaptif 20 detik mengamati 370 dari 388 pembaruan termasuk pemanasan dengan fraksi antara 0 dan 1. Pengurangan getaran yang dirasakan masih PENDING. |
| Adaptif | PASS. Satu stall terisolasi tidak memicu perubahan pada fixture. Cooldown, pemulihan faktor 0,7 ke 1, ukuran dan fokus diperiksa. Pada Quick 1440×810 aktual turun ke 1360×765 pada 2,14 detik dan 1120×630 pada 6,19 detik. Semua 329 interval efektif di atas 50 ms pada llvmpipe. Data utuh ada di quick.json. |
| Worker dan keamanan termal | PASS untuk JVM dan fixture. WorkerTest Java menguji single flight, pembacaan saat lambat, thread berbeda serta melewati PSS saat panas. Snapshot lama ditolak, timeout dan stop termal/baterai diuji. Worker Android pada HP dan suhu nyata PENDING. |
| Empat waktu dan penyimpanan | PASS. Write/read empat indeks di berkas uji terpisah. Aktivasi lampu sore dan malam serta kondisi mati pagi dan siang diperiksa. Garasi, jalan, air, kaca, lampu depan dan mercusuar ditinjau dari render Cloud. |
| CP 02 | PASS dalam model dan pemeriksaan visual. Posisi awal tangga (−29,025433, 0,71, −119,890602), akhir (−29,025433, 6,038807, −104,635994), beda tinggi per langkah 0,166525 m. Uji memeriksa teras, tepi, jarak lateral, tinggi di atas air dan pendekatan lereng. Bukan bukti bebas clipping untuk semua sudut. |
| CP 06–07 | PASS. Dua renderer, tiga mobil, pengujian salip sore/malam serta lampu mati pagi. Pembanding langkah fisika dengan input yang sama mengonfirmasi posisi dan gerbang. Pergantian arah halus, ujung beam, penghentian tracking dan detail dekat/jauh diuji. |
| Sesi Lab | PASS untuk cakupan yang dijalankan. Lighthouse MALAM Nivra S High 45 detik COMPLETE, 1 putaran, 1 alih, 1 keluar zona, 0 salah target. Visual Inspection MALAM 15 detik COMPLETE dengan PNG CP 06. Quick ADAPTIF 20 detik COMPLETE. Jalur Comparison, Stress, Endurance, Physics dipercepat untuk pengujian keadaan, tanpa klaim performa jangka panjang. |
| Ekspor dan riwayat | PASS. Pencocokan TXT, JSON, CSV, ambang dan interval, screenshot PNG, status parsial, STOPPED, INTERRUPTED, THERMAL STOP, pemulihan dan pengembalian konfigurasi. UI 1280×576, 1280×720, 1024×768 dan 960×540 pada cakupan tes berbeda. |
| APK ARM64 | PASS build dan pemeriksaan file. Min API 21, target 36, hanya arm64-v8a, apksigner v1/v2/v3, zipalign, segmen ELF LOAD alignment 0x4000 dan tanpa uses-permission. GL3 memakai override renderer dan GL2 default mobile. |
| Isi paket | PASS. Verifikasi lokal kedua APK dari arsip CI mencocokkan checksum, sertifikat, package, DEX bridge dan SensorWorker tanpa WorkerTest, skrip, lisensi dan tujuh berkas audio. CSV dari CI dan lokal identik, 12 tekstur ETC bermipmap dan 3 StreamTexture per APK. Tidak ditemukan berkas kunci dalam paket. |
| HP dan keputusan pemilik | **PENDING**. Instalasi, Android lifecycle, sensor sebenarnya, share/save file, input fisik, efek pada frame pacing, keterbacaan, suhu, daya, Endurance utuh dan kelayakan untuk produksi. |

## Bukti visual

Arsip bukti memuat folder before pada 3.0, pagi, siang, sore, malam dan gl2. Enam pose GLES3 High per waktu pada keluaran 1440×810, adaptif mati, internal 1360×765. Transformasi kamera dan FOV setiap pose cocok dengan log acuan 3.0. Gambar gl2 adalah pemeriksaan Legacy malam 1280×720, internal 960×540. Gerak lingkungan dan arah sweep dapat berubah menurut jam simulasi. Empat-Waktu.jpg berurutan pagi dan siang di atas, sore dan malam di bawah. Sebelum-Sesudah.jpg memakai 3.0 di kiri dan 3.1 siang di kanan. Review.html berisi 30 pratinjau JPEG offline. Logika penggeser, navigasi dan pergantian waktu diuji secara programatis.

Mercusuar.mp4 adalah rekaman tanpa suara dari game Godot GLES3 High, 224 frame, 20 fps, 11,2 detik, 1280×720 ditambah dua bidang teks di luar viewport. Tiga tick per frame dengan interpolasi dimatikan hanya untuk ekspor offline pada tick utuh. Ini cuplikan skenario Lighthouse dengan kamera udara. CSV leader.csv merekam setiap tick yang digambar. Label mengikuti frame 0 sapuan, 43 Nivra S, 107 Elara GT dan 191 kembali menyapu. Kesalahan titik akhir transformasi beam di bawah 0,001 m untuk seluruh rekaman. Sudut kamera dan label video tidak menunjukkan performa atau HUD Android. Lihat track.png untuk tampilan aplikasi.

## Reproduksi dan sisa risiko

Gunakan checkout bersih dengan dependensi yang dipatok di cloud/setup.sh dan Godot 3.6.3. Jalankan python3 cloud/verify.py dan bash cloud/build.sh --test-only. Percobaan lokal awal berhenti karena marker P30 di runner salah disebut P31. Marker diperbaiki dan suite P31 ditambahkan terpisah. Run final Actions menjalankan bash cloud/setup.sh --android dan bash cloud/build.sh sampai selesai, termasuk semua suite dan dua ekspor APK. Hasil selektif ada di proof/CI-52183552323.txt, verification.txt, elf.txt dan apk-textures.csv. Pemeriksaan tambahan memakai java ApkSignerTool verify, aapt dump badging, aapt dump permissions, readelf -lW, python3 tools/check_alpine.py 04 dan sha256sum.

Untuk render di salinan bersih buat direktori keluaran build/p31 seperti dalam arsip. Gunakan Xvfb, Godot 3.6.3 dan argumen --no-window --audio-driver Dummy --path argent21 --resolution 1440x810 --video-driver GLES3 --script res://tests/scenery.gd. Untuk acuan, tambahkan hanya harness tersebut ke salinan b2317cb dan gunakan REF31=1. Untuk demo, gunakan --fixed-fps 20 --resolution 1280x720 --video-driver GLES3 --script res://tests/beacon_demo.gd dan folder frames kosong, lalu jalankan bash proof/encode.sh dari build/p31. Skrip tambahan quick31.gd dan runtimes31.gd dalam proof dipakai pada desktop untuk sesi nyata, masing-masing 1440×810 dan 960×540.

Impor awal mengeluarkan pesan set_path lama untuk aerial_grass_rock-Diffuse.jpg seperti P30. Tekstur tetap terverifikasi di kedua paket. Kompilasi Java memunculkan peringatan bootstrap class path untuk source 8. Tidak ada klaim kedua pesan tersebut sudah hilang. Periksa aliasing kabel, batas berkas cahaya, kamera udara di dekat pohon, potensi clipping, keterbacaan rambu malam dan peralihan LOD pada HP. Lihat [analisis stutter dan teknik pencahayaan](P31_INVESTIGATION.md) dan [panduan pemilik](P31_OWNER.md).
