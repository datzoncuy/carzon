# CARZON • Catatan pengujian fisik Phase 0

**26 Desember 2026 · Infinix HOT 60 Pro · USB ADB 1.0.41 (37.0.0).** Perangkat yang disetujui pemilik adalah HOT 60 Pro, menggantikan asumsi Hot 6 pada pack. Tanpa nomor seri, data akun, tangkapan layar sistem atau log perangkat mentah.

## Perangkat dan build

| Parameter | Bukti |
|---|---|
| Sistem operasi dan ABI | Android 16, API 36, arm64-v8a |
| GPU | ARM Mali-G57 MC2, OpenGL ES 3.2 tersedia, GLES2 dipakai probe |
| RAM dan layar | MemTotal 7.51 GiB, layar fisik 1080 × 2400, jendela landscape 2400 × 1080 |
| Profil | Godot 3.6.3 Standard, 864 × 486 internal tetap, rasio 16:9, batas 60 FPS |
| APK | CARZON-P0-arm64-debug-02.apk, org.carzon.probe, 0.1.0-p0 (1), min 21 / target 36 |
| SHA-256 lokal dan di HP | `5e05467305b89231db41c68f31e39f5dcbbf9fa2dfcdbb9d76135d70f3d83de1` |
| Ukuran | APK 14.335.484 byte. Sampel du -sk saat uji menunjukkan direktori kode 47.231 KiB dan data privat 74 KiB. Angka ini tidak mencakup seluruh cache sistem. |
| Provenans | Build lokal, belum ada commit atau rilis. Source, template, lisensi, dan konfigurasi ada di [laporan Phase 0](PHASE_0.md). |

## Pengujian interaktif

ADB sempat kehilangan koneksi. Setelah HP tersambung kembali dan otorisasi diterima, instalasi menggunakan `adb -d install --no-streaming -t` berhasil. Intent generik menggunakan opsi -p gagal di perangkat ini. Perintah dengan nama komponen eksplisit di bawah berhasil. Tidak perlu mengubah APK.

| Skenario | Bukti yang diamati | Hasil |
|---|---|---|
| A01 • instalasi dan startup | Paket yang terpasang cocok dengan SHA-256 lokal. Cold pertama 1.066 ms, WaitTime 1.125 ms. Cold kedua setelah proses probe dihentikan 712 ms, WaitTime 816 ms. | PASS |
| A01 • tampilan | Gambar viewport Android memperlihatkan jalan, marka, bukit, pepohonan, mercusuar, HUD dan tombol. Orientasi landscape sesuai laporan aplikasi. | PASS |
| A02 • sentuh | Sentuhan layar via ADB pada jendela yang terkonfirmasi aktif mengubah status JEDA/LANJUT, KAMERA dan UJI. Perubahan kamera atau jeda menghentikan pengukuran. | PASS |
| A03 • suspend dan resume | Home saat pengukuran, lalu kembali melalui activity yang sama. Terlihat peristiwa SUSPEND dan RESUME. Hot return 136 ms, WaitTime 151 ms. LANJUT menghasilkan running=True dan test=False, sesuai pembatalan uji. | PASS |
| A03 • relaunch | Peluncuran baru melaporkan READY, PREVIEW 0, TOUCH 2 dan MEASURING. Tidak memakai sampel dari sesi yang terputus. | PASS |

TotalTime dari Android Activity Manager mengukur peluncuran activity, bukan waktu hingga seluruh scene siap dimainkan. Sentuhan terinjeksi menguji respons event, bukan latensi dari ujung jari ke layar. Gambar pratinjau diambil sebelum pengukuran. FPS sesaat pada gambar tidak mewakili benchmark.

## Cara pengukuran

Gunakan [runbook](PROBE_RUNBOOK.md) dengan izin pengguna. Periksa model dan fokus aplikasi sebelum mengirim event. Contoh perintah yang digunakan pada perangkat ini:

