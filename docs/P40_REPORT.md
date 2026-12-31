# CARZON Phase 4.0 • Handoff untuk pengujian Owner

**0.12.0-p40 (19) • Android ARM64 • Godot 3.6.3 Stable • Prarilis.** Dari 32 kriteria, 29 lulus dalam cakupan cloud. Ketiga pemeriksaan perangkat G20, G21 dan G22 serta persetujuan produksi masih menunggu Owner. Perubahan terbatas pada empat pekerjaan Phase 4.0. Tidak ada perubahan pada main, animasi pemilihan kendaraan, AI atau rute.

[Prarilis](https://github.com/datzoncuy/carzon/releases/tag/v0.12.0-p40) · [Kode 256f896](https://github.com/datzoncuy/carzon/commit/256f896578b7fb317e775546bce7c64080e09c08) · [Build](https://github.com/datzoncuy/carzon/actions/runs/52951812638) · [Verifikasi ulang](https://github.com/datzoncuy/carzon/actions/runs/52953081234) · [Penempatan APK](https://github.com/datzoncuy/carzon/actions/runs/52953328340) · [Drive privat](https://drive.google.com/drive/folders/1OpNWCK34-NYNLApPfRPmF_pIBAbk2Ssw)

[Panduan HP](P40_OWNER.md) · [Matriks](P40_MATRIX.md) · [Data matriks](P40_MATRIX.json) · [Pengukuran](P40_PERFORMANCE.md) · [Sumber aset](ASSETS_P40.csv)

## Apa yang berubah

**001 · Tinggi bodi dan zoom.** Dua fader depan dan belakang berfungsi di Customize dan A1. Mobil diperbarui langsung tanpa mengganti instans pada setiap gerakan. Angka permintaan dan koreksi aktual dibedakan. Batas bergantung panjang mobil, kit, diagonal dan kompresi. Skema 3 membaca posisi lama sebagai dua nilai identik dan menyimpan setelah sentuhan terakhir dilepas. Zoom tiap tampilan memakai satu penggeser vertikal. Tombol ukuran di editor kontrol tetap ada.

**002 · Antarmuka.** Tombol bersudut siku dengan garis tipis dan sambungan diagonal memakai area tekan yang diuji pada batas piksel. Customize dan Putar 45° seukuran. Pengaturan memakai panel transparan layar penuh, kategori, sorotan dan tab sesi saat jeda. UI, foto, HUD, hasil, Lab, galeri, kontrol dan alat inspeksi memakai gaya yang sama. Enam ukuran dari 640 × 360 hingga 2000 × 900 diperiksa, termasuk 21:9 dan area aman simulasi. Terdapat 190 PNG baru, 70 pembanding P39 dan 71.300 pemeriksaan termasuk pengulangan. Enam kegagalan navigasi galeri/velg pada fixture lama 800 × 450 tidak berulang di P40.

**003 · Neon.** Masker buatan sendiri menggabungkan sinar dan bayangan dalam satu permukaan. Tidak ada tambahan draw saat dinyalakan di tiga skenario. Pada pengukuran terpisah mobil saja teramati dua stall di kedua keadaan P40. Pengukuran dunia penuh dibatasi rasterisasi software, seluruh interval rilis di atas 50 ms. Pengaruh pada HP dan penyebab stutter Android belum dapat disimpulkan.

**004 · Verdant Vale.** Sungai, tepian dan jeram disambungkan di area jembatan. Lereng mendapat tumbuhan berlapis, rumput bergerak dan batu. Tujuh tipe bangunan membentuk kelompok pertanian dengan jalur pejalan kaki dan halaman. Sebanyak 20 bangunan, 1.324 batu, 9.768 rumpun dan 1.093 kelompok vegetasi dipilah dalam 32 zona. Median vertex sepuluh kamera GLES3 naik dari 116.139 menjadi 161.001. Rumput bersilang bisa terlihat dari sudut inspeksi sangat tinggi. Semua aset baru berasal dari kode atau generator orisinal. Foto pemilik dan referensi hanya dipakai untuk perancangan.

## Bukti dan cakupan

- ZIP produksi 48.599.560 byte, SHA-256 d1680cdaed09baa0ff3948a038117e5b1daa367622469ded896fc94d8f6cddf0. Seluruh 76 entri manifest cocok. Tinjauan mencakup 15 gambar Owner, 10 paket laporan dengan pose serta 8 foto referensi. Baseline 5120517, handoff a9bfa9e, main b36a949. Sumber game untuk pengambilan gambar cc03a30. Selisih akhir pada kode game hanya penerapan katalog untuk perintah modifikasi lama, terpisah dari render. Pengujian CI memakai commit sumber APK di atas.
- Pada setiap renderer, 14.385 pose dan 5.040 pose bahu jalan menunjukkan celah minimum 20,016 mm terhadap model jalan dan 26,783 mm pada sampel bahu. Posisi kontak ban terhadap segitiga aspal render memiliki selisih −10,592 hingga +12,831 mm, dalam toleransi 15 mm. Posisi setiap kombinasi di luar sampel belum diverifikasi. Migrasi dan pemulihan diuji 3.805 kali per renderer dengan data sintetis dan berkas lama buatan P39.
- Semua 10 pasang pose untuk setiap API memakai transformasi Inspector yang sama pada 2000 × 900, FOV 70°, siang cerah, Ultra tetap. Selisih terhadap JSON asli maksimal 0,000008°. Fase angin dan air dapat berbeda. Rute terukur 5.407,490 m dengan 16 checkpoint. Pada setiap renderer, enam pembalap menuntaskan total 66 putaran dan 1.056 lintasan checkpoint dalam uji 1/2/3/5 putaran. Uji pagar 256 kali, Free Drive dua arah dan pengujian peta lama 1/3/5 putaran. Rincian setiap lokasi beserta ID ada di matriks.
- Tes awal menemukan penetrasi ujung bodi pada marka, perbedaan pembulatan pada sambungan tombol dan ketidakcocokan penyimpanan dari perintah tinggi lama. Koreksi diuji tanpa melonggarkan pemeriksaan. Proses impor bersih kini menunggu ekspor paket dan memeriksa 53 hasil. Dua percobaan impor terdahulu berhenti sebelum tes, percobaan berikutnya mengungkap kegagalan P32. Tidak ada APK dari percobaan tersebut yang digunakan. Job 52951812638 mengekspor empat paket lalu gagal pada pemeriksa akhir yang masih menunjuk ledger P39. Koreksi 016d2e2 menggunakan ledger P40 dan memeriksa masker tambahan 128 × 256. Job terpisah 52953081234 lulus pada keempat artefak asli tanpa build ulang. Arsip sumber dan ledger di Drive mengikuti commit APK. Patch pemeriksa ada di proof/qa/verification.patch dan branch integrasi.
- Pemeriksaan konten sesudah signing menggunakan skrip terkompilasi dari tiap APK, dua sesi terpisah per varian pada Godot X11, tekstur S3TC desktop sebagai pelengkap. Pilihan mobil, neon, kit, depan −48 dan belakang +33 mm, Vale dan akses Studio diuji. Prosedur ini tidak menjalankan Android, API termal atau input fisik.
- Video Vale memakai gameplay yang dirender langsung dengan pengemudi otomatis, enam mobil di GLES2 896 × 448 dan audio bus game. P39 merekam 94 gambar selama 13,12 detik dan P40 merekam 124 gambar selama 22,06 detik. Encoder mengulangi frame mengikuti timestamp. Laju video 30 fps bukan pengukuran performa. Demo garasi memakai input internal tanpa audio. Video 10 lokasi menyandingkan tangkapan layar, tanpa gerak kamera buatan.

## Verifikasi unduhan

Keempat paket memakai satu sertifikat permanen P39, skema v1/v2/v3, SDK minimum 21, target 36, ARM64, non-debug, tanpa izin tambahan. Pemeriksaan mencakup kesesuaian muatan sebelum dan sesudah signing, integritas ZIP, ELF serta alignment. Semua enam berkas rilis diunduh lagi dan diverifikasi.

Sidik jari SHA-256 sertifikat publik `ab3e59dabff8ba3134adbf2c427290f2fb57c375b26647e97d6cb6e58df2d7a7`

|Berkas|Byte|SHA-256|
|---|---:|---|
|[CARZON-P40-DEVELOPER-GLES2-arm64.apk](https://github.com/datzoncuy/carzon/releases/download/v0.12.0-p40/CARZON-P40-DEVELOPER-GLES2-arm64.apk)|32825189|`33cbe7a3c1ce35e426b788803f1d9219d8c647b889be8fea47e2f2bb2e3ab98a`|
|[CARZON-P40-DEVELOPER-GLES3-arm64.apk](https://github.com/datzoncuy/carzon/releases/download/v0.12.0-p40/CARZON-P40-DEVELOPER-GLES3-arm64.apk)|32825189|`2511845ac125873e476a272ba447d72480a4a0e3ba81fc5394fbcb27cb2611a3`|
|[CARZON-P40-PLAYER-GLES2-arm64.apk](https://github.com/datzoncuy/carzon/releases/download/v0.12.0-p40/CARZON-P40-PLAYER-GLES2-arm64.apk)|32825189|`c9782b20f6ce972de39bb1d4022a7ddee43327bc42bf4f04c13ca50c9b6a3763`|
|[CARZON-P40-PLAYER-GLES3-arm64.apk](https://github.com/datzoncuy/carzon/releases/download/v0.12.0-p40/CARZON-P40-PLAYER-GLES3-arm64.apk)|32825189|`1b32d3a18cf6fc97b06c6a7c3533af24ec2c22d3e9610526f20d676dcbf11c74`|
|[SHA256SUMS.txt](https://github.com/datzoncuy/carzon/releases/download/v0.12.0-p40/SHA256SUMS.txt)|406|`680de92747debd6b005c3852684b62414b98f46dbab74665c483e477ecf01d9d`|
|[SIGNING_VERIFICATION.txt](https://github.com/datzoncuy/carzon/releases/download/v0.12.0-p40/SIGNING_VERIFICATION.txt)|1166|`7ab760eeafa2becd2b0f6f313b186f3d16a8a1e30c49b9f22b5c31acd8851691`|

## Arsip dan langkah berikutnya

Buka INDEX.md di folder hasil privat. Ekstrak kedua arsip Vale dan kedua arsip UI bersama untuk menyatukan bukti sebelum dan sesudah. P40-Stance.zip berisi pengujian kontak, migrasi dan matriks tujuh mobil. P40-Validation.zip berisi data neon mentah, ringkasan CI, skrip pengujian, log rute dan pemeriksaan unduhan. Kode dan aset editable ada di CARZON-P40-source.zip.

Lanjutkan dengan pembaruan varian yang sama di HP. Pertahankan data lama. Kirim laporan berpasangan, hasil pemeriksaan penyimpanan, audio dan sentuhan serta gambar masalah jika ada. Rilis tetap berstatus uji sampai persetujuan Owner.
