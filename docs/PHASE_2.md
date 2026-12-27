# Lake Argent • Phase 2

**Hasil akhir berada di Checkpoint 05.** Revisi 02 siap ditinjau di HOT 60 Pro. Lihat [hasil pengukuran revisi 01](ARGENT_BENCHMARK.md), [panduan pengoperasian](ARGENT_RUNBOOK.md) dan [daftar aset](ASSETS_P2.csv). Status persetujuan visual dan penerimaan Project Owner masih terbuka.

Authorized scope: two original vehicles, garage, a single closed loop, start and results, ordered sector validation, one opponent if viable, safe offline persistence, improved materials and two renderer paths. No additional worlds, migration, installation, commit, push or Phase 3.

Test plan: desktop simulation and visual inspection, Android debug export and ABI checks, A01–A11 on the authorized HOT 60 Pro, profile samples and at least 10 minutes of sustained racing. Save performance evidence without identifiers. Distinguish automated runs from human input. Risks: managed RAM, GLES3 shader cost, USB interruption, state recovery and legacy coverage. Roll back by exiting the new application and returning to the unmodified Phase 1 project. Keep local assets private until publication is approved.

## Checkpoint 01 • 26 Desember 2026, pemulihan

Repo PUBLIC main masih tanpa commit. 16 dokumen cocok dengan manifest dan isi ZIP. Checksum APK lama cocok. File tersisa di build/p2 hanya dua perantara font, tidak ada build atau log P2. Source yang ditemukan: race.gd, coach.gd, vehicle.gd, dua shader kendaraan, profile.gd, jalan, material, audio dasar, preset, dan tools/build-argent.ps1. Belum tervalidasi. main.tscn belum memiliki main.gd, UI dan tes belum dibuat. Lanjutkan integrasi, landmark, audio, QA desktop dan HP. Jangan ubah hasil P0/P1.

## Checkpoint 02 • Integrasi

main.gd terhubung ke garage, input, AI, lap, HUD, preset, SFX dan ukur jeda antarframe. Uji awal Godot 3.6.3 GLES2 desktop di RTX 2050 menyelesaikan kedua lap otomatis tanpa penalti (33,267 dan 32,650 detik). Waktu simulasi, bukan hasil HP. ADB terdeteksi kembali. Pemeriksaan gambar pertama memperlihatkan mobil di belakang panel, garis pagar bertumpuk dan normal degenerat. Koreksi telah diterapkan bersama revisi hidung mobil, pelek dan rumput. Berikutnya uji ulang dua renderer, build terpisah dan ukur di HP.

## Checkpoint 03 • APK 01 dan perangkat

Tes sebelum ekspor lolos pada GLES2 dan GLES3. Untuk menghindari tes menggantung jika preload gagal, tools/build-argent.ps1 kini memeriksa parse main.gd lebih dahulu. Kedua paket 0.3.0-p2 (1) ditandatangani debug, ARM64, min 21 target 36, landscape, tanpa izin internet. APK masing-masing 19.462.483 byte, arsip dan hash di build/, daftar 33 aset, file runtime dan lisensi di ASSETS_P2.csv. Keduanya terpasang di HOT 60 Pro. Android menolak kueri lintas profil saat pengecekan paket, tidak ada percobaan mengakses profil tersebut lagi. Cold start GLES2 am start -W 1349 ms. Pengujian fisik GLES2 Legacy sampai High sudah menghasilkan sampel. Selesaikan Ultra, kendali dan simpan/muat, bandingkan GLES3 dan jalankan soak. Render video melalui slice/tests/demo.gd sedang berjalan.

## Checkpoint 04 • 12.33 waktu laptop

Kedua paket 01 menyelesaikan seluruh profil masing-masing 40 detik, di luar 5 detik awal. Data di build/p2/phone-GLES{2,3}-profiles.json dan sepuluh screenshot. Satu interval >50 ms pada GLES3 Legacy, tidak ada di sembilan sampel lain. GLES3 High menjalankan sesi 600 detik mulai 12.30.25. Pembalap manual Vanta R 35,500 detik vs CPU 35,350, finis 8/8 dan retry tercatat. ADB sempat terputus saat lap otomatis terpisah sebelum pengguna kembali mengizinkan sesi tanpa sentuhan. Simpan keluaran hasil dan retry baru.

Uji baru handling.gd lulus 160 skenario benturan per model, rem, reset CP3, arah terbalik, kontak dan keluar batas. viewport.gd lulus 900×675, 1280×720, 1280×576, 1440×600 dan adaptif 70–100%. Pemeriksaan visual mendeteksi bodi terpotong di 4:3. Framing diperbaiki, diuji ulang dan gambar sebelum/sesudah disimpan. Sumber 01 dibekukan di build/p2/source-01.zip. Revisi 02 memakai batas FOV lebar di garasi dan saat balapan layar sempit, memperluas gradien UI, serta versi Android 0.3.1-p2 (2). Rasio HP 20:9 tidak melewati cabang sudut pandang baru. Uji statistik 01 tetap harus diberi label 01. Video 01 terverifikasi, 1.309 frame H.264 + AAC, 43,63 detik.

