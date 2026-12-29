# CARZON 3.6 · Living World, Drift Feel & Advanced Optimization

**0.8.0-p36 (15) • QA Cloud selesai • penerimaan perangkat tertunda**

[Pre-release dan berkas verifikasi](https://github.com/datzoncuy/carzon/releases/tag/v0.8.0-p36) · [Panduan instalasi dan uji HP](P36_OWNER.md) · [Perubahan](https://github.com/datzoncuy/carzon/pull/6) · [Regresi dan build](https://github.com/datzoncuy/carzon/actions/runs/52403442406) · [Distribusi](https://github.com/datzoncuy/carzon/actions/runs/52404321159)

## Rantai produksi

Source P35 56f8c0e, checkpoint 989be3b, penanganan arah e91fcc2, efek 14faf7c, source APK 72e4a8dc74343efb3db8b40e77083fd29010b400 dan staging b784f89. Tag v0.8.0-p36, player/stable, developer/inspection serta release-source/v0.8.0-p36 menunjuk source APK yang sama. Integrasi di phase-3.6-living-world-drift-optimization. Main tetap b36a949. Perubahan dokumentasi dan pemindahan workflow sekali pakai setelah build tidak perlu dikompilasi kembali.

Godot 3.6.3 stable a3378686f, ARM64, min SDK 21 dan target SDK 36, runner Linux standar. Kunci distribusi permanen milik pemilik proyek tetap digunakan di workspace privat. Seperti pada P35, cloud/configure.py membuat identitas debug sekali pakai untuk validasi preset editor di runner sementara. Ekspor CI tanpa signature. Keempat paket distribusi ditandatangani hanya oleh sertifikat lama. Fingerprint SHA-256 adalah `ab3e59dabff8ba3134adbf2c427290f2fb57c375b26647e97d6cb6e58df2d7a7`. Verifikasi v1/v2/v3, satu penanda tangan, CRC, zipalign, dua pustaka ARM64 dengan ELF PT_LOAD minimal 16 KiB, 240 entri asli tidak berubah, tanpa permission Android tambahan. Semua aset rilis diunduh ulang dan dicocokkan dengan SHA-256. Tidak ada perubahan skema simpan. Pembaruan lintas edisi atau renderer tidak berbagi sandbox.

## HND-01, HND-02, HND-03 dan DRF-01

Input HUD melewati Driver.apply, Race.step dan Vehicle.step tiap 1/60 detik. VisualPose menginterpolasi tampilan yang digunakan Coach dan kamera. Sudut beta dihitung dari perpindahan dunia setelah setiap langkah dengan atan2 dari komponen ke kanan dan maju relatif terhadap bodi. Positif setir memutar ke kiri. Positif beta berarti lintasan di kanan hidung kendaraan. Pisahkan kontak dan mundur saat menafsirkan sudut.

P35 menggunakan besar selisih antara permintaan kemudi dan yaw yang tersedia untuk menentukan sudut gerak. Ketika kemudi jenuh, batas untuk Kairo dan Bravon mencapai 0,46 dan 0,32 rad meskipun rem tangan lepas. Hasil cermin simetris. Bukti menunjukkan masalah pada respons selip terhadap saturasi setir. Gambar diam tidak cukup untuk mengidentifikasi seluruh keadaan HP.

P36 memisahkan sudut kecil ketika ban mencengkeram dari kehilangan traksi belakang. Sudut mengikuti selisih laju yaw dan arah lintasan dengan pemulihan bergantung pada grip, massa, model, arah dan countersteer. Vektor kecepatan ini menggerakkan posisi. Kecepatan lateral gandar belakang mencakup rotasi pada setengah wheelbase. Pemulihan, tumbukan dan reset diuji terpisah. Ini model sepeda sederhana dengan batas stabilitas, tanpa simulasi ban laboratorium empat titik.

| Model | Maks normal P35 | Maks normal P36 | Drift P36 saat mulai 60 km/jam |
|---|---:|---:|---:|
| Vanta R | 7,45° | 2,41° | 23,35° |
| Elara GT | 13,75° | 3,12° | 19,56° |
| Nivra S | 5,16° | 1,99° | 19,35° |
| Aurex X1 | 6,87° | 2,27° | 21,44° |
| Kairo DRS | 26,35° | 4,18° | 27,01° |
| Ravex RS | 4,87° | 1,91° | 18,65° |
| Bravon V8 | 18,33° | 3,69° | 21,15° |

Maks normal merupakan puncak absolut pada pad tanpa pagar untuk 30/50/60/90 km/jam, empat kondisi permukaan, tap, tahan dan pembalikan. Drift memakai satu skenario kering mode 4. Nilai akhir beta dalam skenario ini kurang dari 0,001° untuk semua model. Setiap revisi menghasilkan 1.704 kasus dan 255.600 sampel, termasuk kedua map. Uji tambahan di koridor Port menggabungkan 49/57/62 km/jam, 4 tingkat assist, kedua transmisi, dua arah dan empat permukaan. Tanpa assist, seluruh 336 percobaan per revisi bebas kontak. Dengan assist, sebagian input keras tetap mengenai pembatas, turun dari 64 ke 47 kasus dari 1.008. Auto Gas tidak mengemudi atau mengerem untuk pemain. Uji ekstrem gas tinggi mode 3 pada bagian lain juga dapat menghasilkan kontak berulang. Tidak ada jaminan terhadap semua manuver.

Pada rekaman salju Chase dengan start 57 km/jam dan Auto Gas OFF, puncak Kairo turun dari 25,52° menjadi 3,29°, Bravon dari 17,35° menjadi 2,97°. Keempat pasangan rekaman salju dan kering bebas kontak. Uji batas drift menunjukkan tiga skenario menyentuh pembatas ketika koreksi terlalu pendek. Kelima pengambilan ulang dengan ruang awal dan durasi koreksi yang disesuaikan selesai tanpa benturan. Kedua rangkaian disimpan.

## FX-01 dan FX-02

- effects.gd mengisi dua MultiMesh pada kedua renderer. Partikel berasal dari posisi roda belakang ±0,883 m, 1,34 m di belakang pusat. Kecepatan selip, gas, gerak, kondisi permukaan, tinggi pegas dan tabrakan menyaring emisi. Gerak angin dan sedikit momentum dipertahankan di ruang dunia. Hujan memperpendek umur dan melembutkan semprotan. Salju memberi warna serbuk dingin. Partikel berhenti pada reset dan habis bertahap saat traksi kembali.
- Jejak pemain memakai 144 segmen daur ulang, lebar dan warna mengikuti selip serta cuaca. Skid tidak mengubah jalan, checkpoint atau grip. Tidak ada simulasi karet permanen.
- Coach.outlet menjadi sumber yang sama bagi bibir knalpot dan semburan. Di ruang bodi, Y 0,249 m, arah +Z, X ±0,624 m kecuali Nivra ±0,132 m. Urutan Z dalam meter untuk tujuh model di atas adalah 2,289 / 2,411 / 2,178 / 2,373 / 2,260 / 2,454 / 2,519. Dua bidang meruncing dan inti melintang per lubang. Ada variasi nyala awal, pembebanan dan RPM, pergantian gigi serta pelepasan gas. Efek berakhir saat diam, jauh atau tidak terlihat. Kendaraan parkir tidak memiliki pemancar.
- Uji beban malam memakai enam kendaraan dengan masukan terprogram, siklus reset per detik, 3.600 langkah, cerah lalu hujan deras dan salju. Render disampel 300 kali selama 60 detik simulasi per API. Puncak 112 partikel dan 12 lubang aktif. Maksimum lampu lingkungan 4 pada GLES3 dan 0 pada GLES2. Efek menambah nol lampu. Puncak vertex 619.194 / 501.156 dan draw 126 / 124. Interval sampel median 193,8 / 291,1 ms dengan overhead penjadwalan Cloud. Memori statis rata-rata 25 sampel awal dan akhir berbeda kurang dari 4 KiB. Ini belum menjadi uji ketahanan memori di HP. Saat kapasitas penuh, slot lama digunakan kembali. Overdraw GPU belum terukur.

## ENV-01, ENV-02, VIS-01 dan OPT-01

- Port Velora memiliki 130 pohon melalui coastal_tree, 16 kelapa besar, 27 palma kompak dan 87 pohon berdaun lebar. Ada 15 titik tanam baru dibanding loop P35. Tajuk memiliki 28 atau 23 pelepah lengkung dalam beberapa tingkat, masing-masing dengan pasangan anak daun pada tekstur transparan. Bentuk mengikuti usia, berat dan puntiran. Tajuk lebar menggunakan cabang bertingkat, rumpun samping dan enam daun jatuh per pohon yang dihitung shader. Angin bertambah sesuai hujan dan salju. Collision tetap statis.
- Tambahan detail kanopi pintu masuk, bingkai, pegangan, panel pintu, daun jendela dan ambang. Bayangan, kabut, lampu, animasi crane, gondola dan pelacakan mercusuar yang sudah ada dipertahankan. Tidak ada perubahan geometri lintasan.
- Pisahkan detail jalan, fasad, area parkir, rigging kapal dan kelompok desa agar frustum Godot dapat mengabaikan kelompok di luar kamera. Tetap gunakan LOD berjarak dengan hysteresis, margin gerak daun dan shadow caster tersendiri. Buang segitiga degenerat dan duplikasi bumper parkir, hindari sampel es saat kering dan pembaruan tint yang identik. Tidak ada pemotongan AI atau fisika berdasarkan arah kamera. Tidak ada occlusion bake baru.
- Batas FPS tidak mengubah profil. Penurunan skala tetap memerlukan opsi adaptif. Tekanan adaptif memakai minimum antara cap pilihan dan target profil. Lab mencatat puncak objek, kelompok aktif, partikel, kecepatan lateral belakang dan lubang aktif. Statistik renderer diambil berkala sehingga kejadian singkat dapat terlewat.

## Bukti performa dan batas

Pada tur 12 sudut identik, vertex rata-rata GLES3 berubah dari 258.498 ke 247.453 dan GLES2 dari 193.290 ke 186.340. Draw rata-rata naik dari 39,4 ke 41,3 dan 32,9 ke 34,8. Untuk tangkapan perbandingan GLES2, MSAA viewport dimatikan di kedua versi sesuai fallback inspeksi karena readback hitam di Cloud. Kebijakan gameplay Ultra GLES2 tetap MSAA 2×.

Pada 42 pose Port, empat kamera dan pembalikan pandangan, setiap cap 60 dan 120 menghasilkan vertex dan draw identik dalam versi yang sama. Resolusi tetap 2000 × 900, FXAA aktif dan bayangan aktif pada Ultra GLES3. Posisi kamera sama, variasi komponen arah maksimum sekitar 0,000001. Rata-rata vertex 560.927 → 544.493 dan draw 72,6 → 75,1. Waktu sampel 123,94 → 124,05 ms serta pembaruan tampilan 0,52 → 0,64 ms. Alokasi tekstur bertambah 786.432 byte. Tidak ada bukti percepatan menyeluruh dari tur ini.

Quick memakai 5 detik pemanasan, 20 detik pengukuran, 6 mobil, Aurex X1, Normal, seed 32, siang cerah, Chase, Standar, tanpa adaptif. 15 sesi per versi mencakup kedua API dan tiga pengulangan profil utama. Perekaman visual paralel membebani beberapa sesi. Semua hasil dipertahankan. Lima pasangan tambahan dijalankan bergantian tanpa produksi video. Tabel ini hanya untuk llvmpipe, satu pasangan per pengaturan.

| Map dan cap GLES3 | FPS P35 | FPS P36 | P95 P35 → P36 dalam ms |
|---|---:|---:|---:|
| Port Ultra 60 | 7,73 | 9,27 | 165,59 → 131,51 |
| Port Ultra 120 | 7,01 | 8,17 | 173,59 → 145,96 |
| Port Medium 120 | 11,65 | 16,87 | 115,56 → 73,72 |
| Port High 60 | 8,63 | 9,92 | 148,86 → 114,68 |
| Lake High 60 | 8,70 | 9,15 | 136,66 → 126,66 |

Durasi nyata yang sama tidak menjamin posisi lintasan yang sama pada software renderer yang tertinggal dari laju simulasi. Gunakan tur pose untuk perbandingan geometri. Angka ini tidak memprediksi FPS Android. CPU/GPU, batas termal jangka panjang, kelancaran pada 60/90/120 Hz dan kenyamanan sentuhan menunggu data perangkat.

## Aset dan pemulihan

Lihat [ledger 129 entri](ASSETS_P36.csv), [referensi](P36_REFERENCES.md), [matriks QA](P36_ACCEPTANCE.md) dan [checkpoint](../CARZON_RECOVERY.md). CI mencatat konflik pemuatan path aerial_grass_rock-Diffuse.jpg saat impor editor yang juga muncul di P35 serta peringatan Vector2.clamped lama. Audit keempat APK mengonfirmasi seluruh 16 tekstur lama, termasuk grass rock, identik byte demi byte dengan edisi P35 terkait. Dua tekstur baru ikut terkirim. Tidak ada kegagalan skrip atau kompilasi shader yang terdeteksi oleh gate. Pertahankan pesan impor ini sebagai isu pemeliharaan.
