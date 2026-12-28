# Phase 3.0 • laporan regresi untuk review pemilik

**READY FOR OWNER VISUAL & DEVICE REVIEW** · 0.4.0-p30 (8) · ARM64 · 27 Desember 2026 UTC

[Branch phase-3.0-argent](https://github.com/datzoncuy/carzon/tree/phase-3.0-argent) berasal dari phase-2.2-lab di 5ba366911104407bf1a4607e83ed6e5b7eeaea73. [PR #1](https://github.com/datzoncuy/carzon/pull/1) tetap draft ke branch tersebut. Main di b36a949bde001f93024ddc4954eaf410e5b6f467, tanpa merge atau rilis. Repositori publik, runner Linux standar dan dependensi lokal, tanpa biaya tambahan atau ADB.

## Pasangan APK yang diperiksa

Build dari [dc6b56eb5f79c44973afa8767e892aec4bd69db1](https://github.com/datzoncuy/carzon/commit/dc6b56eb5f79c44973afa8767e892aec4bd69db1). [GitHub Actions 52128309703](https://github.com/datzoncuy/carzon/actions/runs/52128309703) berhasil. Dokumentasi sesudahnya tidak mengubah input APK. Gunakan berkas dari run ini. Run 52128027547 juga selesai tetapi mendahului koreksi label manual dan interval bersamaan.

| APK | ID | Byte | SHA-256 |
|---|---|---:|---|
| CARZON-P30-GLES3-arm64-qa.apk | org.carzon.argentqa3 | 29770968 | baf1b84410bb6a96e33776cb95dc4aecd200eef7d55ea7f64fd3155d4b357ff4 |
| CARZON-P30-GLES2-arm64-qa.apk | org.carzon.argentqa2 | 29770968 | 31e91e2ee14931193ce7001aaa7679997946e5236ca3033ae55c4e657445af9d |

Arsip Actions 17983568740, retensi satu hari. SHA-256 hasil unduhan cocok dengan digest GitHub, c6d806cf267cb548f0a4a9debb5d9f9edd005975e728f14921e64630f6c98c8a. Keduanya memakai sertifikat debug sementara dengan sidik jari SHA-256 8d75dfc9891aa33a1c6c8b0c8ccee2b56fe820a23fa9fc72b461aa2097193beb. Build ulang memakai kunci baru dan dapat menghasilkan hash berbeda. Jangan menimpa aplikasi lama. Lihat [panduan pemasangan](P30_OWNER.md).

## Bukti cloud

Godot 3.6.3.stable.official.a3378686f, Xvfb, llvmpipe LLVM 19.1.7 di Cloud dan LLVM 20.1.2 di runner Ubuntu 24.04. Pengukuran desktop memakai software rendering. Driver audio desktop Dummy.

| Lingkup | Hasil teramati |
|---|---|
| Integritas | PASS · python3 cloud/verify.py memeriksa rantai hash baseline, P22 dan P30, 68 entri ledger, 16 berkas Master Pack serta referensi sumber. |
| Game dan UI | PASS · tests/check.gd dan tests/p30.gd menghasilkan nol kegagalan di GLES2 dan GLES3. Lima profil, tiga pilihan garasi, AI, start, kontrol sintetis, reset, jeda, skor lama dan rekor mobil ketiga. Tampilan 1280×576 dan 1280×720. |
| Handling | PASS · tests/handling.gd, tiga mobil, masing-masing 160 kondisi benturan pembatas, putaran terbalik dan keluar lintasan ditolak, pemisahan kontak dua mobil dan reset CP3 berhasil. |
| Viewport | PASS · tests/viewport.gd memeriksa batas tombol dan tumpang tindih, pembesaran adaptif simulasi 0,70 ke 1,00 dan pembatalan saat fokus hilang. |
| Lab | PASS untuk cakupan tes · pemanasan, jawaban statistik yang diketahui, STOPPED, INTERRUPTED, riwayat parsial, pemulihan pengaturan, kontrol manual dan label pengemudi, kondisi sensor dan simpan bersamaan. Seluruh variasi Quick dibuka dan dihentikan. GLES2 melewati FXAA sesuai desain. |
| Mode dan ekspor | PASS untuk cakupan tes · Visual Inspection 15 detik menghasilkan PNG, TXT, JSON dan CSV. python3 cloud/check_report.py memeriksa hubungan durasi, interval, FPS dan persentil serta kecocokan format. tests/lab_paths.gd pada GLES2 1024×768 memakai waktu dipercepat untuk urutan lima profil, Stress, Endurance dan Physics. THERMAL STOP diuji dengan sensor tiruan. |
| Android | PASS untuk build dan inspeksi statis · kedua debug APK lolos apksigner v1/v2/v3, zipalign, pemeriksaan min SDK 21, target 36, hanya arm64-v8a dan tanpa uses-permission. Library ELF terkompresi memiliki segmen LOAD dengan alignment 0x4000. GL3 meminta --video-driver GLES3 dan GL2 memakai default mobile GLES2. |
| Muatan paket | PASS · tools/check_alpine.py 04 memeriksa ZIP, DEX bridge, skrip, tujuh lapisan/sumber suara, lisensi dan 15 tekstur tiap APK. Dua belas ETC dengan mipmap, tiga StreamTexture. Tidak ditemukan berkas kunci atau skrip tes. Pemeriksaan lokal mengulang checksum, sertifikat, manifest, konten dan membandingkan CSV tekstur dengan hasil CI. |
| Perangkat fisik dan persetujuan visual | **PENDING** · instalasi, driver, frame time, pemanasan, speaker, kontrol fisik, simpan/bagikan Android, pemulihan setelah aplikasi ditutup, Endurance riil dan keputusan pemilik. |

### Simulasi 60 Hz

| Mobil | Kecepatan setelah 2 detik | Langkah rem hingga ≤ 0,05 m/s | Finis setelah reset CP3 termasuk penalti 2 detik |
|---|---:|---:|---:|
| Vanta R | 13,586867 m/s | 61 | 37,083333 dtk |
| Elara GT | 17,049868 m/s | 90 | 36,083333 dtk |
| Nivra S | 12,397402 m/s | 53 | 37,600000 dtk |

Pada skenario setelah reset, ketiganya finis tanpa tambahan benturan atau kontak. Penanda P21 pada log lama adalah nama fixture sebelumnya dan dipertahankan untuk parser.

### Diagnosis Ultra di Cloud

Dua Quick Benchmark Nivra S, GLES3 Ultra 1600×900, batas 60, MSAA 2×, FXAA mati, masing-masing 5 detik pemanasan dan sekitar 20 detik efektif. STANDAR bertahan di 1600×900 dengan 65 interval dalam 20,056712 detik. ADAPTIF menghasilkan 86 interval dalam 20,207444 detik, menurun ke 1440×810, 1280×720 lalu 1120×630. Seluruh interval kedua sesi melebihi 50 ms pada llvmpipe. Jumlah gerbang terlewati berbeda, dua dan tiga. Hasil ini hanya memeriksa fungsi adaptasi dan ekspor. Tidak ada pengukuran GPU Android atau kesimpulan tentang penyebab stutter. [Analisis teknis](P30_DESIGN.md) memuat konfigurasi dan eksperimen HP.

### Bukti visual

Dalam arsip bukti, before memuat 16 PNG dari sumber game 5ba3669 dengan harness review yang sama. after memuat 19 PNG Phase 3.0. Posisi, orientasi dan FOV pada semua 16 pasangan identik menurut log kamera. Tampilan 1440×810 GLES3 High, internal 1360×765, adaptif mati. Sepuluh titik lintasan memakai Vanta R dengan langkah fisika sama. Animasi lingkungan berjalan menurut waktunya sendiri. Nivra S memiliki tiga tampilan tambahan. Folder gles2 berisi tujuh PNG Legacy 1280×720, internal 960×540. comparison.jpg menempatkan P22 di kiri dan P30 di kanan. Review.html berisi pratinjau JPEG interaktif offline. Logika navigasi, penggeser dan 35 gambar diperiksa secara programatis.

Video Nivra.mp4 memakai 834 frame hasil render Godot GLES3 High pada 960×540, 20 frame/detik, H.264 dan AAC sepanjang 41,70 detik. Tiga langkah fisika per frame, kontrol test_inputs, AI aktif, empat perpindahan kamera dan finis 33,60 detik tanpa reset. SFX orisinal disusun ulang offline dari RPM, gear, kecepatan, slip dan isyarat game. Video dan audionya bukan rekaman HP atau bukti FPS. Dekode penuh dan durasi dua stream diperiksa. Bukti visual serta sampel Visual Inspection dibuat sebelum koreksi pelabelan dan penghitung Lab yang tidak mengubah rendering. Pasangan Quick Ultra dan CI akhir menggunakan kode dengan koreksi tersebut.

## Reproduksi dan batasan

1. Gunakan checkout bersih, ikuti cloud/setup.sh dengan Godot yang dipatok. Jalankan python3 cloud/verify.py dan bash cloud/build.sh --test-only. Di runner Android, workflow menjalankan bash cloud/setup.sh --android lalu bash cloud/build.sh. Jangan memakai Godot 4.
2. Untuk perbandingan, buat build/p30/before dan build/p30/after. Di salinan basis 5ba3669 tambahkan hanya argent21/tests/review.gd dari P30 dan gunakan P30_BASE=1. Di salinan P30 biarkan variabel itu kosong. Jalankan Godot 3.6.3 dengan Xvfb dan opsi --no-window --audio-driver Dummy --path argent21 --resolution 1440x810 --video-driver GLES3 --script res://tests/review.gd. Bandingkan baris POSE menurut kunci. Gunakan direktori keluaran baru agar bukti lama tetap utuh.
3. Periksa keluaran di arsip bukti, termasuk proof/CI-52128309703.txt, verification.txt, CSV tekstur, trace video, laporan diagnostik dan skrip bantu. Untuk reproduksi, letakkan skrip bantu di .tools dalam salinan baru. film30.gd memerlukan --fixed-fps 20, direktori build/p30/demo/frames dan resolusi 960x540. motor30.py menghasilkan campuran WAV dari trace. diagnostics.gd memerlukan build/p30/diagnostics dan 1600x900. compat.gd memerlukan build/p30/gles2 dan 1280x720 GLES2.

**Masih terbuka.** Saat impor awal muncul pesan set_path untuk aerial_grass_rock-Diffuse.jpg yang juga tercatat pada P22. Tekstur lolos pemeriksaan muatan dan scene tetap bisa dirender. Kompilasi bridge mengeluarkan peringatan bootstrap class path untuk Java source 8. Keduanya belum dihilangkan. Pantulan masih berbasis panorama, kanopi menggunakan bidang bersilang, dan transisi LOD, pertemuan objek, tepi tipis dan aliasing perlu diperiksa sambil bergerak. Tidak ada klaim 30 atau 60 FPS stabil pada HP. Tunda lintasan kedua dan persetujuan produksi sampai hasil pemilik tersedia.
