# CARZON Argent • menjalankan dan memeriksa Phase 2

## Lingkup

Versi debug lokal 0.3.1-p2 untuk Android ARM64. Proyek Godot berada di `slice/`. Jangan membuka `probe/` atau `drive/` untuk mengekspor P2. Dua aplikasi P2 berdiri sendiri, termasuk pengaturan dan rekor. Pengguna bisa kembali ke aplikasi P1 kapan saja. Tidak memerlukan akun, unduhan level atau layanan jaringan.

Di garasi pilih Vanta R atau Elara GT lalu **Mulai Balap**. Tahan GAS, belok dengan panah kiri atau kanan, dan rem dengan REM / R. Menahan rem sesudah berhenti selama lebih dari 0,38 detik mengaktifkan mundur. Saat bergerak mundur, GAS menghentikan mobil lebih dahulu. CAM mengganti kamera dekat dan tinggi. RESET memindahkan mobil ke gerbang terakhir dengan penalti dua detik. Tekan II untuk jeda, atur kualitas, matikan suara, ulangi balapan atau kembali ke garasi. Kehilangan fokus menjeda permainan dan melepas input.

Selesaikan tujuh gerbang searah lintasan lalu lewati garis finis. Bilah tengah menunjukkan progres dan perkiraan jarak dengan pendekatan sudut. Waktu dihitung dari 60 langkah fisika per detik ditambah penalti. Rekor tercepat lokal per mobil hanya diperbarui pada balapan manual. Laju simulasi dapat tertinggal terhadap waktu dinding jika perangkat kelebihan beban. Penanda P1/P2 di HUD berarti posisi pembalap. Kontrol desktop menggunakan WASD, tombol panah, C, R, Esc dan klik.

## Source dan keputusan implementasi

| Modul | Peran dan batas |
|---|---|
| main.gd, main.tscn | Status garasi, pengaturan, hitung mundur, aktif, jeda dan hasil. Dua kamera kejar, 18 partikel debu pakai ulang, jadwal benchmark dan pemisahan UI dari viewport 3D. |
| road.gd, markers.gd | Satu kurva polar tertutup. Panjang tengah 739,37 m dari 1.000 ruas. Elevasi, kemiringan melintang, pagar kontinu, tujuh pasang penanda dan gapura finis. |
| race.gd | Akumulasi perubahan sudut bertanda dengan validasi batas per tick, lebar dan urutan sektor. Putaran terbalik tidak menambah gerbang. Satu AI pada jalur berbeda menggunakan prediksi tikungan, koreksi kemudi dan rem jarak dekat. Kontak antarmobil memakai pendekatan jarak longitudinal dan lateral, belum model kerusakan bodi. |
| vehicle.gd | Model sepeda, batas traksi gabungan rem dan kemudi, kehilangan grip di bahu, respons yaw, perpindahan beban, pegas empat titik dan proyeksi sudut bodi di pagar. Dua tabel respons. Model arcade, belum simulasi ban empiris. |
| coach.gd, coach.shader, glass.shader | Dua siluet dengan pola struktur bersama. Loft 96 atau 32 segmen, normal halus, fascia, splitter, gagang pintu dan kaca berwarna, setir, jok, dasbor, roda 48 atau 16 segmen, cakram dan lampu. Pantulan panorama dan kilap berlapis. |
| valley.gd, batch.gd, range.shader, water.shader | 20 sektor, warna vertex dan kartu bayangan, vegetasi silang bertekstur, batu, kabin, lereng dan punggung bukit 3D di depan panorama. Air memakai gelombang, Fresnel, pantulan langit dan buih pantai prosedural. Tidak ada pantulan objek dinamis di danau. |
| hud.gd, profile.gd | HUD berbasis tinggi logis 600 dan area lebar minimal 920. File privat user://argent-v1.cfg menyimpan mobil, profil, adaptif, audio dan rekor. Salinan .bak dimuat bila file utama gagal dibaca. |
| sounds.gd | Empat sumber PCM proyek, nada hitung mundur dan gerbang yang disintesis lokal. RPM, pergantian gigi, angin, slip dan benturan. |
| metrics.gd | Selisih monotonik antarpanggilan _process dalam mikrodetik. Median kedua nilai tengah, p95 peringkat terdekat ke atas, jeda >50 ms. Sampel mentah hanya dalam memori. |

## Build dari root

Prasyarat lokal sama dengan Phase 0. Godot Standard 3.6.3.stable.official.a3378686f beserta template debug versi identik, Microsoft OpenJDK 17.0.18, SDK Android dengan Build Tools 36.1.0, platform 36, platform-tools dan PowerShell 7. Editor portabel, konfigurasi ekspor dan debug keystore berada di luar repo. Tidak ada keystore, token atau berkas editor privat yang perlu disalin ke Git.

```powershell
$editor = Join-Path $env:LOCALAPPDATA 'CARZON\phase0-3.6.3\Godot_v3.6.3-stable_win64.exe'
New-Item -ItemType Directory -Force build/p2 | Out-Null
& $editor --no-window --audio-driver Dummy --path slice --editor --quit
& $editor --no-window --audio-driver Dummy --path slice --script res://tests/handling.gd
& $editor --no-window --audio-driver Dummy --path slice --video-driver GLES3 --resolution 900x675 --script res://tests/viewport.gd
pwsh -NoProfile -File tools/build-argent.ps1 -Renderer GLES2 -Revision 03
pwsh -NoProfile -File tools/build-argent.ps1 -Renderer GLES3 -Revision 03
```

