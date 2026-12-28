# Harbor Rivals • desain dan pemeliharaan

## Sumber dan ruang lingkup

Baseline 24aedef, source Android 7b7bd6bc724041f8293b853a1da2bb1dad475dbc. Godot Standard 3.6.3 stable a3378686f. Roadmap A untuk infrastruktur, B dan D untuk rute dan simulasi, C dan E untuk kendaraan dan UI, F untuk validasi dan distribusi. Jalankan python3 tools/ledger32.py hanya setelah meninjau perubahan terhadap 24aedef di clone dengan riwayat. Periksa diff ledger, jalankan python3 cloud/verify.py. Versi asli Master Pack dan riwayat hash tetap. Skill v2.0 melengkapi skill v1 di .agents/skills/carzon-studio. Tidak ada aset baru pihak ketiga. Referensi README yang dievaluasi tercatat di skill. Teks lisensi bawaan, font Barlow OFL dan sumber CC0 tetap ada dalam paket atau ledger sesuai jenis. Lihat docs/ASSETS_P32.csv dan cloud/dependencies.json.

## Dunia dan cuaca

* velora.gd memetakan sudut ke radius dan ketinggian. Integrasi 1.024 segmen menghasilkan 2.883,84 m. Empat belas sektor, 13 checkpoint dan finis. Lebar radial 17 m. Harbor.gd membangun 896 segmen menjadi 32 grup dengan dua jarak culling. Arah progres positif. Tikungan di sekitar 1,58 radian diperketat, jembatan naik 21 m, terowongan 4,34–4,86. Area industri mencakup terminal, derek, silo dan gudang. Tidak ada layout Reverse karena batas gerbang, pengarahan dan manuver belum diuji arah sebaliknya.
* Free Drive membuka tiga akses pada 0,08, 0,34 dan 0,62 radian ke jalan servis sisi dalam serta area parkir. Batas memakai koordinat pusat dan margin. Mobil dapat berbalik. AI berkeliling di jalan utama dengan tempo lebih rendah. Tidak ada jaringan traffic di gang. Properti dekoratif memakai batas area, tanpa collider per objek. Beberapa pertemuan dinding atau properti masih perlu tinjauan di HP.
* Lake Argent tetap memakai road.gd. Pergantian map menyembunyikan scenery nonaktif. Port dibuat saat pertama dipilih lalu dipertahankan agar tidak dibangun ulang. Ada biaya memori untuk dua dunia dan jeda pembuatan pertama di menu. Dermaga dan mercusuar dipertahankan. Sorot melacak indeks pemimpin aktif dalam rentang fase 4,18–5,53 setiap lap sore/malam.
* climate.gd memuat lima parameter untuk awan, kebasahan, kabut, salju dan grip. Mode Acak menggunakan seed modulo enam. Dinamis menahan empat detik lalu menginterpolasi selama sebelas detik pada 60 Hz menuju preset berikutnya. Grip cerah dan mendung 1, hujan ringan 0,90, deras 0,78, kabut 0,95, salju 0,64. Rem dan batas yaw memakai grip aktual. Kecepatan target AI memakai akar grip. Kabut, partikel CPU lokal dengan jumlah dibatasi tier, warna langit, jejak salju, lampu dan pantulan pendekatan di aspal. Hujan berhenti di dalam terowongan. Wiper berupa animasi HUD di dua kamera depan. Tidak ada akumulasi salju volumetrik.
* Lampu jalan dan jendela memakai bahan terang, terowongan memakai bayangan tekstur dan modulasi periodik, kontak kendaraan memakai kartu bayangan. Proyeksi aspal hanya untuk pemain dan satu lawan, termasuk hujan deras dan terowongan. Sisanya memiliki lensa. Pertahankan batas ini sebelum pengukuran GPU. Audio terowongan memakai satu bus reverb.

## Kendaraan dan modifikasi

Parameter permainan berikut merupakan rancangan fiktif. Angka batas kecepatan adalah pembatas simulasi dan belum tentu tercapai sebelum tikungan.

| Mobil | kg | kW | Nm | batas m/s | grip | karakter |
|---|---:|---:|---:|---:|---:|---|
| Vanta R |1280|208|330|41|12,9|kupe responsif|
| Elara GT |1620|302|480|46|11,85|grand tourer dengan perpindahan beban lebih lambat|
| Nivra S |1160|185|308|38|13,6|hatch rali lincah|
| Aurex X1 |1375|409|531|57|14,9|atap rendah, mesin tengah, respons cepat|
| Kairo DRS |1245|249|395|44|11,3|kupe roda belakang dengan slip progresif|
| Ravex RS |1545|323|465|50|14,25|sedan empat pintu, traksi tinggi|
| Bravon V8 |1810|358|675|49|11,65|kap panjang, torsi tinggi dan yaw lambat|

vehicle.gd mempertahankan bicycle model dan suspensi empat titik. Mobil lama mempertahankan kurva drive asli. Mobil baru juga memakai batas torsi terhadap massa dan daya terhadap kecepatan. Diferensiasi AWD/RWD merupakan pendekatan lewat traksi dan slip, tanpa simulasi diferensial individual. Manual membatasi gaya dorong berdasarkan gigi dan mencegah turun gigi berlebihan. Mundur tetap melalui rem. coach.gd mengatur penampang, lengkung fender, join, kaca, interior, roda, identitas lampu dan aero. LOD jauh menggabungkan roda statis ke mesh trim. Goresan akibat kontak hilang saat reset. VisualPose mencampur sudut dan pose visual tanpa mengubah tick simulasi.

