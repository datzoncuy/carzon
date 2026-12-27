# Phase 1 • Lake Argent

**Gate teknis PASS · 26 Desember 2026.** HOT 60 Pro, 600,01 detik, 60,00 FPS rerata, p95 17,724 ms. Belum ada persetujuan kualitas visual final, Phase 2 atau publikasi.

Scope approved by the owner: one original driveable coupe, one closed mountain test road, physical handling, HUD, quality controls and a compact visual study. Phase 0 is a placeholder and must stay intact. No race, garage, economy, new engine install, commit, push or Phase 2 work.

Plan: create an isolated Godot 3.6.3 project, package and artifacts. Verify grade and road continuity, cornering, gas, brake, reverse, suspension, impact containment, reset, multi-touch, focus, quality and ratios. Compare fixed conditions on GLES2 and GLES3. Gate requires an actual Android drive of at least ten minutes with measured frame intervals and memory, plus successful interaction and lifecycle checks. Renderers from newer engines remain untested alternatives. Key risks: mobile frame cost, texture bandwidth, shader differences, vehicle contact and USB availability. Revert by exiting the test app and using the unchanged P0 package. No file deletion or phone configuration changes required.

## Prototipe Lake Argent • 26 Desember 2026

Pemilik mengoreksi target ke Infinix HOT 60 Pro dan menyetujui Phase 1. Catatan ini melengkapi PLANS.md, GOALS.md dan docs/AI_DEVELOPMENT.md tanpa mengubah checksum pack asli. Standar akhir yang dituju adalah balapan semi-realistis hingga realistis. Probe P0 dan aset P1 berstatus **placeholder teknis / studi visual**. Aset belum disetujui untuk produksi final.

Pengembangan lokal oleh Codex berbasis GPT-6 sesuai identitas runtime, dengan arahan pemilik dan uji HP fisik. Context7 tidak dapat diautentikasi. Verifikasi teknis memakai runtime Godot, dokumentasi resmi dan hasil uji. Repo datzoncuy/carzon tetap PUBLIC. Branch main belum memiliki commit. Tidak ada SHA, rilis, push, penagihan, instalasi engine tambahan, pengaturan OS yang diubah, atau pekerjaan Phase 2. Semua perubahan lokal belum di-stage.

### Hasil kerja dan bukti

- [Source dan runbook](FOUNDATION.md) serta [keputusan renderer](RENDERER_P1.md). Kode ada di drive/, terpisah dari probe/. Daftar aset orisinal, hash dan alat pembuatan di [ASSETS_P1.csv](ASSETS_P1.csv). Ledger P0 mencatat engine, SDK, JDK dan ADB yang dipakai kembali. Notifikasi lisensi Godot dan pihak ketiga dalam drive/licenses/ dan APK. Aset terbuat dari bentuk, seed noise, warna dan sintesis sendiri. Tidak menggunakan mesh merek, rekaman game atau musik pihak ketiga.
- Alat tools/forge.py, tools/build-foundation.ps1, tools/demo_audio.py. Tes drive/tests/check.gd, ratios.gd dan demo.gd. Aset terimpor dan cache editor tidak dibagikan. Build diuji sebelum skrip diberi perbaikan kecil untuk otomatis membuat subfolder build/p1 pada checkout baru. Penambahan skrip rasio dan video khusus desktop tidak mengubah runtime aplikasi. Tes di luar ekspor APK.
- Perbaikan selama iterasi mencakup tekstur berulang yang meregang, aliasing aspal, garis horizontal pada panorama, celah antara air dan horizon, siluet vegetasi, posisi kamera dan HUD yang semula menutup bumper. Saat impor perdana ada referensi main.gd yang belum dibuat dan pesan reimport aspal. Setelah source lengkap dan aset terimpor, kedua uji runtime dan ekspor berhasil. Sesi pembanding pertama diinterupsi input dan tidak digunakan.
- Artefak privat di build/p1/: review.html (perbandingan lokal), gl3.png (kontrol sentuh), g2-ref.png / g3-ref.png (viewport HP dari posisi awal), coupe-android.png, settings.png, serta CARZON-Lake-Argent.mp4. Video berisi 720 frame 1540 × 720, 30 fps, 24 detik, H.264/AAC, render desktop offline lewat tiga sudut kamera dengan audio simulasi ulang. Video diverifikasi dengan ffprobe dan dekode. Tidak dipakai sebagai bukti FPS. Berkas sementara render sekitar 875 MiB di luar Git, tidak dihapus. Hasil P0 termasuk checksum APK tetap utuh.

