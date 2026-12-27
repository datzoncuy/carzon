# CARZON 3.1 QA • panduan untuk Infinix HOT 60 Pro

**Mulai dari CARZON-P31-GLES3-arm64-qa.apk.** Buka **CARZON 3.1 QA GL3**. Ini APK uji 0.4.1-p31 (9). CARZON lama dan QA 3.0 tetap bisa dipakai. Data dan riwayatnya terpisah. Simpan aplikasi lama. Tidak perlu login, laptop, USB atau ADB.

APK GL2 adalah cadangan jika GL3 gagal berjalan, tampilan rusak atau muncul layar hitam. ID aplikasi masing-masing org.carzon.beamqa3 dan org.carzon.beamqa2. Tanda tangan QA bersifat sementara. Build mendatang mungkin menggunakan tanda tangan berbeda. Jika Android menolak pemasangan, catat pesan persisnya dan berhenti. Jangan hapus data, mencopot aplikasi atau mematikan pengamanan.

## Lihat perubahan dalam dua menit

1. Di garasi pilih **NIVRA S**, masuk **PENGATURAN → HIGH → KEMBALI**. Ketuk tombol waktu di kiri **PERFORMANCE LAB** untuk membandingkan PAGI, SIANG, SORE dan MALAM. Pilih MALAM dan pastikan pilihan tetap tersimpan setelah aplikasi dibuka kembali.
2. Buka **PERFORMANCE LAB → 07 LIGHTHOUSE**. Pilih NIVRA S, HIGH, MALAM dan 45 DETIK. Tekan **MULAI UJI**. Tunggu sekitar 50 detik termasuk pemanasan. Mobil akan mengerem untuk memberi kesempatan lawan menyalip. Ini bagian khusus skenario uji.
3. Menjelang CP 06 kamera berpindah ke atas. Sorot semestinya mengikuti mobil kuning, beralih ke mobil biru saat menyalip, lalu menyapu kembali. Periksa **COMPLETE**, satu atau lebih alih sorot dan keluar zona, serta nol salah target. Pilih **JSON** untuk menyimpan laporan lengkap. Jalankan saat SIANG untuk pembanding bila perlu. Lampu semestinya mati dengan nol perpindahan.
4. Pilih **06 VISUAL INSPECTION**, ketuk **KAMERA** untuk memilih **CP 02 • DERMAGA** atau **CP 06 • MERCUSUAR**. Pilih waktu dan 15 detik. Mulai uji dan ketuk **PNG** setelah selesai. Ulangi dari sudut yang sama untuk waktu lain. Prioritaskan CP 02 pagi dan CP 06 malam. Kamera khusus ini memotret pemandangan. Untuk mengamati sorot berpindah gunakan Lighthouse.
5. Kembali ke garasi dan pilih **MULAI BALAP**. Coba satu putaran dalam SORE atau MALAM, termasuk pengereman, CAM, RESET dan jeda. Perhatikan sorot lampu depan, mobil lawan, keterbacaan belokan, perubahan tingkat detail serta getaran bodi atau latar.

## Uji kelancaran dengan kondisi yang sama

Buka **01 QUICK BENCHMARK**. Untuk pembanding Phase 3.0 gunakan GLES3, SIANG, Nivra S dan **40 DETIK**. Setiap pengujian memiliki pemanasan tambahan 5 detik. Pertahankan mode daya dan pengaturan layar. Catat suhu awal dan hindari pengisian daya. Jalankan bertahap saat HP dingin.

| Urutan | Profil | Diagnosis | Tujuan |
|---|---|---|---|
| 1 | High | STANDAR | Bandingkan dengan 56,92 FPS versi sebelumnya |
| 2 | Ultra | STANDAR | Ukur konfigurasi baru FXAA tanpa glow |
| 3 | Ultra | MSAA 2X | Bandingkan dengan konfigurasi AA dan glow sebelumnya |
| 4 | Ultra | ADAPTIF | Cek kelancaran dan perubahan ukuran render |
| 5 | High | TANPA INTERPOLASI | Bandingkan getaran mobil dan kamera dengan nomor 1 |
| 6 | Ultra | MANUAL lalu MANUAL ADAPTIF | Tekan gas dan setir sendiri seperti biasa |
| Opsional | High | PSS MIN | Kurangi frekuensi pembacaan memori |
| Opsional | Medium | STANDAR | Cek sasaran 60 FPS pada beban lebih ringan |

Jika waktu terbatas, kirim nomor 1 sampai 4 dan Lighthouse terlebih dahulu. Untuk melihat pengaruh pencahayaan ulangi nomor 1 dengan MALAM. Saat ragu, ulangi tes paling berbeda dengan urutan terbalik. Jangan berpindah aplikasi selama uji. Gunakan HENTIKAN atau II di uji manual bila HP panas. Setelah THERMAL STOP biarkan perangkat mendingin. Jika SENSOR TIMEOUT, laporkan statusnya.

**Kirim kembali** JSON setiap sesi, atau teks dari SALIN bila penyimpanan gagal, beserta PNG dan komentar pendek. BAGIKAN membuka pilihan berbagi Android. RIWAYAT memuat 12 sesi terakhir. Simpan berkas sebelum melakukan banyak pengujian. Catat nama profil, waktu, CP saat tersendat, apakah yang bergetar mobil atau seluruh gambar, dan perbedaannya saat bermain biasa. Jika tersedia, sertakan laporan sesi terputus. Tidak perlu menyertakan data akun atau nomor perangkat.
