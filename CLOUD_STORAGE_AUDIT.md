# Audit penyimpanan CARZON • 27 Desember 2026

Made sebelum migrasi memuat **5,897 berkas dan 8,858,697,836 byte** (8.859 GB desimal atau 8.250 GiB). Ukuran logis dari seluruh file termasuk berkas tersembunyi dan metadata Git. Pemisah ribuan di tabel adalah koma. Tidak ada tautan direktori yang diikuti. Inventaris path, ukuran, waktu dan SHA-256 tiap file serta klasifikasi lengkap disimpan privat di staging. Tidak ada penghapusan.

## Isi utama

| Kelompok | Berkas | Byte | MiB |
| --- | ---: | ---: | ---: |
| build | 5533 | 8,732,605,696 | 8328.06 |
| argent21 | 144 | 78,313,729 | 74.69 |
| drive | 65 | 27,544,944 | 26.27 |
| slice | 69 | 19,811,644 | 18.89 |
| docs | 26 | 211,428 | 0.20 |
| probe | 16 | 92,850 | 0.09 |
| tools | 12 | 55,412 | 0.05 |
| Berkas root | 8 | 30,697 | 0.03 |
| .git | 19 | 26,521 | 0.03 |
| .agents | 1 | 2,782 | 0.00 |
| templates | 4 | 2,133 | 0.00 |

## Rincian build, kategori saling terpisah

| Kelompok | Berkas | Byte | MiB |
| --- | ---: | ---: | ---: |
| build/p21/frames/ | 1311 | 1,979,687,182 | 1887.98 |
| build/p2/frames/ | 1310 | 1,954,017,824 | 1863.50 |
| build/p21/r03/desktop/frames/ | 1309 | 1,570,376,794 | 1497.63 |
| build/p1/frames/ | 724 | 921,229,191 | 878.55 |
| build/ | 57 | 765,832,709 | 730.35 |
| build/p21/r04/ | 57 | 615,285,270 | 586.78 |
| build/p21/ | 520 | 578,119,939 | 551.34 |
| build/p2/ | 206 | 198,535,677 | 189.34 |
| build/p21/raw/ | 8 | 82,829,724 | 78.99 |
| build/p1/ | 31 | 66,691,386 | 63.60 |

## Tujuan penyimpanan

| Kelompok | Berkas | Byte | MiB |
| --- | ---: | ---: | ---: |
| 5. Arsip dan backup historis | 5597 | 8,279,249,901 | 7895.71 |
| 3. APK • kandidat Releases setelah izin | 16 | 382,348,293 | 364.64 |
| 6. Cache dan berkas sementara | 136 | 88,955,548 | 84.83 |
| 2. Master aset cloud | 8 | 82,829,724 | 78.99 |
| 1. GitHub • kandidat sumber | 121 | 25,287,849 | 24.12 |
| 7. Metadata Git lokal dan sensitif | 19 | 26,521 | 0.03 |
| 4. Dependensi eksternal di luar Made | 0 | 0 | 0.00 |

Git reguler menampung proyek aktif, pack, dokumen, pengujian, alat produksi dan metadata impor. Estimasi di atas sebelum tambahan skrip cloud dan dokumen. Tidak memerlukan Git LFS. Kategori 3 tidak berarti sudah dipublikasikan. Kategori 5 mencakup frame mentah, bukti uji, arsip dan sumber generasi sebelumnya. Simpan salinan kurasi di penyimpanan privat. File yang tidak dikirim tetap di laptop.

## Kebutuhan produksi dan duplikasi

