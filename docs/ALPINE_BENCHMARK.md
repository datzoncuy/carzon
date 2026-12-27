# CARZON 2.1 • Validasi HOT 60 Pro

26 Desember 2026 • Lake Argent • 0.3.5-p21 (6) • debug ARM64 • Godot 3.6.3

## Metode dan bukti

- Infinix HOT 60 Pro, Android API 36, Mali-G57 MC2. Hasil ini hanya untuk ponsel yang diuji. Tidak ada informasi pribadi, nomor seri atau tangkapan aplikasi lain di laporan. Pengambilan melalui viewport internal aplikasi berukuran 2400 × 1080. Pengukuran dilakukan lewat USB, tanpa mengubah setelan termal atau refresh rate sistem.
- Hash kedua base.apk pada perangkat diverifikasi terhadap berkas lokal sebelum uji. Cold start yang dilaporkan Android untuk aktivitas CARZON adalah 1.273 ms pada GLES2 dan 736 ms pada GLES3. Satu pengamatan per paket, belum termasuk semua biaya saat pemain mulai berinteraksi.
- Setiap tier menjalankan Vanta R dan lawan AI, 5 detik pemanasan kemudian sekurangnya 36 detik pencatatan. Kamera pembanding dikunci pada tick fisika 150, sekitar 2,500 detik setelah start, di posisi (128.76445, 20.980383, -15.106399). Pergerakan daun dan permukaan air berbasis waktu nyata. Cuplikan arsip Phase 2 diambil sekitar 2,5 detik dengan selisih beberapa tick. Bandingkan lewat build/p21/review-04.html.
- metrics.gd mengukur selang antarpanggilan _process dengan jam monoton. FPS = n dibagi waktu terukur. Median dan persentil ke-95 dihitung dari durasi semua selang. Stutter dihitung untuk setiap selang melebihi 50 ms. Tidak ada frame awal saat mengambil PNG di dalam sampel. Ini mengukur frame aplikasi, tanpa pengukuran GPU terpisah, SurfaceFlinger atau latensi sentuh ke layar.
- Skala 3D tetap di sesi T, Y dan B. Profil biasa dapat memakai skala adaptif. Opsi adaptif milik pemain disimpan lalu dikembalikan setelah benchmark. Tanda FXAA dan MSAA di JSON menunjukkan pengaturan viewport, bukan jaminan implementasi driver.
- Status termal adalah angka layanan sistem. Suhu yang tersedia berasal dari sensor baterai dalam persepuluh derajat Celsius. PSS dan RSS diambil dari proses CARZON, bukan dari seluruh HP. Nilai sesaat tidak menjamin bahwa lonjakan di antara pembacaan terukur. Pengujian tidak memberi kesimpulan tentang kebocoran memori jangka panjang.

## Hasil profil

| API | Profil | Internal | Batas | Frame | Detik | FPS | Median ms | p95 ms | Maks ms | >50 ms | Lap |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| GLES3 | Legacy | 1200 × 540 | 30 | 1081 | 36.037 | 30.00 | 33.133 | 36.637 | 46.886 | 0 | 1 |
| GLES3 | Low | 1400 × 630 | 30 | 1081 | 36.034 | 30.00 | 33.181 | 36.557 | 45.622 | 0 | 1 |
| GLES3 | Medium | 1500 × 675 | 60 | 2161 | 36.015 | 60.00 | 16.673 | 18.120 | 26.393 | 0 | 1 |
| GLES3 | High | 1700 × 765 | 60 | 2140 | 36.005 | 59.44 | 16.831 | 18.284 | 41.372 | 0 | 1 |
| GLES3 | Ultra | 2000 × 900 | 60 | 1761 | 36.011 | 48.90 | 20.317 | 22.745 | 38.429 | 0 | 1 |
| GLES2 | Legacy | 1200 × 540 | 30 | 1080 | 36.003 | 30.00 | 33.494 | 36.440 | 51.702 | 1 | 1 |
| GLES2 | Low | 1400 × 630 | 30 | 1081 | 36.031 | 30.00 | 33.090 | 36.689 | 40.344 | 0 | 1 |
| GLES2 | Medium | 1500 × 675 | 60 | 2161 | 36.016 | 60.00 | 16.641 | 18.216 | 36.448 | 0 | 1 |
| GLES2 | High | 1700 × 765 | 60 | 2161 | 36.015 | 60.00 | 16.646 | 18.192 | 22.811 | 0 | 1 |
| GLES2 | Ultra | 2000 × 900 | 60 | 2160 | 36.001 | 60.00 | 16.674 | 18.037 | 30.850 | 0 | 1 |

