# Keputusan teknis Phase 0 • 26 Desember 2026

**Rekomendasi akhir untuk persetujuan pemilik adalah Godot 3.6.3 Stable Standard, GLES2, GDScript dan APK native ARM64.** Pertahankan ini sebagai konfigurasi acuan prototipe pertama, dengan sasaran awal 30 FPS stabil pada perangkat uji. Belum ada pekerjaan Phase 1 atau persetujuan publikasi.

## Alasan

- [Pengukuran pada Infinix HOT 60 Pro](DEVICE_TEST.md) memvalidasi instalasi, startup, kontrol, interupsi dan jalur ekspor. Beban diagnostik mencapai rerata 60,00 FPS dengan p95 18,407 ms pada 864 × 486. Anggaran 30 FPS adalah 33,33 ms per interval. Selisih tersebut masih harus diuji kembali dengan fisika, kendaraan dan HUD. Angka ini tidak dapat diterjemahkan langsung menjadi anggaran GPU tersisa.
- Referensi aktual HOT 60 Pro menjalankan Android 16/API 36, arm64-v8a, Mali-G57 MC2, ES 3.2. Pemilihan GLES2 didasarkan pada hasil yang terukur. Perangkat tidak terbatas pada GLES2.
- [Godot 3.6.3 resmi](https://godotengine.org/download/archive/3.6.3-stable/) dengan template Standard yang sama berhasil memakai JDK 17 dan SDK 36 lokal. Penyimpanan awal sekitar 1,33 GiB termasuk arsip. Pengeluaran Rp0, lisensi MIT beserta pemberitahuan pihak ketiga disertakan. Blender dan engine kedua belum diperlukan untuk probe.
- [Godot 4.8 Compatibility](https://docs.godotengine.org/en/4.8/about/system_requirements.html) layak diuji jika fitur atau pemeliharaan proyek membutuhkan versi lebih baru. Belum ada perbandingan langsung dengan GLES3, Vulkan atau Unity. Tidak ada bukti bahwa GLES2 lebih cepat daripada seluruh alternatif.
- Adegan statis, kamera otomatis dan batas 60 FPS tidak mengukur balapan atau resolusi layar asli. Jangan menetapkan dukungan perangkat lain atau preset Ultra berdasarkan uji tunggal ini.

## Batas keputusan dan fallback

Saat pemilik menyetujui tahap selanjutnya, pertahankan APK revisi 02 sebagai pembanding. Uji beban permainan pada perangkat yang sama. Jika p95 berulang kali melampaui 33,33 ms, ukur penyebab dan turunkan kompleksitas visual sebelum menambah konten. Jika keterbatasan renderer menghalangi target kualitas, ajukan uji A/B terpisah pada rute, resolusi, durasi dan kondisi termal yang setara. Kembali ke baseline terukur bila alternatif tidak memenuhi target. Jangan menurunkan ambang menjadi 20 FPS tanpa persetujuan.

**Status:** rekomendasi teknis selesai, persetujuan pemilik untuk engine dan Phase 1 masih ditunggu.
