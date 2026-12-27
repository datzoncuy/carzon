# CARZON • Laporan akhir Phase 2.1

**Revisi 04 · 0.3.5-p21 (6) · ARM64 debug · 27 Desember 2026**

**Status keseluruhan PARTIAL.** Sasaran teknis yang terukur pada HOT 60 Pro tercapai untuk GLES3 High. Penilaian visual akhir tetap menjadi keputusan Project Owner. Belum ada izin rilis, migrasi engine atau Phase 3.

[Buka perbandingan interaktif](../build/p21/review-04.html) · [Video Android](../build/p21/r04/CARZON-Lake-Argent-Android-R04.mp4) · [Benchmark dan keterbatasan](ALPINE_BENCHMARK.md) · [Cara menjalankan](ALPINE_RUNBOOK.md)

## Lingkup dan hasil

Prioritas pekerjaan adalah memperbaiki kualitas dua mobil dan lintasan Lake Argent tanpa memperluas dunia. Vanta R dan Elara GT memperoleh bodi serta kabin yang lebih berbeda, panel, optik, roda, material cat dan kaca. Perbaikan lingkungan mencakup relief, panorama, permukaan jalan, bahu dan marka, tumbuhan, bangunan, bendera, material danau serta atmosfer. Profil mengubah resolusi, jarak LOD, antialiasing, bayangan dan detail material. HUD mengikuti ukuran keluaran.

Tinjauan Android R03 mengungkap aspal gelap pada profil dengan pencahayaan. R04 memperbaiki konversi warna, kaca dan relief bukit. Nilai rata-rata piksel abu-abu pada petak aspal High yang sama naik dari 20,4 menjadi 83,6 dari 255. Bukti dan area pengukuran ada di [laporan benchmark](ALPINE_BENCHMARK.md). Lihat [riwayat revisi](PHASE_21.md) untuk detail implementasi dan [peta sumber](ALPINE_RUNBOOK.md) untuk modul dan parameter.

## Dasar penerimaan

Uji fisik pada 26 Desember 2026 menggunakan Infinix HOT 60 Pro, Android API 36, Mali-G57 MC2, keluaran 2400 × 1080. Godot Standard 3.6.3, JDK 17, Android build-tools 36.1.0. Dua paket dipasang sebagai pembaruan setelah verifikasi fokus. Bukti berasal dari viewport CARZON, log proses aplikasi dan sensor yang diizinkan. Finalisasi tanggal 27 hanya memeriksa berkas lokal dan metadata repositori. Tidak ada akses ADB, pemasangan, perekaman atau benchmark baru.

| Gate | Harapan | Hasil dan batas bukti | Status |
| --- | --- | --- | --- |
| A01 | Dua aplikasi berjalan landscape | Hash APK di HP cocok, kedua renderer diluncurkan dan menghasilkan gambar 2400 × 1080 | PASS |
| A02 | Input dan pengukuran per profil | Dua renderer × lima profil, satu lap per pengukuran. Satu interval 51,702 ms pada GLES2 Legacy | PASS pada cakupan uji |
| A03 | Jeda, kembali dan peluncuran | Jeda permainan, pergantian dua aplikasi CARZON serta pemulihan garasi teramati. Kehilangan fokus diuji lokal. Pemulihan audio setelah penghentian paksa belum diuji terpisah | PARTIAL |
| A04–A05 | Kendali, elevasi, benturan dan pemulihan | Gas, kemudi, rem, mundur dan CAM diuji dengan input ADB. Reset +2 detik. 320 skenario pembatas diuji lokal | PASS |
| A06–A07 | Balapan, AI, restart dan rute invalid | 7/7 checkpoint, finis dan balap ulang. Lompatan ditolak, AI bergerak. AI finis sendiri dan jalan pintas diuji lokal | PASS |
| A08 | Garasi, setelan dan simpanan | Rekor Elara 37,250 detik tetap tersimpan setelah pembaruan dan putaran otomatis. Pilihan akhir Elara GT Ultra dipulihkan | PASS pada skenario ini |
| A09 | Kualitas gambar dan audio | Sepuluh PNG R04 dari tick 150 dan dua renderer. Bukti tambahan dari garasi serta putaran. SFX direkonstruksi tanpa clipping pada campuran yang diperiksa. Keluaran speaker fisik belum diukur | PARTIAL |
| A10 | Berkendara minimal 600 detik | High 1700 × 765, 600,006575 detik, 18 lap, 59,37 FPS, p95 18,367 ms, 0 interval >50 ms, tanpa crash teramati | PASS |
| A11 | Tanpa jaringan | Kedua APK tanpa izin Internet dan permainan tidak memerlukan login. Tidak dilakukan uji khusus dengan jaringan HP dimatikan | PARTIAL |
| A12–A14 | Cakupan multi-perangkat dan publikasi | Tidak ada klaim perangkat lain. APK debug saja. Publikasi dan audit rilis resmi di luar fase ini | Belum berlaku untuk rilis |

