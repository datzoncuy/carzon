# CARZON 2.1 • Lake Argent

## 01 • Pemisahan proyek dan audit

Phase 2 diterima secara teknis. Sumber lama dan hasil pengujian lama dipertahankan. Pekerjaan di argent21/ berasal dari slice/ revisi 02. Origin datzoncuy/carzon, main tanpa commit. Tanpa migrasi, instalasi editor, publikasi atau Phase 3.

Tujuan uji mencakup 5 gambar HP pada tick dan kamera sama, dua renderer, kontrol dan balapan, aset berizin, 600 detik pengukuran build yang diserahkan. Risiko meliputi biaya MSAA, overdraw vegetasi, memori panorama dan gangguan USB. Kembali ke Phase 2 lewat aplikasi terpisah. Legacy lama hanya 800 × 360 ke layar 2400 × 1080, anisotropi mati, marka tipis berupa pita geometri dan tepi vegetasi alpha scissor. Pohon datar, pengulangan rumah, refleksi generik dan kemiripan bentuk mobil perlu ditinjau ulang melalui gambar nyata.

## 02 • Perubahan sumber dan pengujian awal

Preset org.carzon.alpine dan org.carzon.alpine3 terpisah. Arsip source P2 utuh. Koreksi audit awal, anisotropi P2 aktif pada asphalt.png tetapi mati pada firs.png dan granite.png. P2.1 memakai dua bagian panorama 4096 × 1024, material Poly Haven CC0, shader jalan dengan marka analitik, lereng, chalet, bendera, pohon baru, air, LOD, bodi alternatif GT, profil 540/630/720/864/1080, audio mesin dan kamera pembanding terkunci pada tick 150. Import awal JPG panorama tidak didukung. Konversi tekstur ke PNG dan impor ulang menghasilkan jalur ETC dan ETC2. Berikutnya periksa gambar, shader dan paket aktual, jalankan profil T, beban Y, ketahanan B dan lap F. Izin ADB diterima.

## 03 • Kandidat 0.3.4-p21, 26 Desember 2026

Sumber permainan di argent21/ tetap memakai Godot 3.6.3. Dua aplikasi ARM64 debug terpisah, org.carzon.alpine3 (GLES3) dan org.carzon.alpine (GLES2). APK 01 dan 02, proyek lama beserta bukti uji sebelumnya tetap tersedia. Tidak ada biaya. Repositori GitHub datzoncuy/carzon terverifikasi public, cabang utama main. Pekerjaan lokal belum di-commit atau dikirim. Versi 03 dapat memperbarui 01 tanpa menghapus simpanan. Versi Android code 5, min SDK 21, target 36. Manifest dasar kedua APK menyebut GLES 2.0. Aplikasi GL3 membutuhkan driver GLES3 yang benar-benar berfungsi.

### Dasar perubahan

