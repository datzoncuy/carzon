# CARZON 3.8 • Coastal World, VFX Reliability & Workshop Detail

Prarilis 0.10.0-p38 (17). Godot 3.6.3 Stable. Android ARM64 GLES3 dan GLES2. Basis dokumentasi 5833d63, APK sebelumnya 12c8b3e. Kandidat 8f35081. Pengembangan di branch phase-3.8-coastal-world-vfx-workshop. Lihat [panduan uji HP](P38_OWNER.md), [biaya gambar](P38_PERFORMANCE.md) dan [ledger](ASSETS_P38.csv).

## Perubahan untuk sepuluh laporan aktif

| ID | Perubahan | Bukti privat |
|---|---|---|
|001|Area servis memakai satu kontur bersama untuk jalur, batas mobil dan peta kecil. Bundaran berjari-jari luar 32 m, pulau 5,6 m dengan pohon berlapis, taman, parkiran dalam dan luar, jalur ke A1.|P38-District.mp4|
|002|Transisi hitung mundur mengaktifkan kembali efek dan jejak ban. Api kontinu, dukungan Auto Gas saat drift, asap di titik kontak belakang.|P38-VFX.mp4 dan P38-VFX-proof.zip|
|003|Pangkal jembatan memakai kepala tanggul sesuai kaki lereng, pasir menurun ke air.|P38-Port-proof.zip, AB-000 dan AB-003|
|004|Kontur sekitar gedung dan fondasi menara mengatur batas busa.|AB-001 dan AB-004|
|005|Sudut plaza, paving, pasir basah dan kering memakai batas yang sama dengan air.|AB-002 dan AB-005|
|006|Tiga lensa merah per crane dan halo tanpa penambahan 33 lampu dinamis.|AB-009, AB-010|
|007|Dua puluh satu mulut silo aktif di tujuh kelompok. Arah uap mengikuti angin.|AB-011, AB-012 dan P38-Seafront.mp4|
|008|Rak, empat desain roda, profil ban, komponen, alat, laci, dongkrak dan mesin servis dalam satu mesh interior. Area gerak tengah bebas.|P38-Workshop-Fog-AB.mp4 dan P38-A1.mp4|
|009|Masuk kembali bergantung pada jarak keluar, arah dan gerak maju. Tidak ada waktu tunggu 15 detik.|P38-A1-Fog-proof.zip|
|010|Kabut berlapis dengan koordinat dunia, ketinggian, angin dan waktu simulasi di dua peta.|P38-Mist.mp4|

## Akar masalah dan batas bukti

Saat hitung mundur, efek tersembunyi. Peralihan langsung ke state play di 3.7 melewati pembaruan visibilitas. Instans api dan asap sudah terisi walaupun tidak menghasilkan piksel. Jeda dan lanjut saja mengembalikan gambar. Di 3.8, transisi memakai change dan mempertahankan jari yang sudah menekan gas. Dorongan Auto Gas tetap dihentikan selama tuas drift sesuai kendali sebelumnya. Permintaan visual diteruskan ke api tanpa menambah torsi.

Kamera belakang diuji dengan gambar pembanding dengan dan tanpa emisi. Dalam 28 kombinasi unik, kedua api terbaca pada 734 dari 748 sampel layak. Empat kasus tertinggal di awal nyala. Setelah pasangan api muncul, 734 dari 735 sampel menunjukkan keduanya, termasuk 308 dari 308 sampel drift. Hujan dan salju membuat semprotan sulit dipisahkan dari asap. Kepulan dapat menutupi bagian mobil bila dilihat dari belakang. Rincian ambang, koordinat, kamera dan tabel tiap mobil ada di laporan VFX. Sampel berpasangan diambil selama pengembangan. Uji integrasi, uji paket, dan log GitHub menilai kode gabungan. Waktu pemutaran video berasal dari sampel simulasi dan tidak menunjukkan FPS perangkat.

Pintu A1 melepas kendali di luar pada jarak lokal 8 m. Setelah melewati batas bebas 6,3 m, pemain harus bergerak maju kembali dengan arah yang sesuai. Diam atau terus mundur tidak membuka kunjungan. Auto Gas ditahan sampai ada masukan pedal baru. Batas waktu keselamatan untuk jalur terhalang tetap ada. Kamera membatasi jangkauan samping 5,46 m. Zoom dekat dapat memangkas sebagian bodi. Rekaman bengkel dan kabut awal dibuat sebelum seluruh kawasan Port digabung. Posisi dinding dibandingkan dengan kamera tetap, orbit mengikuti batas baru. Tidak ada koordinat kamera asli dari pemilik di dalam gambar.

## Asal aset dan distribusi

Model, data kontur, material, shader dan tes baru dibuat secara prosedural dalam sumber yang dapat diedit. Tidak ada model pihak ketiga, rekaman pribadi atau gambar konsep yang dipaketkan. Lisensi Godot, Barlow dan aset lama tetap disertakan. Sebanyak 145 entri diverifikasi bersama 16 berkas Master Pack repo. Foto pemilik, acuan dan bukti privat hanya untuk pemeriksaan. Format simpanan, ID aplikasi dan kode native sensor dipertahankan.

Verifikasi di PC Cloud menggunakan llvmpipe dan tekstur desktop untuk mengeksekusi pack. ZIP uji itu terpisah dari APK resmi dengan tekstur ETC. Tidak ada bukti instalasi fisik, latensi sentuhan, suhu atau performa GPU Android untuk versi ini. Gunakan SHA-256 dan sertifikat di halaman prarilis dan pilih edisi lama yang sesuai. Tidak ada persetujuan final.
