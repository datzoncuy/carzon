# Phase 2.2 • Laporan QA cloud

**READY FOR OWNER DEVICE TEST** — persetujuan akhir masih PENDING.

Sumber APK 07fd027ae5b5ac2bb7cbe9160d2ce358db9ee9bf di [phase-2.2-lab](https://github.com/datzoncuy/carzon/tree/phase-2.2-lab). [Run 52123332503](https://github.com/datzoncuy/carzon/actions/runs/52123332503) lulus. Runner Ubuntu 24.04, JDK 17, Godot 3.6.3, Xvfb dan Mesa. Codex Cloud Debian 13 x86-64 juga menjalankan editor terverifikasi, Xvfb lokal tanpa root dan llvmpipe. Tanpa ADB, Windows, rilis, merge atau akses HP. Anggaran tambahan Rp0.

## Bukti

| Pemeriksaan | Hasil |
|---|---|
| Integritas | PASS. 59 entri ledger, 16 Master Pack, hash dasar dengan daftar perubahan Phase 2.2, referensi resource dan diff setelah ekspor |
| GLES2 dan GLES3 | PASS. Keduanya P21 TEST FAILURES 0. Dua mobil finis dengan 8 gerbang termasuk garis akhir. Waktu simulasi 33,267 dan 32,65 detik. AI finis pada uji terpisah dalam 35,35 dan 35,883 detik |
| Handling | PASS. 160 skenario pagar per model, uji rem, arah terbalik, pelanggaran batas, tabrakan dan finis setelah reset CP3 |
| UI dan viewport | PASS pada pengujian cloud. 1280 × 576, adaptif 0,7 ke 1. Batas zona menu dan hasil diperiksa, termasuk hasil di 1024 × 768. Demonstrasi GLES2 960 × 540. Belum menguji cutout atau sentuhan fisik |
| Lab | PASS. LAB PATH FAILURES 0 dan LAB FAILURES 0. Uji stop, kehilangan fokus, status PARTIAL saat baca ulang, pemulihan pilihan pemain, fixture termal level 3 dan 39 °C, multibarisan profil |
| Laporan | PASS. Fixture interval 10, 20, 30, 40, 100 ms menghasilkan 25 FPS, median 30 ms, p99 100 ms, low1 10 FPS. TXT memuat JSON identik. CSV dan PNG diperiksa. JSON menyimpan memori engine, sensor Android unavailable pada Linux |
| Skenario nyata di cloud | Visual Inspection 15 detik setelah pemanasan, PNG pose tetap. Graphics Comparison 5 × 30 detik setelah pemanasan masing-masing 5 detik. Demo Quick 20 detik pada checkpoint 2c31a27, perekaman memengaruhi waktu frame |
| APK aktual | PASS. Dua paket terpisah ARM64, minimum SDK 21, target 36, debug v1/v2/v3 diverifikasi CI dan lokal. zipalign -c -P 16 4 lulus CI. Tidak ada uses-permission di hasil aapt. DEX LabBridge, pengaturan modul, skrip terkompilasi, audio, lisensi dan 15 tekstur tiap APK diperiksa |
| Keutuhan R04 | main tetap b36a949. Aset, shader, suara, kelas fisika, balapan, trek dan AI tidak diubah. Pemeriksaan persepsi visual dan audio Android tetap PENDING |

### Graphics Comparison • contoh cloud saja

GLES3 llvmpipe, Vanta R, layar 1280 × 720. Angka menguji fungsi pelaporan. Jangan memilih profil ponsel berdasarkan angka ini.

| Profil | Render | Interval | Detik | FPS | P95 ms |
|---|---|---:|---:|---:|---:|
| Legacy | 960 × 540 | 877 | 30,009 | 29,2 | 40,476 |
| Low | 1120 × 630 | 725 | 30,047 | 24,1 | 50,669 |
| Medium | 1200 × 675 | 578 | 30,003 | 19,3 | 64,362 |
| High | 1280 × 720 | 340 | 30,014 | 11,3 | 102,698 |
| Ultra | 1280 × 720 | 160 | 30,056 | 5,3 | 228,594 |

Ultra tidak menyelesaikan satu putaran dalam jendela waktu ini. COMPLETE berarti interval pengukuran selesai. Hanya Physics & Gameplay yang juga mensyaratkan finis.

### Artefak dan keterbatasan

[Artefak 17981591968](https://github.com/datzoncuy/carzon/actions/runs/52123332503/artifacts/17981591968) dengan retensi satu hari. Digest ZIP yang diunduh identik dengan metadata GitHub. Kedua APK 29.676.429 byte masing-masing.

```
7938513c16c1ec8148bcbf6bea8b6557c0f8931f534ffe96399e2fd5493ad0b5  CARZON-P22.zip
8a5f392d8bdf277317357d7ca16634e120459983c5c7e0c70274e87496cff883  CARZON-P22-GLES3-arm64-qa.apk
36453c7c9e19af65f716a13882cdc7bf7f306c167ac89f62792a58379cf42163  CARZON-P22-GLES2-arm64-qa.apk
```

Run awal 52122800342 gagal pada pemeriksaan hash project.godot setelah editor mengurutkan bagian android. Diperbaiki dengan menyimpan urutan kanonis. Pesan impor set_path untuk aerial_grass_rock-Diffuse.jpg seperti R04 masih muncul. Tidak menghalangi pemuatan, uji atau ekspor. Tidak ada klaim bahwa masalah impor sudah hilang.

**PENDING di HP** — pemasangan, startup modul Android, pembacaan PSS, suhu dan status termal, ekspor melalui pemilih dokumen, clipboard, bagikan, background/resume dan pemulihan setelah proses benar-benar dihentikan, latensi dan kenyamanan sentuhan, audio dan GPU. Jangan sengaja memanaskan perangkat. Stress, Endurance dan Physics diuji melalui jalur dipercepat serta fixture, belum melalui sesi penuh di perangkat. Batas overhead sensor dan penyimpanan perlu dinilai di HP. Uji manusia dan persetujuan pemilik diperlukan sebelum merge atau kelulusan penuh.
