# CARZON QA • Panduan uji di HP

Mulai dengan **CARZON QA GL3** (ARM64, 0.3.6-p22, kode 7). Pilih GL2 bila GL3 tidak terbuka atau untuk membandingkan renderer. Keduanya aplikasi terpisah dari CARZON Alpine lama. Jangan hapus aplikasi atau data lama. Unduh dari paket sesi ini, periksa nama dan checksum, lalu buka APK di Android. Jika Android memblokir pemasangan, catat pesannya dan berhenti. Tidak perlu USB, akun, koneksi saat bermain atau izin akses penyimpanan luas.

1. Biarkan HP dingin. Catat apakah sedang diisi daya dan apakah mode hemat daya aktif. Mulai dengan layar landscape, kecerahan yang sama dan tanpa perekam layar.
2. Di garasi ketuk **Performance Lab**. Pilih **Quick Benchmark**. Ketuk mobil sampai Vanta R, grafis sampai High dan durasi sampai 40 detik. Ketuk **Mulai Uji**. Biarkan mobil menyetir sendiri selama sekitar 45 detik.
3. Tunggu **Complete**. Ketuk **Salin**, lalu tempel hasilnya di percakapan. Untuk rincian, ketuk **JSON**, pilih folder lokal dan simpan. Kirim JSON itu bersama ringkasannya. **Bagikan** membuka pemilih aplikasi untuk teks lengkap. TXT dan CSV juga tersedia. Tidak ada kiriman otomatis.
4. Setelah dingin, jalankan **Graphics Comparison** 30 detik per profil, sekitar 2 menit 55 detik termasuk pemanasan. Gunakan mobil yang sama. Kirim JSON kedua. Saran profil tidak mengubah pengaturan permainan.
5. Bila waktu memungkinkan, uji **Physics & Gameplay** selama 60 detik, kemudian **Visual Inspection** 15 detik. Ketuk **PNG** di hasil visual dan kirim gambarnya. Periksa apakah suara, arah mobil, kamera dan tampilan normal tetap baik ketika kembali ke garasi.
6. Coba **Hentikan** dan berpindah ke layar utama pada dua sesi pendek yang berbeda. Periksa **Riwayat** setelah membuka kembali aplikasi. Laporan terputus tidak boleh bertanda Complete. Ketuk **Lainnya** untuk menelusuri 12 sesi terakhir. Simpan laporan penting sebelum tertimpa.
7. Stress Test dan Endurance Test bersifat lanjutan. Lakukan setelah uji pendek stabil, mulai dari durasi terpendek dan tetap awasi HP. Segera hentikan bila panas, muncul peringatan sistem atau perangkat tidak nyaman dipegang. Jangan memaksa uji ulang. Sensor bisa tidak tersedia.

Jika ada masalah, kirim varian GL2/GL3, nama mode, tombol terakhir, gejala dan foto layar tanpa data pribadi. Jika Bagikan tidak membuka dialog, coba tempel teks dari clipboard. Jika sensor bertanda unavailable, kirim apa adanya. Ketika aplikasi ditutup paksa, sesi dapat tertinggal sebagai PARTIAL dengan sampel terakhir yang sempat disimpan.

Build ini menggunakan tanda tangan uji sementara. Build CI lain dapat memiliki tanda tangan berbeda. Jangan gunakan APK ini sebagai pembaruan aplikasi lama. Bila ada konflik pemasangan, laporkan tanpa mencopot aplikasi. Keputusan kelulusan dan merge menunggu pemilik.