Pilih revisi yang belum dipakai. Artefak sesi ini memakai 01 dan 02. Nomor berkas terpisah dari version/code dan version/name di export_presets.cfg. Skrip memeriksa versi, parse, integrasi dan ekspor, apksigner, manifest, ABI, zipalign, pemberitahuan lisensi, berkas suara, pengecualian tes dan kunci, kemudian menghitung SHA-256. Pilih varian APK sesuai perangkat. Kedua manifest menyatakan GLES 2.0 minimum dari template. Varian GL3 meminta GLES3 saat dijalankan, tanpa fallback otomatis. Jangan mendistribusikan varian ini sebagai build universal.

## Protokol pengujian

1. Pastikan pemilik sudah mengizinkan perangkat dan input ADB. Hubungkan melalui USB, cek dengan `adb -d get-state`. Cocokkan checksum lokal dengan sidecar. Gunakan `adb -d install --no-streaming -t <apk>` untuk paket baru. Hindari menimpa instalasi yang sudah ada. Paket GLES2 bernama org.carzon.argent, GLES3 bernama org.carzon.argent3.
2. Buka aplikasi dengan aktivitas com.godot.game.GodotApp. Konfirmasi log READY dari PID aplikasi dan renderer yang benar. Sebelum input, periksa fokus pada aktivitas paket tersebut. Jangan merekam layar sistem atau menarik log umum. Hanya gunakan perangkat selama jendela pengujian yang diizinkan.
3. Di garasi, tombol T (kode Android 48) mengurutkan lima profil. Y (53) hanya Medium dan High. B (30) menjalankan 600 detik pada profil terpilih. F (34) menjalankan satu lap otomatis pada mobil terpilih dengan hitung mundur dan hasil. J (38) menguji lompatan ilegal pada objek balapan terisolasi. P (44) untuk mengambil viewport aplikasi di luar benchmark. Simulasi F dan benchmark tidak memperbarui rekor. Tekan kembali untuk membatalkan uji.
4. T, Y dan B memakai Vanta R melawan Elara GT, mode kamera dekat dan skala tetap. Tiap awal profil mendapat pemanasan lima detik, termasuk satu tangkapan sekitar 2,5 detik. Waktu pengukuran profil 40 detik. Setelah finis, simulasi segera mengulang start tanpa jeda, termasuk biaya pergantian putaran. Jumlah lap mencakup pemanasan. Saat selesai konfigurasi semula dipulihkan. Fokus hilang membatalkan uji. Hanya anggap sah jika ada DONE dan jumlah baris benar.
5. Ambil ringkasan privat dengan `adb -d exec-out run-as <paket> cat files/profiles.json` atau `soak.json`. Nama PNG adalah profiles0.png sampai profiles4.png, soak diikuti nomor tier, atau drive.png. Ambil PSS proses melalui dumpsys meminfo paket, suhu baterai dan status termal tanpa identitas perangkat. Jangan menyamakan waktu callback dengan waktu GPU, panel, atau latensi sentuh. Jangan memasukkan data mentah HP ke repo.
6. Video offline memakai direktori keluaran baru build/p2/frames, Godot --path slice --video-driver GLES3 --no-window --audio-driver Dummy --resolution 1920x864 --fixed-fps 30 --script res://tests/demo.gd. Godot membatasi ukuran aktual sesuai desktop. Dua tick per frame. Jalankan `python tools/argent_audio.py` dan gabungkan frames/%04d.png 30 FPS dengan motor-demo.wav memakai ffmpeg H.264 CRF 18, pad genap dan AAC. Periksa stream dengan ffprobe dan dekode penuh. Simpan hasil lama sebelum membuat video lain. Render ini tidak mengukur performa HP.

## Optimasi dan batas

| Profil | Tinggi internal maksimum | Target | LOD dekat mobil | Detail tanah | Pohon sektor |
|---|---:|---:|---:|---:|---:|
| Legacy | 360 | 30 | 9 m | mati | 78 m |
| Low | 450 | 30 | 14 m | 38 m | 110 m |
| Medium | 576 | 60 | 22 m | 62 m | 150 m |
| High | 720 | 60 | 34 m | 86 m | 205 m |
| Ultra | 900 | 60 | 50 m | 120 m | 300 m |

UI dirender pada resolusi layar. Adaptif memeriksa jendela tiga detik, turun 10 poin persentase bila rasio FPS terhadap target di bawah 84%, naik lima poin di atas 98%, minimum 70%. Ultra meminta MSAA 2×. Aspal, granit, gelombang dan panorama memiliki impor ETC/ETC2 dengan mipmap. Tekstur transparan terpisah. Bayangan statis memakai warna vertex, kartu transparan dan kontak kendaraan. GLES3 Medium ke atas mengaktifkan matahari, bayangan dinamis, aspal yang menerima cahaya, lapisan kilap dan gelombang tambahan. High ke atas juga meminta glow. Legacy menonaktifkan fog. Detail tertinggi tetap memakai billboard, pencahayaan campuran dan panorama. Uji ini tidak mengukur batas grafis maksimum setiap engine.