Pilihan kit disimpan per indeks kendaraan di profile.gd. Kustomisasi membuat ulang hanya model terpilih saat perubahan. Tinggi bodi ±32 mm tidak menggeser collision. Plat disaring menjadi A–Z, digit dan spasi. Laporan menyamarkan plat. Kamera kap, bumper dan kabin mengikuti ukuran mobil dan fraksi interpolasi yang sama, tanpa jeda posisi tambahan. Tombol, setir virtual dan akselerometer Android memakai antarmuka axes. Sensor nol mengembalikan tombol. Tilt memakai sumbu X landscape, kalibrasi posisi saat ini, ambang dan low pass. Arah aktual di kedua rotasi dan keyboard Android perlu verifikasi.

SFX orisinal tools/harbor_sfx.py menghasilkan PCM mono 22.050 Hz, 16 bit, durasi dua detik. Empat bentuk spektrum mesin baru, tiga mesin sebelumnya, pelepasan turbo, surf dan hujan. Pitch mengikuti RPM, gain mengikuti beban dan perpindahan gigi. Lima voice lawan dibatasi radius 64 m dan gain jarak. Mixer memakai limiter. Sumber suara sintetis, tanpa musik dan tanpa sampel ekstraksi. Stereo posisi kompleks, klakson, sein dan Photo Mode khusus belum ditambahkan.

## Intelligent Rivals

race.gd mempertahankan tick 60 Hz dan gerbang berurutan dengan validasi perubahan sudut. Grid dua kolom tiga baris. AI selesai tetap di tabel waktu. Posisi mengurutkan waktu finis lalu kemajuan kontinu. Reset pemain kembali ke gerbang terakhir dengan penalti dua detik, kecuali eksplorasi. AI yang hampir diam selama lebih dari 260 tick menggunakan pemulihan ke gerbang terakhir. Tidak ada bonus kecepatan karena tertinggal.

rival.gd membagikan tanpa pengulangan lima karakter dan lima model berbeda dari pemain. Seed normal berasal dari waktu lokal monoton. Lab 32–37 dapat dipilih. Easy sampai Expert mengubah tempo dan interval keputusan 5–17 tick. Professional mengambil garis atas dasar kelengkungan, Opportunist menunggu jarak lebih kecil, Strategist menghindari serangan saat belokan besar, Aggressor melindungi jalur dari belakang dan Wildcard memvariasikan jalur serta sesekali mengangkat gas. Jarak lateral diprediksi selama 0,49 detik, jarak maju dan belakang memakai selisih kecepatan. Setiap keputusan memeriksa kembali koridor. Pemeriksaan rem berlangsung setiap tick. Target lateral berpindah bertahap. Pembatalan yang dipicu risiko memberi jeda 78 tick sebelum mencoba lagi. Keberhasilan dihitung setelah unggul sekitar 5,1 m pada koordinat radial. Angka ini menghitung manuver terencana dan tidak menghitung setiap perubahan urutan.

## Data, performa dan batas

Simpan user://argent-v1.cfg melalui .new dan .bak. Baca best0–2 historis dan isikan slot kosong 3–6. Catatan satu putaran Lake tetap terpisah. Map dan jumlah putaran lain memakai kunci map-laps-car. Rekor tidak dipisah cuaca dan difficulty. ConfigFile tambahan untuk kits dan harbor. Riwayat dua generasi, 12 laporan, direktori user:// tetap. Update in-place hanya berlaku dalam package yang sama. Tes salinan terpisah tidak memverifikasi installer Android.

Lab mempertahankan tujuh skenario, menambah enam di bilah kedua. Laporan menyimpan kondisi, seed, kendali, kamera, snapshot metrik, posisi, kejadian dan perubahan grip. Riwayat detail antar-grid dibatasi 12 grid selesai ditambah grid aktif, 64 kejadian per AI per grid dan 128 peralihan cuaca per grid. Nilai draw_calls_peak dan vertices_peak adalah maksimum sampel sekitar satu detik sekali dari monitor engine, termasuk HUD bila terhitung. Dukungan bergantung driver. Lihat P22_TECHNICAL.md dan P31_INVESTIGATION.md untuk definisi interval dan worker. Tetap hitung seluruh stall. Sampling termal 2 detik, PSS lebih jarang, stop saat termal ≥3, baterai ≥45°C atau timeout worker. Offline, tanpa izin INTERNET dan tanpa cek versi otomatis.

Target frame Legacy 30, Low/Medium/High/Ultra 60. Tinggi maksimum 540/630/675/765/900, dibatasi layar. GLES3 FXAA, GLES2 Ultra MSAA 2×, diagnosis terpisah. Jarak shadow High 40 dan Ultra 48 m di GLES3 saat aktif. Adaptif hanya bila dipilih, histeresis dan cooldown P31. Penerimaan 60 memerlukan rerata ≥59,5, P95 ≤18 ms, P99 ≤22 ms, 1% low ≥50 dan nol interval >50 ms. Angka perangkat belum ada.
