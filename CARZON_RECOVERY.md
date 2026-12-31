# CARZON • Pemulihan 2.1

## 26 Desember 2026 • 17.27

Baca AGENTS.md, docs/PHASE_21.md dan arahan pemilik. Repo main belum ada commit. 16 berkas Master Pack cocok SHA-256. Jangan mengubah probe/, drive/, slice/, build lama, atau visibility. Salinan kondisi awal di build/p21/source-01.zip (C451A28D28119631300CEED37863DECBDD94049A082FEC811CE854EED25177AA). Sumber aktif argent21/ dan tools/build-alpine.ps1. Godot 3.6.3, ARM64. Dua APK 01 tersedia.

GLES3-profiles.json lengkap pada revisi 01 dengan lima PNG dari tick 150. High 51,10 FPS dan Ultra 39,76 FPS memberi dasar penyesuaian. GLES3-pressure.json lama berisi kesalahan cat, tidak valid. Belum ada sesi ketahanan, pengukuran revisi final, video atau ledger 2.1. Pemilik mengonfirmasi aplikasi lain sudah ditutup dan CARZON Alpine GL3 dibuka pada 17.26. Sebelum uji beri tahu pemilik, konfirmasi hanya fokus paket CARZON, hentikan saat fokus berpindah. Jangan akses aplikasi lain.

Rencana berikutnya perbaiki aspal gelap, siluet pohon, transisi lereng dan biaya grafis. Bekukan versi sumber, uji dua aplikasi, buat bukti dan laporan. Tidak ada izin publikasi, migrasi atau Phase 3.

## 17.35 • Kandidat 02

0.3.3-p21 (4), Godot 3.6.3 ARM64, APK 29.659.594 byte per varian. Lihat build/CARZON-P21-*-arm64-debug-02.apk.sha256. Perbaikan jalan dan cahaya, terrain tepi air, palet, spion dan grille, FXAA GLES3, MSAA Ultra, pembagian beban baru, pencatatan viewport khusus CARZON. Verifikasi melalui tools/check_alpine.py 02 lulus. Bukti ETC per berkas di build/p21/r02/apk-textures.csv. Ledger docs/ASSETS_P21.csv memuat 50 hash. Tes integrasi dua renderer, handling.gd dan viewport.gd lulus. Sesi sebelumnya berhenti sebelum pembaruan APK, karena ADB offline lalu pemeriksaan fokus gagal. Owner sedang menyiapkan HP. Jangan akses ADB sampai siap. Keluaran revisi 02 selalu di build/p21/r02. Video desktop pelengkap Ultra sedang dirender di build/p21/frames. Belum ada bukti Android 02.

Uji berikutnya setelah izin siap, pasang pembaruan tanpa menghapus data, verifikasi hash, lap F GLES2 dan uji GLES3 T untuk kelima tier (36+5 detik masing-masing), Y mode beban High dan Ultra (15+5 detik), B soak (600+5 detik tetap), V rekaman viewport aplikasi dengan Elara. Jangan mulai P3.

## 17.44 • Revisi 03 dan batas perangkat

Setelah pemilik menyampaikan HP tersambung, pemeriksaan USB semula offline. Sambung ulang transport USB berhasil. Model Infinix HOT 60 Pro cocok, tetapi pemeriksaan fokus org.carzon.alpine3 gagal. Otomatisasi berhenti tanpa instalasi atau input. Sudah meminta pemilik membuka kembali CARZON layar penuh. Tunggu konfirmasi sebelum ADB berikutnya. Jangan memeriksa aplikasi lain.

Pada revisi 02 sudah ada video offline desktop Ultra 43,633 detik (1309 bingkai), Elara GT 32,65 detik, audio dari telemetri. Tinjauan gambar menemukan batas panorama, susunan hutan terlalu teratur dan gril terang. Pada revisi 03, valley.gd, coach.gd, main.gd dan preset diperbarui. Aman mempertahankan 01 dan 02. Dua APK 03 versi 0.3.4-p21 (5) 29.659.594 byte lulus ekspor, tes permainan dua renderer, tanda tangan v1–v3, hash dan pemeriksaan arsip. Ledger baru docs/ASSETS_P21_R03.csv 50 entri. Laporan tekstur build/p21/r03/apk-textures.csv. Uji pose offline ditambahkan ke argent21/tests/compare.gd.

Target pengujian sekarang 03, langsung dari 01 yang masih ada di HP jika hash cocok. Gunakan user://r3-profiles.json, r3-profiles0.png hingga 4, r3-pressure.json, r3-soak.json dan drive2103.frames serta drive2103.csv. Semua keluaran lokal ke build/p21/r03. Rekaman Android hanya viewport CARZON. Laporan 01 tidak mewakili revisi 03.

## 17.52 • Pengujian fisik dan koreksi berikutnya

Pemilik mengonfirmasi CARZON Alpine GL3. ADB telah pulih, hash kedua paket 01 cocok, pemasangan dan hash kedua 03 sukses. Bukti GLES2 di build/p21/r03/GLES2-*.png, skip ditolak, Vanta R selesai 33,267 detik. Sesi internal T GLES3 berakhir DONE, lima kamera tick 150. Beberapa pemeriksaan eksternal tidak memperoleh fokus, sehingga pemantauan berhenti. Fokus diverifikasi ulang sebelum mengakses CARZON. Aplikasi sendiri tidak membatalkan sesi profil. Jangan mengakses aplikasi lain. Temuan di gambar HP, jalan jauh lebih gelap mulai Medium daripada pada desktop. 03 tidak dipilih sebagai final.

Revisi 04 (0.3.5-p21 code 6) mengoreksi konversi ruang warna tarmac.shader, transparansi kaca, relief latar dan penamaan foto serta video. Verifikasi ZIP, hash, 12 ETC, dua APK, uji integrasi lokal lulus. Sumber build/p21/source-04.zip SHA-256 baeeb8f230dfa3f9283059de802ff77dbaa202a734165cb4920637904f930bc8 (tanpa spasi). Ledger docs/ASSETS_P21_R04.csv. Penting, nama JSON di dalam aplikasi pada 03 maupun 04 tetap files/r2-profiles.json, r2-pressure.json dan r2-soak.json. Gambar 03 bernama r3-profiles0.png dst dan 04 r4-profiles0.png dst. Arsipkan setiap hasil ke subdirektori revisi yang sesuai sebelum pengukuran berikutnya. Video 04 drive2104.frames dan drive2104.csv. Uji berikutnya pasang 04, ulang profil, bandingkan aspal pada HP, uji Y, B dan V, uji input, dokumentasi dan laporan.

## 18.01 • Bukti R04 sudah ada, B berjalan

Dua APK R04 di HP cocok dengan hash. J dan F GLES2 sukses. Satu salinan GLES2-race.png R04 tidak lolos dekode, jangan gunakan, ambil pengganti dengan nama baru. GLES3 T dan Y selesai. Lima PNG di build/p21/r04/GLES3-0.png hingga 4 valid pada 2400 × 1080. FPS 30,00 / 30,00 / 60,00 / 59,44 / 48,90. Setelah perbaikan shader, nilai abu-abu High pada petak aspal naik dari 20,4 ke 83,6. Kamera terkunci. Tekanan Y mencapai 59,94 dan 49,23 FPS. Sesi B High mulai sekitar 17.58.31 waktu lokal, selesai diperkirakan 18.08.36. Periksa DONE dan JSON sebelum memulai ulang. Bila terputus verifikasi fokus terlebih dahulu, file hasil B adalah files/r2-soak.json di org.carzon.alpine3. Sesi aplikasi batal saat kehilangan fokus.

