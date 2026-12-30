# CARZON • Phase 3.9 • Laporan produksi dan matriks penerimaan

**0.11.0-p39 (18) • Android ARM64 • Godot 3.6.3 Stable • Prarilis uji perangkat**

[Unduhan resmi](https://github.com/datzoncuy/carzon/releases/tag/v0.11.0-p39) · [Panduan HP](P39_OWNER.md) · [Performa](P39_PERFORMANCE.md) · [Ledger](ASSETS_P39.csv) · [Sumber APK](https://github.com/datzoncuy/carzon/commit/5120517e4a6b9235717eb8a511fb2286025188fe) · [Build dan regresi](https://github.com/datzoncuy/carzon/actions/runs/52714973588) · [Penempatan paket](https://github.com/datzoncuy/carzon/actions/runs/52765608258)

**Hasil dalam cakupan Cloud** — 29 PASS, 2 PARTIAL, 1 PENDING. Seluruh pemeriksaan kritis prarilis lulus pada cakupan ini. Persetujuan produksi dan uji Android fisik masih menunggu. * menandai pemeriksaan kritis sesuai matriks pemilik. Bukti merujuk ke folder proof dalam arsip P39-Cars, P39-World-UI dan P39-Validation di folder hasil privat pemilik.

## W0–W7

| ID | Status | Bukti dan cakupan |
|---|---|---|
| G01* | PASS | Tag P38 pada 8f35081, pemulihan c126ac3, checkpoint 26d4b38. SHA-256 ZIP produksi 318744a03760650c1fd94b324593579464d44ee9ab21085e5527923f0934fc09. Manifest, lima gambar pemilik dan lima papan referensi diperiksa. Empat sertifikat cocok. Main tetap b36a949. |
| G02* | PASS | CI membangun empat paket. QA/cold-* memuat konten game dari tiap APK di dua proses baru, menyimpan dan memulihkan modifikasi, lalu membuka Vale. Studio tersedia hanya di Developer. Godot desktop menggunakan tekstur S3TC pendamping untuk uji ini. Boot native masuk G30. |
| G03 | PASS | Seven-Engines dan line/capture.csv memuat tujuh bagian berlabel, masing-masing 73 gambar dari langsam, kenaikan RPM, ganti gigi, lepas gas hingga rem. Puncak 4.529–8.054 RPM. Pembanding p38/before.wav. Selera suara dinilai pemilik. |
| G04* | PASS | QA/audio.log dan focus.wav menguji pergantian motor, jeda, mute, lanjut, beban, idle dan transmisi. 16 dari 18 suara aktif, puncak 18.920/32.767, nol sampel terpotong. CI maksimum 19.939. Tidak ada pengulangan start dalam uji. Fokus OS fisik masuk G30. |
| G05 | PASS | QA/parity-* pada kedua API menunjukkan gain ban lurus, belok dan rem −29,04 / −24,36 / −15,34 dB. Gesekan saat slip, bahu jalan dan tanpa kontak −10,16 / −20,04 / −70,46 dB. Segmen Kairo pada Seven-Engines. |
| G06 | PASS | QA/parity-* memeriksa 24 kejadian pada tujuh kendaraan dengan impuls audio, burn aktif dan interval minimal 17 tick. Uji mixer terpisah 21 kejadian. QA/vfx dan rekaman gas manual serta Auto Gas memakai logika knalpot game. |
| G07 | PASS | Port Velora tanpa bus Underpass. Pada 23 m/s di dalam terowongan enam parameter gain dan pitch sama saat chase dan cockpit. Rekaman dua sudut berturut-turut masing-masing 30 gambar. Suara lingkungan dapat berubah sesuai posisi. |
| G08 | PASS | cars/P38-* dan P39-*, tampilan kokpit, depan, belakang tujuh kendaraan pada dua API. Lihat telemetry, lamp, setir, pelek, rem dan penggantian detail jarak jauh. |
| G09 | PARTIAL | Foto tanpa HUD, orbit, geser, zoom, pratinjau, simpan PNG, baca ulang dan kembali. select/photo.png dan uji kegagalan tujuan QA/parity-* dengan folder sengaja tidak ada. Pemilih berkas, pembatalan dan izin Android harus diuji di HP. |
| G10 | PASS | ui/*, matriks ukuran dan rute menu garasi, balap, Free Drive, modifikasi, A1, HUD, jeda, pengaturan, hasil, foto, Lab dan Studio. Penilaian keterbacaan fisik tetap terbuka. |
| G11* | PASS | Putaran pemilihan maju dan mundur, gerak masuk dan keluar, roda, ketukan beruntun, batas indeks dan interupsi. Lihat ui/fixtures, QA/*-final.log dan video Garage-Photo-Setup. |
| G12 | PASS | ui/*quick-0/1/2, pratinjau tiga peta masing-masing tiga gambar aktual, kendaraan dan minimap dari jalur game. |
| G13* | PASS | Tiga sentuhan simultan gas, arah dan drift, pelepasan, tombol, setir, tilt simulasi dan area aman pada 640×360, 820×410 dan 1000×450 di kedua API. |
| G14* | PASS | ui/fixtures dan relaunch.log. Seret, skala, cegah tumpang-tindih, batal, reset, simpan, migrasi dan buka ulang 800×600. Masukan internal, tanpa otomatisasi HP. |
| G15 | PASS | Preset sekali ketuk, galeri lobi dan A1, cat arsip untuk warna lama. Lihat ui/*gallery* dan *workshop*. |
| G16 | PASS | Setiap mobil memiliki 153 pilihan termasuk standar. Bodi 32, finish 15, pelek 15, warna pelek dan kaliper masing-masing 17, sayap 15, kit 15, tinggi 5, kaca 6, neon 16. Tinggi dibatasi untuk ruang roda, kaca untuk visibilitas. Bentuk dibandingkan melalui cars/P39-parts-*. |
| G17* | PASS | 9.171 pose dan 3.024 langkah gerak per API. Pada −45 mm jarak bodi minimum 19,415 mm, galat kontak maksimum lintas pose 0,296 mm. Temuan uji paksa dan validasi permukaan dijelaskan di bawah. |
| G18 | PASS | cars/*finish-10 hingga 14 pada sudut depan dan samping. Lima pasang cat berubah menurut sudut, termasuk hijau–ungu di kedua API. |
| G19 | PASS | cars/*glow-* mencakup 15 warna + OFF, mati pagi dan siang, aktif sore dan malam, pratinjau, kembali ke waktu asli dan penyimpanan. |
| G20* | PASS | Data uji disimpan P38 di kedua API, dibuka P39 pada empat kombinasi. 2.507 pemeriksaan per API tujuan mencakup tujuh mobil, warna lama, pelat, pengaturan, cadangan dan rekor. Lihat cars/P39-profile-*. |
| G21* | PASS | vale/geometry-*, spline periodik 2.048 sampel, lintasan 5,41 km, 16 CP, 8.192 segitiga aspal, jalur kembali menyatu dengan start, nol perpotongan pusat, sisi atau minimap. |
| G22* | PASS | vale/drive-* dan free-*. Enam mobil dikendalikan otomatis melalui input pemain dan lima pengendali AI lawan. Balapan penuh 1, 2, 3 dan 5 putaran, 66 putaran mobil, 1.056 gerbang per API, nol benturan rel, lima kontak antarmobil, nol reset AI. Reset pemain disengaja. Free Drive dua arah. |
| G23 | PASS | vale/*.png, 32 sektor dan tiga tingkat detail, kebun, jembatan, rumah, perbukitan, cuaca dan waktu. Pohon bidang silang terlihat lebih datar dari atas. Rumah dan jembatan memakai bentuk hemat geometri. |
| G24 | PASS | vale/integration-*, ribbons.sha256.txt, P39 bench 422 dan 022. Dua jalur lama identik, tiga pilihan di Lab dan Studio. Tes integrasi Physics Vale memeriksa awal dan konfigurasi 300 detik, tanpa mengukur 300 detik penuh. |
| G25* | PASS | argent21/tests/p39.gd dan QA/*-final.log. Tepat satu transisi sesudah finis terakhir, HUD hilang, kendali otomatis mengambil alih. Waktu dan peringkat dikunci. |
| G26 | PASS | Overlay setelah 222 tick atau 3,7 detik simulasi. Keenam kendaraan bergerak sesudah panel muncul. Lawan yang belum finis tetap dapat menyelesaikan lomba. Lihat video dan final/capture.csv. |
| G27* | PASS | 36 kasus per API dari tiga peta, peringkat 1/3/6 dan empat jumlah putaran. Jeda, lanjut, ulang, keluar dan penyelesaian lawan diuji. Tidak ada putaran atau pencatatan hasil ganda. |
| G28* | PASS | QA/ci-summary.log, early-p38*, vfx dan ui. Uji lintas fase A1 masuk kembali, asap dan api sejak sesi awal, pantai, kabut, pencahayaan, modifikasi, handling dan Lab. Tidak menjamin efek selalu terlihat dari setiap sudut. |
| G29 | PARTIAL | 13 pengukuran berhasil, lima pasang sesi Port, dua sesi Vale serta satu uji 60 detik. P39 lebih berat di Cloud. CPU bersama dan renderer software membatasi atribusi. Lihat P39_PERFORMANCE.md. |
| G30 | PENDING | Infinix HOT 60 Pro. Pembaruan dengan data nyata, sensor, multitouch, pemilih PNG, speaker, FPS, jeda dan termal memerlukan perangkat. |
| G31* | PASS | Empat APK non-debuggable, ARM64 saja, target SDK 36, 0 izin, satu penanda tangan v1/v2/v3, kode 18, pemeriksaan CRC, alignment, manifest dan SHA-256. |
| G32* | PASS | Enam berkas publik diunduh ulang. Panjang dan SHA-256 cocok, tanda tangan empat APK diverifikasi ulang. Lihat downloads.json, public-download-check.json, QA/public-signatures.log dan indeks salinan Drive. |

## Interpretasi dan keterbatasan

- **Tinggi kendaraan.** Uji ekstrem Bravon yang memaksa perlambatan 14 m/s² saat berhenti memicu satu peringatan dan kode keluar 1 di fit_components. Rel hias neon masuk 1,894 mm di bawah bidang simulasi. Pemeriksaan sinar pada segitiga aspal menunjukkan rel masih 7,145 mm di atas aspal pada pose tersebut. Minimum 64 kasus lanjutan 3,979 mm. Bodi, kontak ban dan gerak aktual lulus. Lihat cars/README.md untuk reproduksi.
- **Rendering.** CI mencatat konflik pemuatan aerial_grass_rock-Diffuse.jpg saat impor editor. Pemeriksaan sumber, isi paket dan render berjalan sampai selesai. Pada Xvfb GLES2, pembacaan Ultra MSAA pernah hitam. Tangkapan hamlet GLES2 memakai High. Photo Mode GLES2 menonaktifkan MSAA selama sesi foto lalu memulihkannya. Target FPS tidak mengubah profil secara otomatis.
- **Video.** Gambar berasal dari viewport Godot. Simulasi dikendalikan untuk pengulangan. Seven-Engines dan Verdant-Vale-Finish mengikuti waktu mixer dengan audio game 44,1 kHz. Ada 624 dan 156 gambar sumber, masing-masing 5 dan 4 tick per gambar. Enkode 30 fps mengulang gambar. Durasi tayang tidak mengukur FPS game. Video finis dimulai dari skenario dekat gerbang terakhir. Bukti balapan penuh ada di vale/drive-*. Garage-Photo-Setup memakai 20 gambar sumber per detik tanpa suara tambahan.
- **Pembaruan.** Keempat ID tetap org.carzon.game, org.carzon.compat, org.carzon.dev dan org.carzon.dev.compat. Sertifikat publik SHA-256 ab3e59dabff8ba3134adbf2c427290f2fb57c375b26647e97d6cb6e58df2d7a7. Pilih pasangan yang sama dengan 3.8. [Checksum](https://github.com/datzoncuy/carzon/releases/download/v0.11.0-p39/SHA256SUMS.txt) dan [verifikasi](https://github.com/datzoncuy/carzon/releases/download/v0.11.0-p39/SIGNING_VERIFICATION.txt).
- **Batas pekerjaan.** Tidak ada sistem traffic baru, poin drift, replay, perubahan main atau pengembangan fase berikutnya. Persetujuan pemilik masih diperlukan.