## Catatan produksi dan perubahan dari P1

- Aplikasi terpisah di `slice/`, dua model mobil orisinal dengan dua LOD dan shader cat serta kaca. Geometri berbasis penampang, kabin, rem, pelek dan detail aerodinamika. Model berbagi sebagian struktur. Tidak ada instalasi Blender.
- Balapan satu putaran Lake Argent dengan tujuh checkpoint, satu AI, penghitung waktu, klasemen, penalti, hasil dan balap ulang. Pengaturan dan rekor lokal terpisah per paket. Kamera, input sentuh, model grip, pengereman, respons suspensi, audio mesin, perubahan gigi serta isyarat gerbang diintegrasikan.
- Kontur tambahan, pondok, pohon dan semak, tepian berbatu, buih, lapisan salju dan kabut. GLES3 Medium ke atas menambahkan bayangan dinamis pada aspal dan material berlapis. Variasi detail di lima tier dijelaskan di [runbook](ARGENT_RUNBOOK.md).
- [Daftar aset dan lisensi](ASSETS_P2.csv) mencakup aset asli dan materi yang dipakai ulang dari [P1](ASSETS_P1.csv). Barlow SemiBold dan Barlow Condensed Bold Italic dari The Barlow Project Authors dipakai tanpa modifikasi di bawah OFL 1.1. Teks OFL, lisensi MIT Godot serta pemberitahuan komponen disertakan di APK. Tidak ada musik, aset pabrikan, layanan berbayar atau paket eksternal lain. Alat lokal Python, Pillow dan FFmpeg dicatat di P1 dan tidak dikemas dalam game. Hak rilis karya asli tetap memerlukan keputusan pemilik.

## Matriks verifikasi

| Gate | Pengamatan dan bukti |
|---|---|
| A01 | Kedua APK debug 01 terpasang dan diluncurkan di HOT 60 Pro. READY 2400×1080, landscape. Cold start tercatat di [benchmark](ARGENT_BENCHMARK.md). |
| A02 | Input layar via ADB, satu lap manual yang terekam game dan sepuluh sampel. Satu interval 51,059 ms di Legacy GLES3. Tidak ada pengukuran latency jari-ke-panel. |
| A03 | Kembali ke layar utama saat aktif menjeda balapan. Hot resume 128 ms, menu jeda tampil. Cold relaunch kedua GLES2 756 ms. Bukti phone-resume.png dan phone-reloaded.png. |
| A04 | Input gas, belok dan rem melalui ADB. Saat jeda 7,20 m/s, kemudian −6,04 m/s sebelum reset. Dua sentuhan serentak disimulasikan oleh check.gd. Uji desktop gas dua detik Vanta R 13,59 m/s, Elara GT 17,05 m/s. Pengereman dari kecepatan tersebut 61 dan 90 tick, sehingga ini bukan perbandingan dari kecepatan awal identik. |
| A05 | Pagar membatasi kendaraan saat didorong terus ke tepi. Dua reset di HP mengembalikan mobil dengan total penalti 4 detik. Pada 320 percobaan desktop sentuhan berulang mungkin terjadi, pusat mobil tetap dalam 4,32 m lateral. |
| A06 | Sesi manual terdeteksi sebagai auto False, finis 35,500 vs AI 35,350, kedua pembalap melewati 8 gerbang termasuk finis, lalu restart. Sesi benchmark memakai input otomatis dan tidak mengubah rekor. |
| A07 | Objek uji di HP menolak lompatan ilegal dan mempertahankan gerbang nol. Desktop menolak jalur di luar batas, putaran terbalik dan memvalidasi reset CP3 beserta penalti 2 detik hingga finis. Tidak ada klaim anticheat. |
| A08 | Di HP Elara GT, High, audio OFF dan adaptif ON bertahan setelah proses dihentikan dan dijalankan lagi. Bukti phone-settings.png dan phone-reloaded-settings.png. |
| A09 | Sepuluh capture profil. Tidak ditemukan shader gagal atau tekstur hilang pada sampel. Empat WAV PCM mono 22.050 Hz masing-masing 44.100 sampel. Puncak penjumlahan absolut dengan gain maksimum dan nada gerbang sekitar 21.141 dari 32.767 sebelum interpolasi. Campuran video mencapai −8,81 dBFS sebelum AAC. Kualitas dengar speaker HP, clipping sesudah perangkat memproses audio dan keseimbangan subjektif belum divalidasi. |
| A10 | Hasil sesi berulang dilaporkan tersendiri pada bagian akhir. |
| A11 | Tanpa izin jaringan di manifest. Kedua paket meluncurkan permainan, memuat aset, menyimpan pengaturan dan menyelesaikan balapan lokal tanpa login. Tidak mengubah pengaturan konektivitas sistem. |
| A12–A14 | Uji perangkat lain, signing produksi dan penerbitan belum masuk lingkup. Build debug tetap lokal. |

### Reproduksi dan artefak

