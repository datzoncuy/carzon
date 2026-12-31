# P40 • Neon dan biaya render

**Cakupan.** Baseline APK 5120517 dan kandidat rilis 256f896 (render identik dengan cc03a30 dan d01e2b3). Godot 3.6.3 a3378686f, Linux X11, Xvfb, llvmpipe LLVM 19.1.7, satu thread raster, GLES3, Ultra, 800 × 360 tetap, target 60, adaptif mati. Ini perbandingan pada CPU cloud. Belum ada hasil GPU, PSS, termal atau frame pacing Android P40. Waktu CPU dan GPU terpisah tidak tersedia.

## Perubahan

P39 menggambar bayangan kontak, bidang bercahaya aditif dan bingkai terpisah. Daerah tumpang tindih bisa menonjolkan sudut. P40 mengganti mesh bayangan saat lampu aktif dengan satu bidang empat vertex bertekstur. Masker 128 × 256 mengemas falloff dan bayangan, dengan satu pembacaan dan pengujian kedalaman normal. Intensitas dan bentuk tidak lagi memerlukan lampu dinamis atau bloom. Material dan kedua mesh digunakan ulang. Saat intensitas sama, fungsi preview langsung kembali. Kit, sumbu dan kemiringan memengaruhi posisi. Pembanding tiga sudut memakai kamera yang diputar ulang pada kedua revisi di 2000 × 900. Ini pendekatan sudut screenshot neon Owner, berbeda dari sepuluh pose Inspector yang memiliki transformasi asli.

## Cara mengulang dan membaca

Gunakan proof/neon/pairs.gd pada masing-masing revisi dengan REV=p39 atau final, OUT direktori baru. Kamera garasi tetap, Bravon V8, malam, cuaca awal, seed skenario 32, tanpa lalu lintas. Bodi 10, velg 9, spoiler 7, tinggi warisan −2, neon 4, cat 10. Kondisi aktif dan nol ditukar melalui night_level tanpa membangun ulang mobil atau mengganti pencahayaan. Setiap pasangan mendapat pemanasan 5 detik per kondisi, kemudian lima blok per kondisi minimal 4 detik dengan urutan awal dibalik setiap pengulangan. Tiga callback stabilisasi setelah pergantian tidak masuk blok. Semua interval selama pengukuran dihitung termasuk yang lambat. Uji mengukur biaya berkelanjutan, bukan jeda saat menu mengganti kit.

Kolom nilai OFF/ON adalah median antarulangan per kondisi. Delta adalah median selisih ON dikurangi OFF dalam setiap pasangan. Persentase kehilangan FPS positif berarti lebih lambat. Angka negatif dapat muncul akibat variasi beban cloud. FPS = jumlah interval dibagi waktu nyata. Min = kebalikan interval terlama. 1% low = kebalikan rerata 1% terlama dibulatkan ke atas. P95/P99 memakai peringkat terdekat ke atas. Stalls dijumlah per kondisi dan disajikan terhadap jumlah interval. Draw dan vertex adalah penghitung frame yang dibaca di akhir blok, diambil maksimum per kondisi lalu median antarpasangan.

|Tahap|Map|Pasang|FPS OFF/ON|Kehilangan %|Δ P50 ms|Δ P95 ms|Draw OFF/ON|Δ vertex|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|p39|Port Velora|3|10.23/9.71|1.59|+1.34|+4.44|33/35|+30|
|p39|Verdant Vale|3|9.92/9.97|0.73|+0.83|-5.40|30/32|+30|
|p39|Lake Argent|1|8.55/8.59|-0.50|+2.00|-9.74|62/64|+30|
|isolate|Port Velora|3|9.0/9.07|-0.78|-2.26|+4.69|33/33|-24|
|isolate|Verdant Vale|3|9.4/9.29|0.45|+0.44|+0.28|30/30|-24|
|isolate|Lake Argent|1|9.7/9.83|-1.29|-2.22|+1.30|62/62|-24|
|p40|Port Velora|3|10.12/10.14|-0.18|+0.49|+1.68|33/33|-24|
|p40|Verdant Vale|3|11.31/11.26|0.83|+0.98|+0.35|44/44|-24|
|p40|Lake Argent|1|11.14/10.95|1.69|+1.11|+6.01|62/62|-24|
|final|Port Velora|3|10.71/10.64|-0.95|+0.12|-1.25|33/33|-24|
|final|Verdant Vale|3|11.95/12.0|-0.38|+0.65|-0.63|42/42|-24|
|final|Lake Argent|1|11.69/11.65|0.37|+1.07|-1.55|62/62|-24|