Berikutnya V Elara GT High, uji langsung input, kembalikan Elara GT Ultra seperti saat mulai. Lengkapi profil GLES2 jika perangkat memungkinkan. Bukti data 03 dan 04 dipisah. Jangan menimpa. QA lokal 04 kembali lulus 320 benturan, empat rasio, perubahan adaptif, pembatalan fokus dan kamera 2400 × 1080 dua renderer. Keputusan penerimaan visual tetap ada pada pemilik.

## 18.09 • Ketahanan R04 selesai

GLES3 High 1700 × 765 skala tetap, 35.621 interval selama 600,006575 detik efektif, 59,367683 FPS, median 16,821 ms, p95 18,367 ms, terburuk 41,632 ms, tanpa interval di atas 50 ms. 18 putaran, kontak dan hit 0, soak DONE. Berkas di build/p21/r04/GLES3-soak.json dan validation-soak.txt. Puncak suhu baterai yang tersampel 41,6 °C, status termal 1. Pengukuran sudah tuntas, jangan ulangi. Perekaman V Elara High dimulai sesudahnya. Jika aplikasi sudah membuat rekaman, jangan memulai V kedua kali. Sisa uji sentuh, GLES2 semua profil serta pemeriksaan berkas dan paket akhir.

## 27 Desember 2026 • Finalisasi R04 • STANDBY

Checkpoint ini menggantikan daftar pekerjaan tersisa di atas. Perangkat terakhir dikembalikan ke garasi GL3 Elara GT Ultra. Sesi 26 Desember menyelesaikan video 748 frame, uji sentuh, profil GLES2 dan pengganti gambar rusak. Bukti di build/p21/r04. Tidak ada lagi uji HP yang tertunda untuk paket ini. Jangan mengakses ADB lagi tanpa penjelasan kebutuhan dan izin baru. Finalisasi 27 Desember dilakukan tanpa ADB, build, benchmark atau perekaman ulang.

Paket lokal build/CARZON-P21-review-04.zip berukuran 194.248.694 byte dengan SHA-256 01db9932dec7cb9dd5ad5bb35395b9928ed074d504bfd71373deda368c106b92. Berkas .zip.sha256 terpisah. Verifikasi ZIP lulus untuk 74 hash dan satu manifest. Termasuk 36 gambar, 25 dari R04. Salinan awal GLES2-race.png rusak tetap terpisah dan tidak disertakan. Gunakan GLES2-drive.png. Kode aktif cocok dengan seluruh 82 berkas source-04.zip. Ledger 50 entri. Semua hasil profil, tekanan dan ketahanan sesuai log. Tidak ada tindakan Git publikasi.

Laporan akhir dan pembaruan roadmap di docs/PHASE_21_FINAL.md. Buka build/p21/review-04.html untuk perbandingan. A03, A09 dan A11 masih memiliki batas bukti sesuai laporan. Visual belum disetujui. Tidak ada izin untuk migrasi, rilis, commit, push atau Phase 3. Pertahankan Master Pack, bukti dan semua revisi sebelumnya.

## Infrastruktur cloud v1 • A
Audit selesai. Made tetap utuh. Inventaris privat 5.897 berkas, 8.858.697.836 byte. Lihat CLOUD_STORAGE_AUDIT.md. Area kerja CARZON-Cloud-v1 terpisah. Berikutnya buat dan uji ekstraksi backup, periksa staging publik, publikasikan baseline dan jalankan CI. Batalkan penggunaan staging jika integritas berbeda. Tidak ada pengembangan Phase 3 atau izin ADB.

## Infrastruktur cloud v1 • B
Backup privat backup/CARZON-P21-preserved.zip, SHA-256 b4402fa1687f00834ca54d5c74dd9a59c15b69c69439ef80ad2d7417ded9b14b, mencakup 229 berkas asli dan manifest, dua APK referensi, dokumen dan kode lama. Ekstraksi ulang dan hash lulus. Snapshot R04 dan ZIP tinjauan tervalidasi. Belum ada push. Jangan menyalin folder cache atau kunci ke staging.

## Infrastruktur cloud v1 • C dan persiapan E
GitHub PUBLIC main menerima baseline cfcc0323a8f4d4235234103a63895750ae7fc3cc, tree argent21 7305ad091828088545eeb52865e628703d6442b4. Tidak ada perubahan pada 77 berkas game. Clone ulang untuk verifikasi. Setup Linux melalui bash cloud/setup.sh --android dan bash cloud/build.sh di runner sementara. Jalankan python3 cloud/verify.py untuk memeriksa 16 hash pack dan ledger. Status CI dan verifikasi Drive belum final. Semua kunci lama tetap lokal.

## Infrastruktur cloud v1 • D dan E
Drive pemilik, CARZON, sepuluh subfolder tanpa perubahan berbagi. Metadata 12 berkas utama + dua dokumen pemulihan cocok dengan SHA-256 lokal. Gabungkan dua bagian arsip tinjauan dalam urutan .001 lalu .002. Petunjuk dan hash di CHECKSUMS. Semua aset wajib tersedia langsung dalam Git. GitHub Actions mulai pada cbe5a1843523d03902594d486cc6464e69637755. Periksa tab Actions, jangan mengulang bila sudah sukses. Berikutnya verifikasi artefak, clone bersih dan handover.

## Infrastruktur cloud v1 • F, hasil runner
GitHub Actions run 52115302579 lulus pada cbe5a1843523d03902594d486cc6464e69637755. ZIP artefak 17979170011 telah diunduh dan diverifikasi dengan SHA-256 6b6bdbf349a494a22cc10b37a28ae8165023e3148d87b22c5c0a5f89a050bf37. Masing-masing 153/153 entri di luar META-INF cocok per byte dengan APK referensi. Pesan set_path saat impor rumput tidak mengubah hasil ekspor. Kedua pengujian game, handling dan viewport lulus di llvmpipe. Sertifikat uji baru, jangan memasang di atas versi acuan. Berikutnya periksa hasil Windows, dokumentasi, salinan Drive dan tree remote akhir. Uji langsung Codex Cloud masih menunggu pemilik.

## Infrastruktur cloud v1 • F Windows dan G serah terima

Clone HTTPS cbe5a18, 23,61 MiB pack. Ekspor Windows di editor portabel baru lulus untuk kedua preset. Kedua APK CI dan kedua APK Windows masing-masing cocok 153/153 entri dengan R04 di luar metadata tanda tangan. ZIP CI disalin ke Drive privat, RELEASE_ARCHIVES/CARZON-CI-52115302579.zip. Validasi ulang Made menghasilkan 5.897 berkas yang sama hingga SHA-256 dan waktu modifikasi. Tidak ada akses HP. Detail dan checksum di docs/CLOUD_MIGRATION.md.

Untuk pemulihan, gunakan git rev-parse HEAD dan git ls-tree HEAD argent21 pada main. Cocokkan tree 7305ad091828088545eeb52865e628703d6442b4. Jalankan python3 cloud/verify.py. Verifikasi offline artefak dengan python3 tools/verify_r04_payload.py diikuti lokasi ZIP CI. Salinan privat lokal di CARZON-Cloud-v1/backup, di luar Made. Hash Git akhir tercatat terpisah di MIGRATION_STATUS.md pemilik agar tidak merujuk commit sendiri.