```text
adb -d get-state
adb -d shell getprop ro.product.model
adb -d shell am start -W -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -n org.carzon.probe/com.godot.game.GodotApp
adb -d shell "dumpsys window | grep mCurrentFocus | grep org.carzon.probe/"
adb -d shell "dumpsys meminfo org.carzon.probe | grep 'TOTAL PSS:'"
adb -d shell "dumpsys battery | grep 'temperature:'"
adb -d shell "dumpsys thermalservice | grep 'Thermal Status:'"
adb -d shell run-as org.carzon.probe cat files/probe-result.json
```

Uji terukur terpisah dari uji interupsi. Kamera dan adegan otomatis, HP tersambung USB, tanpa sentuhan lanjutan selama pengukuran. Pemanasan 5 detik dikecualikan. Waktu frame adalah interval antarpanggilan _process berdasarkan jam monotonik. Nilai ini tidak mengukur presentasi panel atau waktu GPU langsung. P95 memakai nearest rank. Suhu diukur pada baterai. PSS adalah bagian RAM proses termasuk alokasi bersama yang dibagi proporsional. Pengambilan statistik ADB dapat menambah beban.

## Hasil aktual • PASS

Satu sesi penuh sesudah cold launch kedua. Kedua sumber hasil, pesan COMPLETE dari proses aktif dan JSON privat aplikasi, identik. Penghitungan ulang 18.001 / 300,002843 menghasilkan 60,002765 FPS. Pembulatan dan posisi batas interval menjelaskan selisih kecil dari batas 60 FPS.

| Metrik | Hasil |
|---|---:|
| Durasi pengukuran | 300,002843 detik |
| Interval | 18.001 |
| FPS rata-rata | 60,002765 |
| Waktu minimum | 4,127 ms |
| Median | 16,680 ms |
| P95 | 18,407 ms |
| Maksimum | 32,961 ms |
| Interval >50 ms | 0 |

Batas 16,67 ms untuk setiap frame 60 FPS tidak selalu terpenuhi. Interval terlama tetap di bawah 33,33 ms. Tidak terlihat crash, kehabisan memori, ANR atau interupsi selama sesi. Pengukuran tidak membuktikan nol frame presentasi yang terlewat.

### Sampel sumber daya

Waktu relatif dari tombol mulai, termasuk pemanasan. Pra-uji diambil tepat sebelum sentuhan dan 309 detik sesudah sesi selesai. Angka desimal pada tabel berikut memakai titik agar konsisten dengan CSV mentah.

| Offset | Jam lokal | PSS KiB | PSS MiB | Baterai °C | Status termal |
|---|---|---:|---:|---:|---:|
| Pra-uji | 07:38:38 | 242851 | 237.16 | 34.5 | 0 |
| 35 s | 07:39:15 | 244136 | 238.41 | 34.4 | 0 |
| 65 s | 07:39:44 | 232634 | 227.18 | 34.4 | 0 |
| 125 s | 07:40:44 | 229321 | 223.95 | 33.9 | 0 |
| 186 s | 07:41:45 | 225011 | 219.74 | 32.6 | 0 |
| 245 s | 07:42:45 | 223139 | 217.91 | 32.2 | 0 |
| 309 s | 07:43:49 | 220605 | 215.43 | 32.4 | 0 |

Rentang PSS seluruh sampel 215,43–238,41 MiB. PSS tidak menunjukkan kenaikan berkelanjutan. Angka maksimum ini hanya maksimum sampel, bukan puncak absolut. [Status termal Android 0](https://developer.android.com/reference/android/os/PowerManager#THERMAL_STATUS_NONE) pada semua sampel. Pengukuran diskret tidak menyingkirkan perubahan di antara sampel.

Bukti lokal di build/ yang diabaikan Git: android-preview.png, android-result.json, android-samples.csv, APK revisi 02 dan berkas SHA-256. Hanya viewport aplikasi yang direkam. Tidak ada video, audio, pengujian lap panjang, kendaraan, lawan atau pengukuran GPU terpisah pada Phase 0.

**Gate teknis A01–A03 lulus untuk build dan HP ini.** Keputusan pemilik untuk tahap berikutnya belum diberikan.
