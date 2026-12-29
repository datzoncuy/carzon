# CARZON • Phase 3.7 • Matriks pengujian

**Versi 0.9.0-p37 (16)** • [Sumber 12c8b3e](https://github.com/datzoncuy/carzon/commit/12c8b3ea22c2d3cc12098e24da0ff9b84730a775) • [Build 52454075918](https://github.com/datzoncuy/carzon/actions/runs/52454075918) • [Distribusi 52455013723](https://github.com/datzoncuy/carzon/actions/runs/52455013723).

PASS berlaku pada pengujian Cloud yang disebutkan. PARTIAL menunjukkan batas cakupan atau penurunan yang terukur. Persetujuan visual, pembaruan di Android, sentuhan fisik, FPS dan suhu **PENDING** untuk Phase 3.7. Laporan HP mengenai save yang aman dan handling yang membaik berasal dari Phase 3.6.

|Gate|Cloud|Bukti, hasil dan batasan|
|---|---|---|
|G00|PASS|8ebe55c mencakup sumber 72e4a8d. 15 ID terbaru, 45/45 hash cocok. P37-15-reports.csv mencatat pose dan pasangan render.|
|G01|PASS|Trace 1.368 kasus per versi, tujuh model, dua arah, pergantian arah, 40/60/80 km/j, kering, hujan dan salju. Selisih sudut mode 0–3 tanpa drift nol.|
|G02|PARTIAL|168 kasus datar, puncak rata-rata 16,28° → 18,96°, galat akhir ≤0,000313°. Input ekstrem tanpa koreksi di dua rute menyentuh batas pada 179/224 kasus, sebelumnya 172/224. Kendali manusia menunggu HP. Lihat drift-summary dan film drift.|
|G03|PASS|Uji kontak kedua renderer, asap kering pertama pada tick 10–14 setelah input. Puncak 42 partikel pada film drift. Uji enam mobil mencapai batas 152. Asap tebal bisa menghalangi pandangan.|
|G04|PARTIAL|Jejak mengikuti kontak dan permukaan pada uji cuaca. Lihat coast, P37-drift dan sampel render. Belum menyisir kedipan permukaan di setiap sudut kamera atau kemiringan.|
|G05|PASS|Setiap renderer 9.408/9.408 sampel bertahan dengan dua jet pada gas 82/100%, manual dan Auto Gas. Film gas tinggi 98/98 aktif, sebelumnya 51/98. Sampel diam atau mundur tanpa nyala 3.580 per API. Lihat sustain dan film flame.|
|G06|PASS|Dua titik knalpot per mobil mengikuti model, termasuk sepasang titik tengah Nivra. Uji tujuh mobil, belokan, pergeseran gigi, drift, gas otomatis dan pelepasan. P37-AutoGas serta P37-flame. Angka jet mengukur instans aktif, visibilitas dinilai lewat sampel film.|
|G07|PASS|Film dunia dan showroom, deret environs, pose 00 dan 01. Gerak tajuk, daun gugur, lobi dan dua map.|
|G08|PARTIAL|Pesisir di dua ujung jembatan, pasir, busa dan properti menurut waktu, bukti gambar tambahan siang dan malam. Pemeriksaan visual setempat, belum seluruh tepi pantai.|
|G09|PASS|P37-world dan gambar pasangan. Uap tiga cerobong dan suar crane, dua ID menunjuk pose yang sama.|
|G10|PARTIAL|49 titik per akses dan 36 titik putar, uji kedatangan tujuh mobil tanpa benturan, regresi putaran dan checkpoint. Belum menelusuri setiap sisi jalan secara manual.|
|G11|PASS|Pose A1, sektor 105/896, bukaan 7,6 × 5 m, dok kanan dipertahankan. Tujuh kedatangan dan pemeriksaan ambang.|
|G12|PASS|Film A1 dan pemeriksaan posisi kamera orbit serta jarak pintu. Alat di tepi, jalur tengah bebas dalam sampel.|
|G13|PASS|Uji kecepatan berlebih, pendekatan, batal, mode Race dan Free Drive. Mobil yang sama menempuh jalur dengan langkah <11,5 cm.|
|G14|PASS|Film A1 mengunci kendali frame 45, mulai masuk 72 setelah kamera berpindah, tutup 134, menu 154. Uji pintu terhadap badan mobil.|
|G15|PASS|Ketukan VELG lewat zona HUD, pemisahan dari setir, kamera terbatas, simpan dan baca ulang profil terisolasi pada tujuh mobil. Uji pembaruan Android dan buka ulang proses di HP masih PENDING.|
|G16|PASS|Buka keluar 258, mundur 278, tutup 349, kontrol pulih 370. Empat kamera asal dan identitas mobil diverifikasi.|
|G17|PASS|Cooldown 900 tick dan wajib keluar zona. Hambatan, jeda, pembatalan, reset, Back, watchdog dan interupsi internal diuji. Lihat 27 skenario revisit per API dan 12 skenario matrix. Penghentian proses dan latar fisik Android PENDING.|
|G18|PASS|Delapan ketukan PUTAR 45° kembali ke asal tanpa perpindahan mobil. Trace orbit pada target 30/60/120.|
|G19|PASS|Film showroom dan uji seret, pemusatan kamera, zoom, pitch, penekanan tombol tersembunyi dan pemulihan melalui busur terpendek.|
|G20|PARTIAL|Input internal pada beberapa rasio layar termasuk 20:9, 16:9 dan 4:3 serta uji pointer. Safe area dan multitouch perangkat fisik PENDING.|
|G21|PASS|15/15 pasangan pada pose laporan. Dua ID crane ditautkan. Teks 1.191 karakter diuji melalui TXT dan JSON. Penerimaan visual semua laporan menunggu pemilik.|
|G22|PARTIAL|Sembilan Quick Benchmark dan rute tetap 42 pose untuk setiap batas 60 dan 120 pada 3.6/3.7. Vertex rata-rata turun 4,9%. Draw call, heap dan waktu render software rute tetap naik. PSS, termal dan performa HP PENDING. Rincian P37-performance.md.|
|G23|PASS|Godot 3.6.3, GLES2 dan GLES3, nol kegagalan pada rangkaian P21 hingga P37 yang dijalankan, handling, Lab, ekspor, profil, AI, cuaca dan kamera. Catatan import di bawah.|
|G24|PASS|Empat APK ARM64 dengan ID masing-masing, kode 16, satu sertifikat lama, v1/v2/v3. Enam unduhan publik cocok byte dan SHA-256. Tag serta dua cabang edisi tepat di 12c8b3e. Main tetap b36a949.|
|G25|PASS|Paket bukti pemilik menyertakan indeks, tautan, checksum, arsip sumber, panduan HP dan checkpoint. Status STANDBY. Persetujuan pemilik PENDING.|

## Batasan dan uji tambahan

- Editor Godot mengeluarkan pesan “Another resource is loaded” satu kali pada import aerial_grass_rock-Diffuse.jpg. Semua APK memuat descriptor dan tekstur ETC berheader GDST berukuran 699.084 byte beserta bytecode bengkel dan pantai. Bukti texture-check.txt. Tidak ada galat shader atau skrip dalam rangkaian runtime final. Peringatan deprecated Vector2.clamped masih ada.
- Uji kunjungan ulang pada sumber final menggunakan fixture posisi awal Kairo dan lalu lintas aktif. Per renderer ada 12 kunjungan biasa, 14 uji reset dan Back di tujuh tahap serta satu jalur mundur yang sengaja diblokir. Back sistem juga memicu jeda dan lanjut ketika terkunci. Pemeriksaan menggunakan callback internal. Hambatan berkepanjangan memicu pengembalian darurat ke jalur. Perjalanan normal memakai mobil yang sama. Peralihan kembali ke posisi fixture dan percepatan hitungan cooldown di antara kunjungan hanya bagian dari pengujian. Durasi 900 tick diuji terpisah pada P37.
- Hasil setelah masing-masing kunjungan pada kedua renderer adalah 972 node, 3.214 objek, 74 resource dan 48.264.524 byte memori tekstur. Heap Godot GLES2 83.434.488–83.470.144 byte, GLES3 44.291.616–44.293.480 byte. Ini pengamatan singkat, tanpa kesimpulan tentang PSS Android atau kebocoran jangka panjang.
- P37-QA.zip memuat cuplikan log CI yang disaring, hasil uji tambahan, manifest, sertifikat publik, checksum, dan hasil unduhan. P37-telemetry.zip memuat CSV pengujian dan sembilan hasil Quick JSON. Uji ekspor desktop memakai tambahan format tekstur S3TC hanya pada salinan Linux. Menjalankan APK dan menilai hasil sentuhan serta sensor di HP masih PENDING.
