# CARZON 3.8 • Matriks hasil pengujian

Penilaian atas source 8f35081 dan bukti pengembangan 3.8. PASS berlaku pada kasus Cloud yang disebut di barisnya. PARTIAL menandai batas hasil yang tetap perlu dicatat. Pengujian fisik oleh pemilik belum dilakukan untuk 3.8.

|Gate|Status|Hasil yang dapat diperiksa|
|---|---|---|
|G00|PASS|36 hash pack cocok. 19 tangkapan pemilik dan 6 konsep untuk 10 laporan diperiksa. Basis 5833d63 dan APK 12c8b3e. Tidak mengulang backlog lama.|
|G01|PASS|Phase 3.7 menyembunyikan kedua lapisan saat transisi. Jeda saja memulihkannya. Setelah perbaikan, 2 skenario × 3 proses × 2 API tampil tanpa ganti preset.|
|G02|PARTIAL|28 kombinasi unik, 8 ulangan. Dua api tampak 734/748 sampel sejak syarat awal, 734/735 sejak pertama tampak, keterlambatan sampai 200 ms. Empat kasus di bawah 95% saat awal nyala dihitung. Jejak bertambah dalam 0–14 tick. Cuaca basah bisa mencampur semprotan dengan asap.|
|G03|PASS|Pasangan api 308/308 sampel drift. Gas, lepas, berhenti, mundur, empat kamera, sudut luar dan posisi ujung pipa diuji. Auto Gas selama drift hanya menambah tampilan.|
|G04|PASS|Kedua roda belakang tanpa kontak menghasilkan nol partikel. Uji 794 emisi memakai ulang 152 slot. Cakupan dan durasi jejak diukur setelah kamera berhenti. Saat diam asap masih dapat menutupi bagian mobil.|
|G05|PASS|Tiga tampilan atas sebelum/sesudah dan inspeksi tambahan. Hash CSV 896 sampel jalur Race identik.|
|G06|PASS|Tujuh mobil melalui dua arah dan keluar. Radius belok 5,56–7,57 m pada 4 m/s. Kairo dan Bravon melampaui 3,2 putaran drift per arah tanpa benturan dengan kemudi uji.|
|G07|PASS|14 perjalanan per API melalui dua petak, mundur dan keluar. Sasaran terpusat di antara marka pada uji akhir. Survei terpisah 2.103 sinar tanpa lubang.|
|G08|PASS|14 perjalanan tiap API mencapai pintu dengan galat samping <0,29 m dan kembali. Tiga akses tertutup dalam Race. Seed 87, kelima AI Hard dan pemain mencapai 14 gerbang dengan waktu identik P37 dan P38 di GLES2.|
|G09|PASS|13 pasangan gambar area pantai, lampu dan asap. Tiga lokasi pantai dipotret ulang dari atas, rendah dan sisi lain. Sudut beton tetap lebih tegas daripada konsep.|
|G10|PASS|9.408 titik tumbukan dan 56 tampilan hujan malam per API, termasuk kedua ujung jembatan. Pada dua fondasi, sinar balik mengonfirmasi dinding di belakangnya. Penelusuran siang 320 sudut GLES3.|
|G11|PASS|11 crane, 33 lensa, 2 jarak dan 2 waktu. Semua 132 sampel per API menunjukkan piksel merah, hingga 138,3 m.|
|G12|PASS|21 mulut silo dalam 7 kelompok, 42/42 per API memberikan selisih piksel terhadap kontrol tanpa uap. Uji siang dan malam.|
|G13|PASS|Empat desain roda, profil ban, alat, mesin dan komponen baru. Lima sudut dinding dan 12 sudut orbit perbandingan. Persetujuan estetika menunggu pemilik.|
|G14|PASS|Per API, 7 mobil × 2 batas zoom × 72 sudut = 1.008 pose A1. 56 gambar sampel. Posisi mobil tetap dan mata kamera di dalam batas. Zoom dekat dapat memotong bodi.|
|G15|PASS|30 kunjungan per renderer. 10 pada Kairo dan 10 pada Bravon, masing-masing 2 pada model lain. Pintu kembali terbuka setelah maju, tidak terpicu sendiri ketika diam atau mundur. Velg dibaca kembali.|
|G16|PASS|12 skenario transisi dan 27 percobaan tambahan per API, termasuk kehilangan fokus, pemulihan, Kembali, reset dan jalur terhalang.|
|G17|PASS|Port dan Lake siang/malam. 24 perbandingan kontrol dengan lapisan kabut disembunyikan, perubahan piksel 15,31–31,03% termasuk animasi lain. Lihat video untuk gerak sebenarnya.|
|G18|PASS|Kedua renderer, empat kamera, rotasi, kondisi awal, jeda dan 2.700 tick cuaca dinamis tiap skenario. Kabut hilang saat kondisi cerah. Satu draw tambahan pada kontrol.|
|G19|PASS|[Build dan regresi](https://github.com/datzoncuy/carzon/actions/runs/52632753483) lulus. P21–38 termasuk P321 Store, P33 ZIP, P34 runtime, P35–38, FX, distrik pada dua API. Handling, viewport, Lab dan ekspor tambahan sesuai cloud/build.sh. Worker merespons 10.000 polling sintetis.|
|G20|PARTIAL|8 Quick selesai dan 84 pasangan pose cocok. Biaya tambahan terukur, termasuk kenaikan rata-rata draw 8,46% dan vertex 2,94%. Batas FPS lebih tinggi mempertahankan resolusi. Pengujian performa GPU HP masih terbuka.|
|G21|PASS|145 entri aset dan 16 berkas Master Pack dalam repo terverifikasi. Karya prosedural, tanpa aset berbayar atau data privat di Git.|
|G22|PASS|4 APK ARM64, 4 ID tetap, 16 → 17, satu sertifikat yang sama. Uji CRC, isi, SHA-256, manifest, ELF 16 KiB dan v1/v2/v3 lulus. Satu diagnostik duplikasi impor tekstur diperiksa ulang di semua APK.|
|G23|PASS|[Prarilis](https://github.com/datzoncuy/carzon/releases/tag/v0.10.0-p38), [staging](https://github.com/datzoncuy/carzon/actions/runs/52634093370). Enam aset publik diunduh ulang dengan SHA-256 cocok. Arsip sumber, video dan bukti terpisah di SOURCE_004_CODEX_RESULTS milik pemilik.|
|G24|PENDING|[Uji Android](P38_OWNER.md) di Infinix HOT 60 Pro, pembaruan data, sentuhan, kualitas visual, suhu, performa dan persetujuan pemilik.|

## Batas pengukuran

G02 menggunakan ambang empat piksel per pipa di 480 × 240. Pada empat pengulangan tambahan di 960 × 480 dengan build terintegrasi, Nivra S GLES2 terbaca 22/24 saat fase tumbuh dihitung. Ravex RS dan Bravon V8 GLES2 masing-masing 24/25. Ravex RS GLES3 25/25. Sejak pasangan api pertama tampak, semua 95/95 sampel ulangan ini terbaca. Hasil tambahan tidak menggantikan pengukuran awal.

G19 mencatat satu pesan importir Godot terkait sumber tekstur aerial_grass_rock-Diffuse.jpg yang sudah dimuat. Empat APK terverifikasi memuat data GDST ETC 1024 × 1024 dengan mipmap, 699.084 byte dan hash identik. Entri kode sumber dan shader juga diverifikasi. Render desktop menggunakan tekstur desktop. Tampilan tekstur di HP tetap bagian dari G24.

[Ledger](ASSETS_P38.csv) · [Performa](P38_PERFORMANCE.md) · [Tanda tangan](P38_SIGNING.txt) · [Checksum](P38_SHA256SUMS.txt).