Status PARTIAL. Uji lingkungan Codex Cloud langsung oleh pemilik masih PENDING. Ikuti CODEX_CLOUD_HANDOVER.md dan docs/CLOUD_BUILD_RUNBOOK.md. Tidak perlu mengulang CI sukses atau benchmark HP untuk verifikasi tugas cloud. Sampai ada persetujuan berikutnya, jangan mengakses ADB, commit, push, rilis, mengubah signing produksi atau memulai Phase 3.

## Phase 2.2 • checkpoint 01
Branch phase-2.2-lab, titik pulih main b36a949bde001f93024ddc4954eaf410e5b6f467.
Baseline test-only lulus pada Godot 3.6.3 + Xvfb lokal. Gunakan source .tools/env.sh di workspace ini.
Rencana: modul Android tanpa izin tambahan, QA ID terpisah, Lab pada HUD, gunakan ulang race, metrics dan test_inputs. Gate: dua renderer, uji gangguan, histori, ekspor, APK bertanda tangan sementara. Risiko: lifecycle, panas, kompatibilitas modul. HP dan persetujuan pemilik masih PENDING. Pulihkan dengan checkout baseline terpisah.

## Phase 2.2 • checkpoint 02
Setelah 1fd4bb1 di phase-2.2-lab: HUD, lab*.gd, metrics, tests/lab, preset QA, modul Android dan pemeriksaan build ditambahkan. Uji awal Elara GT finis setelah reset. Perbaikan perbandingan tipe pada sensor sudah diterapkan. Verifikasi ulang cloud dan APK sedang berlangsung. Sumber pemulihan R04 tidak berubah di main. Jangan rilis atau merge.

## Phase 2.2 • checkpoint 03
Commit 2c31a27, run 52122800342: ekspor dan tanda tangan lolos, artefak ditahan karena checksum project.godot berubah. Reproduksi di salinan cold import menunjukkan hanya urutan [android]. Gunakan urutan kanonis Godot, jangan lewati pemeriksaan. Tambahkan uji lifecycle GLES2, sampling window dan identitas runtime. Uji fixture lokal LAB PATH FAILURES 0. Tunggu CI berikut dan pemeriksaan perangkat.

## Phase 2.2 • checkpoint 04 — READY FOR OWNER DEVICE TEST
Sumber APK 07fd027ae5b5ac2bb7cbe9160d2ce358db9ee9bf. Branch phase-2.2-lab. CI https://github.com/datzoncuy/carzon/actions/runs/52123332503 PASS, artefak 17981591968 (retensi satu hari), verifikasi lokal kedua APK PASS. Lihat docs/P22_REGRESSION.md untuk checksum, cakupan dan batasan. Full Graphics Comparison cloud 5 × 30 detik selesai. docs/P22_OWNER.md memuat langkah HP dan docs/P22_TECHNICAL.md memuat metode. Direktori build lokal berisi APK, demo, gambar, laporan dan verifikasi. Arsip sumber tidak menyertakan produk build atau kunci.
Berikutnya tunggu hasil pengujian HP dan keputusan pemilik. Jangan merge, menerbitkan rilis, menghapus aplikasi lama atau memulai Phase 3. Titik rollback main b36a949. Bila perlu reproduksi gunakan runner terpisah dengan signing sementara baru, yang dapat berbeda dari pasangan QA ini.

## Phase 3.0 • A • arah produksi
Izin pemilik menggantikan batas Phase 2.2 sebelumnya. Branch phase-3.0-argent dari 5ba3669, main b36a949 tetap. Rekam 16 pose GLES3 High 1440×810 dengan P30_BASE=1 dan tests/review.gd sebelum perubahan. Selesaikan kendaraan, dunia, diagnosis Ultra, lalu QA dual renderer. Risiko batas GPU Ultra dan tampilan vegetasi. Gate mencakup kamera sama, fisika tiga mobil, validasi aset, APK ARM64 terpisah dan review HP. Rollback melalui checkout terpisah 5ba3669.
HP pemilik, Infinix HOT 60 Pro GLES3 P22 High 40 detik: 59,07 FPS, P95 18,503 ms, P99 19,403 ms, low1 39,40 FPS, baterai 40,8 °C dan termal 1. Comparison tetap 29,98 / 29,93 / 59,72 / 58,97 / 47,84. Rasa manual sekitar 60 di Ultra belum merupakan hasil pengukuran.

### B • kendaraan
Setelah b6bea93, Nivra S terhubung ke race, save, suara, garasi dan Lab, 3 model dengan dua LOD, bodywork, kaca dan roda baru. Uji handling tiga model lulus termasuk reset CP3. Kamera pembanding bisa dirender. Berikutnya Lake Argent, Lab dan pembaruan ledger sebelum CI. Jangan gunakan hash P22 untuk perubahan P30.

### C • Lake Argent
Setelah d563508, pegunungan, atmosfer, air, dahan, galeri, gondola, dermaga, gerbang dan aspal berubah. Pemeriksaan 19 render High memperlihatkan dua masalah awal berupa goresan langit dan bidang salju, sudah diperhalus. Lintasan kedua ditunda sampai beban grafis diuji di HP. Berikutnya uji Ultra dan APK.

### D • diagnosis dan kandidat QA
Setelah 920a302, Quick menambah variasi terkontrol resolusi, AA, PSS dan kontrol manual. Pencatatan durasi sensor dan penyimpanan tetap menghitung seluruh waktu. Mesh lingkungan diindeks. Paket QA org.carzon.argentqa3 dan org.carzon.argentqa2 terpisah. Uji lokal cloud/build.sh --test-only selesai tanpa kegagalan tes, ada pesan impor lama aerial_grass_rock. Berikutnya gate Android, pemeriksaan APK dari artefak, bukti visual, laporan dan review HP. Belum untuk rilis.

### E • ketepatan laporan
Kandidat b8cff61 digantikan untuk membedakan label rute manual dan otomatis serta menghitung kedua operasi bila sensor dan simpan terjadi dalam frame yang sama. Penghitung tersebut tidak boleh dijumlahkan. Tes lokal GLES3 P30 termasuk pemeriksaan baru lulus. Gunakan hanya APK dari run setelah koreksi ini.

### F • READY FOR OWNER VISUAL & DEVICE REVIEW

Branch phase-3.0-argent dari 5ba366911104407bf1a4607e83ed6e5b7eeaea73. Main b36a949 tetap. Urutan pemulihan b6bea93 kamera → d563508 kendaraan → 920a302 lingkungan → b8cff61 diagnosis dan QA → dc6b56eb5f79c44973afa8767e892aec4bd69db1 koreksi laporan dan sumber APK. Commit dokumentasi berikutnya hanya menambah laporan dan checkpoint. PR draft https://github.com/datzoncuy/carzon/pull/1 ke phase-2.2-lab. Tidak ada merge atau rilis.

Run https://github.com/datzoncuy/carzon/actions/runs/52128309703 PASS. Artefak 17983568740 berumur satu hari. build/CARZON-P30-GLES3-arm64-qa.apk dan build/CARZON-P30-GLES2-arm64-qa.apk telah diunduh dan diperiksa. Checksum, ID, batas pengujian, pesan impor, cara reproduksi dan hasil lengkap di docs/P30_REGRESSION.md. Desain, metode dan catatan Ultra di docs/P30_DESIGN.md. Ledger docs/ASSETS_P30.csv. Panduan docs/P30_OWNER.md. Bukti lokal di build/p30, termasuk Review.html, Nivra.mp4, before, after, gles2 dan diagnostics. Arsip sumber serta bukti di build, tanpa kunci.

