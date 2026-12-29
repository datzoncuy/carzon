# CARZON • Interactive Workshop, Cinematic Showroom & Living World

**0.9.0-p37 (16) • Prarilis untuk evaluasi pemilik • STANDBY**

[Unduhan](https://github.com/datzoncuy/carzon/releases/tag/v0.9.0-p37) · [Panduan HP](P37_OWNER.md) · [26 pemeriksaan](P37_ACCEPTANCE.md) · [Performa](P37_PERFORMANCE.md) · [Aset](ASSETS_P37.csv) · [SHA-256](P37_SHA256SUMS.txt) · [Verifikasi](P37_SIGNING.txt)

- Sumber APK, tag, player/stable dan developer/inspection sama persis dengan [12c8b3e](https://github.com/datzoncuy/carzon/commit/12c8b3ea22c2d3cc12098e24da0ff9b84730a775).
- Godot 3.6.3 Stable. [Build dan pengujian](https://github.com/datzoncuy/carzon/actions/runs/52454075918) serta [verifikasi distribusi](https://github.com/datzoncuy/carzon/actions/runs/52455013723) berhasil. Sertifikat diperiksa lagi di GitHub. Empat APK dan dua berkas verifikasi diunduh ulang dari URL publik, cocok dengan SHA-256 lokal.
- Ada 20 PASS dan 6 PARTIAL pada cakupan Cloud. Penilaian perangkat fisik serta persetujuan produksi PENDING. Matriks dan laporan merujuk ke arsip bukti pemilik yang disimpan terpisah dari repositori publik. Angka FPS lama adalah data historis.
- Perbaikan meliputi kontrol slip saat drift, asap kontak dan jejak, api kontinu, vegetasi, pantai, area industri dan akses servis, alur bengkel serta showroom. Developer Studio mendukung deskripsi panjang. Tidak ada perubahan profil penyimpanan atau kunci.

## Asal dan metode

Integrasi dari 8ebe55c, APK lama 72e4a8d. Hanya 15 laporan Phase 3.6 yang masuk. Manifest memuat 45 muatan dan dua berkas indeks. Semua hash 45 muatan cocok. Kamera laporan merupakan titik observasi. Pose, waktu, cuaca, FOV dan pemetaan gambar ada di P37-15-reports.csv. Dua laporan crane punya pose identik. Untuk gambar sebelum perbaikan, indeks 05 malam memakai ulang render 04 yang identik. Bukti sesudah memakai render terpisah. Seluruh pengambilan berasal dari Godot 3.6.3, Mesa llvmpipe, di Cloud.

Bukti disimpan bertahap. Perbandingan efek diambil pada revisi fisika 82c8ada sebelum perubahan lingkungan akhir. Pengukuran rute dan Studio pada kandidat yang sudah memuat dunia baru. Koreksi berikutnya hanya membatasi penanganan sentuhan, memperbaiki lintasan balik kamera, melengkapi kemasan dan mengetes ketukan velg. Rekaman A1 final dan uji ketukan memuat koreksi terakhir. Bukti tidak berasal dari perekaman Android.

## Dinamika, asap dan api

- Arah badan dan arah laju tetap terpisah. Gaya pemulih ban belakang berkurang secara progresif selama rem tangan aktif. Tambahan yaw dibatasi massa, keseimbangan dan sisa grip. Countersteer mempercepat penyelarasan. Pegas menerima beban roll lebih besar saat slip aktif. Grip kemudi biasa tetap.
- Trace per versi mencakup 1.368 percobaan 150 tick pada 60 Hz. Kelompok pembanding mode 4 meliputi 168 percobaan di bidang datar, tujuh mobil, dua arah, 40/60/80 km/j, kering, dua intensitas hujan dan salju. Sudut diukur dari proyeksi perpindahan pada sumbu mobil. Rata-rata nilai mutlak puncak naik 16,28° ke 18,96°, maksimum 30,37°. Galat simetri puncak 0 pada presisi CSV. Sisa sudut maksimal tick terakhir 0,000313°. Rata-rata puncak roll naik 0,0835 ke 0,1240 rad. Mode 0–3 tanpa drift memiliki selisih sudut 0.
- Pada dua jalan nyata dalam game, pola kemudi tetap mode 4–5 tidak mengoreksi lintasan setelah benturan. Dari 224 skenario per versi, yang bebas sentuhan pembatas turun dari 52 ke 45. Video lima percobaan juga mencatat benturan dalam empat adegan, sebelumnya tiga. Ini sinyal untuk menilai ruang pemulihan, bukan tingkat tabrakan pemain. Drift sengaja dibuat lebih besar. Evaluasi koreksi arah dan sensitivitas di HP.
- Asap memakai slip gandar, beban handbrake dan kondisi permukaan. Pusat roda lokal ±0,883 dan 1,34 m. Sampel pegas di luar toleransi 20 cm tidak menghasilkan asap. Simulasi pertama pada uji kering mencatat partikel terlihat pada tick ke-10 sampai 14 setelah input. Partikel terpisah dari mobil, terpengaruh angin dan usia. Tersedia 104 slot pemain dan 48 AI dalam satu pool. Strip tapak dibatasi 144 segmen. Asap tebal bisa menutup sebagian mobil, khususnya jika kamera memotong jejak. Jejak menggunakan pergantian slot terlama.
- Semua model mempunyai sepasang mulut knalpot yang dipakai bersama dengan generator bodi. Nivra memakai x ±0,132 m, enam model lain ±0,624 m, koordinat z mengikuti panjang bodi dan lengkung bumper. Nyala arcade berasal dari throttle efektif, RPM, pemindahan gigi, panas dan kecepatan. Input Auto Gas memang berhenti memberi gas selama tuas drift aktif sesuai perilaku assist lama. Panas mempertahankan nyala saat itu. Saat mobil diam atau mundur nyala padam.
- Dalam film perbandingan, sampel saat gas tinggi dengan burn di atas 0,012 berubah dari 51/98 menjadi 98/98. Dalam uji enam detik pada rig datar tanpa pagar, tujuh mobil × empat kondisi 82/100% manual atau Auto Gas × 336 tick menghasilkan 9.408/9.408 tick dengan dua jet per renderer, termasuk belok, drift dan pemulihan. Ini mengukur instance yang dirender. Tampilan piksel diperiksa lewat film, tanpa klaim semua frame terlihat dari setiap kamera. Uji tambahan 0/25/50%, rem dan mundur ada di sustain. Pada 11.340 sampel per API dalam skenario kontak, dua jet tercatat pada seluruh 1.036 sampel gas efektif ≥81% dan kecepatan di atas 2 m/s. Ada 3.580 sampel diam atau mundur tanpa jet.

## Bengkel dan kamera

Gudang 105 dari 896 sektor. T = 105 × 2π/896. Pusat bukaan di sisi jalan pada koordinat lokal u = −2,65 dan w = −13 m, lebar 7,6 m, tinggi 5 m. Dok kanan dipertahankan. Pelat lantai, rak ban, lemari, perkakas, tiang lift, dongkrak, kompresor, lampu, selang dan alat pemadam berada di luar jalur mobil.

Free Drive Port Velora memakai batas geometri analitik. Kendali bebas berhenti sebelum ambang. Jalur terbimbing memeriksa bukaan, jarak kendaraan lain, batas pusat dan panjang langkah maksimum 11,5 cm. Ini kontrol kinematik atas objek Vehicle yang sama. Model visual dibuat ulang oleh editor kit yang sudah ada. Tidak ada perpindahan instan pada alur biasa. Jika jalur mundur tetap terblokir melewati watchdog, pemulihan darurat dapat mengembalikan kendaraan ke jalur. Simulasi pesaing dan perkembangan cuaca ditahan selama tahap terbimbing dan modifikasi untuk mencegah konflik. Saat pintu tertutup penuh kontrol pulih, Auto Gas ditahan sampai ada input pedal. Cooldown 900 tick disertai syarat meninggalkan area.

Dalam video A1 15 fps, pintu membuka pada frame 14, siap pada 34, kontrol terkunci pada 45, mobil masuk mulai 72, pintu menutup 134, modifikasi 154, pembukaan keluar 258, mundur 278, penutupan 349, HUD dan cooldown kembali 370. Posisi, arah kamera, status serta jarak pintu di CSV. Tujuh mobil di jalur servis mencapai capture tanpa benturan di uji pendekatan terpisah. Uji integrasi memasuki bengkel dengan setiap mobil, menyimpan dan membuka profil kembali, serta menguji pause dan cooldown.

Orbit lobi memakai langkah 45° selama 0,49 detik, antrean dibatasi delapan, area kosong memerlukan drag lebih dari 16 unit UI. Gerakan vertikal dibatasi sekitar 8–56°, zoom disesuaikan panjang mobil. Sistem kembali melalui busur terpendek. Developer Studio memakai kontrolnya sendiri dan mendukung masukan beberapa baris serta halaman lanjutan pada galeri. Uji teks 1.191 karakter memeriksa hasil baca JSON dan keberadaan teks dalam TXT.

## Dunia dan batas bukti

Gerakan tajuk memakai shader dengan akar berjangkar. Daun gugur pada spesies terpilih memakai umur siklis tanpa node per daun. Dua sisi ujung jembatan pada sektor 595 memiliki lereng pasir, busa dan perlengkapan yang disembunyikan pada malam hari. Ventilasi tiga silo di sektor 215 memakai plume. Suar puncak crane memakai satu material berdenyut. Kepala putar, garis, batas kontras, pulau pompa dan area parkir mengikuti jalur servis. Lihat arsip PNG, film dunia dan daftar 15 laporan untuk validasi yang masih memerlukan penilaian visual.

Bukti waktu nyata dibagi menjadi tick simulasi dan pengambilan gambar. Video drift dan api membandingkan 15 sampel simulasi/detik yang diputar pada 10 fps. Video A1 dan showroom diputar 15 fps, Auto Gas 12 fps. Film dunia menyajikan sampel render pada 8 fps dan menahan sejumlah gambar area servis lebih lama. Animasi shader memakai waktu mesin saat perekaman. Video tidak dipakai mengukur FPS atau frekuensi kedipan HP.

## Integritas

Semua tambahan memakai kode dan geometri prosedural asli CARZON serta tekstur proyek yang sudah ada. Tidak ada unduhan model, merek atau audio baru. Rincian sumber, atribusi dan hash ada di ASSETS_P37.csv. Tidak ada perubahan skema profil, lokasi penyimpanan, akses jaringan aplikasi atau jalur kunci privat. Anggaran tambahan Rp0. Lihat P37_PERFORMANCE.md untuk hasil benchmark dan keterbatasan GPU, memori dan termal.