Dua revisi lokal tanpa commit. Android minSdk 21 dan targetSdk 36. Ukuran setiap APK 19.462.483 byte. Apksigner v1/v2/v3 dan pemeriksaan zipalign lulus. File berada di build/, checksum terpisah di samping APK. Sumber permainan, preset, aset dan alat reproduksi disimpan dalam build/p2/source-01.zip dan source-02.zip. SHA-256 APK sebagai berikut.

| Paket | Revisi 01 • 0.3.0-p2 | Revisi 02 • 0.3.1-p2 |
|---|---|---|
| org.carzon.argent | `d830494f2087dce5a9207ce579f9e0c1a91a9e8fed842d1e10f653052af9c28d` | `2db9e71bb17b1473f3a11ceba760de338f8e683c9edec8066b26332a95483388` |
| org.carzon.argent3 | `c77ebf98e229d386e5149950366f888ee86ab2bb1caf5abf0947c6282452e5ae` | `e12752fc2713fff643688e92e3a06fdf438a9958774fffec485342ec7f3d4a8f` |

Bukti presentasi di build/p2/. Video CARZON-Argent-P2.mp4 merupakan render offline Godot revisi 01 dengan SFX direkonstruksi dari telemetri, 1540 × 846 termasuk satu baris padding, 30 fps. Audio dan gambar masing-masing 43,633 detik. Pemeriksaan ffprobe dan dekode ffmpeg lulus. Halaman review.html membutuhkan struktur direktori lokal. Gambar lama P1 tetap di build/p1/.

## Checkpoint 05 • Penyerahan lokal, 26 Desember 2026 pukul 12.42

**Status teknis pada HOT 60 Pro memenuhi sasaran uji. Gate Phase 2 tetap terbuka untuk penilaian Project Owner.** [Benchmark](ARGENT_BENCHMARK.md) mencatat 600,009 detik setelah pemanasan, 18 lap termasuk pemanasan, 60,002 FPS, p95 17,975 ms, maksimum 36,207 ms, tanpa interval >50 ms pada GLES3 High revisi 01. Total PSS teramati 378,9–461,9 MiB dan status termal 0 pada titik sampel. A10 selesai. Sesi profil bukan pengujian ketahanan terpisah per profil.

Kedua hash 01 cocok dengan APK terpasang. Pembaruan lokal ke revisi 02 untuk kedua paket berhasil dan hash terpasang kembali cocok. Aktivitas GLES2 dan GLES3 dibuka dari kondisi dingin dalam 1.206 dan 739 ms menurut am start -W. Keduanya menampilkan garasi. Rekor manual Vanta R 35,500 detik masih ada di GLES2 setelah pembaruan. Di GLES3 High 02 Elara GT menyelesaikan uji otomatis 32,650 detik dengan 7/7 checkpoint tanpa penalti, dua kali perubahan kamera, hasil, balap ulang, jeda dan kembali ke garasi. Buktinya r02-vanta.png, r02-elara.png, r02-count.png, r02-race.png, r02-hill.png, r02-lake.png, r02-cp.png, r02-results.png, r02-retry.png dan r02-garage.png. Rangkaian 10 profil dan sesi 10 menit tidak diulang pada revisi 02. Gambar 4:3 sebelum dan sesudah terdapat di ratio-900x675-garage.png serta r02-900x675-garage.png dari desktop.

### Keputusan dan roadmap

Pertahankan Godot 3.6.3 Standard. Gunakan **CARZON Argent GL3 High** untuk evaluasi visual pada HOT 60 Pro. Simpan **CARZON Argent GLES2** sebagai jalur kompatibilitas yang masih perlu diuji di perangkat lain. Nama aplikasi GLES2 di peluncur adalah CARZON Argent. Kedua nama paket mempunyai simpanan terpisah. Rekomendasi ini tidak memperluas cakupan dukungan perangkat. Kualitas gameplay dasar sudah dapat ditinjau, sedangkan status visual belum production-ready.

Tinjauan pemilik yang masih dibutuhkan mencakup kemudi saat disentuh, kualitas suara speaker, keterbacaan HUD, karakter mobil, detail lanskap dan pencahayaan. Catatan visual utama berupa siluet mobil yang masih mirip, trim dan interior sederhana, bayangan tepi kasar, tanaman dengan bidang silang berulang, panorama gunung yang terlihat lunak dan pantulan lingkungan statis. Keterbatasan sistem mencakup perkiraan sisa jarak, AI satu jalur dengan penghindaran sederhana, dan belum ada uji HP entry-level, ARMv7, perangkat ES2 murni atau perangkat lain. Prioritas evaluasi berikutnya di P2 adalah meninjau bukti tersebut, kemudian menguji ulang build yang dipilih pemilik pada perangkat sasaran sebelum memperluas produksi aset.

Rp0. Pemeriksaan API GitHub baca-saja menunjukkan datzoncuy/carzon PUBLIC pada main. Source tanpa commit, tidak ada push, publikasi, perubahan pemilik, perubahan visibility, migrasi engine atau Phase 3. Dokumen pack termasuk PLANS.md tetap asli. Bagian ini menjadi pembaruan roadmap dan riwayat lokal. Seluruh hasil P0 dan P1 dipertahankan.
