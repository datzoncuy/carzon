# CARZON P39 · Kinerja Cloud W6

**G29 PARTIAL.** Di Port Velora, FPS P39 lebih rendah dan waktu bingkai P95 lebih tinggi pada kelima pasangan pengukuran. Pada Ultra dengan batas 120 FPS, rata-rata tiga sesi turun dari **3,75 ke 2,68 FPS** (−28,4%). Beban CPU bersama membatasi kesimpulan tentang penyebabnya. Seluruh 13 sesi selesai, termasuk pengukuran 60 detik. Jitter audio perangkat belum diukur.

**G30 PENDING.** Belum diuji pada Infinix HOT 60 Pro. FPS, kestabilan saat panas, PSS, respons sentuh, pembaruan aplikasi beserta data simpanan, mode foto dan suara melalui speaker masih perlu diperiksa langsung.

## Port Velora · P38 0.10.0-p38 (17) dan P39 0.11.0-p39 (18)

| Versi | Sesi | Profil / batas FPS | Bingkai | FPS rata-rata | 1% low | Median ms | P95 ms | P99 ms | >50 ms | Draw | Vertex | Heap MiB |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| P38 | 441a | Ultra / 120 | 77 | 3,83 | 2,98 | 251,04 | 321,56 | 335,60 | 77 | 88 | 801.237 | 31,93 |
| P39 | 441a | Ultra / 120 | 51 | 2,52 | 1,31 | 351,54 | 753,39 | 766,12 | 51 | 88 | 808.941 | 34,29 |
| P38 | 441b | Ultra / 120 | 71 | 3,55 | 2,40 | 279,46 | 347,20 | 416,97 | 71 | 88 | 801.237 | 31,92 |
| P39 | 441b | Ultra / 120 | 51 | 2,48 | 1,30 | 316,92 | 710,37 | 770,46 | 51 | 88 | 808.941 | 34,29 |
| P38 | 421 | Ultra / 60 | 75 | 3,73 | 2,72 | 264,46 | 327,96 | 368,07 | 75 | 88 | 801.237 | 31,92 |
| P39 | 421 | Ultra / 60 | 69 | 3,43 | 2,40 | 290,27 | 358,35 | 416,53 | 69 | 88 | 808.941 | 34,29 |
| P38 | 011 | Legacy / 30 | 257 | 12,84 | 7,30 | 74,50 | 95,05 | 111,58 | 257 | 62 | 272.229 | 71,00 |
| P39 | 011 | Legacy / 30 | 243 | 12,12 | 7,09 | 79,86 | 102,23 | 125,85 | 243 | 65 | 311.571 | 73,93 |

Pada Ultra 60, P95 naik 9,3% dan puncak heap Godot naik 2,36 MiB. Pada sesi Ultra 441a, 441b dan 421, puncak draw tetap 88 dan vertex bertambah 0,96%. Pada Legacy 30, vertex bertambah 14,45% dan draw naik dari 62 ke 65. Prioritas pemeriksaan berikutnya adalah biaya geometri Legacy dan lonjakan waktu bingkai Ultra 120 pada CPU tanpa pekerjaan lain.

## Pengukuran tambahan di Port Velora
Kondisi grafis dan rute tetap sama. Dua sesi 441c masing-masing menempuh satu checkpoint dalam 20 detik. Sesi sustain P39 berlangsung 60,075 detik dan mencapai tiga checkpoint. Tidak ada penyesuaian kualitas otomatis. Mesin Cloud juga menangani pekerjaan lain. Persentase di atas membandingkan rerata sesi dengan bobot sama.

| Versi | Sesi | Ultra / batas FPS | Bingkai | FPS rata-rata | 1% low | Median ms | P95 ms | P99 ms | >50 ms | Draw | Vertex | Heap MiB |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| P38 | 441c | 120 | 78 | 3,86 | 1,67 | 224,20 | 424,82 | 599,90 | 78 | 87 | 800.397 | 31,93 |
| P39 | 441c | 120 | 62 | 3,05 | 1,48 | 317,65 | 450,25 | 676,46 | 62 | 88 | 808.101 | 34,29 |
| P39 | sustain | 60 | 210 | 3,50 | 1,93 | 243,10 | 469,34 | 506,29 | 210 | 105 | 808.101 | 34,29 |

## Verdant Vale · P39 saja

| Versi | Sesi | Profil / batas FPS | Bingkai | FPS rata-rata | 1% low | Median ms | P95 ms | P99 ms | >50 ms | Draw | Vertex | Heap MiB |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| P39 | 422 | Ultra / 60 | 76 | 3,79 | 2,93 | 265,92 | 329,32 | 341,23 | 76 | 160 | 731.184 | 34,36 |
| P39 | 022 | Legacy / 60 | 275 | 13,71 | 9,03 | 69,07 | 95,44 | 103,07 | 275 | 121 | 284.988 | 59,85 |

Pada Ultra 60, Vale mencapai 160 draw dibanding 88 di Port meskipun puncak vertex lebih rendah. Kedua peta memiliki susunan objek berbeda. Sampel singkat ini hanya mencakup awal lintasan.

## Cara membaca hasil

- Godot 3.6.3 resmi, Linux X11/Xvfb 2400 × 1080, llvmpipe LLVM 19.1.7 pada CPU. Godot mendeteksi lima CPU logis. Skrip memakai dua thread raster secara default. Proses benchmark berjalan tanpa rekam layar. Pembuatan video dan tes lain berjalan bersamaan di proses Godot terpisah dan berbagi CPU. Data ini tidak memprediksi FPS Android.
- Quick Benchmark memakai pemanasan 5 detik dan pengukuran 20 detik, Aurex X1, enam peserta, Normal, seed 32, siang cerah tetap, kamera Chase, otomatis, bantuan 0%, input internal v2 dan fisika 60 Hz. Ultra memakai GLES3 2000 × 900 dengan FXAA dan bayangan. Legacy memakai GLES2 1200 × 540 tanpa keduanya. MSAA dan resolusi adaptif mati. Tidak ada perubahan skala.
- Angka batas menunjukkan setelan. Semua interval melampaui 50 ms. FPS dihitung dari jumlah bingkai per detik terukur. P95 dan P99 memakai peringkat terdekat. Pada sesi P39 Ultra 120 441a dan 441b, 1% low hanya mewakili satu bingkai terlama dari 51. P39 mencapai nol checkpoint dan P38 satu pada masing-masing sesi tersebut. Posisi akhir berbeda meskipun masukan dan durasi target sama.
- Draw, vertex dan heap adalah puncak sampel masing-masing. Heap memakai `OS.get_static_memory_usage()`. PSS dan memori GPU perangkat tidak tersedia.

## Audio dan bukti

Uji mixer P39 terpisah pada GLES2 tanpa render lintasan mencatat tujuh mobil, 21 kejadian pengapian, maksimal 16 suara aktif dari 18 slot, puncak PCM 18.920 dari 32.767 dan nol sampel clipping selama 16,718 detik pada 44,1 kHz. Pemeriksaan mixer mencatat nol kegagalan. Benchmark memakai driver audio Dummy. Data mixer tidak mengukur jitter atau latensi speaker.

Rekap lengkap ada di `proof/benchmark.csv`. Kolom `sumber` menunjuk JSON tiap sesi relatif ke `proof/` dalam `p38/bench/` dan `p39/bench/`. Log dengan nama dasar yang sama mencatat renderer dan status. Bukti mixer ada di `proof/QA/audio.log` dan `proof/QA/focus.wav`.
