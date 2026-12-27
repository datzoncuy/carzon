# CARZON 0.3.6-p22 (7) • Performance Lab

## Batas produk dan arsitektur

Branch phase-2.2-lab. Baseline b36a949 pada main tetap dapat dipulihkan lewat checkout terpisah. Preset Android memakai org.carzon.lab2 dan Compare memakai org.carzon.lab3. Minimum 21, target 36, ARM64. Renderer aktual dibaca dari OS saat startup. Hindari memasang sebagai pembaruan paket lain. Tanda tangan QA sementara berlaku per job.

Garasi membuka lab.gd melalui main.gd dan hud.gd. lab_ui.gd memakai font, palet, geometri dan koordinat sentuhan HUD. lab_store.gd menangani ekspor dan histori. Tidak ada polling sensor di gameplay biasa. Profil, mobil dan adaptif dipulihkan saat keluar uji. Lab tidak mencatat rekor. Setiap profil dimulai dengan race.begin, posisi awal yang sama dan pengemudi test_inputs pada fisika 60 Hz melawan CPU. Perbandingan lintas versi memerlukan mobil, perangkat, kondisi pengisian daya, skala, renderer, durasi dan konfigurasi yang sama. Urutan tetap dapat menimbulkan bias pemanasan. Resolusi dan batas FPS masing-masing profil memang berbeda.

| Mode | Durasi per profil (detik) | Perilaku |
|---|---|---|
| Quick | 20, 40, 60 | Satu profil, balapan berulang |
| Graphics Comparison | 30, 60, 90 | Legacy, Low, Medium, High, Ultra |
| Stress | 60, 120, 180 | Batas 120 FPS, pergantian kamera tiap 480 tick per balapan |
| Endurance | 300, 600, 1200, 1800 | Sampel memori dan tren per jendela waktu |
| Physics & Gameplay | 60, 90, 120 | Fixture akselerasi, rem, pagar dan kontak. Reset CP3 dengan penalti 2 detik, pindah kamera, cek AI maju dan finis pemain |
| Visual Inspection | 15, 30, 60 | Pose kamera dikunci pada tick 150. PNG viewport internal tanpa HUD, diambil sekali |

Interval warm-up 5 detik mendahului pengukuran. Mobil tetap melaju selama warm-up. Counter balapan termasuk periode itu, sedangkan waktu efektif dimulai saat callback pertama setelah warm-up. Balapan otomatis melewati countdown. Tidak mengukur latensi fisik layar sentuh. Jumlah hits mengikuti event pagar yang dapat berulang, contacts mengikuti event antarmobil. Laps menghitung finis, checkpoints menghitung tujuh gerbang per putaran ditambah gerbang putaran aktif. Reset yang dilaporkan adalah reset pemain. Fixture collision terpisah dari hit pemain. AI_gates mencakup gerbang finis AI. Pada FPS sangat rendah, kemajuan simulasi bisa tertinggal dan uji fisika dapat gagal meskipun waktu pengukuran terpenuhi.

## Definisi dan batas pengukuran