Semua tier menyelesaikan satu lap serta mencatat nol hit dan kontak. Satu interval 51,702 ms terjadi pada GLES2 Legacy. Tidak ada interval di atas 50 ms pada sembilan pengukuran profil lainnya. Satu kejadian tersebut tidak cukup untuk menentukan penyebabnya. Dalam uji singkat GLES2 Ultra mencapai 60,00 FPS tanpa pencahayaan dinamis dan efek lengkap GLES3. Angka antarrenderer juga dipengaruhi urutan, suhu dan kondisi sistem. Baterai saat sampel pertama 39,4 °C untuk GLES3 serta 33,8 °C untuk GLES2. Tidak ada uji ketahanan kedua di GLES2. Ini bukan bukti dukungan perangkat lama.

Semua profil dibandingkan pada sudut yang sama di aplikasi. Pada gambar GLES2, bayangan arah lebih sederhana dan tepi kendaraan pada profil awal lebih bergerigi. Bukti tambahan diperoleh dari layar garasi, lintasan, pengaturan dan hasil akhir. Berkas ram-thermal.csv memuat sampel untuk kedua renderer. Pencatatan profil diambil sekitar 10 detik sejak permulaan masing-masing tier termasuk pemanasan, disusul sampel sesudah sesi.

## Ketahanan GLES3 High

Hasil utama pada revisi yang diserahkan. Sesi selesai dengan penanda **soak DONE** dan satu baris JSON yang sesuai. Durasi efektif 600,006575 detik setelah pemanasan 5 detik.

| Ukuran | Hasil |
| --- | ---: |
| Resolusi 3D tetap / keluaran | 1700 × 765 / 2400 × 1080 |
| Interval terukur | 35.621 |
| Rata-rata | 59,37 FPS |
| Interval minimum / median | 5,613 / 16,821 ms |
| p95 / terburuk | 18,367 / 41,632 ms |
| Interval > 50 ms | 0 |
| Lap selesai / kontak AI / benturan | 18 / 0 / 0 |
| PSS saat pengukuran | 452,37–526,30 MiB |
| RSS tertinggi yang disampel | 637,40 MiB |
| Suhu baterai awal / tertinggi / sesudah | 39,9 / 41,6 / 38,5 °C |
| Status termal yang tersampel | 1 |

Pada sesi panjang ini tidak terlihat penghentian, kehilangan fokus atau crash. Statistik tidak memastikan 60 FPS terkunci setiap saat. Frame terburuk melebihi anggaran 33,33 ms untuk 30 FPS. Tidak ada data frame mentah tersimpan untuk menghitung 1% low atau jumlah selang 33,33–50 ms. Tidak ada klaim kepastian terhadap semua perangkat atau kondisi penggunaan. Sampel terakhir di garasi setelah sesi selesai dipisahkan dari rentang PSS saat berkendara.

| Posisi uji | Jam lokal | PSS KiB | RSS KiB | Swap PSS KiB | Baterai °C | Status |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| High +10 s | 17:58:41 | 538931 | 652695 | 26243 | 39.9 | 1 |
| High +65 s | 17:59:36 | 479803 | 568111 | 51120 | 40.1 | 1 |
| High +125 s | 18:00:36 | 483859 | 571483 | 51396 | 40.5 | 1 |
| High +185 s | 18:01:36 | 471114 | 558575 | 51392 | 40.7 | 1 |
| High +245 s | 18:02:36 | 463222 | 549967 | 52112 | 40.9 | 1 |
| High +306 s | 18:03:37 | 467674 | 554419 | 52112 | 41.1 | 1 |
| High +366 s | 18:04:37 | 473757 | 560447 | 52100 | 41.5 | 1 |
| High +425 s | 18:05:36 | 478301 | 564991 | 52100 | 41.6 | 1 |
| High +485 s | 18:06:36 | 471787 | 558171 | 52103 | 41.1 | 1 |
| High +545 s | 18:07:36 | 475367 | 561759 | 52055 | 39.6 | 1 |
| Sesudah uji | 18:08:42 | 459316 | 545727 | 52043 | 38.5 | 1 |

Berkas build/p21/r04/GLES3-soak.json mencatat hasil akhir dan validation-soak.txt memuat pembacaan aplikasi selama pengujian. Waktu relatif termasuk pemanasan. Angka PSS tidak mencakup seluruh memori GPU secara terpisah.

## Uji beban GLES3