Berikutnya minta hasil High dan pasangan Ultra dengan konfigurasi dicatat, gambar Nivra S, hasil pengujian instalasi dan komentar visual. Periksa P95, P99, low1, skala, AA, temperatur, interval sesudah probe dan beban gameplay. Jangan simpulkan sebab sebelum membandingkan kondisi HP. Status fisik PENDING. Belum ada persetujuan produksi atau lintasan kedua. Pertahankan APK lama dan data pengguna. Untuk rollback gunakan checkout terpisah pada 5ba3669 tanpa menulis ulang riwayat.

## Phase 3.1 • A • rencana
Branch phase-3.1-lighting-performance dari b2317cb, input build sebelumnya sama dengan dc6b56e. Lima Quick 40 detik GLES3 Nivra pada Infinix menunjukkan dua stall sesudah sensor per sesi, biaya terlama 67,297–83,810 ms, tanpa stall pascasimpan. Selisih auto/manual kecil. Uji pemindahan sensor, pacing dan interpolasi tanpa mengubah physics, empat waktu, akses CP2, mercusuar CP6 dan pencahayaan jalan. Gate dua renderer, perbandingan kamera, validasi ekspor dan APK QA terpisah. Risiko performa malam serta API sensor. Gunakan checkout terpisah b2317cb untuk rollback. Tanpa merge atau rilis.

### B • pacing dan sensor
Setelah 270aeae. Worker Java satu permintaan, snapshot bertanda waktu, identitas anti-data kedaluwarsa, timeout, proteksi termal dan statistik baru. Uji WorkerTest dengan PSS diblokir 80 ms membuktikan polling tetap berjalan di JVM. Interpolasi visual tanpa perubahan vehicle.gd dan race.gd. Scaler berbasis jendela dan cooldown, FXAA GLES3 Ultra dengan uji pembanding MSAA/glow dan interpolasi. Tes diagnosis GLES3 lulus. Berikutnya pencahayaan, landmark, ekspor terperinci dan uji akhir. Ledger dan CI diperbarui sebelum push.

### C • waktu dan rumah CP02
Setelah 5ba40a4, empat waktu di garasi dan save, shader jalan, panorama, air, pepohonan, kaca dan cat. Akses rumah i=4 dengan anak tangga kayu sampai ke bahu di luar pagar, lampu dan tambatan perahu. Pemeriksaan awal GLES2 malam memperlihatkan satu pohon di ujung akses yang dipindah. Berikutnya menara i=12, tracking, UI Lab dan gate sensor.

### D • mercusuar CP06
Setelah 828c21d, menara i=12 merah putih, fondasi, detail dekat, cahaya sore dan malam mengikuti race.leading() di sektor progres 4,18–5,53 radian. Uji awal pengereman otomatis memperlihatkan pergantian pemimpin ketiga mobil tanpa benturan. Berikutnya integrasi skenario ini di Lab, pengujian kamera dan pemeriksaan paket.

### E • gate kandidat Android
Setelah da13c33. Lab mode Lighthouse, pilihan waktu, tiga kamera Visual Inspection, telemetry terperinci dan kontrol diagnosis. Replay Nivra 224 frame memperlihatkan pemain → AI → sapuan, nol kesalahan target. Tes P31 GLES3 lulus. Perbaiki penanda runner agar suite P30 dan P31 keduanya wajib berjalan. Kandidat 0.4.1-p31 (9), org.carzon.beamqa3 dan org.carzon.beamqa2. Ledger v31 sebanyak 76 entri. Berikutnya cek hasil CI dan APK, kumpulkan laporan dan review HP.

### F • PHASE 3.1 — READY FOR OWNER VISUAL & DEVICE REVIEW

Branch phase-3.1-lighting-performance dari b2317cb. Main b36a949 dan Phase 3.0 tetap. Checkpoint 270aeae kamera → 5ba40a4 sensor dan interpolasi → 828c21d waktu dan dermaga → da13c33 mercusuar → c9818788fbb8cefbe1893e557b9c2f6fd21b3eb2 kandidat APK dan Lab. Setelah itu hanya dokumentasi. Draft https://github.com/datzoncuy/carzon/pull/2 ke phase-3.0-argent. Tidak ada merge atau rilis.

Run https://github.com/datzoncuy/carzon/actions/runs/52183552323 PASS. Artefak 18006255677 retensi satu hari, paket terverifikasi di build/CARZON-P31-GLES3-arm64-qa.apk dan build/CARZON-P31-GLES2-arm64-qa.apk. Bukti di build/p31, termasuk Review.html, Mercusuar.mp4, leader.csv, ekspor dan log. Arsip dan checksum di build. Sumber dan aset pada branch, ledger docs/ASSETS_P31.csv. Lihat docs/P31_REGRESSION.md untuk hash APK, pengujian dan keterbatasan, docs/P31_INVESTIGATION.md untuk angka Infinix P30 serta metode P31, docs/P31_OWNER.md untuk pengujian.

Berikutnya menunggu visual, laporan Lighthouse, Quick High dan Ultra termasuk variasi MSAA, adaptif dan interpolasi dari HP. PENDING untuk sensor Android nyata, target 30/60 FPS, input, thermal, penyimpanan dan persetujuan pemilik. Jangan memulai fase baru. Jangan hapus aplikasi atau data. Rollback melalui checkout terpisah b2317cb tanpa menulis ulang Git.

## 3.2 A • Harbor Rivals
Branch phase-3.2-harbor-rivals based on verified 24aedef. Owner authorized isolated development and test pre-release. See docs/P32_PLAN.md and docs/P32_SIGNING.md. Permanent owner certificate created, encrypted backup verified private. Never regenerate. Cloud Actions unsigned only. Next implement routes, racers and garage. No phone results or release yet.

### B/D simulation after ab3413a
Polar Velora route 2883.84 m, 14 timing sectors, modular harbor batches, three free quay entrances. Seven physical specs, six-slot grid, five seeded brains, weather state and multi-lap rankings. Initial accelerated grid test finished 14/14 with no invalid routes on llvmpipe. Some contacts and rail hits, tightened bend approach. Map and controls not yet wired to UI. Next integrate models, save, scenes and lab then repeat tests. Run python3 tools/ledger32.py from a clone containing 24aedef after edits.

### C/E after b0996f9
Garage, original procedural lofts, cockpit, SFX synthesis, setup, six racers, Free Drive, vehicle kits, four cameras and three controls integrated. Lab now has a second scenario page and per-driver histories. Cloud dry route grid retest all 14 finishes zero player wall hits. First scripted service road test stuck at second turn. Retuned turn-in, verified 7/7 entered service road and stopped at >0.56 rad with zero hits. P21/P30/P31 tests on GLES2 passed first run. Final shaders, tests and release evidence still in progress.

### F • Android candidate after f8bd963
P32 suite added. Seed 32 on Velora, Aurex X1, six racers. AI 5 attempted at tick 161, cancelled at 194 and retried at 282. AI 2 cleared AI 3 at 720. GLES2/GLES3 P32 test and first local predecessor gates passed. Improved wet road headlights and far wheel batching, excluded custom plate text from reports. Run full Actions on this source. Inspect both unsigned builds before private signing. No external asset imports. Device acceptance remains PENDING.

