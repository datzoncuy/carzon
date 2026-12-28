# CARZON Phase 3.3 — Owner device testing
**Status**: pre-release testing guide; APK links and actual signer/hash supplied only after release gate passes.

## Pilih aplikasi
- Player GLES3: org.carzon.game (CARZON); gunakan ini untuk update instalasi GLES3 lama.
- Player GLES2: org.carzon.compat (CARZON Compat), jika butuh kompatibilitas.
- Developer GLES3: org.carzon.dev (CARZON Developer); instal berdampingan dengan Player.
- Developer GLES2: org.carzon.dev.compat (CARZON Developer Compat), jika butuh kompatibilitas.
- Versi 0.5.0-p33, version code 12. Jangan uninstall aplikasi lama, jangan hapus data. Sebelum update Player, ekspor report lama dari Developer Studio 3.2.1 bila masih dibutuhkan. Data tiap package ID terpisah; report lama di Player tidak akan otomatis berpindah ke Developer. File export lama tetap ada.

## Inspeksi perangkat
1. Buka Developer Studio, pilih Lake Argent atau Port Velora, pilih waktu, cuaca dan profil.
2. Joystick kiri = maju/mundur/strafe mengikuti arah pandang; geser jari di area viewport kosong untuk mengubah arah kamera. Tombol NAIK/TURUN = sumbu vertikal. Coba gerak+swipe+naik simultan. Uji TABRAKAN, reset, FOV, variasi speed, hide HUD.
3. Periksa Lake Argent (atap, bebatuan, pepohonan, jalan salju), Port Velora (kapal, kontainer, crane, gedung, terowongan, area kosong). Uji cerah/hujan/salju dinamis serta malam.
4. Pilih objek, buat issue dengan kategori, prioritas dan deskripsi, simpan. Ambil minimal 12 screenshot/report. Dari Gallery tekan EXPORT ALL REPORTS (.ZIP) sekali, lalu SIMPAN ZIP di Files/Google Drive lewat pemilih dokumen Android. Kirim ZIP (bukan puluhan file) untuk audit. Pastikan manifest, SUMMARY.txt dan PNG/JSON/TXT setiap ID tersedia. Report asli harus tetap tersedia.
5. Tutup/buka aplikasi; cek Gallery, GO TO LOCATION, ulangi di kedua map. Coba lokasi lama yang kini terhalang; fallback harus aman. Laporan lama sebelum update tidak boleh hilang atau ditimpa.
6. Player: uji Race Mode, Free Drive, AI, weather, semua kamera, penyimpanan modifikasi, Performance Lab. Developer Studio harus tersembunyi. Cek update tanpa uninstall dan simpan data.
7. Performance Lab: catat FPS, P95 frame time, stall, suhu sebagaimana laporan. Angka Phase 3.2 hanya referensi; belum ada benchmark HP Phase 3.3.

## ZIP schema
Manifest archive_schema_version 1; file record path, SHA-256, unique ID, original metadata. SUMMARY.txt menyajikan deskripsi asli; PNG/JSON/TXT disimpan berdampingan. ZIP stored, tanpa layanan eksternal; penyimpanan melalui SAF. Source commit null hanya pada build editor yang belum dibubuhi metadata; APK release harus menyimpan commit aktual.
