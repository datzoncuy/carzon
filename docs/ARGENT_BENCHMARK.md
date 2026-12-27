# Lake Argent • bukti perangkat Phase 2

**26 Desember 2026, Infinix HOT 60 Pro**. Android 16/API 36, ARM64, RAM 7,51 GiB, Mali-G57 MC2 dan OpenGL ES 3.2 sesuai [audit perangkat](DEVICE_TEST.md). Jendela landscape 2400 × 1080 terkonfirmasi kembali di log READY kedua paket. Hanya perangkat ini yang diuji. Sampel GLES2 diambil lebih dulu, GLES3 setelah tes kontrol. Tersambung USB. Suhu baterai dan status termal tidak menunjukkan temperatur inti GPU. Pengukuran tidak menggunakan data pribadi.

## Sepuluh sesi singkat • revisi 01

Godot 3.6.3, debug ARM64, resolusi tetap per profil, HUD penuh, lintasan dan kedua mobil identik. Pengemudi otomatis Vanta R melalui jalur input kendaraan, satu AI Elara GT. Satu kali tiap kombinasi. Pemanasan 5 detik per profil, lalu sampel minimal 40 detik. Satu putaran lengkap per profil, termasuk pemanasan. Tiap sesi melaporkan nol benturan dan kontak. Data JSON dan gambar di build/p2/phone-GLES2-* serta phone-GLES3-*. Waktu dalam ms kecuali durasi. FPS adalah jumlah interval dibagi waktu monotonik pengukuran. Durasi ini mengukur interval callback game, tanpa pengukuran waktu frame yang benar-benar tampil di panel.

| Renderer | Profil | Internal | detik | n | FPS | median | p95 | maks | >50 ms |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| GLES2 | Legacy | 800×360 | 40.000 | 1200 | 30.000 | 33.331 | 35.955 | 47.418 | 0 |
| GLES2 | Low | 1000×450 | 40.002 | 1200 | 29.999 | 33.330 | 35.916 | 49.307 | 0 |
| GLES2 | Medium | 1280×576 | 40.015 | 2401 | 60.002 | 16.649 | 18.130 | 22.649 | 0 |
| GLES2 | High | 1600×720 | 40.015 | 2401 | 60.003 | 16.657 | 18.235 | 30.882 | 0 |
| GLES2 | Ultra | 2000×900 | 40.016 | 2401 | 60.002 | 16.676 | 18.202 | 22.909 | 0 |
| GLES3 | Legacy | 800×360 | 40.002 | 1200 | 29.999 | 33.344 | 36.069 | 51.059 | 1 |
| GLES3 | Low | 1000×450 | 40.030 | 1201 | 30.003 | 33.318 | 36.004 | 49.627 | 0 |
| GLES3 | Medium | 1280×576 | 40.014 | 2401 | 60.004 | 16.687 | 18.111 | 36.188 | 0 |
| GLES3 | High | 1600×720 | 40.015 | 2401 | 60.003 | 16.661 | 17.984 | 34.046 | 0 |
| GLES3 | Ultra | 2000×900 | 40.001 | 2388 | 59.699 | 16.726 | 18.248 | 33.583 | 0 |

Satu interval 51,059 ms pada GLES3 Legacy, tanpa rangkaian jeda >50 ms. Profil Legacy dan Low dibatasi 30 FPS, tiga lainnya 60 FPS. Sedikit selisih dari pembatas berasal dari pengukuran interval. Rerata tidak menjamin setiap frame selesai dalam 16,67 atau 33,33 ms. Perbedaan sangat kecil antarsampel tidak cukup untuk menyimpulkan satu API selalu lebih cepat. Android am start -W melaporkan cold start aktivitas 1.349 ms di GLES2 dan 777 ms di GLES3. Masing-masing satu observasi, tidak mengukur waktu hingga input pertama.

## Memori proses pada sesi profil

Sampel nominal pada detik 9, 55, 100, 145, 190 dan 231 relatif terhadap perintah T. Kolom terakhir setiap seri adalah pengukuran sesudah kembali ke garasi. PSS, RSS dan swap PSS dari dumpsys meminfo ditulis dalam KiB. Nilai diambil sesaat, bukan puncak penggunaan proses atau VRAM.

| Renderer | Tahap | Jam | PSS | RSS | Swap PSS | Baterai °C | Status termal |
|---|---|---|---:|---:|---:|---:|---:|
| GLES2 | Legacy | 12:19:20 | 454492 | 591063 | 165 | 32.5 | 0 |
| GLES2 | Low | 12:20:06 | 435562 | 573579 | 97 | 32.5 | 0 |
| GLES2 | Medium | 12:20:51 | 439882 | 577903 | 97 | 32.5 | 0 |
| GLES2 | High | 12:21:36 | 451221 | 589195 | 98 | 32.1 | 0 |
| GLES2 | Ultra | 12:22:21 | 503450 | 642139 | 95 | 31.9 | 0 |
| GLES2 | Garasi | 12:23:02 | 480287 | 618579 | 95 | 31.8 | 0 |
| GLES3 | Legacy | 12:26:36 | 433695 | 572607 | 173 | 31.8 | 0 |
| GLES3 | Low | 12:27:22 | 405261 | 539386 | 8001 | 31.8 | 0 |
| GLES3 | Medium | 12:28:08 | 419069 | 482935 | 73091 | 31.7 | 0 |
| GLES3 | High | 12:28:53 | 468044 | 531795 | 73419 | 31.7 | 0 |
| GLES3 | Ultra | 12:29:38 | 529415 | 592323 | 74303 | 31.5 | 0 |
| GLES3 | Garasi | 12:30:19 | 440487 | 502311 | 75391 | 31.7 | 0 |

