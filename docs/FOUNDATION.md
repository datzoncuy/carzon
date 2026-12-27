# CARZON P1 • Panduan source dan pengujian

Prototipe Lake Argent berdiri sendiri di `drive/`. Proyek `probe/` dan hasil P0 tetap terpisah. Jalankan melalui Godot Standard 3.6.3 stable official a3378686f menggunakan GDScript. Satu kupe, satu jalur tertutup, mode berkendara bebas dan pengujian terukur. Tidak ada balapan, progresi, AI lawan, garasi atau rilis produksi.

## Cara bermain

- Tahan GAS. Tahan panah sambil mengatur gas. REM / R memperlambat mobil. Setelah berhenti, terus tahan sekitar 0,38 detik untuk mundur. Gas menghentikan gerak mundur sebelum maju kembali.
- CAM mengganti kamera kejar, kamera tinggi, dan tampak depan tiga perempat. RESET mengembalikan mobil menghadap arah lintasan pada posisi sudut saat ini dan menghentikan laju.
- Tombol jeda membuka kualitas, resolusi adaptif, audio dan uji otomatis. Saat aplikasi kehilangan fokus semua sentuhan dilepas dan permainan dijeda. Pilihan tidak disimpan setelah aplikasi ditutup.
- Desktop memakai W/A/S/D atau panah, R reset, C kamera, Space/Esc jeda. B memulai uji dari awal, P menyimpan gambar viewport privat saat di luar pengukuran. Ketuk kontrol selama benchmark untuk membatalkannya.
- Panel bawah menampilkan gigi, kecepatan absolut km/jam dan indikator putaran mesin. Huruf R menandakan mundur. Tampilan ini masih sementara.

## Struktur source

| Berkas di drive | Tanggung jawab |
|---|---|
| main.tscn, main.gd | Merakit viewport 3D dan HUD terpisah, loop 60 Hz, lifecycle, tiga kamera, resolusi adaptif, pool efek dan pencatatan uji |
| road.gd | Radius, elevasi, kemiringan sisi, arah dan jarak lateral dari jalur tertutup parametrik |
| vehicle.gd | Model sepeda kinematik dengan gaya penggerak, hambatan, pengaruh lereng, batas belok, cengkeraman lateral, rem, empat pegas teredam dan sensor batas bodi |
| coupe.gd, paint.shader | Bodi kupe dari 78 irisan longitudinal per sisi, roda, velg, lampu, kisi, knalpot dan permukaan reflektif |
| batch.gd, valley.gd | Penggabungan mesh per material dan sektor, 320 segmen, relief tebing, pembatas, vegetasi dan detail dengan jarak tampil bertingkat |
| water.shader | Gelombang dan riak bergerak, pantulan panorama pendekatan, kilau serta aksen buih |
| dash.gd | Hitbox multi-touch, kualitas, speedometer, indikator uji, skala menurut rasio |
| sounds.gd | Empat lapis sampel mono sintetis. Pitch dan gain mengikuti RPM, gas, kecepatan, slip dan kontak. Berkas .raw memuat PCM WAV 16-bit dengan header 44 byte |
| metrics.gd | Interval monotonic callback, median, nearest-rank p95, nilai ekstrem dan jumlah >50 ms |
| tests/ | Pemeriksaan kendaraan, viewport dan render desktop. Tidak dikemas dalam APK |

Parameter utama ada di vehicle.gd (wheelbase 2,68 m, dt 1/60 s), road.gd (kontur dan arah), main.gd (target resolusi dan cap), valley.gd (jarak tampil) serta tools/forge.py (material). Suspensi menggerakkan pitch/roll dan ketinggian bodi dari empat sampel jalan. Ini pendekatan simcade. Tidak ada simulasi kontak ban penuh, rigid body bebas, lompatan, deformasi atau tabrakan dengan properti dekoratif. Empat sudut bumper dikoreksi ke dalam koridor radial jika menyentuh pagar. Gerak per langkah dibatasi laju maksimum. Uji benturan bukan bukti matematis untuk semua kondisi.

## Profil yang tersedia

| Profil | Tinggi internal maks. | Batas FPS | Detail tanah / pohon, meter | Refleksi cat |
|---|---:|---:|---:|---:|
| Legacy | 360 | 30 | 0 / 78 | 0,22 |
| Low | 450 | 30 | 38 / 110 | 0,41 |
| Medium | 576 | 60 | 62 / 150 | 0,66 |
| High | 720 | 60 | 86 / 205 | 0,84 |
| Ultra | 900 | 60 | 120 / 300 | 1,00 |

Lebar dihitung mengikuti rasio layar. Tinggi tidak melampaui panel. Resolusi adaptif menyesuaikan skala 70–100% setiap sekitar tiga detik, turun jika laju di bawah 77% cap dan naik bila melampaui 96%. Uji otomatis mengunci resolusi awal profil. HUD terpisah dari viewport 3D. Ultra meminta MSAA 2×, implementasi efektif tergantung backend. Jarak tampil mengatur visibilitas kelompok dan detail tambahan, bukan lima model bodi terpisah. Aset utama aspal, granit dan panorama memakai ETC dalam kedua APK. Pencahayaan vertex, panorama dengan bayangan relief dipanggang, bayangan kartu pohon dan bayangan kontak dipakai untuk mengurangi biaya. Pool berisi 18 bidang efek. Cahaya global dinamis, SSR, SSAO dan tracing tidak diklaim.

