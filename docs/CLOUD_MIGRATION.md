# CARZON • Migrasi infrastruktur v1.0

27 Desember 2026 • Phase 2.1 Revision 04 • **PARTIAL** sampai uji langsung dari akun Codex Cloud pemilik selesai. GitHub Actions sudah membangun dua APK dari sumber publik. Tidak ada perubahan pada game, engine, pemilik, visibilitas, konfigurasi ponsel atau persetujuan fase.

## Lingkup dan penyimpanan

- **A.** [Audit](../CLOUD_STORAGE_AUDIT.md) mencakup 5.897 file, 8.858.697.836 byte. Frame ekspor antara saja menempati 6.425.310.991 byte. Pengecekan ulang di akhir migrasi menemukan nol perbedaan nama, ukuran, waktu modifikasi atau SHA-256 di Made. Klasifikasi tujuh kelompok dan 30 file terbesar disertakan. Tidak ada file asli yang dibersihkan.
- **B.** Backup lokal privat CARZON-P21-preserved.zip memuat 229 berkas dan SNAPSHOT.sha256. Ekstraksi dan seluruh hash cocok. Salinan ini juga menyimpan aplikasi acuan beserta sumber, preset, laporan, alat, pack dan revisi terdahulu. Inventaris menyeluruh dan klasifikasi disimpan di luar Git. Simpan backup ini secara privat.
- **C.** Repository awal kosong. [Commit sumber](https://github.com/datzoncuy/carzon/commit/cfcc0323a8f4d4235234103a63895750ae7fc3cc) di main, tanpa rewrite. Owner datzoncuy, PUBLIC, push disetujui hanya untuk migrasi. Tree argent21 `7305ad091828088545eeb52865e628703d6442b4` mewakili 77 berkas atau 25.025.875 byte. Folder art mengambil 24.838.489 byte. Pack Git checkout CI di Windows berukuran 23,61 MiB. Tanpa LFS.
- **D.** Drive privat CARZON menyimpan pack, skill, sumber R04, sumber historis, bukti, dokumen, dua master Alps Field CC0, ZIP tinjauan dalam dua bagian dan keluaran CI. Buka CHECKSUMS/RESTORE.md untuk perintah penggabungan dan verifikasi dua bagian. Google melaporkan hash yang cocok untuk 12 berkas arsip utama, daftar hash dan petunjuk, serta ZIP CI terpisah. Hak berbagi tidak diubah. Frame antara dan bukti historis yang tidak dibutuhkan build tetap di Made. File gambar rusak R04 tidak dipakai. Arsip memakai penggantinya yang valid.
- **E.** [Commit pipeline](https://github.com/datzoncuy/carzon/commit/cbe5a1843523d03902594d486cc6464e69637755) memakai runner standar publik Ubuntu 24.04, JDK 17, build-tools 36.1.0, Godot Standard 3.6.3 dan template resmi terverifikasi. Hanya memerlukan sumber Git dan dependency resmi. Pilihan penyimpanan artefak satu hari. Tidak mengaktifkan layanan berbayar atau rilis.
- **F.** Hasil di bawah memisahkan CI dari verifikasi lokal dan data HP historis. Tidak ada pengujian HP baru.
- **G.** [Handover](../CODEX_CLOUD_HANDOVER.md), [runbook](CLOUD_BUILD_RUNBOOK.md) dan [checkpoint](../CARZON_RECOVERY.md) siap. Environment CARZON belum teridentifikasi dalam daftar tersimpan saat audit. Pengujian langsung di akun pemilik masih PENDING.

## GitHub Actions • PASS

[Run 52115302579](https://github.com/datzoncuy/carzon/actions/runs/52115302579) • [log job](https://github.com/datzoncuy/carzon/actions/runs/52115302579/job/161147397392) • [artefak 17979170011](https://github.com/datzoncuy/carzon/actions/runs/52115302579/artifacts/17979170011). Checkout bersih cbe5a18. Runner mengunduh dan memeriksa distribusi, memuat scene dengan Godot 3.6.3.stable.official.a3378686f dan menjalankan tes di Mesa llvmpipe.

| Pemeriksaan | Bukti |
| --- | --- |
| Sumber | 16 hash Master Pack, 50 entri ledger, 77 hash baseline, referensi resource dan diff akhir lulus |
| Tes scene | P21 TEST FAILURES 0 di GLES2 dan GLES3, dua mobil finis, AI finis, tidak ada kegagalan garasi atau kontrol simulasi |
| Kendali dan viewport | HANDLING FAILURES 0. Viewport 1280 × 576, skala 0,7 ke 1, nol error |
| Manifest dan ABI | org.carzon.alpine dan org.carzon.alpine3, code 6, 0.3.5-p21, SDK 21/36, hanya arm64-v8a, izin yang diperiksa lulus |
| Ekspor | Dua APK debug 29.659.594 byte per berkas, apksigner v1/v2/v3 lulus, zipalign 16 KiB lulus |
| Isi | 15 tekstur per APK termasuk 12 ETC, rantai mipmap, 6 audio dan pemberitahuan lisensi. CRC dan checksum benar. Tidak ada direktori tes atau kunci signing di paket |

Saat impor dingin pertama, editor mencetak satu ERROR set_path untuk aerial_grass_rock-Diffuse.jpg yang sudah dimuat. Uji pemuatan dan ekspor sesudahnya lulus. ZIP Actions diunduh dan hash-nya dicocokkan dengan digest server. Perbandingan tiap entri terhadap masing-masing APK asli menunjukkan **153 dari 153 entri identik**, termasuk 76 entri assets dan tekstur rumput. Hanya tiga entri metadata tanda tangan JAR dikecualikan dari perbandingan entri. Blok tanda tangan APK dan metadata pembungkus dapat berbeda. Gunakan tools/verify_r04_payload.py untuk mengulangi pemeriksaan isi dari ZIP. Jangan mengabaikan pesan impor baru jika ada perbedaan isi atau masalah pemuatan.

## Windows • PASS

Clone langsung dari HTTPS GitHub ke folder baru pada cbe5a18 memperoleh tree game yang sama. Pengujian memakai PowerShell 7, JDK 17, build-tools 36.1.0, GPU RTX 2050, unduhan editor dan template resmi yang sudah tersedia di luar Made dan dicocokkan hash-nya. Direktori editor portabel, keystore debug dan cache impor dibuat khusus untuk pengujian. Tidak ada dependensi tersembunyi dari Made.

Perintah windows-clean.ps1 selesai dengan exit 0. READY GLES2 dan GLES3 serta dua P21 TEST FAILURES 0 tercatat. Pesan impor awal set_path yang sama muncul di Windows. Kedua APK lulus cek izin, manifest, alignment, tanda tangan v1/v2/v3, sumber, tekstur dan kecocokan 153/153 entri per paket dengan referensi. Diff game kosong. Hasil Windows hanya bukti pembanding lokal. Build Ubuntu di atas menjadi hasil cloud.

## Checksum SHA-256

| Objek | SHA-256 |
| --- | --- |
| Backup lokal CARZON-P21-preserved.zip | `b4402fa1687f00834ca54d5c74dd9a59c15b69c69439ef80ad2d7417ded9b14b` |
| source-04.zip | `baeeb8f230dfa3f9283059de802ff77dbaa202a734165cb4920637904f930bc8` |
| CARZON-P21-review-04.zip | `01db9932dec7cb9dd5ad5bb35395b9928ed074d504bfd71373deda368c106b92` |
| GLES2 acuan HP | `a1fa13f485b41cb58c1622616d9d0e6e79f8e4858adade8cb3b8a22d65000f57` |
| GLES3 acuan HP | `0ed5c227e8972fff5ed9a3855e711af49d061364697088397bcab946fdad2b4f` |
| GLES2 Windows clean | `16ea5154208e403bd39a38ca62056985d67c30d931945117156a487069a66ccf` |
| GLES3 Windows clean | `8fba40ee1d49636e066f4d6e67f7f536d98cfdafb54b6c3da28525c8dac4ca87` |
| ZIP CI 59.322.028 byte | `6b6bdbf349a494a22cc10b37a28ae8165023e3148d87b22c5c0a5f89a050bf37` |
| GLES2 CI | `3cc2c087aa7c4762b863ff5abee87314d493bb7d8a75ab0b8acd9583b1b0841f` |
| GLES3 CI | `d64fe0ce8ec72197f36db80f05099ec209cf95d33baa7c7fb0b1823eecd57726` |
| Sertifikat uji run 52115302579 | `b41befe8a83e16593888a7350a547597074c4515a9332c7d5b775c58df0bf378` |

## Kontrol produksi

Keamanan publikasi mencakup daftar jalur, pola rahasia, metadata Git, batas file, hak sumber, ledger dan pemberitahuan lisensi. Kolom status historis pada ledger R04 mencatat proses saat pembuatan aset. Tinjauan migrasi mempertahankan 37 entri proyek, delapan CC0, tiga entri Barlow/OFL dan dua pemberitahuan Godot. Aset opsional yang hak sumbernya meragukan tetap lokal. [Manifest](../cloud/dependencies.json) tidak membutuhkan Drive saat runtime maupun build.

Sertifikat uji sementara melindungi kunci lama. Hasil CI tidak dapat dipasang sebagai pembaruan atas aplikasi referensi. Tidak ada akses ke kunci lama, tidak ada pembuktian kontinuitas tanda tangan rilis. Biarkan aplikasi dan datanya utuh. Lihat prosedur signing privat di runbook. Tidak ada akses ADB atau benchmark HP dalam migrasi. Angka HP historis hanya berlaku untuk [pengujian R04](ALPINE_BENCHMARK.md). Status visual dan penerimaan fase tetap mengikuti [laporan proyek](PHASE_21_FINAL.md).

Jika terhenti, periksa main dan status Actions dari checkout terpisah. Gunakan sumber backup dan manifest untuk diagnosis bila berbeda. Jangan menimpa Made, menurunkan versi game, mereset pekerjaan yang belum disimpan atau memulai fase lanjutan.