| API | Profil | Internal | Batas | Frame | Detik | FPS | Median ms | p95 ms | Maks ms | >50 ms | Lap |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| GLES3 | High | 1700 × 765 | 120 | 900 | 15.016 | 59.94 | 16.651 | 19.252 | 22.336 | 0 | 0 |
| GLES3 | Ultra | 2000 × 900 | 120 | 739 | 15.012 | 49.23 | 20.154 | 22.867 | 25.361 | 0 | 0 |

Mengangkat batas aplikasi ke 120 FPS memberi 59,94 FPS pada High dan 49,23 pada Ultra. Tiap sampel memakai 15 detik sesudah 5 detik pemanasan, tidak mencakup putaran penuh. Jalur ini tidak memaksa mode layar 120 Hz. Sisa kapasitas GPU, pembatas panel atau komponen yang paling membebani belum dapat dipisahkan. High dipilih untuk uji panjang karena menghadirkan material dan bayangan tambahan dengan laju mendekati 60 FPS. Ultra dapat dipilih bila ketajaman lebih penting daripada 60 FPS.

## Perbandingan visual

| Indikator | Phase 2 | Phase 2.1 R04 |
| --- | --- | --- |
| Dasar gambar Legacy | 800 × 360 | 1200 × 540 dengan filter dan FXAA GLES3 |
| Dataran jauh | Pegunungan pucat, bidang salju dominan | Panorama Alpen bertekstur, bukit 3D, salju di puncak dan warna atmosfer |
| Jalan | Marka tipis dan lereng seragam | Tekstur agregat, garis dua lajur dan bahu, relief serta variasi penggunaan |
| Mobil | Dua desain awal | Bentuk kabin berbeda, gril, ventilasi, cat, spion, pelek, lampu dan kaca tembus pandang |
| Vegetasi | Deretan pohon berulang | Atlas alfa, beragam warna, angin, kelompok pohon tepi danau dan LOD |
| Keterbatasan | Latar dan bahan sederhana | Pohon masih bisa terlihat sebagai kartu datar, tebing dekat kurang kompleks, pantulan tidak mencakup semua objek dinamis, tepi halus masih berkilau |

Sebelum menetapkan R04, hasil langsung dari R03 memperlihatkan aspal terlalu gelap. Untuk membandingkan bagian jalan yang sama, tools/audit_alpine_screen.py membaca petak x 1460–1719, y 780–929 di PNG asli. Skala abu-abu 8 bit ini mengukur nilai piksel, bukan luminansi fisik layar.

| Profil | R03 rata-rata | R04 rata-rata | Standar deviasi R04 |
| --- | ---: | ---: | ---: |
| Legacy | 72,3 | 72,3 | 8,5 |
| Low | 72,2 | 72,2 | 9,4 |
| Medium | 20,2 | 83,6 | 11,5 |
| High | 20,4 | 83,6 | 12,8 |
| Ultra | 21,0 | 83,9 | 15,9 |

Inspeksi menunjukkan tekstur aspal dan interior mobil terbaca kembali. Legacy dan Low tetap lebih lunak. High dan Ultra menyimpan detail yang lebih baik pada marka, agregat dan kontur kendaraan. Beberapa pohon dan batas air dapat terlihat kaku. Kesamaan adegan pembanding tidak membuktikan semua sudut lintasan memiliki kualitas seragam. Pada gambar garasi sudut orbit dapat sedikit berbeda. Belum ada persetujuan visual untuk produksi akhir.

## Balapan, kontrol dan audio

