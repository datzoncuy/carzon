# Keputusan renderer • Phase 1

**Pertahankan Godot 3.6.3 Standard dan GLES2 untuk APK dasar yang tervalidasi. Pertahankan GLES3 sebagai varian evaluasi visual di HOT 60 Pro.** Jangan mengubah engine atau mengunci produksi aset massal berdasarkan selisih kecil ini.

## Perbandingan terkontrol pada HOT 60 Pro

Satu perangkat Infinix HOT 60 Pro, Android 16/API 36, Mali-G57 MC2, OpenGL ES 3.2. Tampilan 2400 × 1080. Kedua paket menjalankan scene, kendaraan, kontrol otomatis, aset ETC, shader, kamera dan batas 60 FPS yang sama. Medium ditetapkan pada 1280 × 576 tanpa penyesuaian resolusi selama uji. Aktivitas baru, 5 detik pemanasan, lalu 60 detik pertama. Renderer diverifikasi dari READY. Urutan GLES3 lalu GLES2. Sesi yang tersentuh tidak dihitung. Perbandingan ini bukan dua uji ketahanan setara.

| Parameter awal | GLES2 | GLES3 |
|---|---:|---:|
| Sampel interval | 3.601 | 3.601 |
| Durasi (s) | 60,014577 | 60,014933 |
| Rerata FPS | 60,002 | 60,002 |
| Median (ms) | 16,658 | 16,662 |
| P95 (ms) | 17,794 | 17,754 |
| Maksimum (ms) | 25,883 | 36,163 |
| Interval >50 ms | 0 | 0 |
| Jarak simulasi (m) | 1.285,51 | 1.285,13 |
| Kontak pagar | 0 | 0 |
| PSS sekitar akhir menit pertama (KiB) | 318.120 | 342.355 |
| Suhu baterai saat sampel akhir (°C) | 31,7 | 32,5 |

Gambar awal menunjukkan komposisi, marka, UI dan siluet yang hampir sama. Perbedaan yang terlihat kecil, terutama pada dedaunan, warna dan fase riak air. Paket GLES3 memakai shader bersama dan belum memanfaatkan jalur efek khusus. Selisih p95 0,040 ms dan selisih sampel PSS sekitar 23,7 MiB tidak membuktikan keunggulan renderer. Batas 60, suhu awal, proses latar dan satu kali pengukuran membatasi kesimpulan. Selisih kecil jarak konsisten dengan pengambilan sampel frame dan tick fisika yang berbeda.

## Pilihan berikut dan konsekuensi

- **Godot 3.6.3 GLES2.** Sudah tervalidasi pada beban dasar, cocok untuk material yang dihitung sebelumnya, shader sederhana dan efek CPU terbatasi. Tidak tersedia HDR, GIProbe atau Particles GPU seperti pada GLES3. Tetap gunakan siluet, tekstur, pencahayaan bake dan LOD. Lihat [perbedaan renderer 3.6](https://docs.godotengine.org/en/3.6/tutorials/rendering/gles2_gles3_differences.html).
- **Godot 3.6.3 GLES3.** Jalur potensial untuk GPU particles, material dan pencahayaan lebih kompleks. Biaya belum terukur dengan fitur tambahan. Lakukan pengujian ketahanan yang sama dan tambahkan efek satu per satu, termasuk uji kualitas bayangan, sebelum mempromosikannya sebagai default. Hindari menyamakan dukungan GLES3 dengan kemampuan menjalankan preset Ultra.
- **Godot 4.8 Compatibility dan Mobile.** Kandidat evaluasi terpisah. HP melaporkan ES 3.2 dan fitur Vulkan versi 4206592. Ini hanya deklarasi Android. Driver Vulkan, renderer Mobile dan Compatibility versi 4 belum dijalankan. Perubahan API GDScript, material, pencahayaan, impor, viewport, fisika dan template menuntut port serta validasi ulang. [Renderer Godot 4.8](https://docs.godotengine.org/en/4.8/tutorials/renderers.html) dan [persyaratan platform](https://docs.godotengine.org/en/4.8/about/system_requirements.html). Tidak ada instalasi atau migrasi engine.
- **ARMv7.** Template resmi memiliki lib/armeabi-v7a/libgodot_android.so. HP hanya mengiklankan arm64-v8a dan daftar 32-bit kosong. Kedua APK hanya memuat ARM64. Dukungan ARMv7 membutuhkan APK dan perangkat Android 32-bit terpisah, termasuk pemeriksaan RAM, driver, startup, kontrol dan uji 10 menit. Saat ini tidak ada klaim dukungan ARMv7 atau seluruh HP entry-level.

Sebelum produksi besar, bandingkan satu set material aktual dengan kamera yang sama di kedua jalur. Ukur p95 terhadap 33,33 ms untuk 30 FPS dan 16,67 ms untuk 60 FPS. Periksa kejernihan marka, transisi LOD, detail cat dan siluet saat bergerak. Tingkatkan kualitas hanya jika manfaatnya terlihat dan memori serta frame pacing bertahan. Tidak ada izin Phase 2 yang diasumsikan.
