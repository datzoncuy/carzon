# Pengukuran Cloud • 3.7 dan 3.8

Godot 3.6.3 GLES3, llvmpipe LLVM 19.1.7, dua thread raster, viewport luar 2400 × 1080. Quick 20 detik setelah pemanasan, Port Velora, Aurex X1, enam mobil, Normal, seed 32, kamera belakang, siang cerah, otomatis, resolusi tetap. Satu percobaan per kombinasi. Proses P37 dan P38 berjalan dalam sesi Cloud terpisah. Beban mesin virtual dapat berubah. Waktu GPU Mali, PSS, baterai, input fisik dan termal Android masih PENDING.

|Versi|Profil|Batas|Render|Frame|FPS|P95 ms|P99 ms|1% low|>50 ms|Draw puncak|Vertex puncak|
|---|---|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|
|p37|HIGH|60|(1700, 765)|115|5.74|213.21|225.77|4.39|115|86|741318|
|p37|ULTRA|60|(2000, 900)|89|4.44|283.25|303.90|3.29|89|86|741318|
|p37|HIGH|120|(1700, 765)|103|5.11|241.95|248.21|3.87|103|86|741318|
|p37|ULTRA|120|(2000, 900)|92|4.57|267.83|293.06|3.41|92|87|742158|
|p38|HIGH|60|(1700, 765)|100|4.99|245.67|280.60|3.49|100|93|800397|
|p38|ULTRA|60|(2000, 900)|86|4.29|296.45|321.17|3.11|86|93|800397|
|p38|HIGH|120|(1700, 765)|95|4.74|256.51|294.76|3.39|95|93|800397|
|p38|ULTRA|120|(2000, 900)|85|4.22|283.92|292.31|3.42|85|93|801237|

Semua interval pada renderer software melampaui 50 ms. Hasil ini tidak dapat memprediksi FPS Android. Pengujian berjalan sesuai jam nyata, sehingga posisi akhir mobil dan jumlah langkah fisika bisa berbeda. Berkas JSON dan CSV lengkap disertakan. Quick tidak menghasilkan drift berat. Pengukuran kepulan memakai skenario terpisah.

## Perbandingan beban per posisi

Dua lintasan kamera identik, masing-masing 42 posisi pada 60 dan 120, Ultra 2000 × 900, bayangan aktif, FXAA, MSAA 0, fisika 60 Hz. Empat mode kamera, enam arah balik tiap putaran. Seluruh 84 pasangan cocok hingga posisi, arah, LOD aktif dan pengaturan render. Durasi update mencakup refresh scene dan VFX. Durasi frame juga mencakup penantian gambar.

|Rata-rata|P37|P38|Perubahan|
|---|---:|---:|---:|
|draws|76.29|82.74|+8.46%|
|vertices|517870.71|533099.57|+2.94%|
|objects|59.48|65.93|+10.85%|
|heap|43931600.67|44652041.05|+1.64%|
|texture|47740236|47764812|+0.05%|
|frame_us|202589.08|243684.82|+20.29%|
|update_us|610.21|668.95|+9.63%|

## Biaya visual dan kendali beban

Dalam uji posisi tetap di depan pintu, penutupan A1 menghindari satu pengiriman mesh berisi **103.902 vertex** pada kedua API. Ketika isi bengkel sengaja dipaksa tampil untuk kontrol, GLES2 naik dari 298.143 ke 402.045 dan GLES3 dari 431.448 ke 535.350. Menyembunyikannya lagi mengembalikan hitungan awal. Mekanisme pembatasan dari 3.7 tetap dipakai. Ini penghematan terhadap kontrol paksa pada 3.8, bukan penurunan total dari 3.7. Penambahan tiga lapisan kabut memakai satu draw dan 720 vertex dalam adegan yang sama. Kabut tidak dikirim ketika cerah. Biaya fragment transparan belum dapat diukur terpisah pada GPU Android.

Perubahan lain meliputi material bersama untuk lensa dan asap per sektor, tabel kontur RGBA8 1024 × 2 sebagai pengganti hitungan geometri berulang per piksel, satu bidang noise berulang 128 × 128 untuk kabut, dan pembagian ruang partikel tetap 104 pemain + 48 AI. Hanya visual yang disaring. Pada 27 uji kunjungan dan interupsi A1, jumlah objek dan memori tekstur tercatat per percobaan. Sampel terakhir GLES3 memuat 1.000 node, 3.286 objek dan 80 resource, sama seperti sampel awal. Ini pengamatan jangka pendek.

**G20 PARTIAL.** Semua pengukuran Quick P38 di software lebih lambat. Waktu per bingkai pada 84 pasangan juga meningkat 20,29%. Perubahan geometri dan pengiriman gambar terukur. Kontribusi masing-masing shader, transparansi dan variasi CPU Cloud tidak bisa dipisahkan dari data ini. Target 60 FPS Ultra dan 90/120 FPS perangkat belum terbukti. Profil High tetap 1700 × 765 dan Ultra 2000 × 900 pada kedua batas. Tidak ada penurunan otomatis profil. Langkah berikutnya adalah membandingkan JSON HP tanpa rekam layar. Jika biaya tambahan juga muncul di HP, ukur per sektor saat mendekati parkir dan saat crane terlihat bersamaan, sebelum mengubah LOD.