- Resolusi Legacy pada Phase 2 hanya 800 × 360 untuk layar 2400 × 1080. Revisi sekarang memproses 2,25 kali piksel sumber pada profil tersebut. HUD mengisi resolusi viewport, terpisah dari skala dunia 3D. Upscaling memakai filter bilinear. Profil manual adaptif mengubah skala tiap 3 detik dengan batas 84% pada dua profil awal dan 70% pada tiga lainnya. Tes performa dan pembandingan gambar memakai skala tetap.
- Hasil HP 2.1 revisi 01 pada High dan Ultra masing-masing 51,10 dan 39,76 FPS selama 25 detik. Revisi 02 mengurangi target resolusi tiga profil atas, membatasi bayangan dinamis, memperbaiki gradasi aspal yang terlalu gelap dan menambahkan antialiasing. Revisi 03 merapatkan mesh pegunungan dari 256 menjadi 512 sektor, mengurangi peregangan bagian bawah panorama, mengelompokkan tegakan pohon dan menambah jarak pandang lapisan bukit. Pada Elara GT, gril menjadi lebih gelap dan renggang dengan bingkai, sirip dan emblem. Emblem belakang dipindahkan ke LOD dekat. Hasil akhir harus dinilai lewat gambar HP.
- Bodi menggunakan kurva penampang dengan normal halus, bukaan roda, panel, optik, relief pelek, spion, kabin dan bayangan kontak. Vanta R memiliki spoiler dan profil rendah. Elara GT memakai kabin memanjang serta lampu bundar. LOD memiliki ambang berbeda dan histeresis. Cat dan kaca memakai panorama. Detail ban, pantulan lokal, sambungan roda dan kabin tetap memerlukan evaluasi seniman.
- Jalan memakai peta warna, detail pori, variasi bahu, jejak dan marka analitik yang dilembutkan menurut jarak. Vegetasi menggunakan atlas alfa, siluet silang dan pergerakan angin. Bendera dianimasikan dengan shader. Bangunan memakai dinding kayu, panel, kaca, cerobong dan atap bertekstur. Air memakai peta riak bergerak, pendekatan kedalaman dari jarak ke tepi, sorot matahari, pantulan panorama dan buih. Mobil berada di lintasan berpagar sehingga tidak ada simulasi percikan kontak air. Efek debu menggunakan 18 objek pakai ulang.
- Pencahayaan menggabungkan warna vertex, bayangan kontak, bayangan statis, kabut dan pencahayaan berarah pada konfigurasi tertentu. Tanpa klaim refleksi real-time, occlusion layar penuh atau pencahayaan global. Bunyi mesin lokal untuk dua mobil, modulasi RPM dan gigi, ban, angin, benturan dan isyarat balapan. Video memakai rekonstruksi SFX dari telemetri, tanpa mikrofon.

### Pengaturan pada viewport 2400 × 1080

| Profil | Dunia 3D | Batas FPS | Anti-aliasing GLES3 | Ciri kualitas |
| --- | --- | --- | --- | --- |
| Legacy | 1200 × 540 | 30 | FXAA | Kontak dan warna vertex, air ringan, LOD terdekat |
| Low | 1400 × 630 | 30 | FXAA | Kabut, riak dan jarak objek naik |
| Medium | 1500 × 675 | 60 | FXAA | Tambahan ornamen, pencahayaan dan riak GLES3 |
| High | 1700 × 765 | 60 | FXAA | Bayangan 48 m di GLES3, variasi aspal dan vegetasi dekat |
| Ultra | 2000 × 900 | 60 | MSAA 2× diminta | Bayangan 62 m dan glow ringan di GLES3, detail cat dan air tertinggi |

GLES2 memakai material yang lebih ringan, tanpa FXAA dan tanpa bayangan arah dinamis. MSAA Ultra merupakan permintaan viewport. Tidak ada verifikasi jumlah sampel GPU lewat profiler vendor. Peta bayangan terkonfigurasi 2048 dengan filter mobile 1. Anisotropi proyek 8× pada aset yang mengaktifkan flag terkait. LOD dapat berubah mendadak pada batas jarak.

### Verifikasi paket dan sumber

Kedua APK 03 berukuran 29.659.594 byte, tanda tangan debug v1, v2 dan v3 terverifikasi. Pemeriksaan ZIP, hash 50 entri, enam berkas suara dan tiga teks lisensi lulus. Dua belas tekstur opaque per APK berupa ETC dengan rantai mip terverifikasi dari ukuran data. Canopy, cloth dan shade dalam StreamTexture transparan dilaporkan terpisah. Tidak mengklaim semuanya ETC2. Bukti di build/p21/r03/apk-textures.csv dan docs/ASSETS_P21_R03.csv. Arsip build/p21/source-03.zip berisi 82 berkas termasuk skrip uji dan alat produksi, SHA-256 7a1645e7ebd67a68751fac2efa111dc7c93a725d473cd58749d39fb202779be3.