- metrics.gd mengukur selisih OS.get_ticks_usec antar callback proses. Satu sampel adalah satu interval positif. Batas 240.000 interval, lalu invalidasi. Tidak mengukur presentasi layar atau waktu GPU langsung. Pengurutan dilakukan setelah pengukuran.
- FPS rata-rata = n dibagi detik efektif. Minimum/maksimum adalah kebalikan interval terbesar/terkecil. Median merata-ratakan dua nilai tengah saat genap. P95/P99 menggunakan nearest rank. 1% low = 1.000.000 dibagi rata-rata mikrodetik dari ceil(n × 0,01) interval terlama.
- Ambang ketat dalam mikrodetik untuk over_16_67, over_33_33, stalls dan over_100 berturut-turut 16667, 33333, 50000 dan 100000. Jendela FPS memakai delta n dibagi delta waktu efektif antar sampel memori. Perubahan resolusi layar membatalkan sesi. Adaptive dikunci mati, scale = tinggi internal / tinggi layar. Cap adalah target engine. Sistem dapat membatasi lebih rendah.
- LabBridge menggunakan API SingletonBase Godot 3.6.3. Pemeriksaan Android kira-kira tiap dua detik dan saat selesai. PowerManager API 29+ mulai SEVERE (3) atau suhu baterai minimal 45 °C menghentikan sesi. EXTRA_TEMPERATURE dibagi 10, tidak mewakili CPU/GPU. Pembacaan ini bukan jaminan keamanan. Jika sensor tidak tersedia, pengguna harus memantau panas sendiri. Nilai maksimum berdasarkan polling.
- Debug.MemoryInfo.totalPss dalam KiB adalah PSS proses. OS.get_static_memory_usage melaporkan byte yang dilacak engine. Nilai nol/tidak didukung diberi unavailable. Snapshot awal, tiap sekitar 16 detik dan akhir. Sampel tidak menangkap seluruh puncak. HUD, sampling, penulisan dan capture dapat menambah waktu frame. Visual Inspection dan Physics tidak dipakai untuk rekomendasi.
- Rekomendasi mempertahankan profil tertinggi dalam urutan uji yang lolos semua syarat. Target T = min(cap,60). FPS >= 0,92 T, p95 <= 1250/T ms, p99 <= 2000/T ms, scale >= 0,5, status termal < 2 dan baterai < 42 °C bila ada. Kekurangan sensor ditandai. Hanya saran, tidak disimpan sebagai pilihan game.
- Histori lokal maksimal 12 sesi dengan dua snapshot bergantian, nomor generasi dan baca ulang setelah tulis. Snapshot saat mulai, pergantian profil, sekitar tiap 15 detik dan akhir. PARTIAL berarti tidak selesai. Kehilangan fokus, jeda, batal atau batas termal tidak menghasilkan rekomendasi. Snapshot terakhir bisa kehilangan interval sejak tulis terakhir. PNG terbaru tersedia pada sesi visual selesai. Simpan melalui SAF sebelum riwayat bergulir.
- TXT berisi ringkasan dan JSON. CSV menyimpan satu baris per profil termasuk kolom JSON sensor dan fixture. File internal user:// disalin ke URI yang dipilih dengan ACTION_CREATE_DOCUMENT. ACTION_SEND membagikan teks hanya atas permintaan. Tanpa jaringan, akses aplikasi lain, pengenal pribadi atau akses luas ke penyimpanan. Clipboard dapat dibaca pihak lain setelah pengguna menyalin.

## Reproduksi

Gunakan Linux x86-64, Python 3.11+, Godot Standard 3.6.3 a3378686f, Xvfb, xauth, Mesa. Dalam workspace yang sudah disiapkan jalankan dari root repo:

```sh
source .tools/env.sh
python3 cloud/verify.py
bash cloud/build.sh --test-only
```

Di runner baru ikuti .github/workflows/android.yml. Gunakan CARZON_HOME kosong dan setup.sh --android dengan JDK 17, Android platform 36 dan build-tools 36.1.0. cloud/android/bridge.sh memeriksa hash template resmi, mengompilasi Java dengan stub kontrak SingletonBase yang tidak dikemas dan menambahkan DEX modul sendiri sebelum ekspor dan penandatanganan. Template vanilla tanpa modul tidak boleh dipakai langsung. Sumber kontrak MIT di https://github.com/godotengine/godot/blob/3.6.3-stable/platform/android/java/lib/src/org/godotengine/godot/Godot.java . Build tools Android dari image runner tidak didistribusikan. Tidak ada SDK analitik tambahan.

cloud/baseline.sha256 tetap milik R04. cloud/phase22.sha256 menimpa hash hanya untuk path fase ini. docs/ASSETS_P22.csv mencatat hash dan asal. Build memeriksa kedua daftar sebelum pengujian dan ledger lagi setelah ekspor. tools/check_alpine.py memeriksa ZIP, aset, lisensi, DEX, project.binary dan GDScript terkompilasi. Nomor 04 pada direktori audit tekstur mengacu pada aset yang diwarisi. Panduan migrasi historis tetap berlaku untuk checkout R04. Jangan mengulangi ekspor dalam direktori dengan kunci atau hasil lama.
