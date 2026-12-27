# Lake Argent • Petunjuk tinjauan dan uji ulang 2.1 R04

## Buka paket

Ekstrak paket tinjauan ke folder baru dengan struktur aslinya. Buka build/p21/review-04.html di browser lokal. Halaman perbandingan tidak memerlukan jaringan. Geser pembatas gambar, pilih profil, atau buka file PNG dari tautan di bawah gambar. Semua hasil di build/p21/r04 adalah pengujian revisi 04. File desktop-wide dan desktop berisi perbandingan lokal terpisah. Video Android memakai bingkai viewport dan efek suara hasil rekonstruksi.

APK yang diuji ada di build/CARZON-P21-GLES3-arm64-debug-04.apk dan build/CARZON-P21-GLES2-arm64-debug-04.apk. File .sha256 disimpan di sebelahnya. Ini versi debug untuk evaluasi. Jangan gunakan untuk distribusi rilis resmi. Pilih aplikasi CARZON Alpine GL3 untuk perangkat uji ini. Gunakan CARZON Alpine untuk jalur alternatif. Phase 0, 1 dan 2 memakai paket berbeda.

1. Pilih Vanta R atau Elara GT di garasi. Buka pengaturan untuk memilih profil, skala adaptif atau audio.
2. Tekan Mulai Balap. Setelah hitung mundur, tahan GAS dan gunakan panah. REM / R memperlambat mobil dan mengaktifkan mundur setelah berhenti.
3. Lewati tujuh checkpoint berurutan dan gerbang finis. CAM mengubah jarak kamera. RESET mengembalikan mobil ke gerbang terakhir dengan penalti 2 detik.
4. Pilih jeda untuk mengubah pengaturan, melanjutkan, mengulang atau kembali ke garasi. Waktu terbaik hanya ditulis untuk putaran manual yang valid.

## Sumber dan ekspor

Arsip build/p21/source-04.zip berisi proyek mandiri argent21, skrip alat produksi dan salinan ledger. Berkas .import di sisi tekstur menyimpan parameter impor. Cache direktori .import dibuat ulang oleh editor. Simpan arsip asli dan ekstrak di folder baru. Gunakan Godot Standard 3.6.3 stable a3378686f, template ekspor Android resmi yang sama, JDK 17 dan Android SDK dengan build-tools 36.1.0. Instalasi lokal yang dipakai saat pengujian menyimpan pengaturan Android dan tanda tangan debug di luar repositori. SDK, editor, keystore dan kredensial tidak dibundel. Lingkungan lain memerlukan konfigurasi ekspor lokal sendiri.

Jalankan dari root hasil ekstraksi baru dengan PowerShell 7. Folder kerja pengembangan sudah memiliki salinan APK dan CSV. Alat menolak menimpa hasil yang ada.

```powershell
pwsh -NoProfile -File tools/build-alpine.ps1 -Renderer GLES3 -Revision 04
pwsh -NoProfile -File tools/build-alpine.ps1 -Renderer GLES2 -Revision 04
python tools/check_alpine.py 04
```

Parameter Portable, Java dan Sdk dapat dipakai untuk lokasi lain. Kompilasi ulang di mesin berbeda dapat menghasilkan hash berbeda. Gunakan hash APK yang dilaporkan untuk memeriksa berkas hasil pengujian. Skrip tools/alpine_art.py merekam cara pembuatan sebagian aset. Tidak perlu dijalankan sebelum ekspor. Berkas art yang sudah jadi dan sumber tekstur berlisensi sudah ada.

## Peta kode

| Lokasi di argent21 | Fungsi |
| --- | --- |
| main.tscn dan main.gd | Siklus layar, viewport, kamera, partikel, profil dan pengujian |
| hud.gd dan profile.gd | Tata letak responsif, input dan simpanan dengan cadangan |
| road.gd, vehicle.gd dan race.gd | Geometri lintasan, kendaraan 60 Hz, grip, suspensi, perhitungan checkpoint, AI dan penalti |
| coach.gd, coach.shader dan glass.shader | Penampang bodi, LOD, roda, kaca, material dan lapisan cat |
| batch.gd, valley.gd dan markers.gd | Mesh gabungan, sektor, vegetasi, bangunan serta gerbang |
| tarmac.shader, range.shader, forest.shader dan water.shader | Aspal, relief, angin serta animasi danau |
| sounds.gd dan art/*.raw | Mesin, angin, ban, benturan serta penanda balapan |
| metrics.gd dan tests/ | Statistik monoton, uji lokal, pembanding gambar dan simulasi |

## Pengujian

check.gd dijalankan saat membangun kedua paket. Untuk uji lokal lain gunakan argumen Godot --path argent21 --video-driver GLES3 --script res://tests/handling.gd. Ganti skrip dengan viewport.gd atau compare.gd untuk menguji tata letak dan kamera. compare.gd menulis ke build/p21/r04 yang harus sudah ada. Pengujian desktop tidak masuk paket APK.

Hanya gunakan HP yang diizinkan. Pastikan CARZON sudah tampil penuh sebelum input dan penyalinan bukti. Hentikan saat kehilangan fokus atau koneksi. Jangan membuka aplikasi lain, mencatat layar sistem, mengirim tombol sistem, mengubah pengaturan HP, atau menyalin log global. Konfirmasi paket yang aktif tanpa menyimpan identitas aplikasi lain. Ponsel menjalankan pengujian internal melalui perintah berikut dari garasi.

| Tombol | Operasi | Bukti internal |
| --- | --- | --- |
| J | Simulasi melewatkan gerbang | SKIP rejected=True |
| F | Lap otomatis dengan hitung mundur dan papan hasil | FINISH dan waktu |
| T | Lima profil berturut-turut | r2-profiles.json serta r4-profiles0.png hingga r4-profiles4.png |
| Y | Permintaan batas 120 FPS pada High dan Ultra | r2-pressure.json |
| B | Durasi ukur 600 detik setelah pemanasan 5 detik | r2-soak.json |
| V | Rekam viewport satu lap dengan mobil aktif | drive2104.frames dan drive2104.csv |
| P | Simpan gambar dari viewport saat ini | drive.png |

Nama r2 pada JSON adalah nama internal bawaan untuk revisi 02 hingga 04. Periksa hash APK, tanda RUN dan DONE dari PID CARZON saat ini, kelengkapan jumlah baris, durasi dan tier. Salin hasil ke direktori revisi yang benar sebelum pengujian ulang. Jangan memakai hasil yang berakhir CANCEL. Gambar P berubah setiap kali diambil. Pertahankan arsip terpisah dengan nama unik. Rekaman V menolak menimpa video di penyimpanan aplikasi. Rekaman ini tidak mengukur kecepatan rendering.

Untuk memeriksa perbandingan aspal, jalankan python tools/audit_alpine_screen.py dari folder paket tinjauan dengan Python dan Pillow. Untuk rekonstruksi audio Android gunakan tools/alpine_audio.py --phone pada salinan kerja yang berisi art dan data mentah viewport Elara GT. Alat menggunakan video-telemetry.csv dan drive2104.frames di build/p21/r04. Arsip tinjauan memuat video terkompresi dan telemetri. Data mentah berukuran besar hanya disimpan lokal.
