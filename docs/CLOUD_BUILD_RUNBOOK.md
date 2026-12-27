# Membangun CARZON dari repositori publik

Gunakan checkout bersih dengan ruang kosong untuk editor, unduhan template, impor dan keluaran. Jangan menjalankan setup di folder produksi lama. Tetapkan direktori baru untuk setiap ekspor. Jangan mengunggah .tools/, folder editor_data, cache, variabel lingkungan atau log mentah.

## 1. Sumber dan identitas build

```bash
git clone --single-branch --branch main https://github.com/datzoncuy/carzon.git
cd carzon
git remote get-url origin
git rev-parse HEAD
git status --short
git ls-tree HEAD argent21
python3 cloud/verify.py
```

Di tugas Codex dengan checkout yang sudah disediakan, mulai dari pemeriksaan Git. Pada baseline ini tree argent21 bernilai `7305ad091828088545eeb52865e628703d6442b4`. Uji hash mencakup 77 berkas game, 50 entri ledger dan 16 dokumen pack. Jangan mengganti hash untuk meloloskan perbedaan. Perubahan game resmi kelak memerlukan baseline baru. Lihat [manifest](../cloud/dependencies.json) dan [ledger](ASSETS_P21_R04.csv). Semua berkas runtime ada di Git, termasuk .import pendamping. Biarkan Godot membangun direktori .import sendiri.

## 2. Setup Codex Cloud dan uji tanpa Android SDK

Pilih repositori datzoncuy/carzon dan Linux x86-64. Gunakan image Ubuntu 24.04 atau image dengan ABI dan pustaka setara, Bash, coreutils, Git, Python 3.11+, curl, Mesa, Xvfb, xauth serta pustaka X11 dan audio. Pada image Ubuntu 24.04 dengan hak root, skrip menyediakan paket sistem yang tertera di cloud/setup.sh bila Xvfb atau xauth belum ada. Gunakan hanya lingkungan sementara yang diizinkan. Pertahankan batas biaya pemilik.

Gunakan perintah setup berikut pada root checkout. Jaringan hanya diperlukan saat pengadaan paket dan editor. Bila ada pembatasan jaringan, sediakan akses setup ke mirror Ubuntu dan distribusi resmi Godot di GitHub beserta host unduhan rilis. Tidak perlu membuka jaringan saat tugas pengujian offline. Jangan memasukkan rahasia di skrip.

```bash
bash cloud/setup.sh
```

Di tugas setelah setup, jalankan perintah berikut. Jika menggunakan CARZON_HOME khusus, gunakan path absolut yang sama dalam setup dan tugas. Default adalah .tools di root checkout. Bila cache tidak dipertahankan, jalankan ulang tahap setup dengan akses unduhan yang disetujui.

```bash
python3 cloud/verify.py
bash cloud/build.sh --test-only
git diff --exit-code -- argent21
```

Pastikan editor 3.6.3.stable.official.a3378686f terdeteksi, READY GLES2 dan GLES3 muncul, kedua `P21 TEST FAILURES 0` terpenuhi, `HANDLING FAILURES 0` dan viewport `errors 0`. Uji mencakup lima profil, garasi, kedua mobil, input simultan simulasi, AI, gerbang, hasil lomba, reset, penalti, tabrakan, batas HUD, penskalaan dan interupsi. Xvfb memakai llvmpipe dengan audio Dummy. Tes ini tidak mengukur mutu speaker, performa GPU HP atau latensi sentuh nyata. Catat SHA, versi dan keluaran singkat di checkpoint.

## 3. APK melalui GitHub Actions