- Proyek aktif argent21 tanpa cache — 77 berkas, 25,025,875 byte.
- Aset art — 26 berkas, 24,838,489 byte. Termasuk tekstur, dua font dan enam suara. Shader — 7 berkas, 7,878 byte. Mesh dan bahan juga dibuat di GDScript.
- Snapshot pengembangan R04 beserta alat dan ledger — 82 berkas, 25,058,234 byte. Semua aset clean build ada di Git. Berkas .import pendamping wajib dibedakan dari folder cache .import.
- Blender, glTF, OBJ, FBX dan berkas material terpisah — 0 berkas, 0 byte.
- Cache impor Godot — 119 berkas, 85,826,851 byte. Frame PNG antara — 4654 berkas, 6,425,310,991 byte. Video MP4 — 5 berkas, 297,673,275 byte. Arsip ZIP — 8 berkas, 490,749,623 byte. PNG build selain frame — 381 berkas, 494,826,685 byte. Data JSON dan CSV di build — 29 berkas, 362,671 byte.
- SHA-256 seluruh berkas menghasilkan 134 kelompok duplikat persis dengan 490 salinan tambahan, 154,581,589 byte. Isi arsip terkompresi tidak dihitung dua kali sebagai salinan file individual. Tidak ada deduplikasi fisik.
- Godot 3.6.3 Standard dan template resmi di luar Made, JDK 17, Android SDK platform 34/35/36/36.1 dan build-tools 36.0.0/36.1.0/37.0.0 terdeteksi di laptop. Pilih 36.1.0 dan target API 36. Template debug Android asli berukuran 57.585.621 byte. Python untuk pemeriksaan, Blender tidak diperlukan. Jangan kirim instalasi, cache, konfigurasi editor, kunci signing lokal, ADB atau metadata Git. Tidak ada keystore di Made berdasarkan nama file. Kunci lokal eksternal tidak dibaca.
- Ledger R04 memuat 37 entri proyek, 8 CC0, 3 item Barlow OFL dan 2 pemberitahuan Godot. Pertahankan lisensi dan atribusi. Berkas panorama mentah tanpa hubungan lisensi yang terbukti dibiarkan lokal. Salinan rusak GLES2-race.png R04 tidak dipilih. GLES2-drive.png merupakan penggantinya.

## 30 file terbesar

| Path relatif | Byte | Kelas |
| --- | ---: | ---: |
| build/p21/r04/drive2104.frames | 491,247,772 | 5 |
| build/CARZON-P21-review-04.zip | 194,248,694 | 5 |
| build/CARZON-P2-review-02.zip | 185,874,286 | 5 |
| build/p21/CARZON-Alpine-Ultra-R02.mp4 | 104,625,856 | 5 |
| build/p2/CARZON-Argent-P2.mp4 | 67,260,709 | 5 |
| build/p21/r03/desktop/CARZON-Alpine-Ultra-R03.mp4 | 54,976,572 | 5 |
| build/p21/raw/alps.jpg | 53,871,215 | 2 |
| build/p1/CARZON-Lake-Argent.mp4 | 46,519,841 | 5 |
| build/CARZON-P21-GLES2-arm64-debug-02.apk | 29,659,594 | 3 |
| build/CARZON-P21-GLES2-arm64-debug-03.apk | 29,659,594 | 3 |
| build/CARZON-P21-GLES2-arm64-debug-04.apk | 29,659,594 | 3 |
| build/CARZON-P21-GLES3-arm64-debug-02.apk | 29,659,594 | 3 |
| build/CARZON-P21-GLES3-arm64-debug-03.apk | 29,659,594 | 3 |
| build/CARZON-P21-GLES3-arm64-debug-04.apk | 29,659,594 | 3 |
| build/CARZON-P21-GLES2-arm64-debug-01.apk | 29,655,498 | 3 |
| build/CARZON-P21-GLES3-arm64-debug-01.apk | 29,655,498 | 3 |
| build/p21/raw/sky.hdr | 26,520,861 | 2 |
| build/p21/source-04.zip | 24,702,773 | 5 |
| build/p21/source-03.zip | 24,702,695 | 5 |
| build/p21/source-02.zip | 24,701,342 | 5 |
| build/p21/source-01.zip | 24,692,955 | 5 |
| build/p21/r04/CARZON-Lake-Argent-Android-R04.mp4 | 24,290,297 | 5 |
| build/CARZON-P2-GLES2-arm64-debug-01.apk | 19,462,483 | 3 |
| build/CARZON-P2-GLES2-arm64-debug-02.apk | 19,462,483 | 3 |
| build/CARZON-P2-GLES3-arm64-debug-01.apk | 19,462,483 | 3 |
| build/CARZON-P2-GLES3-arm64-debug-02.apk | 19,462,483 | 3 |
| build/CARZON-P1-GLES2-arm64-debug-01.apk | 19,269,207 | 3 |
| build/CARZON-P1-GLES3-arm64-debug-01.apk | 19,269,207 | 3 |
| build/CARZON-P0-arm64-debug-01.apk | 14,355,903 | 3 |
| build/CARZON-P0-arm64-debug-02.apk | 14,335,484 | 3 |