Tes integrasi check.gd lokal lulus pada kedua renderer. Waktu simulasi 33,267 detik untuk Vanta R dan 32,650 detik untuk Elara GT. AI dapat finis sendiri dalam 35,350 dan 35,883 detik. Pemeriksaan mencakup tujuh checkpoint dan finis berurutan, penolakan lompatan, penalti, input ganda sintetis, jeda, restart serta tidak menyimpan waktu otomatis sebagai rekor manual. Uji compare.gd dalam viewport internal 2400 × 1080 mengonfirmasi tick 150, kamera (128.76445, 20.980383, -15.106399), FOV 55,936° untuk kelima tier pada dua renderer desktop. Hasil ini hanya bukti lokal.

## 04 • Koreksi setelah perbandingan langsung di Android

Perangkat menjalankan revisi 03 yang diverifikasi terhadap SHA-256 lokal. Bukti 2400 × 1080 menunjukkan aspal hampir hitam pada Medium, High dan Ultra. Desktop tidak mereproduksi masalah dengan tingkat yang sama. Jalur aspal bercahaya selalu memangkatkan warna ke 2,2 sementara jalur ringan sudah menghormati ruang warna keluaran. Pada revisi 04 kedua jalur menggunakan OUTPUT_IS_SRGB untuk memilih konversi. Perubahan lain meliputi penghapusan prepass alfa pada kaca, penyesuaian opasitas dan penyamaran batas panorama dengan elevasi bukit yang bervariasi. Pengujian ulang dilakukan pada dua paket baru, bukan dengan menukar screenshot atau statistik antarrevisi.

Versi 0.3.5-p21 (6), ABI arm64-v8a, target 36, min 21. Kedua varian melewati pemeriksaan pada tools/build-alpine.ps1 dan tools/check_alpine.py 04. Pernyataan dukungan sistem operasi minimum tidak dapat ditarik dari nilai min SDK saja. Arsip sumber 82 berkas di build/p21/source-04.zip. Ledger final di docs/ASSETS_P21_R04.csv dan inventaris tekstur di build/p21/r04/apk-textures.csv.

| Artefak | SHA-256 |
| --- | --- |
| GLES3 04 | 0ed5c227e8972fff5ed9a3855e711af49d061364697088397bcab946fdad2b4f |
| GLES2 04 | a1fa13f485b41cb58c1622616d9d0e6e79f8e4858adade8cb3b8a22d65000f57 |
| Sumber 04 | baeeb8f230dfa3f9283059de802ff77dbaa202a734165cb4920637904f930bc8 |

Pemasangan pembaruan kedua varian mempertahankan data. Hash APK pada HP cocok. Catatan uji lokal check.gd dan compare.gd juga lulus pada revisi 04 untuk GLES2 dan GLES3. Garasi Elara di Android menampilkan rekor lama 37,250 detik. Putaran otomatis menggunakan sesi terpisah dari pencatatan waktu terbaik manual. Uji GLES2 Medium pada HP menolak percobaan melewati gerbang. Vanta R menyelesaikan balapan otomatis dalam 33,267 detik dengan tujuh checkpoint dan finis. Papan hasil menunjukkan posisi pertama. Rincian pengukuran dan keterbatasan ada di ALPINE_BENCHMARK.md.

## Evaluasi akhir revisi 04

Lima profil pada dua renderer telah diukur pada HOT 60 Pro yang sama. Uji ketahanan GLES3 High mencakup 600,006575 detik dan 18 lap penuh. Frame time p95 mencapai 18,367 ms dengan rerata 59,37 FPS. Pengukuran GLES3 Ultra singkat mencapai 48,90 FPS. Kualitas visual masih memerlukan evaluasi pemilik. Kedua paket merupakan APK debug ARM64. Tidak ada validasi ARMv7 atau perangkat lama.

Gunakan [laporan benchmark](ALPINE_BENCHMARK.md), [petunjuk uji](ALPINE_RUNBOOK.md) serta [ledger aset](ASSETS_P21_R04.csv). Galeri interaktif, APK, source snapshot dan bukti tersedia lokal di build/. Empat mode tampilan galeri membandingkan Phase 2 dengan 2.1, Legacy dengan profil pilihan, koreksi R03 ke R04 dan kedua renderer. Lihat build/p21/review-04.html. Tidak ada tindakan Phase 3.