**Pilihan untuk HOT 60 Pro** adalah Godot 3.6.3 GLES3 High. Angka singkat Ultra GLES3 48,90 FPS tergolong di bawah target 60 FPS. GLES2 Ultra 60,00 FPS memakai jalur lebih ringan dalam kondisi suhu berbeda. Hanya GLES3 High menjalani pengukuran 10 menit. PSS aplikasi saat berkendara berkisar 452,37–526,30 MiB. Suhu baterai tertinggi yang tercatat 41,6 °C. Ukuran instalasi penuh, suhu GPU dan utilisasi GPU tidak diukur. Tidak ada hasil untuk ARMv7, HP lama atau perangkat lain.

## Artefak dan integritas

| Berkas | SHA-256 |
| --- | --- |
| [GLES3](../build/CARZON-P21-GLES3-arm64-debug-04.apk) | 0ed5c227e8972fff5ed9a3855e711af49d061364697088397bcab946fdad2b4f |
| [GLES2](../build/CARZON-P21-GLES2-arm64-debug-04.apk) | a1fa13f485b41cb58c1622616d9d0e6e79f8e4858adade8cb3b8a22d65000f57 |
| [Source R04](../build/p21/source-04.zip) | baeeb8f230dfa3f9283059de802ff77dbaa202a734165cb4920637904f930bc8 |
| [MP4 Android](../build/p21/r04/CARZON-Lake-Argent-Android-R04.mp4) | e738ff5d0f55d2694de9d10aca3c052e79b5d164b1c7f59493d2ee3fd9da86ad |

Kedua APK berukuran 29.659.594 byte per paket dan bertanda tangan debug. Arsip proyek berisi 82 berkas yang cocok dengan sumber lokal. Aset siap pakai sudah disertakan, sedangkan editor, SDK, cache impor, kredensial dan keystore tidak disertakan. Ekstrak ZIP tinjauan sebelum membuka HTML. Daftar hash internal ada di [review-04.sha256](../build/p21/review-04.sha256).

Video berisi 748 bingkai dari HP pada 20 FPS tetap, 960 × 432, 37,4 detik. Mobil dikemudikan otomatis. Audio adalah SFX asli berdasarkan telemetri. Data mentah 491.247.772 byte dipertahankan di laptop serta data privat aplikasi GL3 sesuai catatan pengujian terakhir. Satu salinan PNG awal GLES2-race.png yang gagal didekode tidak masuk paket. Penggantinya [GLES2-drive.png](../build/p21/r04/GLES2-drive.png) diambil dan dicek hash pada sesi fisik sebelumnya.

Perintah produksi sebelumnya mencakup dua pemanggilan tools/build-alpine.ps1 dengan -Renderer GLES3 atau GLES2 serta -Revision 04, python tools/check_alpine.py 04, uji bawaan J/F/T/Y/B/V/P, python tools/alpine_audio.py --phone dan pengodean FFmpeg. Lihat [runbook](ALPINE_RUNBOOK.md) dan bukti validation-*.txt, JSON, ram-thermal.csv serta video-telemetry.csv di build/p21/r04. Pemeriksaan final memakai git status --short --branch, git remote get-url origin, Get-FileHash, ffprobe, perbandingan isi ZIP, pengecekan ledger dan tautan lokal. Tidak ada pengulangan pengujian permainan.

## Hak aset, keamanan dan riwayat

[Ledger R04](ASSETS_P21_R04.csv) mencakup 37 item karya proyek, delapan berkas CC0 dari Poly Haven, tiga item Barlow OFL dan dua teks lisensi serta pemberitahuan Godot. Hash semua entri diperiksa terhadap isi arsip sumber. Lisensi disertakan. Pengecekan daftar berkas dan pola rahasia pada materi kiriman tidak menemukan kredensial atau private key. Log dipilih khusus untuk CARZON. Hasil lokal bukan persetujuan distribusi publik.

Origin [datzoncuy/carzon](https://github.com/datzoncuy/carzon) diverifikasi public dengan cabang default main. Cabang lokal main belum memiliki commit. Tidak ada SHA commit, push atau GitHub Release. Anggaran Rp0. Pengembangan dan pemeriksaan dibantu Codex. Finalisasi sesi ini dijalankan oleh Codex berbasis GPT-6 sesuai identitas runtime. Label model seluruh sesi sebelumnya tidak diverifikasi secara terpisah. Pemilik menilai versi sebelumnya dan menyediakan serta mengizinkan perangkat uji.

## Batas kualitas dan pembaruan roadmap

Catatan ini melengkapi PLANS.md tanpa mengubah Master Production Pack v1.0. Perubahan dipisahkan di argent21/ dan paket Alpine. Sumber serta bukti Phase 0, 1, 2 dan revisi lama dipertahankan lokal. Untuk membandingkan dengan versi sebelumnya, gunakan galeri dan paket Phase 2 terpisah. Jangan menurunkan versi aplikasi di atas simpanan aktif.

Vegetasi jauh masih memperlihatkan bidang datar, detail kabin dan tebing belum merata, pantulan memakai panorama, serta kontak pembatas berkelanjutan dapat dihitung lebih dari sekali. Tidak ada simulasi percikan kendaraan masuk danau. Audio mesin masih sintetis. Penerimaan visual belum diberikan. Status setelah penyerahan adalah **STANDBY** sampai keputusan pemilik. Phase 3 belum dimulai.
