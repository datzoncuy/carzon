# Phase 3.6 · Asal aset dan referensi

CARZON mempertahankan aset lama beserta lisensinya. [Ledger lengkap](ASSETS_P36.csv) berisi path, sumber, ketentuan, checksum serta perubahan. Pembuatan aset visual baru memakai kode Python 3 dan Pillow di [living_atlas.py](../tools/living_atlas.py), seed 36061, tanpa berkas foto, mesh eksternal atau sampel audio tambahan.

| Keluaran | Teknik dan fungsi | Hak penggunaan |
|---|---|---|
| art/frond.png | 256 × 512 RGBA. Tulang tengah, 81 anak daun per sisi dengan lebar, lengkung dan bayangan bervariasi. Lima bentang per pelepah. | Karya orisinal CARZON, distribusi proyek diizinkan pemilik. |
| art/plume.png | 128 × 128 RGBA. Lima skala noise untuk tepi dan kepadatan tidak beraturan. | Karya orisinal CARZON. |
| afterfire.shader, effects.gd | Dua bidang bersilangan, inti, gradasi dan denyut berbasis input fisika. | Karya orisinal CARZON. |
| harbor.gd, valley.gd, port_leaf.shader | Bentang pelepah, ranting, daun jatuh, fasad, ornamen pintu dan tekstur lama. | Kode CARZON dan lisensi aset sebelumnya di ledger. |

## Studi visual tanpa menyalin aset

- [Cocos nucifera](https://en.wikipedia.org/wiki/Coconut) dan [Roystonea regia](https://en.wikipedia.org/wiki/Roystonea_regia) untuk bentuk tajuk dan sudut daun menurut usia.
- [Albizia saman](https://en.wikipedia.org/wiki/Albizia_saman) dan [Delonix regia](https://en.wikipedia.org/wiki/Delonix_regia) untuk percabangan lebar dan lapisan tajuk.
- [Drift](https://en.wikipedia.org/wiki/Drifting_(motorsport)), [burnout](https://en.wikipedia.org/wiki/Burnout_(vehicle)) dan [back-fire](https://en.wikipedia.org/wiki/Back-fire) untuk gerak relatif, asap dan semburan singkat. Tautan berkas studi ada di refs.json dalam arsip QA. Foto dan identitas kendaraan referensi tidak didistribusikan bersama game.
- Dokumentasi Godot 3.6 untuk [MultiMesh](https://docs.godotengine.org/en/3.6/classes/class_multimesh.html), [shader spatial](https://docs.godotengine.org/en/3.6/tutorials/shading/shading_reference/spatial_shader.html) dan [Performance](https://docs.godotengine.org/en/3.6/classes/class_performance.html). Tidak ada API Godot 4 atau plugin baru.
- Paket Phase 3.6, reference ledger, skill carzon-production dan carzon-studio serta hasil P35 dipakai sebagai acuan. Bukti pemilik dan salinan referensi tidak dimasukkan ke git. Gambar acuan asap hanya acuan perilaku.

Tidak ada pembelian, perubahan hak milik, telemetri eksternal atau perubahan lisensi aset lama.