## Seluruh APK lama dan baru

| APK | Byte | SHA-256 |
| --- | ---: | --- |
| build/CARZON-P0-arm64-debug-01.apk | 14,355,903 | 867686517211a85fd83f9e83c7f01aed7d740d0bd8e08aca9522f5c678f34d08 |
| build/CARZON-P0-arm64-debug-02.apk | 14,335,484 | 5e05467305b89231db41c68f31e39f5dcbbf9fa2dfcdbb9d76135d70f3d83de1 |
| build/CARZON-P1-GLES2-arm64-debug-01.apk | 19,269,207 | dd60b03beeb2c698360f87de27cc4430c8ac8823d097ab521871977f895b4280 |
| build/CARZON-P1-GLES3-arm64-debug-01.apk | 19,269,207 | 74e7ce4f70c1fd226efb46bd3670ace72db73f7e158e5cdb4fd0909f55b02029 |
| build/CARZON-P2-GLES2-arm64-debug-01.apk | 19,462,483 | d830494f2087dce5a9207ce579f9e0c1a91a9e8fed842d1e10f653052af9c28d |
| build/CARZON-P2-GLES2-arm64-debug-02.apk | 19,462,483 | 2db9e71bb17b1473f3a11ceba760de338f8e683c9edec8066b26332a95483388 |
| build/CARZON-P2-GLES3-arm64-debug-01.apk | 19,462,483 | c77ebf98e229d386e5149950366f888ee86ab2bb1caf5abf0947c6282452e5ae |
| build/CARZON-P2-GLES3-arm64-debug-02.apk | 19,462,483 | e12752fc2713fff643688e92e3a06fdf438a9958774fffec485342ec7f3d4a8f |
| build/CARZON-P21-GLES2-arm64-debug-01.apk | 29,655,498 | e5670a2bfeb85311de61c274dfb92d4bb024acb414c55fc8f1b7e2dec1e2ab5c |
| build/CARZON-P21-GLES2-arm64-debug-02.apk | 29,659,594 | c667c3b4d469af0c40cd7f59ee9a3433c2df1819031b50b2554d05410e827305 |
| build/CARZON-P21-GLES2-arm64-debug-03.apk | 29,659,594 | 9fca8d3d5f33abce288caf82ee365f797648b873f32dc7083d4217f0e5934fe6 |
| build/CARZON-P21-GLES2-arm64-debug-04.apk | 29,659,594 | a1fa13f485b41cb58c1622616d9d0e6e79f8e4858adade8cb3b8a22d65000f57 |
| build/CARZON-P21-GLES3-arm64-debug-01.apk | 29,655,498 | f1268f2b7ba1393ee91e797a0ab7c986ba41c888e4859bdf51f550d9884a08f3 |
| build/CARZON-P21-GLES3-arm64-debug-02.apk | 29,659,594 | dfe0f0be182289a072eef95b623508eb9af3a91eff43d738e51076881f30fa55 |
| build/CARZON-P21-GLES3-arm64-debug-03.apk | 29,659,594 | 2dd0a9925208366c024ba143c8a75b76adfed4cc2b14c13e52eb9e938972e84e |
| build/CARZON-P21-GLES3-arm64-debug-04.apk | 29,659,594 | 0ed5c227e8972fff5ed9a3855e711af49d061364697088397bcab946fdad2b4f |