| APK debug 0.2.0-p1 (1), 19.269.207 byte masing-masing | SHA-256 lokal = terpasang |
|---|---|
| CARZON-P1-GLES2-arm64-debug-01.apk · org.carzon.foundation | `dd60b03beeb2c698360f87de27cc4430c8ac8823d097ab521871977f895b4280` |
| CARZON-P1-GLES3-arm64-debug-01.apk · org.carzon.foundation3 | `74e7ce4f70c1fd226efb46bd3670ace72db73f7e158e5cdb4fd0909f55b02029` |

Keduanya debug ARM64, min SDK 21, target SDK 36, orientasi landscape, verifikasi signature v1/v2/v3 dan zipalign lulus. Ukuran direktori kode sekitar 52.055 KiB tiap paket menurut du. HP HOT 60 Pro memakai Android 16, Mali-G57 MC2. Angka min SDK paket tidak menjamin game berjalan di semua versi Android. Tidak ada APK, kredensial, cache, rekaman pribadi atau log mentah yang ditambahkan ke Git.

### Matriks penerimaan

| Pemeriksaan | Bukti | Status |
|---|---|---|
| A01 • instalasi dan startup | Keduanya terpasang, tampilan 2400 × 1080. TotalTime aktivitas utama 948 ms pertama, 585 ms cold ulang. GLES3 1388 ms pertama, 737 ms cold pembanding. Durasi activity bukan siap berkendara. | PASS |
| A02 • HUD dan kontrol | Screenshot aplikasi dan input gas bersamaan dengan kemudi di HP. Respons sentuhan layar, bukan pengujian latensi ujung jari. | PASS |
| A03 • jeda dan interupsi | Home → SUSPEND → RESUME, kembali HOT 125 ms, tombol lanjut dan relaunch. Input dibersihkan saat kehilangan fokus. | PASS |
| A04 • akselerasi, kemudi, rem dan mundur | ADB injeksi sentuh pada jendela game saja. Kecepatan positif melampaui 35 km/jam, kemudi kanan mencapai -1, rem ke 0 lalu -26,6 km/jam. | PASS |
| A05 • lereng, pagar dan reset | Dua kontak pada tes kendali, lalu reset ke jalur, tiga kamera. Pada desktop 80 benturan dengan kecepatan awal 43 m/s per renderer, offset pusat maksimum 4,187 m. Rute otomatis 70 s sekitar 1.463 m tanpa kontak. | PASS untuk koridor uji |
| Rasio dan kualitas | Desktop 960 × 540, 900 × 675, 1280 × 576, 1100 × 600. Semua hitbox di dalam viewport, tidak tumpang tindih dengan dial, gas dan pelepasan bekerja. Lima profil lulus pemeriksaan skala. Pada HP, tombol Ultra mengubah target menjadi 2000 × 900, tanpa uji durasi Ultra. | PASS fungsional |

Dua renderer masing-masing lulus 17 pemeriksaan desktop utama. Bukti fisik berasal dari paket debug di satu HP. Jalur uji otomatis menggunakan kendali gas, rem dan kemudi pada model yang sama. Pengujian manual dilakukan terpisah dan tidak dihitung dalam sesi 10 menit.

### Kesenjangan visual dan batas bukti

