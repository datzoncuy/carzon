# CARZON • Handover Codex Cloud

## Mulai dari HP

1. Di HP, buka Codex dan pilih Cloud. Jika **Default environment** tersedia, mulai tugas baru dengan prompt di bawah ini. Tidak perlu memindahkan chat lama atau menyalakan laptop. Pastikan penggunaan masuk kuota yang ada. Jangan membeli kredit atau membuka layanan berbayar.
2. Untuk setup yang dapat dipakai berulang, gunakan **Work in → Cloud → Create environment** di web bila tersedia. Pilih hanya datzoncuy/carzon dari GitHub dan main sebagai basis. Pilih Get started. Di Linux x86-64 minta Codex menjalankan `bash cloud/setup.sh` dari root repo di bagian Install script. Tinjau laporan, simpan dan pilih Publish hanya untuk lingkungan pribadi. Jangan membagikan environment, memasukkan token atau memasang kunci signing. [Panduan resmi](https://learn.chatgpt.com/docs/environments/cloud-environments).
3. Jalankan tugas baru pada environment pilihan. Cocokkan SHA checkout, keluaran kedua renderer, handling dan viewport dengan [panduan](docs/CLOUD_BUILD_RUNBOOK.md). Bila akses unduhan dibatasi, selesaikan setup di environment yang disetujui lalu jalankan pengujian offline. Gunakan Actions untuk ekspor APK. Catat hasil dan keterbatasan sebelum menyatakan verifikasi langsung Codex Cloud lulus.

> Gunakan datzoncuy/carzon branch main di Cloud. Jika belum tersedia, clone https://github.com/datzoncuy/carzon.git ke folder baru. Baca AGENTS.md, CODEX_CLOUD_HANDOVER.md, CARZON_RECOVERY.md dan skill carzon-production. Verifikasi SHA dan jalankan python3 cloud/verify.py. Jika editor belum siap, jalankan bash cloud/setup.sh di lingkungan sementara. Jalankan bash cloud/build.sh --test-only dan periksa git diff --exit-code -- argent21. Laporkan bukti serta kendala. Batas Rp0, tanpa perubahan game, ADB, commit, push, rilis atau Phase 3. Kembali ke STANDBY.

## Identitas dan keputusan

Pemilik proyek adalah pengguna dengan repositori resmi https://github.com/datzoncuy/carzon.git. Tetap PUBLIC, anggaran tambahan Rp0. Ini game balap Android 3D orisinal. Baseline game cfcc0323a8f4d4235234103a63895750ae7fc3cc, tree argent21 7305ad091828088545eeb52865e628703d6442b4, Phase 2.1 R04, Godot Standard 3.6.3, ARM64, min SDK 21, target 36. Versi 0.3.5-p21 code 6. GLES2 org.carzon.alpine, GLES3 org.carzon.alpine3. Jangan mengubah ID, renderer atau versi secara diam-diam.

Master Production Pack v1.0 berada di root, docs/, templates/ dan .agents/skills/carzon-production/SKILL.md. Mulai dari START_HERE.md, GOALS.md dan PLANS.md. PROMPTS.md adalah arsip panduan. Gunakan instruksi terbaru pemilik. Ponsel rujukan adalah Infinix HOT 60 Pro, Mali-G57 MC2, API 36. Catatan HP dalam dokumen lama telah dikoreksi. Pengukuran historis GLES3 High pada resolusi internal tetap 1700 × 765 selama 600,007 detik menghasilkan 59,37 FPS dan p95 18,367 ms. Ultra mencapai 48,90 FPS pada sampel pendek. Pengujian cloud tidak mengukur performa ponsel. ARMv7 dan HP lama belum tervalidasi.

## Peta kode dan standar

- main.tscn dan main.gd mengelola layar, kamera, viewport adaptif, efek dan sesi pengujian. hud.gd dan profile.gd menangani sentuhan, pilihan, cadangan serta rekor.
- road.gd, vehicle.gd dan race.gd menangani sirkuit Lake Argent, fisika 60 Hz, grip, elevasi, tumbukan, lawan AI, tujuh checkpoint, penalti dua detik dan hasil balapan.
- coach.gd dan shader cat serta kaca membentuk Vanta R dan Elara GT. valley.gd, markers.gd dan batch.gd menangani relief, sektor, tanaman dan dekorasi. art/ menyimpan aset siap bangun. sounds.gd menangani RPM, perpindahan gigi, ban, angin dan benturan. metrics.gd dan tests/ menyediakan pengukuran dan pengujian.
- Pertahankan arah semi-realistis, konsistensi skala, detail bodi, vegetasi, tekstur, cahaya dan audio orisinal. Lima tingkat kualitas Legacy hingga Ultra. Target 30 FPS stabil atau 60 FPS bila perangkat sanggup. Bandingkan di kamera yang sama. Tidak ada aset ekstraksi game, replikasi merek atau musik berhak cipta.
- Keterbatasan mencakup bidang vegetasi jauh, detail kabin dan tebing, refleksi panorama, suara mesin yang sintetis dan hit berulang pada pagar. Validasi speaker, suspend/resume lanjutan dan mode jaringan mati belum lengkap. Penilaian visual akhir menunggu pemilik. Baca docs/PHASE_21_FINAL.md dan docs/ALPINE_BENCHMARK.md.

## Pemulihan dan batas

Catat SHA, status branch, perubahan berkas, log pemeriksaan, tautan run, sisa pekerjaan dan batas izin di CARZON_RECOVERY.md sebelum sesi habis. Setelah terputus baca checkpoint terakhir, periksa origin dan git status, cocokkan cloud/baseline.sha256 dan status Actions. Pulihkan dari checkout bersih terpisah jika ada perbedaan. Pertahankan pekerjaan lokal sebelumnya. Arsip privat hanya diperlukan untuk bukti dan histori. Semua sumber build sudah di Git.

Izin commit dan push sesi migrasi ini tidak berlaku untuk pekerjaan lanjutan. Minta persetujuan pemilik sebelum perubahan keamanan, pengeluaran, akses HP, commit/push berikut, rilis atau migrasi. Phase 3 adalah usulan ekspansi setelah evaluasi pemilik, belum mendapat izin. Jangan mulai pengembangan baru.
