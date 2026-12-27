# Lake Argent • catatan desain dan diagnosis 0.4.0-p30

Pengerjaan di Codex Cloud oleh Codex (GPT-6) untuk CARZON. Perubahan mengikuti izin Phase 3.0 pemilik. Godot 3.6.3 Stable dipertahankan. Produksi memakai GDScript, shader Godot dan sintesis PCM lokal. Sumber geometri adalah kode yang membuat mesh langsung di game. Tidak diperlukan Blender atau pengunduhan model saat bermain.

## Tiga kendaraan

| Mobil | Bentuk dan detail | Batas maju dalam kode | Respons kemudi | Parameter grip |
|---|---|---:|---:|---:|
| Vanta R | Coupé rendah merah jingga, ventilasi kap, sayap terpisah, velg lima pasang jari | 41 m/s | 3,80 | 12,90 |
| Elara GT | Fastback biru, kabin lebih panjang, lis kaca, lampu cincin dan velg emas sembilan pasang jari | 46 m/s | 2,92 | 11,85 |
| Nivra S | Hatch reli kuning grafit, garis ganda, lampu tambahan bulat, spoiler atap, velg enam pasang jari | 38 m/s | 4,35 | 13,60 |

Angka tabel adalah konstanta simulasi dari vehicle.gd. Batas maju tidak menjamin kecepatan tersebut bisa dicapai di lintasan. Respons mengatur laju perubahan input kemudi ternormalisasi. Nivra mengutamakan perubahan arah, grip dan sedikit drift dengan akselerasi lebih rendah. Karakter Vanta dan Elara dipertahankan. Ketiganya berbagi wheelbase 2,68 m, jejak tumbukan dan langkah 60 Hz. AI memakai Elara melawan Nivra. Penyimpanan mempertahankan dua indeks lama dan menambah rekor ketiga. Aplikasi QA terpisah tidak mengakses ruang data aplikasi lain.

- **Bodi.** coach.gd menyusun profil longitudinal 124 atau 44 segmen, panel dan potongan lengkung roda. Dua tingkat detail dipilih menurut jarak kamera dengan ambang masuk dan keluar berbeda. Kaca, pilar, ruang duduk, intake, lampu, bibir bumper, kisi dan diffuser terpisah. Ban bertepi miring dan velg berlapis bergerak mengikuti permukaan, sudut setir dan putaran. Respons lampu rem mengikuti input rem.
- **Material.** coach.shader dan glass.shader menggunakan arah pandang, normal, sorotan dan panorama lingkungan. Pantulan benda yang bergerak di dekat mobil belum dihitung secara langsung. Bayangan kontak sederhana tetap ada di profil rendah.
- **Suara.** tools/nivra_sfx.py menghasilkan loop mono 16-bit 22.050 Hz dua detik, tiga pulsa per dua putaran, resonansi dan desis sintetis dengan seed tetap. sounds.gd mengatur pitch menurut RPM dan memperhalus transisi gigi menurut waktu. Lapisan angin, ban, benturan, nada penanda dan opsi senyap tetap ada. Evaluasi speaker HP masih diperlukan.

## Lake Argent

Layout lama sepanjang sekitar 739,37 m, tujuh gerbang lalu finis, jalur AI dan logika pemulihan tetap. Gunakan gerbang bernomor untuk melaporkan gangguan visual.

- alpine.gd membentuk pegunungan berlapis, dermaga, tiang dan kabel gondola, kabin bergerak serta detail galeri pelindung. ridge.shader membagi hutan, granit dan salju berdasarkan elevasi, orientasi serta variasi tekstur. basin_sky.shader menyesuaikan langit dan horizon.
- valley.gd mengatur warna kanopi, rumput tepi jalan, batu dan bangunan. Vegetasi memakai bidang bertekstur bersilang dan lapisan radial dengan gerak angin. water.shader menambah riak, kilau dan detail dangkal. tarmac.shader menambah variasi permukaan dan naungan, termasuk area di bawah galeri. markers.gd dan standard.shader mengatur nomor gerbang dan bendera bergerak.
- Geometri statis digabung menurut sektor dan material. batch.gd mengindeks verteks yang atributnya sama tanpa menyatukan sambungan UV berbeda. Detail dekat, jarak vegetasi, bayangan dan pencahayaan mengikuti profil. Texture ETC dan mipmap lama dipakai kembali. Konsumsi memori saat pembuatan mesh, pergantian LOD dan biaya fill rate tetap perlu dicek di HP.
- **Lintasan kedua ditunda.** Menjaga rute acuan memungkinkan pengukuran sebelum dan sesudah. Ultra sebelumnya sudah di bawah target otomatis. Keputusan lintasan baru menunggu pengujian stabilitas, panas dan anggaran detail pada HP setelah perubahan ini.

## Profil dan audit Ultra

| Profil | Batas FPS | Tinggi acuan maksimal | AA GLES3 | Bayangan matahari GLES3 |
|---|---:|---:|---|---|
| Legacy | 30 | 540 | FXAA | mati |
| Low | 30 | 630 | FXAA | mati |
| Medium | 60 | 675 | FXAA | mati |
| High | 60 | 765 | FXAA | 48 m |
| Ultra | 60 | 900 | MSAA 2× | 52 m ditambah glow |

Tinggi internal dibatasi juga oleh tinggi layar. Lebar mengikuti rasio layar. GLES2 tidak mengaktifkan FXAA, glow atau bayangan matahari dinamis melalui preset ini. Ultra meminta MSAA 2× pada viewport. Laporan menampilkan properti konfigurasi engine, bukan pembacaan sampel fisik GPU. Nilai enum MSAA 0 berarti mati dan 1 berarti 2×.

