# CARZON • 3.2 Harbor Rivals • laporan produksi Cloud

**READY FOR OWNER VISUAL & DEVICE REVIEW** · approval PENDING · 28 Desember 2026 UTC

Sumber APK [7b7bd6b](https://github.com/datzoncuy/carzon/commit/7b7bd6bc724041f8293b853a1da2bb1dad475dbc). [Draft PR 3](https://github.com/datzoncuy/carzon/pull/3) dari phase-3.2-harbor-rivals ke phase-3.1-lighting-performance. Baseline 24aedef dan main b36a949 tetap. Pengembangan Cloud, runner Linux standar publik, tanpa layanan berbayar yang diaktifkan. Integration memiliki WRITE, pemeriksaan admin Actions/Secrets mengembalikan 403 sehingga total penggunaan akun tidak dapat diaudit.

## Distribusi dan build

[Pre-release v0.4.2-p32](https://github.com/datzoncuy/carzon/releases/tag/v0.4.2-p32) • [Build](https://github.com/datzoncuy/carzon/actions/runs/52197556294) • [Staging](https://github.com/datzoncuy/carzon/actions/runs/52198232823) • [Panduan HP](P32_OWNER.md)

| Android ARM64 • min 21 • target 36 | ID | Byte | SHA-256 |
|---|---|---:|---|
|[CARZON GLES3](https://github.com/datzoncuy/carzon/releases/download/v0.4.2-p32/CARZON-GLES3-arm64.apk)|org.carzon.game|29.643.739|d67e592c5efeb82019ec488eae584347d14733eb36ec9753805d7376ae41b6ad|
|[CARZON Compat GLES2](https://github.com/datzoncuy/carzon/releases/download/v0.4.2-p32/CARZON-GLES2-arm64.apk)|org.carzon.compat|29.647.835|972cff02bd5c943aa4bbd90a320035602edf36e6ebea6cea1baba107d79db1ae|

Version 0.4.2-p32 (10). Satu signer v1/v2/v3 pada masing-masing paket. SHA-256 sertifikat ab3e59dabff8ba3134adbf2c427290f2fb57c375b26647e97d6cb6e58df2d7a7. Perbandingan seluruh 211 entri awal per APK identik setelah signing, tambahan tiga entri JAR. Tidak ada izin Android, flag debuggable, keystore atau tes internal di payload distribusi. ARM64, flag renderer, DEX bridge, lisensi, audio dan 12 tekstur ETC + 3 StreamTexture dikonfirmasi. Kedua URL APK merespons 200 dan seluruh digest aset GitHub sama dengan keluaran lokal.

Run 52197556294 memakai ubuntu-24.04 selama sekitar 3m25s. Hanya satu build APK, dua varian. Runner memakai JDK 17, SDK 36, build-tools 36.1.0. Arsip Godot dicache dan diverifikasi hash sebelum pemakaian. Output unsigned pada artifact 18010323505 retensi satu hari. Tahap signing privat memakai apksigner 35.0.2. Endpoint unggah langsung 401, kemudian staging lewat Actions dengan izin tulis tanpa secret signing. Percobaan awal staging dihentikan saat tag draft berbeda. Sesudah metadata dikoreksi, job staging kedua lolos, termasuk zipalign dan verifikasi ulang. Tidak ada kompilasi ulang. Detail di [runbook](P32_SIGNING.md).

## Regresi dan kompatibilitas

| Cakupan | Hasil dan bukti |
|---|---|
| Integritas | PASS. 91 entri ledger dan 16 berkas Master Pack, manifest berlapis, hash source serta lisensi. Semua aset tambahan orisinal CARZON. |
| Godot 3.6.3 a3378686f | PASS. P21, P30, P31 dan P32 nol kegagalan di GLES2 dan GLES3. Xvfb, Mesa llvmpipe dan audio Dummy. Handling, viewport, Lab paths dan ekspor lulus. |
| Balapan | PASS dalam simulasi. 7 mobil × 2 map, 6 pembalap, seed 32, Normal. 14 finis valid dan nol benturan pagar pemain setelah penyesuaian pengereman. 1–2 kontak antar kendaraan di setiap run Velora. Pemeriksaan urutan gerbang 1–5 lap di kedua rute, reverse dan skip, ranking enam posisi, finish order, tabrakan, pause, restart, reset dan reparasi. |
| Lima putaran penuh | PASS. Vanta Lake 9.515 tick, 40 gerbang dan 158,583 detik simulasi. Aurex Velora 33.435 tick, 70 gerbang dan 557,25 detik simulasi. Nol hit pagar pemain, dua kontak pada Velora. Waktu simulasi bukan FPS. |
| Rivals | PASS untuk skenario terukur. Lima peran unik, empat tingkat tempo, rem untuk kendaraan lambat. Seed 32 Aurex, AI 5 Elara mencoba tick 161, batal 194, retry 282. AI 2 Kairo menyalip AI 3 Ravex dengan jarak aman pada tick 720. Urutan peristiwa cocok di kedua renderer dan sesi Lab. Kewajaran perilaku di luar seed ini PARTIAL. |
| Free Drive | PASS untuk jalur uji. Solo dan traffic, tanpa gate wajib. Ketujuh mobil mencapai jalan servis dan berhenti sesudah fase 0,56 radian tanpa benturan setelah koreksi turn-in. Persimpangan saat berlawanan arus dan seluruh parkiran PARTIAL. |
| Mercusuar dan dermaga | PASS. Uji sambungan, tiga model baseline dengan enam mobil, perpindahan sorot saat sore/malam dan nonaktif pagi. Kandidat indeks 5 juga diperiksa. |
| Cuaca dan kamera | PASS untuk render tujuh kendaraan, enam cuaca, empat waktu dan empat perspektif. Uji transisi 900 dan 1.800 tick. Perubahan kamera saat simulasi, interpolasi, dan recovery diuji. Seluruh kombinasi cuaca, kamera, kit dan profil belum dicakup. |
| Kontrol, save dan modifikasi | PASS di fixture untuk multitouch, kemudi virtual, fallback tanpa sensor, shift manual, pemisahan kit, reset kerusakan, migrasi dua/tiga mobil dan baca ulang konfigurasi. PARTIAL untuk UI warna dan keyboard. Installer Android, pembaruan sebenarnya, orientasi, kalibrasi, speaker dan tombol fisik PENDING. |
| Lab dan keselamatan | PASS untuk worker JVM single flight, stale response, timeout, suhu baterai dan status termal simulasi, kehilangan fokus, stop, parsial, pembacaan riwayat dan ekspor TXT/CSV/JSON/PNG. Skenario tambahan diuji dengan fixture singkat. PSS, share dan thermal Android, Endurance penuh dan validasi HP PENDING. |

## Performa dan bukti

Satu sesi Overtake & Retry pada X11 llvmpipe High GLES3 1120 × 560, FXAA, skala tetap, pemanasan 5 detik, 545 interval / 30,05001 detik terukur menghasilkan 18,14 FPS, P95 66,9 ms, P99 223,9 ms, low1 3,9 FPS dan 274 interval >50 ms. Monitor sampel mencatat puncak 59 draw call dan 523.614 vertices. Dua kontak, nol hit pagar pemain, tiga gerbang. Sensor Android unavailable. Ekspor Overtake.json, CSV dan TXT konsisten. Ini bukti jalur pengukuran di CPU Cloud. Tidak ada inferensi FPS, penghematan daya atau penurunan stutter pada Mali-G57 MC2. Target 30/60 dan kualitas suara HP PENDING. Prioritas data berikutnya Quick High kedua map pada kendaraan, waktu, kamera, cuaca dan seed sama. Bandingkan fixed dan adaptif terpisah.

Implementasi mengelompokkan sektor, menyederhanakan roda jauh, membatasi partikel, mengurangi frekuensi keputusan AI dan memakai ulang buffer pose. Untuk profil tertinggi periksa 6 model dekat, pencahayaan malam dan lalu lintas saat hujan. Belum ada isolasi biaya per subsistem di HP.

Galeri Review.html memuat 46 gambar termasuk 4 pasang perbandingan kamera identik. Garasi, dermaga, tower dan coast memakai transform dan FOV yang sama pada siang. Dua kamera pemain tick 480 dan 1420 bergeser karena hasil simulasi berubah sehingga dikecualikan dari slider. Bukti GLES2 di folder gl2 adalah inspeksi kandidat sebelum penyesuaian kecil lampu/LOD terakhir. CI menguji ulang kedua renderer pada SHA APK. Video tanpa audio 302 frame 15 fps memakai tick tetap, pandangan udara untuk meninjau manuver, lalu balapan dan cuaca. Segmen cuaca dipercepat 6,25×. Tampilan timer Lab pada replay mengikuti waktu simulasi. Angka benchmark terpisah ada di Overtake.json. Log fixture dan replay tidak mengukur latensi layar sentuh.

## Risiko dan hal yang belum selesai

Cold import masih melaporkan set_path pada aerial_grass_rock-Diffuse.jpg seperti versi sebelumnya, meskipun payload, hash dan render lolos. Compiler Java memberi peringatan source 8, Actions memberi peringatan runtime cache Node 20. apksigner melaporkan metadata META-INF bawaan di luar cakupan JAR v1. v2/v3 dan hash seluruh APK lolos. Keberlanjutan signing memerlukan pemilik menyimpan berkas akses terpisah dari backup terenkripsi. Tidak ada transfer otomatis data dari ID lama.

Port Velora semi-terbuka, dengan objek dekoratif dan batas analitik. Potensi perpotongan geometri, occlusion pintu gerbang, popping, animasi hujan, tingkat terang malam, jeda awal map dan gesekan AI perlu inspeksi. Audio prosedural dan dashboard masih bergaya sederhana. Reverse, Photo Mode, sein, klakson, lalu lintas jalan samping dan cek pembaruan dalam aplikasi ditunda. Detail [arsitektur, spesifikasi dan save](P32_TECHNICAL.md). Pertahankan tag dan main. Jangan lanjut fase lain tanpa arahan.