p39 merupakan baseline. isolate menempatkan perubahan neon pada lingkungan lama. p40 merupakan integrasi awal sebelum revisi akhir terrain dan tepi jalan. Hash file terkait ada di isolate.sha256 dan p40-run.sha256. final memakai konten game rilis. Ulangan awal final berlangsung bersamaan dengan pekerjaan lain di Cloud. Angka absolut antarsesi rentan terhadap variasi beban tersebut.

|Tahap|Map|Min FPS|1% low|P50 ms|P95 ms|P99 ms|>50 ms OFF|>50 ms ON|
|---|---|---:|---:|---:|---:|---:|---:|---:|
|p39|Port Velora|6.09/4.58|6.39/5.21|93.53/99.15|124.41/128.84|147.84/152.67|603/603|591/591|
|p39|Verdant Vale|6.22/4.34|6.34/5.42|97.43/98.26|126.15/124.91|154.82/144.73|597/597|601/601|
|p39|Lake Argent|5.75/6.32|5.83/6.58|113.82/115.81|146.72/136.98|168.79/145.99|173/173|175/175|
|final|Port Velora|6.01/7.18|6.87/7.68|91.24/91.35|112.17/115.2|135.04/124.03|612/612|617/617|
|final|Verdant Vale|8.04/8.07|8.46/8.32|81.13/81.78|98.88/97.45|114.19/116.22|709/709|711/711|
|final|Lake Argent|7.57/7.5|8.11/8.46|83.39/84.45|99.34/97.79|118.74/106.81|237/237|236/236|

## Biaya lingkungan

Inspector Ultra siang cerah 2000 × 900, median sepuluh kamera P39 → P40. GLES3 naik dari 91 ke 100,5 draw dan 116.139 ke 161.001 vertex. GLES2 naik dari 82 ke 88 draw dan 110.019 ke 146.052 vertex. Rumput, batu, sungai dan rumah baru menambah detail. Pengelompokan, seleksi jarak dan material bersama membatasi biaya, tetapi penghematan neon tidak mengimbangi seluruh penambahan lingkungan. Lihat proof/vale/checks.csv dan pengujian perubahan jarak pandang. Tidak ada penurunan kualitas otomatis berbasis target FPS.

Data mentah, konfigurasi, interval mikrodetik, kode uji, trials.csv serta reduce.py untuk menghitung ulang terdapat dalam P40-Validation.zip di proof/neon. Lihat P40_OWNER.md untuk verifikasi di Infinix HOT 60 Pro.

## Penafsiran dan batas pengukuran

Penghitungan ulang 11.607 interval dalam 56 seri cocok dengan ringkasan engine. Pada kandidat akhir, median selisih per pasangan ΔP95 adalah −1,249 ms di Port, −0,631 ms di Vale dan −1,547 ms di Lake. Median selisih P50 bertambah 0,115 sampai 1,068 ms. Selisih kecil ini berada di tengah variasi waktu cloud. Dalam satu pasangan Port, P95 justru bertambah 3,029 ms dan satu pasangan Vale bertambah 2,102 ms. Di tahap integrasi awal Lake, selisihnya +6,01 ms. Seluruh sampel adegan penuh pada kandidat akhir melampaui 50 ms untuk kedua kondisi. Penghitung stall jenuh sehingga tidak bisa dipakai untuk membuktikan kelancaran di HP.

Untuk memeriksa pengaruh ON ketika masih ada ruang render, micro.gd menempatkan mobil yang sama pada bidang netral dengan dunia dan HUD disembunyikan, dua thread raster, 480 × 216, GLES3. Satu pasangan per versi dengan prosedur waktu yang sama, termasuk gambar saat pemanasan. Ini uji biaya tampilan mobil terisolasi. Angkanya tidak mewakili balapan.

|Versi|Draw OFF/ON|P50 ms|P95 ms|1% low FPS|>50 ms OFF/ON|Maksimum ms|
|---|---:|---:|---:|---:|---:|---:|
|P39|17/19|16,663 / 16,664|16,816 / 16,878|37,64 / 34,44|0 / 0|44,963 / 43,968|
|P40|17/17|16,664 / 16,665|16,789 / 16,776|33,64 / 36,74|2 / 2|54,821 / 53,285|

**G14 lulus untuk biaya tambahan neon di cloud.** Di tiga lokasi jumlah draw tambahan turun dari dua menjadi nol. Mengaktifkan neon mengganti geometri sehingga selisih penghitung vertex berubah dari +30 ke −24. Tidak ditemukan tambahan stall berat yang konsisten saat dinyalakan. Dua stall per kondisi pada uji terisolasi P40 tetap dicatat. Uji ini tidak dapat menentukan penyebab jeda yang dirasakan di Mali-G57. **G21 PENDING.** Perlu pengujian berpasangan di HP untuk menilai target 60 FPS, usulan anggaran penurunan median FPS ≤5% dan tambahan P95 ≤2 ms, suhu dan sensasi stutter.