## Build dan reproduksi

Ikuti prasyarat editor portabel, JDK 17.0.18, SDK 36, Build-Tools 36.1.0, kunci debug privat dan template versi identik pada [runbook P0](PROBE_RUNBOOK.md). Jangan bagikan file kunci atau konfigurasi pribadi. Source dan aset turunan diperlukan. Pada checkout baru buka drive/project.godot dan tunggu impor selesai sebelum menjalankan tes. Gunakan PowerShell 7 di root.

```powershell
$editor = Join-Path $env:LOCALAPPDATA 'CARZON/phase0-3.6.3/Godot_v3.6.3-stable_win64.exe'
New-Item -ItemType Directory -Force build/p1 | Out-Null
& $editor --no-window --audio-driver Dummy --path drive --editor --quit
& $editor --no-window --audio-driver Dummy --path drive --video-driver GLES2 --script res://tests/check.gd
& $editor --no-window --audio-driver Dummy --path drive --video-driver GLES3 --script res://tests/check.gd
& $editor --no-window --audio-driver Dummy --path drive --resolution 960x540 --script res://tests/ratios.gd
pwsh -NoProfile -File tools/build-foundation.ps1 -Renderer GLES2 -Revision 02
pwsh -NoProfile -File tools/build-foundation.ps1 -Renderer GLES3 -Revision 02
```

Sufiks 01 merujuk APK teruji. Gunakan nomor baru untuk menghindari penimpaan. Preset Android menggunakan GLES2. Preset Compare meneruskan --video-driver GLES3 di paket terpisah agar scene dan impor aset tetap sama. Manifest keduanya mendeklarasikan GLES2 sebagai minimum. APK Compare hanya untuk pengujian terkontrol pada perangkat GLES3. Konfirmasi renderer aktual dari pesan READY sebelum membandingkan. Skrip memeriksa signature, ABI, min/target API, orientasi, alignment, sampel suara, lisensi dan isi ZIP. APK debug disimpan di build/, tidak dimasukkan ke Git.

## Verifikasi di HP

Gunakan HP milik pemilik dengan izin. Jangan memeriksa nomor seri, menyimpan dump utuh, memotret UI sistem, mengubah pengaturan keamanan atau menimpa paket lain. Sesudah memeriksa hash, pasang dengan adb -d install --no-streaming -t diikuti jalur APK, bila paket belum ada. Nama activity kedua aplikasi adalah com.godot.game.GodotApp. Gunakan nama paket sebagai pengganti PKG di perintah berikut.

```text
adb -d shell am start -W -n PKG/com.godot.game.GodotApp
adb -d shell "dumpsys window | grep mCurrentFocus | grep PKG/"
adb -d shell "dumpsys meminfo PKG | grep 'TOTAL PSS:'"
adb -d shell "dumpsys battery | grep 'temperature:'"
adb -d shell "dumpsys thermalservice | grep 'Thermal Status:'"
adb -d shell run-as PKG cat files/p1.json
```

Uji kontrol manual dan lifecycle terpisah. Mulai dari proses baru pada Medium. Setelah memastikan jendela aplikasi aktif, pilih UJI OTOMATIS atau kirim tombol B ke aplikasi. Kamera kejar, posisi, kecepatan dan profil diatur ulang. Pengendali otomatis memberi input fisika yang sama dengan sistem manual pada jalur berulang. Tidak ada teleportasi per frame. Tunggu pemanasan lima detik. Pesan MINUTE adalah 60 detik pertama sesudah pemanasan. Pesan DONE dan file hasil baru diperlukan untuk uji penuh 600 detik. Hentikan sesi jika aplikasi kehilangan fokus. Data PSS adalah sampel dan bukan puncak absolut. Pengukuran dilakukan melalui USB dan bukan uji konsumsi baterai.

## Aset dan video

tools/forge.py menghasilkan tekstur dan suara dari seed lokal, tanpa mengunduh sumber. Python 3.13 dan Pillow 13 dipakai untuk generasi. Tidak diperlukan untuk memainkan APK. Jalankan ulang hanya bila ingin memperbarui aset. Untuk video, buat build/p1/frames, jalankan Godot dengan --path drive --fixed-fps 30 --script res://tests/demo.gd dan gunakan tools/demo_audio.py dari root. Gabungkan 720 PNG dengan motor-demo.wav memakai FFmpeg 9, H.264/AAC, 30 fps. Video adalah render desktop terpisah dengan lintasan otomatis dan suara yang disinkronkan ulang dari telemetri. Video tidak mewakili performa HP atau rekaman speaker perangkat.