- Perubahan dari P0 meliputi kontur jalan, tebing 3D, salju dengan transisi berbasis elevasi dan kemiringan pada panorama, lapisan awan, pantulan air animasi, material aspal, marka, rel, vegetasi, bayangan murah, dan kupe berefleksi. Perbandingan P0/P1 membandingkan tahap pekerjaan, bukan gambar pada kamera identik. Perbandingan P1 antar-renderer memakai posisi awal yang sama.
- Pegunungan jauh masih panorama silindris, bukan medan 3D penuh. Ada batas air-horizon yang masih tampak. Awan dan atmosfer dipanggang. Pohon adalah kartu tekstur bersilang. Semak, bebatuan dan transisi permukaan masih kasar. Efek air berupa riak, pantulan pendekatan dan aksen buih. Tidak ada percikan dari roda karena lintasan kering tertutup pagar.
- Model kendaraan masih tampak bersudut. Jok dan interior sederhana, kaca belum transparan, lampu belum berkas fisik, bayangan kontak belum AO penuh. Kamera orbit depan untuk inspeksi dan belum memiliki occlusion solver umum. Debu/selip adalah sprite sementara, bukan simulasi asap lengkap.
- Audio sintetis bereaksi terhadap kondisi kendaraan. Berkas suara dan pemicunya sudah diperiksa, tetapi kualitas subjektif speaker HP belum dinyatakan lulus. Belum ada bank audio final. Tidak diuji pada HP entry-level lain, ARMv7, Vulkan, Godot 4, kondisi baterai lepas USB atau setelah pemanasan lama dengan beban balapan. Tidak ada klaim performa aset produksi.

### Uji ketahanan di HOT 60 Pro • PASS

Satu sesi lengkap GLES2 Medium pada 1280 × 576, HUD 2400 × 1080, audio aktif, batas 60 FPS, kabel USB, tanpa sentuhan selama sesi. Profil standar dimuat ulang saat mulai. Durasi dihitung setelah pemanasan 5 detik. Waktu frame memakai selisih monotonik antarpanggilan _process. Ini bukan durasi GPU atau presentasi fisik panel.

| Metrik | Hasil |
|---|---:|
| Durasi | 600,009739 s |
| Jumlah interval | 36.002 |
| FPS rerata (N / waktu) | 60,002359 |
| Minimum / median | 3,641 / 16,659 ms |
| P95 / maksimum | 17,724 / 35,671 ms |
| Interval >50 ms | 0 |
| Jarak / laju puncak | 12.856,07 m / 86,46 km/jam |
| Elevasi min–maks | 5,02–20,57 m |
| Kontak pagar pada sesi otomatis | 0 |

Angka yang sedikit melebihi 60 dibulatkan menjadi 60,00. P95 di atas 16,67 ms berarti tidak semua frame memenuhi anggaran 60 FPS. Ada interval lebih dari 33,33 ms meski tidak ada yang melewati 50 ms. Tidak terlihat freeze berkepanjangan, ANR, crash, OOM atau kehilangan input. Catatan DONE sama dengan JSON yang dibaca kembali dari paket. Pengujian otomatis mengukur pengendali uji dengan simulasi kendaraan nyata, bukan penilaian subjektif handling manual.

| Detik dari pemicu | Jam lokal | PSS MiB | Baterai °C | Status termal |
|---:|---|---:|---:|---:|
| 0 | 08:06:17 | 318.53 | 32.2 | 0 |
| 10 | 08:06:28 | 319.72 | 32.2 | 0 |
| 68 | 08:07:26 | 310.66 | 31.7 | 0 |
| 125 | 08:08:23 | 304.04 | 31.4 | 0 |
| 185 | 08:09:23 | 302.81 | 30.7 | 0 |
| 245 | 08:10:23 | 301.98 | 30.4 | 0 |
| 305 | 08:11:23 | 301.34 | 30.1 | 0 |
| 365 | 08:12:23 | 310.05 | 29.4 | 0 |
| 425 | 08:13:23 | 302.73 | 29.4 | 0 |
| 486 | 08:14:23 | 300.14 | 29.3 | 0 |
| 545 | 08:15:23 | 308.25 | 28.9 | 0 |
| 610 | 08:16:28 | 303.29 | 28.8 | 0 |

Sampel 0 sebelum pemicu. Sampel 610 setelah selesai. Kolom desimal tabel mengikuti CSV. PSS tersampel 300,14–319,72 MiB. Tidak ada tren kenaikan terus-menerus. Suhu adalah suhu baterai, bukan suhu chip. Status termal 0 di seluruh sampel belum menjamin kondisi di antara sampel. Data lokal di build/p1/android-600s.json, android-memory.csv dan renderer-60s.json. Tidak ada klaim 60 FPS untuk resolusi native atau profil lain.

**Gate teknis Phase 1 lulus untuk prototype pada konfigurasi yang diuji.** Rekomendasi utama Godot 3.6.3 GLES2. GLES3 untuk evaluasi berikutnya. Persetujuan visual final, Phase 2, commit, push dan publikasi belum diberikan.