Di [Android ARM64](https://github.com/datzoncuy/carzon/actions/workflows/android.yml), pilih Run workflow pada main bila memang perlu build baru dan telah diizinkan. Perubahan pada jalur yang tercantum di android.yml juga memicu build pada push main. Tidak ada pemicu dari pull request asing, izin tulis atau penerbitan rilis. Gunakan hanya runner Linux standar pada repositori PUBLIC. Jangan menggunakan runner berbayar. Jika kebijakan organisasi atau kuota memblokir eksekusi, hentikan dan laporkan.

Pipeline memakai JDK 17 Temurin, SDK bawaan runner dengan platform 36, platform-tools dan build-tools 36.1.0, serta [Godot 3.6.3 Standard](https://godotengine.org/download/archive/3.6.3-stable/) dan export templates versi yang sama. SHA-256 editor, template dan android_debug.apk diperiksa sebelum digunakan. Skrip tidak menerima persyaratan lisensi SDK. Jika ingin mereplikasi di Linux di luar Actions, mulai dari checkout baru tanpa menjalankan --test-only terlebih dahulu. Sediakan SDK dan JDK yang telah disetujui beserta JAVA_HOME dan ANDROID_SDK_ROOT absolut.

```bash
export CARZON_HOME="$(mktemp -d)"
bash cloud/setup.sh --android
bash cloud/build.sh
```

| Preset | Renderer | Paket | ABI | Versi | SDK min / target |
| --- | --- | --- | --- | --- | --- |
| Android | GLES2 | org.carzon.alpine | arm64-v8a | 0.3.5-p21 (6) | 21 / 36 |
| Compare | GLES3 | org.carzon.alpine3 | arm64-v8a | 0.3.5-p21 (6) | 21 / 36 |

Pastikan proses selesai hijau. Baca log impor dan tes sebelum menyatakan lulus. Unduh artefak CARZON-ARM64 yang sesuai commit dalam satu hari. Simpan di direktori privat baru. Cocokkan SHA-256 ZIP dengan digest GitHub. Untuk baseline R04 jalankan dari root checkout dan ganti variabel dengan lokasi berkas. Jalankan pemeriksaan per APK pada hasil ekstraksi yang sudah diperiksa.

```bash
sha256sum "$ZIP"
python3 tools/verify_r04_payload.py "$ZIP"
cd "$EXTRACTED"
sha256sum -c ./*.apk.sha256
for apk in ./*.apk; do
  "$ANDROID_SDK_ROOT/build-tools/36.1.0/apksigner" verify --verbose --print-certs "$apk"
  "$ANDROID_SDK_ROOT/build-tools/36.1.0/zipalign" -c -P 16 4 "$apk"
  "$ANDROID_SDK_ROOT/build-tools/36.1.0/aapt2" dump badging "$apk"
done
```

Verifikasi isi dapat dijalankan tanpa akses APK asli. Alat menghitung SHA-256 setiap entri di luar tiga berkas tanda tangan JAR yang diizinkan. Daftar disusun menurut nama, diformat sebagai hash, dua spasi, nama dan LF dalam UTF-8, kemudian dihitung SHA-256 lagi. Perbedaan isi harus diselidiki. Cek tanda tangan dan hash ZIP tetap diperlukan. Lihat [laporan](CLOUD_MIGRATION.md) untuk nilai acuan dan hasil.

## 4. Windows opsional

Gunakan Git, Python 3.11+, curl.exe, PowerShell 7, SDK dan JDK setara. Di clone kosong dari produk build, sediakan JAVA_HOME dan ANDROID_SDK_ROOT. Gunakan direktori CARZON_HOME baru atau default .tools. ZIP editor Windows dan TPZ resmi boleh disediakan di direktori ini bila koneksi lambat. Keduanya diperiksa dengan checksum yang sama seperti unduhan otomatis.

```powershell
python cloud/verify.py
pwsh -NoProfile -File cloud/windows-clean.ps1 -Java $env:JAVA_HOME -Sdk $env:ANDROID_SDK_ROOT
python tools/verify_r04_payload.py build/CARZON-P21-GLES2-arm64-debug-04.apk --renderer GLES2
python tools/verify_r04_payload.py build/CARZON-P21-GLES3-arm64-debug-04.apk --renderer GLES3
```

tools/build-alpine.ps1 tetap mendukung parameter Windows lama. Skrip baru memasok lokasi terisolasi secara eksplisit. Skrip opsional alpine_art.py dan audit_alpine_screen.py memakai Pillow. Audit layar dan alpine_audio.py memerlukan bukti atau telemetri historis. Jalur tersebut tidak dipakai untuk build. Jangan membuat ulang aset yang telah diverifikasi.

## 5. Signing, pemulihan dan batas izin

CI membuat PKCS12 uji sementara per job dan menyimpan pengaturan hanya di editor portabel. Jangan menyalin editor_data atau kunci ke artefak, Drive, Git atau chat. Dua APK dengan package sama tetapi sertifikat berbeda tidak dapat dipakai untuk memperbarui instalasi acuan. Jangan mencopot aplikasi dan jangan menghapus data.

Untuk pembaruan berkelanjutan, pemilik harus menguasai kunci dan alias asli di penyimpanan privat terpisah. Verifikasi sidik jari sertifikat publik terhadap APK referensi menggunakan apksigner. Minta persetujuan keamanan sebelum menyediakan penandatanganan yang persisten. Gunakan lingkungan penandatanganan privat, file sementara terbatas dan input rahasia yang tidak masuk log. Verifikasi ulang sertifikat, ID, versi dan isi sebelum distribusi. Tidak ada kunci referensi di pipeline ini.

Jika gagal, simpan keluaran gagal secara privat, cek dependensi dan checkout bersih terpisah pada SHA terakhir yang lulus. Jangan mereset perubahan pengguna atau memaksa push. Kegagalan pada unduhan, metadata impor, lisensi atau hash menghentikan bagian yang terpengaruh. Jangan menguji ponsel tanpa izin baru.

Referensi resmi tersedia di [lingkungan Codex](https://learn.chatgpt.com/docs/environments/cloud-environments), [biaya Actions](https://docs.github.com/en/billing/concepts/product-billing/github-actions) dan [ekspor Android Godot 3.6](https://docs.godotengine.org/en/3.6/tutorials/export/exporting_for_android.html).