## Penilaian renderer

Kedua jalur memakai model dan siklus balapan yang sama. GLES2 mengutamakan shading vertex, refleksi panorama serta bayangan kontak dan pepohonan yang diproyeksikan terlebih dahulu. GLES3 menambahkan pencahayaan arah serta bayangan dinamis pada aspal, lapisan kilap tambahan dan dua pembacaan tekstur riak tambahan mulai Medium. Profil High dan Ultra mengaktifkan glow. Bukti High diambil sekitar 2,5 detik dari awal simulasi. Gerakan mobil berselisih satu tick antara kedua gambar. Perbedaan yang mudah terlihat adalah jejak bayangan dua kendaraan dan respons aspal terhadap cahaya. Bayangan masih bergerigi dan detail vegetasi jauh masih datar. Gambar di tikungan tersebut tidak cukup untuk menyimpulkan kualitas air pada semua pencahayaan. Ini menguji konfigurasi khusus tiap jalur, bukan batas maksimum fitur renderer.

GLES3 High memberi pilihan dengan efek tambahan dan p95 yang baik pada HP ini. Ultra meminta lebih banyak piksel dan MSAA dengan hasil 59,70 FPS sesaat. GLES2 tetap berguna sebagai opsi kompatibilitas. Kedua APK menggunakan template dengan syarat manifest GLES 2.0, tetapi GL3 memerlukan dukungan aktual GLES3 saat dijalankan. Belum ada validasi ARMv7, perangkat ES2 murni, kelas bawah atau flagship lain. Belum ada bukti kinerja yang memerlukan perpindahan engine. Keterbatasan paling terlihat ada pada aset, geometri latar, pengulangan tanaman, kontak ban, pantulan lokal dan bayangan. Belum ada benchmark Godot 4. Evaluasi engine baru hanya relevan bila kebutuhan khusus, misalnya refleksi lokal bergerak atau pencahayaan lebih menyeluruh, tetap tidak tercapai setelah perbaikan aset dan pengukuran biaya pada Godot 3. Tidak ada migrasi.

## Uji ketahanan A10 • revisi 01 GLES3 High

**600,009 detik terukur, 36.002 interval, rata-rata 60,002 FPS, median 16,676 ms, p95 17,975 ms, minimum 5,747 ms dan maksimum 36,207 ms.** Tidak ada interval di atas 50 ms. Internal 1600 × 720, baterai 31,9 hingga 32,7 °C pada titik sampel, status termal 0. Sebanyak 18 lap otomatis termasuk pemanasan 5 detik, tanpa kontak atau benturan. Sesi berakhir dengan DONE. Tidak teramati crash, ANR, kehabisan memori atau pemutusan fokus selama sesi. File bukti build/p2/phone-GLES3-soak.json dan phone-GLES3-soak.png.

| Jam | PSS KiB | RSS KiB | Swap PSS KiB | Baterai °C | Termal |
|---|---:|---:|---:|---:|---:|
| 12:30:25 | 432418 | 497207 | 73531 | 31.9 | 0 |
| 12:30:35 | 473002 | 537883 | 73447 | 31.9 | 0 |
| 12:31:30 | 422742 | 487647 | 73427 | 32.0 | 0 |
| 12:32:31 | 422888 | 485739 | 75483 | 32.1 | 0 |
| 12:33:31 | 416687 | 479555 | 75475 | 32.2 | 0 |
| 12:34:31 | 415369 | 478083 | 75698 | 32.3 | 0 |
| 12:35:31 | 423597 | 486355 | 75696 | 32.4 | 0 |
| 12:36:31 | 392369 | 448707 | 81919 | 32.4 | 0 |
| 12:37:31 | 422686 | 478571 | 81932 | 32.7 | 0 |
| 12:38:31 | 388005 | 443891 | 81932 | 32.7 | 0 |
| 12:39:31 | 414838 | 470743 | 81920 | 32.7 | 0 |
| 12:40:36 | 392368 | 448291 | 81904 | 32.7 | 0 |

PSS tercatat 388.005–473.002 KiB (378,9–461,9 MiB) termasuk awal dan setelah kembali ke garasi. PSS tidak naik terus-menerus pada titik sampel tersebut, sementara swap PSS bertambah. Pengukuran belum menyingkirkan kemungkinan kebocoran lambat atau masalah termal pada kondisi berbeda. Ukuran terpasang total tidak tersedia karena pembatasan Android pada cache terkompilasi. Ukuran APK dan checksum dilaporkan terpisah. Data ini hanya untuk build 01. Uji layar sempit dan pembaruan build 02 dicatat di [laporan](PHASE_2.md).