- Aplikasi terpasang melalui pembaruan, tanpa menghapus data. Vanta R di GLES2 menolak lompatan checkpoint, lalu menyelesaikan lap otomatis dalam 33,267 detik. Elara GT di GLES3 High menyelesaikan lap otomatis dalam 32,650 detik. Keduanya melewati tujuh checkpoint dan finis tanpa penalti. Lawan mencapai gerbang ketujuh saat pemain finis. Pengujian lokal terpisah membuktikan AI dapat finis saat pemain diam.
- Input sentuh sintetis melalui ADB di layar CARZON memulai balapan ulang. HUD memperlihatkan 52 km/jam setelah GAS. Uji belok dengan CAM mengubah sudut pandang. Mobil menyentuh pembatas dan melambat. Pembacaan kecepatan bertanda pada dua jeda dan satu reset berturut-turut 3,91, −5,68 dan −3,91 m/s. Ada 10 hit selama uji kontrol yang sengaja menyentuh pembatas. Hit dapat terhitung beberapa kali pada kontak berkelanjutan. Ini sesi terpisah dari benchmark tanpa benturan.
- Jeda, lanjut, pengereman ke mundur, pemulihan ke gerbang awal dengan penalti dua detik, kembali ke garasi dan pilihan grafis High lalu Ultra terverifikasi. Rekor lama Elara GT 37,250 detik tetap ditampilkan setelah catatan otomatis 32,650 detik. Perangkat dikembalikan ke pilihan awal Elara GT Ultra. Tidak ada penilaian ergonomi manusia atau pengukuran latensi sentuhan multitouch fisik.
- Tes lokal memeriksa dua sentuhan bersamaan, pergantian kamera, lepasnya kontrol ketika jeda, reset di CP3, putaran arah terbalik, pemotongan jalur di luar jalan, pemisahan tabrakan dan 160 skenario pembatas per mobil. Setelah dua detik akselerasi sintetis, Vanta R mencapai 13,59 m/s dan Elara GT 17,05 m/s. Pengereman hingga ambang 0,05 m/s memerlukan 61 dan 90 tick. Empat viewport lokal 900 × 675, 1280 × 720, 1280 × 576 dan 1440 × 600 lulus pemeriksaan batas serta tumpang-tindih tombol. Uji skala memulihkan 0,70 menjadi 1,00. Simulasi kehilangan fokus membatalkan sesi pengukuran sesuai rancangan.
- Berkas CARZON-Lake-Argent-Android-R04.mp4 adalah 748 frame dari viewport HP pada langkah simulasi tetap. Tiga tick per frame, H.264 960 × 432 20 FPS, audio AAC, 37,400 detik. Dekode seluruh video dan inspeksi sampel gambar serta audio dilakukan. Hash data frame mentah sama sebelum dan sesudah transfer. File mentah drive2104.frames berukuran 491.247.772 byte tersimpan di data privat CARZON Alpine GL3 dan di laptop. Tidak disertakan dalam ZIP tinjauan.
- SFX direkonstruksi dari RPM, gigi, throttle, selip, kecepatan serta isyarat pada CSV. Puncak campuran sebelum AAC −8,63 dBFS, tanpa pemotongan dalam proses campur. Sampel audio akselerasi terdengar sintetis dengan rentang warna suara terbatas. Tidak ada rekaman speaker fisik atau mikrofon, sehingga keluaran speaker HP, latensi audio perangkat, penilaian pemain dan kualitas pada volume berbeda belum terukur.

## Status penerimaan

| Aspek | Status |
| --- | --- |
| Ekspor dan instalasi ARM64 serta peluncuran dua APK | Lulus pada HOT 60 Pro |
| Balapan, AI, checkpoint, restart dan konfigurasi | Lulus untuk skenario di atas |
| Ketahanan GLES3 High selama 600 detik | Lulus pada satu perangkat |
| Target 60 FPS pada Ultra GLES3 | Tidak tercapai pada resolusi tetap dalam uji pendek |
| Visual produksi akhir | Menunggu evaluasi pemilik |
| ARMv7, ponsel lama, kelas bawah dan flagship lain | Belum tervalidasi |

Rekomendasi saat ini adalah mempertahankan Godot 3.6.3 dan GLES3 High pada HOT 60 Pro. Gunakan Medium jika ingin menurunkan beban sistem. GLES2 tetap tersedia untuk evaluasi kompatibilitas. Hasil di atas tidak cukup untuk mengganti engine atau mengklaim keunggulan atas Godot 4. Tidak ada migrasi, publikasi, commit, push atau pekerjaan Phase 3.

## Batas bukti dan tindak lanjut

- Salinan awal satu gambar GLES2-race.png terdahulu tidak dapat didekode. Berkas itu dipertahankan lokal, dikecualikan dari pengiriman dan diganti dalam galeri dengan tangkapan baru yang dicek hash. Pengujian resmi memakai nama revisi dan paket terpisah. Dua jeda pada pemantauan fokus awal terjadi pada R03. Sesi B R04 ditandai DONE oleh aplikasi.
- Tinjau gerakan vegetasi, sambungan panel dan roda, batas bukit jauh, pantulan lokal, perilaku benturan berulang, serta suara mesin sebelum menyetujui arah produksi. Perbandingan interaktif menyediakan sumber PNG langsung. Hasil render desktop tidak dipakai untuk menyatakan performa Android.
- Bukti pengujian di build/p21/r04 meliputi JSON, CSV RAM dan suhu, cuplikan log CARZON tersaring, tangkapan dalam aplikasi dan telemetri. Flat shading masih terlihat di sebagian interior, pembatas dan pepohonan. Air memakai pantulan panorama. Tidak ada refleksi kendaraan lain di bodi maupun interaksi air langsung. Cuaca dan pencahayaan hanya diuji dalam satu kondisi.