### Acuan HP milik pemilik

Pada Infinix HOT 60 Pro GLES3 Phase 2.2, High 40 detik menghasilkan 59,07 FPS, P95 18,503 ms, P99 19,403 ms, 1% low 39,40 FPS, baterai maksimum 40,8 °C dan termal maksimum 1. Perbandingan tetap Legacy sampai Ultra menghasilkan 29,98 / 29,93 / 59,72 / 58,97 / 47,84 FPS. Pemilik merasakan Ultra manual sekitar 60 FPS. Tidak ada log berpasangan tentang resolusi aktual, suhu awal dan frame time manual. Penyebab selisih belum ditentukan.

1. Phase 2.2 menetapkan resolusi tetap selama Lab. Permainan biasa secara bawaan mengizinkan adaptif dan menyimpan pilihan pengguna. Scaler setiap sekitar 3 detik waktu proses membandingkan jumlah frame dengan batas. Di bawah 84% faktor turun 0,10 hingga 0,70 untuk Medium ke atas dan 0,84 untuk Legacy atau Low. Di atas 98% naik 0,05 hingga 1. Bila tidak dibatasi layar, faktor 0,90 dan 0,80 mengurangi area piksel sekitar 19% dan 36%. Nilai tersebut adalah perhitungan geometri. Perubahan aktual terlihat di resolution_log.
2. Pada rasio layar sama dan tinggi layar cukup, Ultra penuh menggambar sekitar 38% lebih banyak piksel dari High sebelum memperhitungkan AA. MSAA, glow, jarak bayangan dan detail jauh juga berubah. Ultra Phase 2.2 memakai jangkauan 62 m. Phase 3.0 membatasinya ke 52 m sambil mempertahankan AA dan batas FPS bawaan. Penghematan waktu GPU belum terukur.
3. Auto memakai test_inputs, AI, hitungan checkpoint, HUD Lab dan pengulangan putaran segera. Manual Lab memakai kontrol permainan, HUD manual, AI dan pengulangan yang sama. Balap biasa memiliki hitung mundur, berakhir di layar hasil dan tidak menjalankan pengambilan sampel Lab. Waktu melintasi bagian lintasan, tabrakan, sudut kamera dan urutan Graphics Comparison bisa mengubah beban serta suhu. Bandingkan juga Ultra dari kondisi dingin di Quick.
4. Diagnosis Quick memakai pasangan STANDAR dan ADAPTIF, MANUAL dan MANUAL ADAPTIF, AA MATI dan FXAA, serta PSS MIN. PSS MIN mengambil PSS saat awal dan akhir, juga jika proteksi panas terpicu. Pengecekan panas berkala tetap berjalan. Ini membantu mempersempit dugaan, tetapi tidak menghilangkan seluruh biaya Lab. Variasi diagnosis tidak memberi rekomendasi grafis otomatis.

### Interpretasi laporan

Pengukuran menggunakan interval monotonic antarpanggilan proses setelah pemanasan 5 detik. FPS adalah jumlah interval dibagi durasi efektif. P95 dan P99 memakai nearest rank. Low 1% adalah kebalikan rata-rata interval terlambat sebanyak pembulatan ke atas 1% sampel. Interval di atas 50 ms masuk stalls. Hasil mencakup biaya kerja selama pengukuran. Tidak mengukur presentasi panel, waktu GPU murni atau latensi sentuhan.

- scale dan min_scale membandingkan tinggi internal dengan tinggi layar. resolution_log berisi detik sejak awal skenario termasuk pemanasan serta ukuran aktual. render adalah resolusi terakhir.
- sensor_ms dan store_ms menjumlahkan waktu dinding probe berkala dan penulisan riwayat selama loop, termasuk pemanasan. Akhiran max_ms menunjukkan satu operasi terlama. Pembacaan final dan penyimpanan sesudah pengukuran tidak termasuk penghitung operasi berkala. Sensor diperiksa sekitar tiap 2 detik, PSS penuh dan riwayat sekitar tiap 15 detik. PSS Android dalam KiB dan memori statis engine dalam byte berbeda cakupan.
- post_sensor_stalls dan post_store_stalls menghitung interval lambat setelah operasi terkait. Satu frame dapat tercatat pada keduanya. Jangan dijumlahkan atau dianggap bukti sebab akibat. Tidak ada pengurangan angka overhead dari frame time.
- Proteksi berhenti pada status termal Android minimal 3 atau suhu baterai minimal 45 °C jika tersedia. Suhu baterai tidak menggambarkan suhu inti CPU atau GPU. Laporan yang terputus dipisahkan. Lihat juga [panduan HP](P30_OWNER.md).

## Sumber dan hak penggunaan

[Ledger 68 entri](ASSETS_P30.csv) memuat lokasi, hash, asal, lisensi dan atribusi. Sumber baru dibuat untuk proyek CARZON. Tidak ada model atau SFX pihak ketiga baru. Materi warisan mencakup tekstur CC0 dari Rob Tuytel, Amal Kumar dan Andreas Mischok serta Barlow berlisensi OFL 1.1. [Lisensi](../argent21/licenses/) berisi pemberitahuan Barlow, Godot MIT dan daftar komponen Godot. Status publik repositori tidak memberikan lisensi baru atas karya asli. Tidak ada integrasi jaringan atau pelacakan baru.
