# CARZON 3 QA • panduan HP

**Mulai dari CARZON-P30-GLES3-arm64-qa.apk** di Infinix HOT 60 Pro. Ini APK pengujian ARM64 0.4.0-p30 (8). Pasang dari berkas yang diserahkan bersama checksum. Buka **CARZON 3 QA GL3**. Aplikasi akan membuat ruang data QA sendiri. Skor dan riwayat aplikasi lain tidak disalin. Biarkan CARZON lama dan QA Phase 2.2 terpasang.

GLES2 adalah pembanding jika GL3 gagal dibuka, menampilkan layar hitam atau bermasalah. Namanya **CARZON 3 QA GL2**. Keduanya punya ID berbeda. Tanda tangan QA sementara dapat berubah saat build ulang. Bila Android menolak karena konflik paket atau tanda tangan, hentikan instalasi dan kirimkan teks penolakan. Jangan hapus aplikasi, data, atau menonaktifkan proteksi perangkat.

## Pemeriksaan singkat

1. Di garasi, ketuk **PENGATURAN**, pilih **High**, lalu kembali. Lihat Vanta R, Elara GT dan Nivra S dari tombol bawah. Pilih **NIVRA S → MULAI BALAP**. Uji satu putaran dengan gas, rem dan kemudi. Coba CAM, RESET dan jeda. Periksa suara mesin, kaca, roda, sambungan bodi, garis aspal, pepohonan, dermaga, air dan atap galeri. Setelah finis, kembali ke garasi dan cek apakah rekor tersimpan setelah aplikasi dibuka lagi.
2. Ketuk **PERFORMANCE LAB → Quick Benchmark**. Ketuk opsi untuk mengganti nilai. Pilih **STANDAR**, mobil yang sama dengan uji High sebelumnya, **High**, **40 detik**. Jika lupa mobil sebelumnya, pakai Vanta R untuk seluruh perbandingan berikut dan sebutkan pilihan itu.
3. Ketuk **MULAI UJI**, tunggu 5 detik pemanasan dan 40 detik pengukuran. Mobil berjalan sendiri. Jangan pindah aplikasi. Pilih **SALIN** dan tempel hasil ke percakapan. **JSON** menyimpan detail dan **BAGIKAN** membuka pilihan berbagi. Jika terputus, hasil parsial tetap dibedakan dari COMPLETE. Tombol **RIWAYAT** dan **LAINNYA** membuka hingga 12 sesi terbaru.
4. Pilih **Visual Inspection → Nivra S → High → 15 detik → MULAI UJI**. Setelah selesai, ketuk **PNG** untuk menyimpan gambar. Kirim PNG dan keterangan bagian visual yang perlu dibenahi. Bila sempat, jalankan **Physics & Gameplay** dengan Nivra S selama 60 detik untuk memeriksa reset, AI dan finis.
5. Jika HP nyaman, jalankan **Graphics Comparison** sekali dengan mobil yang sama dan 30 detik per profil. Siapkan sekitar 175 detik. Simpan JSON. Lakukan bagian berikut pada sesi terpisah setelah HP dingin.

## Mengurai stutter Ultra

Pilih **Quick Benchmark**, Ultra dan 40 detik. Ketuk **DIAGNOSIS** untuk berpindah variasi. Pertahankan mobil, kamera awal, kecerahan, mode baterai dan pengaturan layar yang sama. Mulai setiap sesi pada suhu awal yang mirip. Hindari sambil mengisi daya. Catat bagian lintasan saat tersendat, khususnya saat mendekati galeri atau mengulang putaran. Simpan hasil sebelum menjalankan tes berikutnya.

| Urutan | Diagnosis | Yang dilakukan |
|---|---|---|
| 1 | STANDAR | Biarkan mobil berjalan otomatis pada resolusi tetap. |
| 2 | ADAPTIF | Biarkan resolusi menyesuaikan sebagaimana opsi adaptif di permainan biasa. |
| 3 | MANUAL | Kendarai sendiri di resolusi tetap, langsung mulai saat kontrol muncul. |
| 4 | MANUAL ADAPTIF | Kendarai sendiri dengan resolusi adaptif. |
| Opsional | AA MATI lalu FXAA | Bandingkan dengan STANDAR untuk mengisolasi biaya perataan tepi. FXAA tersedia di GLES3. |
| Opsional | PSS MIN | Uji dengan pembacaan memori proses lebih jarang. Proteksi panas tetap aktif. |

Jika waktu terbatas, prioritaskan **High STANDAR**, **Ultra STANDAR**, **Ultra ADAPTIF**, dan **PNG Nivra**. Untuk memastikan pola, ulangi pasangan paling berbeda dalam urutan terbalik saat perangkat dingin. Hasil manual dipengaruhi jalur dan cara menyetir. Jangan mengira rasanya lancar berarti angka FPS tertentu.

**Berhenti jika HP panas** dengan HENTIKAN, atau II di uji manual. Jangan memaksa melanjutkan sesudah THERMAL STOP. Kirim laporan beserta statusnya meski terhenti. Sensor yang tidak tersedia tidak bisa memberi perlindungan berbasis sensor tersebut.

## Yang dikirim kembali

Kirim ringkasan atau JSON tiap sesi, PNG, nama HP, versi Android, varian GL, pilihan adaptif saat balap biasa, dan komentar singkat. Tuliskan mobil, lokasi tersendat atau artefak, profil dan apakah muncul lagi saat diulang. Hindari informasi akun atau nomor perangkat. Tidak perlu USB, ADB, atau pengiriman data otomatis.