### F • signed pre-release staged
Source 7b7bd6b validated by Actions 52197556294. Original archive 18010323505 SHA-256 4294e7fea1785d71e6d952449ca87d2433f88f4218f1ea1dbdb64d64ffd7cf29. Permanent signatures v1–3 and 211 payload entries checked, IDs game and compat, code 10. 2654d92 staging job 52198232823 uploaded five verified files to draft 500184660. Keep procedure in docs/P32_SIGNING.md. Never regenerate identity or commit sensitive material. Next publish verified pre-release at source SHA, check public URLs and record final gate.

### F • Harbor Rivals published for owner review • after b910649

Branch phase-3.2-harbor-rivals. Baseline phase-3.1-lighting-performance 24aedef, main b36a949 preserved. [Draft PR 3](https://github.com/datzoncuy/carzon/pull/3) stays open. [Pre-release v0.4.2-p32](https://github.com/datzoncuy/carzon/releases/tag/v0.4.2-p32) points at 7b7bd6bc724041f8293b853a1da2bb1dad475dbc, the exact APK source. Later commits only handle delivery and documentation. No merge. [Build and regression](https://github.com/datzoncuy/carzon/actions/runs/52197556294) and [staging](https://github.com/datzoncuy/carzon/actions/runs/52198232823) passed. All five public asset digests checked, both direct APK URLs HTTP 200. No further compilation needed for this milestone.

* CARZON GLES3 org.carzon.game code 10 SHA-256 d67e592c5efeb82019ec488eae584347d14733eb36ec9753805d7376ae41b6ad
* CARZON Compat GLES2 org.carzon.compat code 10 SHA-256 972cff02bd5c943aa4bbd90a320035602edf36e6ebea6cea1baba107d79db1ae
* Keep the same private owner signer for both identities. Increment code for any subsequent replacement. Keep the access file and private encrypted backup separate. See [release runbook](docs/P32_SIGNING.md).
* Drive private archive CARZON-P32-evidence.zip verified SHA-256 5e7a9d4f9fe6da23a2f62d1800a574ab17b20e262978e16574ab13756e4709aa. Includes interactive gallery, four paired cameras, replay, real Lab exports, verification logs and docs. Production Skills v2 backed up separately. Tracked sources include editable generators and assets.
* Read [report](docs/P32_REPORT.md), [technical notes](docs/P32_TECHNICAL.md) and [phone guide](docs/P32_OWNER.md). Four generations of regression gates passed on both renderers. 14 valid car/map finishes and both five-lap simulations complete. Rival contacts remain possible. Inspect visibility, controls, traffic and stutter on hardware.
* CLOUD PRODUCTION COMPLETE for this pre-release. READY FOR OWNER VISUAL & DEVICE REVIEW. PRODUCTION APPROVAL PENDING. Request Overtake & Retry JSON, Aurex X1, Port Velora, High, Normal, seed 32. Await device performance, motion, audio, share, thermal and visual review. Update-in-place verification requires a subsequent higher code. Preserve older installations and data. Do not proceed to another phase.

## Phase 3.2.1 — Native Developer Studio
Owner authorized direct Native Dot implementation, no external agent/session. Use branch phase-3.2.1-developer-studio from 89317d0. Version 0.4.3-p321, code 11, same package IDs. See docs/P321_REPORT.md, docs/P321_SCHEMA.md and docs/P321_OWNER.md. Native headless tests are not GLES/Android release evidence. Check exact CI source, APK hashes and prior signer before release; signing remains private and never commit a credential. Do not merge main or start Phase 3.3.

## Phase 3.5 • Wave 1
Integration phase-3.5-racing-city-refinement based on verified 7e2d47f (P34 release code 13, all four branch refs and tag). Private pack verified 10 P34 reports, 30 file hashes. No older report backlog. Baseline matched shots and static counters both renderers, driving windows and 12 grid traces under build/p35. No change to main. Hard/Expert use sampled braking envelope, Easy/Normal and QA path retained. First high pace trial had wall hits. Retuned grip margin, repeat before acceptance. Continuous industrial rails gave 489 spans, 10,269 points, 19/19 hits in inspection-only physics. Pending art, controls, display, release and owner gate. Regenerate ledger after all edits.

### Wave 2 • after d2892bd
Twelve dry grid runs (Hard with 3 starting gaps, Normal/Easy/Expert, both routes) clear of AI rail hits after limiting lateral transitions at speed. Contact still possible. Port has continuous street parcel rails, botanical atlas, original profile-derived static cars, facade strips, shaped furniture, plaza and bridge illumination. Inspector excludes light cones and contact decals. Actual P31 simulation passed including handoff and moving shaft tracking in place of P34's no-lock expectation. Private proof/clean and proof/art are internal tuning outputs. Final capture and signing pending.

### Waves 3–4 • after 6ab4d24
Integrated 60 Hz progressive lever drift, skid ring, manual-priority Auto Gas, per-profile or 30/60/90/120 cap, OS refresh request and asynchronous read in Lab. Tested native GLES2 fixture, 7 chassis drift/recovery, old defaults, new save, six-car cadence, inspector parking and lighthouse. Signed P34 Player APK signer matched the existing owner credential. Next run the full gate with both renderers and 4 unsigned release variants at 0.7.0-p35 code 14. No public release before validation. Never place private production reports or signing credentials in Git.

### Wave 5 • packaging gate after 9daa802
The first CI run passed the runtime tests on both renderers but failed the 16-texture gate. An independent Android export-pack reproduced omission of the new coast atlas and three shaders from the scenes-only export. Added explicit export globs to all four presets and byte checks for every shader plus compiled script and atlas checks. Local export-pack verified. No changes to simulation or rendering source since the matched captures. Never sign the first artifacts.

### Wave 5 • wet surface regression after 77654cd
Packaging and tests succeeded in Actions 52278033697 and local payload verification. Additional two-lap Hard runs with a leading player exposed repeated Bravon rail impacts in Port snow (seed 87). Keep these unsigned test artifacts out of distribution. Reduce the rate of lane changes, reserve acceleration grip and coast near the rail in reduced traction on Port for Hard and Expert. Eight Port runs with seeds 32,55,66,87 on heavy rain and snow reached 28 gates for all six entries without sampled AI rail strikes. Added a 2700-tick snow regression. Dry tuning, both maps' art and inspector captures are unchanged. Rebuild required because this changes the shipped AI.

### Phase 3.5 • owner review checkpoint

- Source and tag **v0.7.0-p35** at **56f8c0e54ddba4864a04934d754264e3ff2399c5** (14). Public pre-release [downloads](https://github.com/datzoncuy/carzon/releases/tag/v0.7.0-p35). Fast-forwarded player/stable and developer/inspection, created release-source/v0.7.0-p35. The integration branch phase-3.5-racing-city-refinement additionally carries the release record. Main remains b36a949 and P34 remains 7e2d47f. No force push or merge.
- Cloud 52279092415 and isolated staging 52288787666 passed. Signing used the existing owner identity privately. All four APKs and both TXT files re-downloaded and SHA-256 matched. Temporary staging workflow at b00aef6 archived as a non-executable example. No APK, key or private report in Git.
- See [report](docs/P35_REPORT.md), [phone guide](docs/P35_OWNER.md), [references](docs/P35_REFERENCES.md) and [ledger](docs/ASSETS_P35.csv). Private SOURCE_003_CODEX_RESULTS contains 10-ID evidence, raw Lab windows, wet and dry traces, video, QA scripts, build verification and links. P34 captures are matched to the same camera poses. No earlier reports were reopened.
- Follow-up requires owner feedback on Hard, tilt, drift, visual acceptance, Android updates, sharing and sustained FPS. Cloud quick P95 worsened in two pairs despite reduced vertices. Compare matched Android JSON before attributing the cost. Watch contact in traffic, foliage overdraw, shadow transitions and the Godot editor resource warning. No physical FPS or final acceptance claimed.
- **STANDBY** at Phase 3.5. No new phase authorized.

## Phase 3.6 • handling checkpoint
Branch phase-3.6-living-world-drift-optimization from 989be3b, APK ancestor 56f8c0e. The pre-change 60 Hz displacement harness showed symmetric but excessive slip caused by converting unsigned steering saturation to motion angle. Replaced with signed course relaxation and rear axle velocity, with separate breakaway, recovery and load pulse state. Same model for human and AI. 1,704 cases each revision, pad peak normal Kairo 26.35→4.18°, Bravon 18.33→3.69°. Drift at 60 km/h dry 18.65–27.01°. P35 suite GLES2 passed, 12 race grids completed. Extreme rail contacts require separate review. Next FX, world, matched proxies, Android QA. No change to signing.

### P36 FX checkpoint
After e91fcc2. Original smoke field and twin exhaust on shared Coach sockets. Isolated GLES2 sample 4 particles, P35 suite still passes. GLES3 close-up confirmed flame center on actual rims. First side recording showed hard cuts at road plane. Added a ground-relative billboard center bound. Recheck both APIs after world changes. No per-puff nodes or dynamic lights. No release yet.

### P36 living world and release candidate
After 14faf7c. Layered wind-driven palm crowns and deciduous leaves on the same sector draw. Added planted bays, marquee and Lake joinery. Split street, parking, facade, ship and village detail bounds without changing simulation. Cached tint updates. Skip dry snow work. Adaptive opt-in pressure ceiling uses the selected profile, independent of high refresh requests. Extended Lab JSON with axle, pool and scene counters. Existing IDs, code 15. A/B camera sweep shows 247,453 vs 258,498 mean submitted vertices on GLES3 with ~2 more draws per view. Not a device FPS claim. P36 tests passed both renderers after centering the mirrored fixture. Recheck final via Actions. No new keys, owner approval pending.

### Phase 3.6 • pre-release published, standby for owner

- Git source 72e4a8dc74343efb3db8b40e77083fd29010b400, staging b784f89. Both edition branches and release-source/v0.8.0-p36 advanced normally from the verified P35 line. Tag v0.8.0-p36 points to the APK source. Main remains b36a949. The documentation commit containing this entry retires the one-time staging workflow. Find it with git log -1 -- CARZON_RECOVERY.md on phase-3.6-living-world-drift-optimization.
- [Release](https://github.com/datzoncuy/carzon/releases/tag/v0.8.0-p36), [draft PR 6](https://github.com/datzoncuy/carzon/pull/6), [CI 52403442406](https://github.com/datzoncuy/carzon/actions/runs/52403442406) and [staging 52404321159](https://github.com/datzoncuy/carzon/actions/runs/52404321159). ARM64 code 15, previous distribution certificate, four unchanged package IDs, no secrets in the repo. Signed APKs plus both integrity files downloaded and matched by SHA-256. No additional builds needed for this checkpoint.
- Read [report](docs/P36_REPORT.md), [acceptance](docs/P36_ACCEPTANCE.md), [owner steps](docs/P36_OWNER.md), [references](docs/P36_REFERENCES.md) and [asset ledger](docs/ASSETS_P36.csv). Godot 3.6.3 only. The private Phase 3.6 production pack has SOURCE_004_CODEX_RESULTS with eight videos, A/B renders, raw handling traces, serialized and shared-run benchmarks, harness, signed packages and source. The Cloud-QA archive has harness/README.md. Do not commit owner screenshots or device JSON.
- Both renderer regression suites passed. Remaining issues include high throttle rail contacts, more draw submissions in some views, GLES2 readback with MSAA in Cloud and a repeated editor import message for a verified unchanged texture. No confirmed GPU gain. Wait for update/save checks, touch and motion input, visual/drift judgment, sharing, thermal and FPS evidence on Android. Do not promote or merge this pre-release without the owner.

## Phase 3.7 A — baseline and physics
Branch phase-3.7-interactive-workshop from 8ebe55c, plan 6774276. Verified 15 current reports, 45 hashes, P36 camera replay, 1368 response probes per build. Signed course peak averaged 16.28° → 18.96° on pad mode 4. Ordinary mode 0–3 beta delta 0. GLES2 P36 suite zero failures. No device result yet. New pooled tyre trails, sustained throttle flame and separate player reserve. Continue with A1 and preview, scenery, test both APIs before any edition promotion. No main changes.

## Phase 3.7 B — physical workshop and preview
A1 uses the street face at warehouse sector 105, a 7.6 × 5 m split opening, bounded approach, workshop orbit, and existing kits store. Initial GLES3 integration test passed seven entry/exit cycles, pause and simulated profile reload. Recheck touch, visibility, obstructions and weather before distribution. Effects checkpoint 82c8ada. All HP observations pending.

## Phase 3.7 C — four ARM64 candidates
Following 35fa30e. Shoreline and temporary umbrellas, moving vents, beacons, turning head, service barriers and pump court, trim and axle sharing. P37 gates incl obstruction, loss of focus and 1191-character report passed GLES3 locally. Release restricted until CI, certificate, gameplay and visual evidence checks. Keep v0.8.0-p36 immutable.

## Phase 3.7 D — input isolation
CI 52424110137 stopped before export on an integer/string comparison in the historic multi-touch test. Scope orbit to showroom and bay, guard synthetic IDs, clear capture on screen changes and return by shortest arc. P21 test rerun on GLES2, zero failures. No artifact from that attempt may be distributed. Matrix probes completed 12 weather/camera cases per renderer.

## Phase 3.7 E — packaging correction
Runtime gates passed on both APIs in run 52424470276 at 723adbd, but the post-export inventory correctly failed. Do not use those artifacts. Local Godot 3.6.3 --export-pack reproduced the absent coast and workshop_art bytecode. Include both explicitly in all four presets. Rechecked all four exports, 145 entries each, no missing script bytecode, loose .gd or tests. No change to gameplay. The distribution archive must match this new source.

## Phase 3.7 F — physical input path
Evidence review of the A1 movie showed actual wheel taps went to steering while direct customization commands worked. Limit the steering zone to driving outside custom state. Exercise the actual HUD wheel rectangle before persisting/loading all seven kits. Retest GLES2 on the real touch path passed locally. Supersede ff35a84 for release, use the source of the final green Actions run with version 16. Original A1 capture is pre-correction.

## Phase 3.7 G — owner testing release, STANDBY

Godot 3.6.3 ARM64, v0.9.0-p37 (16), source 12c8b3ea22c2d3cc12098e24da0ff9b84730a775. Exact tag and fast-forwards of player/stable, developer/inspection and release-source/v0.9.0-p37 verified. No merge to main (b36a949), P36 branch preserved at 8ebe55c. Integration branch phase-3.7-interactive-workshop carries this documentation after the staging commit ff796c6. The one-time staging workflow has been retired. Do not reuse the draft ID or artifacts. No new signing identity or application IDs.

[Pre-release](https://github.com/datzoncuy/carzon/releases/tag/v0.9.0-p37) • [Build](https://github.com/datzoncuy/carzon/actions/runs/52454075918) • [Stage](https://github.com/datzoncuy/carzon/actions/runs/52455013723) • [Report](docs/P37_REPORT.md) • [Owner test](docs/P37_OWNER.md) • [Matrix](docs/P37_ACCEPTANCE.md). 136 ledger hashes, both renderer suites, all four signed APKs and six public download hashes verified. Code and camera evidence refer to actual Godot renders. A1 final movie includes the rim tap correction. Additional 27 bay cases per renderer (repeated entry, Back/reset per stage and blocked-path recovery) passed. Full proof bundle in the owner's Phase 3.7 SOURCE_004_CODEX_RESULTS. Use CARZON-P37-source.zip at 12c8b3e, never the earlier ff35a84 candidate for distribution.

Owner approval PENDING. Confirm Android in-place upgrades, settings/history, touch including Back, A1 persistence, dynamic visuals, contact marks and steering feel after larger drift. Fixed extreme input touched more barriers. Rendered vertex count fell on the matched route but draw calls and software frame time rose. Collect the owner's comparable 20 s Quick Ultra 120 JSON without screen recording, assess temperatures, PSS and frame pacing before further tuning. No device FPS claim. Hold here until owner feedback.

## Phase 3.8 A • 06caecd baseline plan and A1 approach
Branch phase-3.8-coastal-world-vfx-workshop, base 5833d63, prior code 16 and signing ID checked with all four actual APKs. 36 pack files hashed, 19 screenshots and six concepts reviewed, ten reports only. No new phone measurements. Pack and results remain private. P37 baseline GLES2 suite passed. Replace the timed lockout with clearance and positive travel. Local P38 fixtures ran 30 visits per GLES API with real pedal commands, seven models including ten consecutive visits per Kairo and Bravon, zero failures. Retest on integrated district. Evidence in build/p38. Refresh ledger only at integrated build. Continue with VFX, area, detail, weather and release. No device approval yet.

## Phase 3.8 B • coastal integration and cold-start recovery
Integration branch only. First green now restores effects through change("play") without dropping held inputs. The invisible P37 branch was reproduced on llvmpipe. New tests include held pedals, ground contact and the 152-puff pool. P36's old smoke expiry assertion ran at 2.752 s, before the revised 2.93 s dry maximum. Check immediate flame reset and require all particles expired at 3.008 s. P36 now passes both APIs. 30 A1 visits, 12 transition cases and 27 interruption/recovery trials per API passed. All four exported packs reached customization with desktop texture overlays. Do not infer phone GPU results.
Port free-drive only uses a new polygon and obstacle plan. The P37/P38 sampled race ribbon matches (SHA-256 2f5e62770a5c16d34d83c2332b8f6ad2dd30f007eafcc985b4e61d12b7a86d38). P38 district tests include 7 models, left/right and reversals, drifting, main lanes and measured steering. 3 coast sites, all crane warning lenses, stack plumes, A1 and the moving fog layer have rendered evidence. No third-party assets added. Reload the 145-entry ledger via cloud/verify.py. Follow the 25-gate matrix in the private pack and retain the existing certificate. Four 0.10.0-p38 code 17 outputs must clear CI, signing, staging, public download and archive checks. Phone acceptance pending.

## Phase 3.8 C • STANDBY untuk pengujian pemilik

Source APK **8f35081dea54436f693d7d1bb83a90f76c14a5b3**, 0.10.0-p38 (17), Godot 3.6.3 ARM64. Tag v0.10.0-p38, player/stable, developer/inspection dan release-source/v0.10.0-p38 menunjuk source yang sama. Branch integrasi phase-3.8-coastal-world-vfx-workshop menyimpan dokumentasi akhir setelah staging 01f3d50. Workflow staging sudah dipindah ke contoh nonaktif. Main tetap b36a949. Jangan menggunakan kembali ID draf, delta atau artefak sementara. Tidak ada kunci baru. Keempat ID dan sertifikat dari 3.7 dipertahankan.

[Prarilis](https://github.com/datzoncuy/carzon/releases/tag/v0.10.0-p38) · [Build](https://github.com/datzoncuy/carzon/actions/runs/52632753483) · [Staging](https://github.com/datzoncuy/carzon/actions/runs/52634093370) · [Laporan](docs/P38_REPORT.md) · [Matriks](docs/P38_ACCEPTANCE.md) · [Benchmark](docs/P38_PERFORMANCE.md) · [Uji HP](docs/P38_OWNER.md).

Regresi Cloud lulus. Empat APK terverifikasi dengan skema v1/v2/v3 dan satu sertifikat. Enam berkas publik diunduh ulang dan hash cocok. Arsip pemilik SOURCE_004_CODEX_RESULTS pada pack Phase 3.8 menyimpan source, 6 video, 4 ZIP bukti, laporan, ledger dan panduan. Untuk melanjutkan gunakan tag atau CARZON-P38-source.zip dan checkpoint ini. Tidak perlu mengulang build maupun memulai fase baru.

22 PASS pada cakupan Cloud, G02 dan G20 PARTIAL, G24 PENDING. Uji pertama sesudah membuka aplikasi tanpa jeda atau membuka grafis harus memeriksa api dan drift. Empat dari 28 kombinasi awal di bawah 95% saat nyala tumbuh. Pada 84 pasangan kamera, rata-rata draw naik 8,46%, vertex 2,94%, heap 1,64%. Kumpulkan JSON Quick 20 detik pada HP dalam kondisi sebanding, nilai tampilan, panas, update data dan kontrol A1. Tidak ada persetujuan pemilik atau klaim FPS Android.

## Phase 3.9 W0 / authorized, in progress
Branch phase-3.9-vehicle-identity-ui-verdant-vale from c126ac3, APK source 8f35081 (code 17, tag v0.10.0-p38). Main stays b36a949. P39 owner ZIP SHA-256 318744a03760650c1fd94b324593579464d44ee9ab21085e5527923f0934fc09, member digests checked, five owner views and five design boards reviewed privately. Four previous APKs verified against existing certificate ab3e59dabff8ba3134adbf2c427290f2fb57c375b26647e97d6cb6e58df2d7a7. Reserve 0.11.0-p39 (18). Work spans sound, cabin and parts, interface, closed Vale route and live finish. Keep original IDs, signed update path, player saves, both editions, world features and coherent opt-in resolution. No traffic expansion, replay or points. Acceptance via owner matrix G01–G32. No Android performance claims from Cloud.

### P39 W1–W5 integration snapshot
The working branch now has original combustion and tire loops (tools/powertrain39.py), contact and afterfire mixer, camera-independent routing, rendered part and route atlases, parameterized cabin, presets, new controller/layout and photo paths, rolling selection, distance-based Vale and continued driving across the finish. Three-map finish boundaries, carousel and photo smoke ran on both software APIs. Final QA including reset penalties, handling, visual fit, thermal/performance, APK inventory and distribution is open. Do not publish this checkpoint. Continue with W6/W7 and docs in the approved P39 results folder. Temporary captures stay outside git.

### W6 candidate after 009b755
Finalized loaded suspension contact, seat pose, live standings and chase camera arc. Photo temporarily uses single-sample readback on GLES2 and restores AA. Included catalog and cabin explicitly after the Linux pack inventory identified missing dependencies. Added 16-sector Vale QA coverage and Lab Free Drive. Local 3.6.3 boundary fixtures both renderers and audio mixer passed. Build requested on the isolated branch. Signing, public re-download checks, Drive handoff and on-device review remain separate gates.

### P39 W6–W7 • 0.11.0-p39 (18) • Prarilis siap ditinjau

APK source and tag v0.11.0-p39 at 5120517e4a6b9235717eb8a511fb2286025188fe. player/stable, developer/inspection and release-source/v0.11.0-p39 point to the same commit. The phase-3.9-vehicle-identity-ui-verdant-vale branch retains the release documentation. Main unchanged at b36a949. P38 retained. Do not rebuild, re-sign, republish or change the certificate for this handoff.

- [Release and checksums](https://github.com/datzoncuy/carzon/releases/tag/v0.11.0-p39) · [CI](https://github.com/datzoncuy/carzon/actions/runs/52714973588) · [Asset staging](https://github.com/datzoncuy/carzon/actions/runs/52765608258). Single-use staging workflow retired at 4c2f84e. Four original ARM64 IDs, original certificate, signature v1/v2/v3. Public re-fetch of all six assets matched. No signing secret in repository or evidence.
- [Owner archive](https://drive.google.com/drive/folders/1W76SqWgVFuCFxLr26ukYiGg7OvwMxNZW) contains INDEX.md, exact source, four APKs, hashes, signature proof, three recordings, benchmark data, screenshots, QA, ledger and checkpoint. See docs/P39_REPORT.md, docs/P39_PERFORMANCE.md and docs/P39_OWNER.md. The index records the documentation commit separately from APK source.
- Cloud scope 29 PASS, 2 PARTIAL (G09 Android photo destination, G29 performance), G30 pending physical review. G17 forced neon rail warning resolved against actual asphalt triangles, see cars/README.md. Legacy geometry and Ultra frame times need on-device review. No Android performance or final acceptance claim.
- Next input is the owner's phone report after installing the same edition and renderer over P38. Check one short Vale run, settings and mods, audio, photo, controller and live results. Remain on standby. Phase 4.0 is not authorized.

### P40 W0 • 0.12.0-p40 (19) • phase-4.0-stance-ui-verdant

Baseline a9bfa9e, APK 5120517, main b36a949. Remote refs, previous signed APK hashes and permanent certificate ab3e59dabff8ba3134adbf2c427290f2fb57c375b26647e97d6cb6e58df2d7a7 verified. Owner production ZIP d1680cdaed09baa0ff3948a038117e5b1daa367622469ded896fc94d8f6cddf0 and 76 entries verified. Read 15 owner images, ten report triples with source ZIP, eight photo references, PRD, workflow, skill and 32 acceptance gates. Private evidence in build/p40/proof. Frozen P39 game in build/p40/private/baseline. Ten original inspector poses recorded before Vale edits. Preserve carousel and road. Rebuild the release ledger only after review of all staged project files. Private owner evidence and keys stay outside Git. No release authorization until critical tests pass.

### P40 W1–W3 • checkpoint integrasi

Simpan perubahan pada phase-4.0-stance-ui-verdant. Skema 3 dua as, fader, UI siku, tapak neon satu permukaan dan lingkungan Vale dalam integrasi. G16 jalur, grid dan uji balap 1/2/3/5 putaran Vale, Free Drive dua arah, 256 uji batas per API serta balapan 1/3/5 dan Free Drive kedua peta lama lulus di Cloud. Uji terpisah lampu malam pada tujuh kendaraan lulus di kedua API. Perbandingan beban lengkap, pengujian migrasi, HUD, kesesuaian seluruh lokasi Vale dan regresi kandidat akhir masih berlangsung. Jangan merilis dari checkpoint ini. Data pembanding, 10 pose dan pengukuran mentah tersimpan di build/p40/proof.

### P40 W4 • validasi dan perbaikan kompatibilitas

Integrasi f13bb04, revisi geometri dan UI cc03a30. Proyek bersih menunggu ekspor paket sebelum tes pada d01e2b3, 53 hasil impor lengkap. Pengujian P32 mendeteksi perintah lama untuk tinggi hanya menulis satu ID sebelum dimuat ulang. Kini melalui katalog yang menyiapkan kedua sumbu sebelum penyimpanan. Tes P32 asli tanpa pengurangan pemeriksaan lulus lokal. Konten visual, aksi carousel dan geometri lintasan tidak berubah oleh koreksi ini. Tunggu job [apk] pada commit ini. Lanjutkan dari artefak terverifikasi, gunakan identitas P39 dan periksa ulang semua gerbang sebelum publikasi. Bukti privat dan handoff di folder 1OpNWCK34-NYNLApPfRPmF_pIBAbk2Ssw.

### Phase 4.0 • W5–W6 • 0.12.0-p40 (19) • menunggu pengujian HP

Sumber APK, tag v0.12.0-p40, release-source/v0.12.0-p40, player/stable dan developer/inspection menunjuk 256f896578b7fb317e775546bce7c64080e09c08. Branch integrasi phase-4.0-stance-ui-verdant menyertakan koreksi alat 016d2e2, staging 8fc69a7 dan dokumen akhir. Main tetap b36a949. P39 tetap tersedia. Untuk memeriksa ulang sumber game, bandingkan direktori argent21 antara tag dan branch integrasi. Gunakan branch integrasi untuk checker baru.

- [Prarilis](https://github.com/datzoncuy/carzon/releases/tag/v0.12.0-p40) memuat 4 APK dan 2 bukti. Semua enam unduhan publik cocok SHA-256. Setiap APK ditandatangani v1/v2/v3 menggunakan sertifikat P39 yang sama. Jangan membuat kunci pengganti, mengunggah berkas privat atau mengulang build yang telah selesai.
- [Build 52951812638](https://github.com/datzoncuy/carzon/actions/runs/52951812638) menghasilkan seluruh APK setelah regresi runtime lulus. Status merah berasal dari pemeriksa ledger usang. [Verifikasi ulang 52953081234](https://github.com/datzoncuy/carzon/actions/runs/52953081234) lulus untuk empat artefak yang sama dengan pemeriksa P40. [Staging 52953328340](https://github.com/datzoncuy/carzon/actions/runs/52953328340) lulus. Kedua workflow sekali pakai diarsipkan sebagai contoh di docs.
- Lihat docs/P40_REPORT.md, P40_MATRIX.md dan JSON, P40_PERFORMANCE.md, P40_OWNER.md dan ASSETS_P40.csv. [Arsip privat](https://drive.google.com/drive/folders/1OpNWCK34-NYNLApPfRPmF_pIBAbk2Ssw) memuat INDEX.md beserta hash, ukuran dan ID Drive, arsip sumber dari commit APK, paket, video, pengukuran, laporan dan bukti pengujian. Patch alat dan log verifikasi dalam P40-Validation.zip.
- G01–G19 dan VV-01–10 lulus di cloud. G20–22, uji Infinix, kenyamanan dan keputusan pemilik masih PENDING. Bandingkan neon OFF/ON tanpa mengganti kondisi, cek migrasi, touch, ekspor PNG/ZIP dan detail Vale. Tunggu laporan Owner. Tidak ada pekerjaan tahap berikutnya yang disetujui.
