# Phase 3.6 · Matriks penerimaan

PASS menunjukkan bukti pada lingkup uji yang disebutkan. PARTIAL mencakup keterbatasan atau hasil campuran. PENDING memerlukan perangkat fisik atau penilaian pemilik. Artefak bukti disimpan di folder hasil privat. Source dan berkas uji regresi tersedia di git.

| Gate | Status | Bukti dan batas |
|---|---|---|
| G0 baseline | PASS | 56f8c0e → 989be3b → 72e4a8d. Empat gambar dan tiga JSON diverifikasi. Tidak membuka kembali backlog lama. |
| G1 Kairo | PASS | Dua arah pada pad serta Port saat 49/57/62 km/jam, cerah dan salju. Rekaman salju tanpa benturan dan plot arah tersedia. |
| G2 Bravon | PASS | Pengukuran sama, tanpa bias kiri dan kanan pada pad, sudut turun dan pulih ke netral. |
| G3 tujuh model | PARTIAL | 1.704 kasus per versi dan 1.344 uji koridor tambahan per versi. 336/336 koridor Auto Gas OFF bebas kontak. Tersisa 47/1.008 kasus berbenturan dengan assist aktif. Mode input pada HUD diuji terpisah, bukan seluruh kombinasi perangkat. |
| G4 drift | PASS | Ketujuh model menghasilkan selip bertanda melalui perpindahan. Pemulihan bebas kontak di lima rekaman yang dikoreksi. Rekaman batas juga disimpan. Kenyamanan menunggu pemilik. |
| G5 invariansi | PASS | Cermin dan interpolasi dengan empat jadwal render pada 60 Hz fisika. Reset dan posisi kamera diuji. |
| G6 asap | PASS | Kontak, kurva peningkatan, gerak dunia, hujan, salju, siang, malam, kabut, tidak ada asap drift saat menikung biasa. Video kedua API. |
| G7 skid | PASS | Jejak gandar belakang, putus saat kehilangan kontak, pembersihan saat reset dan ring 144 segmen. Periksa artefak di kemiringan lain pada HP. |
| G8 knalpot | PASS | Dua soket per model. Uji launch, upshift, lift, decay, reset dan tujuh segmen video per API. Mobil parkir statis. |
| G9 beban efek | PARTIAL | Dua rangkaian 3.600 langkah, enam kendaraan, 112 partikel, 12 outlet, lampu tambahan nol. Overdraw dan bandwidth GPU Android belum terukur. |
| G10 vegetasi | PASS | Loop penanaman, 130 pohon, bentuk dan siluet baru. Perbandingan 12 sudut per renderer. |
| G11 gerak dunia | PASS | Video angin 132 frame dengan daun jatuh, cerah, hujan, salju. Geometri fisika tidak dipindah oleh shader. |
| G12 visual | PARTIAL | Kedua map, shader dan fallback diuji. MSAA readback hitam di Cloud GLES2 ditangani lewat jalur inspeksi. Persetujuan artistik masih diperlukan. |
| G13 visibilitas | PARTIAL | Tur 42 pose × dua cap, empat kamera, perubahan arah dan Studio. Vertex berkurang, draw bertambah. Belum ada jaminan semua sudut bebas popping. |
| G14 kualitas per cap | PASS | P36 lulus GLES2/GLES3 pada viewport 1280 × 640 serta 2400 × 1080. Profil, AA, bayangan dan ukuran tetap ketika cap berubah. Uji adaptif lama lulus. |
| G15 performa | PARTIAL | 30 Quick awal, 10 Quick tambahan serial, dua stress, tiga JSON HP P35. Waktu tur pose hampir sama, hasil Quick dipengaruhi beban mesin. Belum ada FPS HP P36. |
| G16 regresi | PASS | Gates P21–P36, handling, viewport, race, AI, reset, cuaca, lighthouse dan Lab lulus. 12 grid tambahan di dua map, Hard tanpa reset pada tiga seed. |
| G17 Studio | PASS | Swipe, penerbangan, pelepasan input, galeri, pose, ZIP, manifest, simpan dan muat fixture. Pembaruan sandbox HP dan berbagi native menunggu pemilik. |
| G18 Android | PASS | Empat paket ARM64, 15 > 14, empat ID tetap, satu sertifikat distribusi lama, v1/v2/v3 lulus, integritas dan alignment lulus. |
| G19 distribusi | PASS | Pre-release v0.8.0-p36. Semua enam aset diunduh ulang dan hash diverifikasi. Source, panduan, ledger dan arsip hasil tersedia. |
| G20 pemilik | PENDING | Instalasi di atas P35, data lama, kontrol sentuh dan tilt, rasa drift, efek, audio, suhu, sharing, FPS dan persetujuan. |

## Indeks bukti

- **Handling-traces.zip** berisi jejak gzip berpasangan, rangkuman kasus dan benturan, input, CSV pengambilan gambar, kode reproduksi dan catatan metode. Motion.png menampilkan input, sudut dan laju lateral.
- **World-p35.zip** dan **World-p36.zip** berisi pose yang sama per nama berkas. Folder tour berisi gambar kedua API, route mencakup sapuan tambahan GLES3. Perubahan siang, salju, detail pelabuhan dan kabin Lake terlihat di sini.
- **Cloud-QA.zip** berisi 40 sesi Quick lengkap termasuk TXT/CSV/JSON, ringkasan benchmark, stress, UI, AI, verifikasi APK, pilihan log CI, checksum dan harness terpisah dari source produksi. Nama serial-pairs.csv menunjukkan pengujian bergantian. Nilai unavailable tetap dipertahankan.
- **Video 01–06** mencakup arah gerak, perbandingan lingkungan, vegetasi, drift dengan pemulihan, tujuh model knalpot, dan masukan ekstrem. Nomor 05 dan 06 masing-masing tersedia di kedua API. Rekaman memakai frame asli viewport, tanpa audio. Kecepatan pemutaran animasi angin mengikuti sampling Cloud. Waktu video tidak mengukur FPS.
- **CARZON-P36-source.zip** adalah git archive dari source APK. Dokumen akhir terpisah pada branch integrasi. Jangan menggabungkan alat bukti dengan paket Android.
