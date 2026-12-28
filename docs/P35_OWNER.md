# CARZON 3.5 • Uji singkat di HP

**0.7.0-p35 (14)** · Android ARM64 mulai Android 5.0 · pengujian sebelum persetujuan produksi

## Pilih satu APK

| Jika ingin | Unduhan utama | Alternatif kompatibilitas |
|---|---|---|
| Balapan dan Performance Lab | [Player GLES3](https://github.com/datzoncuy/carzon/releases/download/v0.7.0-p35/CARZON-P35-PLAYER-GLES3-arm64.apk) | [Player GLES2](https://github.com/datzoncuy/carzon/releases/download/v0.7.0-p35/CARZON-P35-PLAYER-GLES2-arm64.apk) |
| Fitur di atas dan inspeksi visual | [Developer GLES3](https://github.com/datzoncuy/carzon/releases/download/v0.7.0-p35/CARZON-P35-DEVELOPER-GLES3-arm64.apk) | [Developer GLES2](https://github.com/datzoncuy/carzon/releases/download/v0.7.0-p35/CARZON-P35-DEVELOPER-GLES2-arm64.apk) |

Pilih edisi dan renderer yang sama dengan aplikasi 3.4 di HP. Kalau laporan visual sebelumnya dibuat dengan Developer GLES3, perbarui **Developer GLES3** untuk memeriksa lokasi yang sama. Bila ingin menguji permainan biasa saja, gunakan Player GLES3. Tidak perlu memasang keempat APK.

1. Unduh dari tabel atau [halaman resmi](https://github.com/datzoncuy/carzon/releases/tag/v0.7.0-p35). Ketuk APK di Unduhan. Periksa nama aplikasi, lalu pilih **Perbarui**.
2. Jika Android menawarkan instalasi baru saat seharusnya memperbarui, batalkan dahulu dan periksa varian. Setiap kombinasi edisi dan renderer menyimpan data sendiri. Jika muncul konflik, simpan tangkapan pesan. Jangan hapus aplikasi, data atau laporan lama.
3. Pastikan pilihan mobil, cat, pelat, rekor, pengaturan dan daftar laporan lama masih ada. Pada save lama **Auto Gas** mulai dengan OFF dan **Target FPS** mengikuti Profil.

## Coba dulu sekitar lima menit

1. Di garasi, pilih **Kairo DRS**. Buka **Pengaturan**, pilih High, Target FPS 60 dan Auto Gas 82%. Kembali dan pilih **Free Drive → Port Velora → Sendiri → Mulai**.
2. Pastikan mobil berakselerasi sendiri. Belok dan rem seperti biasa. Di atas 18 km/jam, coba tahan **DRIFT** sebentar sambil membelok pada ruang lebar, lalu lepaskan dan koreksi setir. Efek makin jelas sekitar 50 km/jam. REM mengalahkan gas. Jika mundur, tekan GAS untuk kembali maju. Auto Gas tidak mengerem atau menghindari rintangan. Di jalan servis, kendalikan setir sendiri. Tombol di HUD dapat mengubah tingkat Auto Gas.
3. Matikan Auto Gas. Coba **Quick Race → Port Velora → 1 putaran → Hard → Siang → Tetap → Cerah → Mulai**. Perhatikan respons lima lawan saat Anda memimpin, cara mereka mengerem di tikungan, dan pagar gudang. Coba salju bila ingin menguji Bravon di permukaan licin.
4. Di garasi buka **Performance Lab → Lighthouse**, pilih **Malam** dan mulai. Perhatikan apakah sorot berpindah ke pemimpin dan kembali menyapu setelah mereka keluar. Di Free Drive dan Inspector sorot bergerak bebas.
5. Untuk evaluasi singkat buka **Performance Lab → Quick Benchmark**. Pilih **Aurex X1**, **High**, **Siang**, **Standar**, **20 detik**. Di **Skenario** pilih Port Velora, 6 mobil, Normal, Cerah, Tetap, Chase, seed 32 dan FPS 60. Ketuk **Siap**, lalu mulai. Tunggu pemanasan dan pengukuran selesai. Jangan rekam layar selama pengukuran. Hentikan bila HP panas.

Jika masih nyaman, ulangi satu kali dengan Medium dan FPS 120 pada layar ber-refresh tinggi. Gunakan pengaturan lain yang sama. Angka 120 merupakan batas yang diminta. Android dapat memilih refresh lain. Laporkan hasil apa adanya. Jangan menguji sambil mengisi daya jika HP mulai panas.

## Pemeriksaan visual dan umpan balik

- Developer Studio → Report Gallery → pilih laporan 3.4 → Buka Laporan → **Go to Location**. Cocokkan pohon, mobil parkir, plaza, pagar, pilar dan jalan malam. Gerakkan jari di bidang kosong untuk melihat sekeliling. Joystick maju mengikuti arah kamera, termasuk saat melihat ke atas.
- Di Inspector tekan **Report**, tulis masalah, lalu **Simpan Laporan**. **Export All Reports (.ZIP)** mencakup seluruh riwayat. Simpan ZIP secara privat. Tidak perlu menghapus laporan lama. Kirimkan ID baru yang ingin diperiksa beserta PNG atau ZIP jika diperlukan.
- Kirim **JSON Quick High 60** dan bila ada **JSON Medium 120** melalui menu hasil atau Riwayat. Jika JSON tidak tersedia gunakan TXT atau Salin. Sertakan edisi, renderer, kontrol, apakah data lama masih ada dan kapan terasa tersendat.
- Untuk masalah AI, sorot atau drift, video pendek 10–20 detik di luar benchmark lebih berguna daripada pengujian panjang. Sebutkan mobil, map, cuaca dan kesulitan. Nilai apakah Hard masih masuk akal, kontrol terasa alami dan kota terlihat meyakinkan. Tidak ada unggahan otomatis.
