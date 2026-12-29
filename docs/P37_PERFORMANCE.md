# Phase 3.7 • Pengukuran performa

## Data HP yang tersedia
Infinix HOT 60 Pro, GLES3, Ultra 120 tetap. Phase 3.5 mencapai 46,36 FPS dan Phase 3.6 mencapai 49,15 FPS. Pada dua pengukuran itu, PSS puncak naik dari 524.591 menjadi 682.489 KiB, draw call dari 69 menjadi 80, vertex dari 556.440 menjadi 654.714 dan suhu baterai dari 40,9 ke 43,1 °C. Keduanya mencatat nol stall. Hanya satu pasangan data, tanpa bukti penyebab. Belum ada pengukuran HP Phase 3.7.

## Quick Benchmark di Cloud
Godot 3.6.3, llvmpipe GLES3, Port Velora, Aurex X1, enam mobil, siang cerah, Normal, Chase, seed 32, durasi 20 detik. Resolusi tetap, FXAA, tanpa MSAA. Satu sampel per kombinasi. Angka dari ekspor Performance Lab. Monitor sensor fisik dan PSS Android tidak tersedia. Hasil Medium 3.7 berpotensi terkena beban proses lain menjelang akhir pengujian. Jangan gunakan angka ini untuk memilih profil HP.

|Versi|Profil|Batas|Resolusi|FPS|P95 ms|P99 ms|1% low|Stall|Draw maks|Vertex maks|
|---|---|---|---|---|---|---|---|---|---|---|
|0.7.0-p35 (14)|ULTRA|60|(2000, 900)|7.73|165.59|186.77|5.28|155|81|765492|
|0.7.0-p35 (14)|ULTRA|120|(2000, 900)|7.01|173.59|180.12|5.54|141|81|765492|
|0.7.0-p35 (14)|MEDIUM|120|(1500, 675)|11.65|115.56|130.28|7.56|234|55|363294|
|0.8.0-p36 (15)|ULTRA|60|(2000, 900)|9.27|131.51|149.51|6.51|186|80|659238|
|0.8.0-p36 (15)|ULTRA|120|(2000, 900)|8.17|145.96|153.03|6.48|164|85|740532|
|0.8.0-p36 (15)|MEDIUM|120|(1500, 675)|16.87|73.72|80.95|11.78|307|63|372402|
|0.9.0-p37 (16)|ULTRA|60|(2000, 900)|8.68|143.11|149.44|6.08|174|86|741318|
|0.9.0-p37 (16)|ULTRA|120|(2000, 900)|8.50|144.28|151.96|6.24|170|82|660054|
|0.9.0-p37 (16)|MEDIUM|120|(1500, 675)|13.90|103.48|109.36|8.41|279|64|369654|

## Profil rute tetap
42 posisi yang sama untuk masing-masing batas 60 dan 120 pada Ultra 2000 × 900, shadow dan FXAA tetap aktif. Empat kamera, beberapa arah dibalik. Simulasi tetap 60 Hz. Rata-rata monitor seluruh frame sampel, termasuk bayangan. Nilai heap adalah penghitung Godot. Waktu frame Cloud dipengaruhi kerja lain pada mesin.

|Versi|Cap|Draw|Vertex|Heap byte|Tekstur byte|Waktu frame ms|
|---|---|---|---|---|---|---|
|3.6|60|75.10|544493|43419103|47740236|127.11|
|3.6|120|75.10|544493|43419248|47740236|120.98|
|3.7|60|76.29|517871|43932041|47740236|157.59|
|3.7|120|76.29|517871|43932376|47740236|144.89|

Geometri rata-rata turun sekitar 4,9% dari 544.493 ke 517.870 vertex. Draw call dan heap meningkat sedikit, memori tekstur tetap. Optimisasi meliputi berbagi mesh roda per sisi, ambang LOD roda AI 9–11 m, bilah tipis dua bidang, batch per distrik, interior yang tidak digambar ketika tidak terlihat, serta efek berkapasitas tetap. Interior tetap dialokasikan. Uji ekstrem enam mobil mencapai batas 152 partikel dengan 104 tempat khusus pemain. Ada risiko overdraw saat asap padat. Waktu render perangkat lunak memburuk pada rute tetap. Hasil Quick juga bervariasi menurut skenario. Belum ada dasar untuk menyimpulkan peningkatan FPS Android.

Langkah berikutnya adalah memakai rute yang sama di HP tanpa rekaman layar, memeriksa PSS, suhu dan stall, lalu memprofilkan transparansi asap serta material bengkel sebelum mengubah kualitas.
