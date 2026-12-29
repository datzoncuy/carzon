# CARZON 3.8 • Uji singkat di HP

**Pertahankan instalasi lama.** Buka [prarilis 0.10.0-p38](https://github.com/datzoncuy/carzon/releases/tag/v0.10.0-p38). Pilih edisi dan renderer yang sama dengan 3.7. Untuk Infinix HOT 60 Pro yang sudah memakai GLES3, pilih Player GLES3 untuk bermain dan Developer GLES3 bila perlu Performance Lab atau Studio. Tidak perlu memasang keempat APK.

| APK ARM64 | ID aplikasi | Gunakan untuk |
|---|---|---|
| [Player GLES3](https://github.com/datzoncuy/carzon/releases/download/v0.10.0-p38/CARZON-P38-PLAYER-GLES3-arm64.apk) | org.carzon.game | Bermain |
| [Developer GLES3](https://github.com/datzoncuy/carzon/releases/download/v0.10.0-p38/CARZON-P38-DEVELOPER-GLES3-arm64.apk) | org.carzon.dev | Inspeksi dan laporan |
| [Player GLES2](https://github.com/datzoncuy/carzon/releases/download/v0.10.0-p38/CARZON-P38-PLAYER-GLES2-arm64.apk) | org.carzon.compat | Bermain di versi kompatibilitas |
| [Developer GLES2](https://github.com/datzoncuy/carzon/releases/download/v0.10.0-p38/CARZON-P38-DEVELOPER-GLES2-arm64.apk) | org.carzon.dev.compat | Inspeksi di versi kompatibilitas |

Android seharusnya menawarkan **Perbarui** saat ID dan sertifikat cocok. Bila instalasi ditolak, hentikan dan kirim tangkapan pesan. Jangan copot aplikasi atau hapus data. Keempat varian memiliki penyimpanan terpisah. Setelah pembaruan cek mobil terakhir, warna, velg, kontrol, rekor, riwayat dan satu laporan lama di Developer Studio.

## Urutan uji yang paling berguna

1. Tutup game sepenuhnya dan buka kembali. **Jangan buka pengaturan grafis atau jeda dulu.** Masuk Quick Race. Pakai kamera belakang, tahan GAS sejak hitung mundur, belok, lalu drift saat sudah melaju. Periksa api sejak mulai bergerak dan kepulan pertama di belakang ban. Lepaskan gas, rem hingga berhenti. Coba ulang di Free Drive dengan Auto Gas. Jika efek hilang, rekam sebelum dan sesudah jeda serta sebutkan mobil, peta, cuaca dan renderer.
2. Di **Free Drive → Port Velora**, ikuti jalan servis ke bundaran dengan pohon besar. Coba Kairo atau Bravon, tiga putaran ke tiap arah jika nyaman. Coba masuk gedung parkir terbuka, mundur ke parkir luar, lalu ikuti jalan servis ke A1.
3. Hadapkan mobil lurus ke pintu A1. Dekati perlahan, sekitar 10–15 km/jam. Saat berhenti di dalam, putar kamera, zoom dan ganti velg. Tekan **Selesai** dan biarkan mobil mundur otomatis sampai kontrol kembali. Coba diam dahulu, lalu tekan **GAS** ke arah pintu. Pintu harus bisa dibuka lagi saat itu juga. Periksa velg sesudah game dibuka ulang.
4. Di Developer Studio, cek pasir dekat jembatan, gedung tinggi dan plaza. Bandingkan lampu crane malam dan uap di kawasan industri. Coba cuaca **Kabut** di Port dan Lake Argent. Diam sejenak, perhatikan gerak lapisan rendah sambil mengecek keterbacaan jalan.
5. Saat HP sejuk, jalankan **Performance Lab → Quick Benchmark** di Port Velora, Aurex X1, 6 mobil, siang cerah, kamera belakang, otomatis, standar, Ultra, adaptif mati, 60 FPS, 20 detik. Gunakan seed 32 bila tersedia. Jangan rekam layar selama pengukuran. Jika nyaman, ulangi sekali dengan batas 120 FPS. Hentikan bila terasa panas atau aplikasi memberi peringatan.

Kirim **JSON** atau TXT dari Lab, keterangan singkat efek pertama, apakah A1 bisa langsung dikunjungi lagi, serta klip pendek bagian yang masih ganjil. Untuk laporan visual, sertakan ZIP Developer Studio supaya posisi kamera dapat diulang. Tandai edisi, renderer dan apakah pengaturan grafis sudah dibuka. Tidak diperlukan ADB atau kabel.
