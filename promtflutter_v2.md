# PROMPT PENGEMBANGAN PADICARE (v2)

Dokumen ini terdiri dari **Bagian A** (cara kerja AI agent) dan **Bagian B** (PRD fitur). Keduanya wajib diikuti. Jika bertentangan, Bagian A berlaku untuk urusan teknis, Bagian B untuk urusan fitur. Jika ragu, tanyakan dulu.

---

# BAGIAN A: INSTRUKSI UNTUK AI AGENT

## A0. Data proyek (diisi pemilik proyek)

| Data | Nilai |
|---|---|
| Lokasi model `.pt` | `ml/checkpoints/best_model.pt` |
| Lokasi notebook training | `ml/notebooks/training.ipynb` |
| Isi file `.pt` | [state_dict / full model / checkpoint dict / belum tahu] |
| Jumlah kelas model saat ini | [9 / 10 / belum tahu] |
| Lokasi dataset | [isi path] |
| OS komputer | [Windows / macOS / Linux] |
| HP uji | [merek, versi Android, RAM] |

Jika file tidak ada di lokasi tersebut, **berhenti dan tanyakan**. Jangan mencari model pengganti, mengunduh model lain, atau membuat model tiruan.

## A1. Langkah wajib sebelum menulis kode

1. **Baca semua skill AI yang tersedia.** Periksa `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.claude/skills/`, `.agents/skills/`, `.cursor/rules/`, dan skill bawaan tool yang dipakai. Baca `SKILL.md` yang relevan (Flutter, Dart, UI, backend, database, testing) sebelum mengerjakan bagian terkait.
2. Pasang skill dan MCP resmi Flutter/Dart jika tool mendukung (https://docs.flutter.dev/ai/get-started). Untuk skill bawaan package: `dart run skills@ get` (https://dart.dev/ai/package-skills). Minta izin sebelum memasang apa pun.
3. Laporkan skill yang dibaca dan dipakai. Jika tidak ada, katakan tidak ada.
4. Baca seluruh isi repository dan notebook training.
5. Jalankan `flutter --version` dan `flutter doctor -v`.
6. Buat rencana di `docs/PLAN.md`, lalu **tunggu persetujuan** sebelum menulis kode.

## A2. Aturan kerja

- Kerjakan satu phase sesuai Bagian B nomor 12. Berhenti di akhir phase, laporkan, tunggu persetujuan.
- Sebelum memakai package, cek halaman pub.dev-nya: versi terbaru, dukungan platform, batas SDK. Jangan menebak API dari ingatan.
- Setelah setiap perubahan jalankan `dart format .`, `flutter analyze`, `flutter test`.
- Jangan bilang "berhasil" tanpa menjalankannya. Sertakan output perintah. Yang belum diuji ditulis **belum diuji**.
- Jangan menghapus atau menimpa file milik pengguna tanpa izin.
- Jika error sama gagal diperbaiki 3 kali, berhenti dan jelaskan penyebab serta opsinya.
- Catat keputusan teknis di `docs/DECISIONS.md` dan progres di `docs/PROGRESS.md`.

## A3. Lingkungan dan versi

- **Flutter 3.50.4-stable.** Jangan upgrade atau downgrade. Pakai Dart bawaannya (seri 3.14, pastikan lewat `flutter --version`).
- **Penting:** sejak Flutter 3.50, `package:flutter/material.dart` dan `cupertino.dart` deprecated. Gunakan `package:material_ui` (dan `cupertino_ui` bila perlu). Contoh lama di internet masih memakai import lama. Panduan: https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui
- Android: ikuti default `flutter create` (AGP 9.3.1, Gradle 9.5.0, Java 17 minimum, minSdk 24). Naikkan minSdk hanya jika package mewajibkan.
- Pastikan plugin Android kompatibel dengan Built-in Kotlin / AGP 9.
- Target utama: Android arm64. iOS menyusul.
- `executorch_flutter` (kandidat, 0.8.0 saat dokumen dibuat): buktikan dulu build dan inference di HP pada Phase 1.
- Versi ExecuTorch Python untuk ekspor harus cocok dengan runtime di dalam package Flutter. Cek changelog package, lalu kunci versinya di `ml/requirements.txt`.
- Kunci versi dengan commit `pubspec.lock` dan `package-lock.json`.

## A4. Struktur folder

```text
padicare/
├── AGENTS.md
├── docs/                      # PLAN.md, PROGRESS.md, DECISIONS.md, API.md
├── ml/                        # Python, TIDAK ikut masuk APK
│   ├── checkpoints/
│   │   └── best_model.pt      # model asli, jangan diubah
│   ├── notebooks/training.ipynb
│   ├── scripts/
│   │   ├── inspect_checkpoint.py
│   │   ├── export_pte.py
│   │   └── verify_parity.py
│   ├── exports/               # hasil ekspor + laporan uji
│   └── requirements.txt
├── mobile/                    # proyek Flutter
│   ├── assets/
│   │   ├── models/            # resnet50_padi.pte + 4 file JSON
│   │   ├── catalog/diseases.json
│   │   └── images/diseases/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app/               # router, theme, bootstrap
│   │   ├── core/              # config, error, network, database, utils
│   │   ├── services/          # inference, preprocessing, sync
│   │   └── features/
│   │       ├── onboarding/  dashboard/  scan/  result/  catalog/
│   │       ├── history/  auth/  settings/  ai_explain/  chat/
│   │       └── <fitur>/{data,domain,application,presentation}/
│   ├── test/
│   ├── integration_test/
│   └── pubspec.yaml
└── backend/                   # NestJS
    ├── prisma/schema.prisma
    ├── src/modules/           # auth, users, scans, sync, diseases, ai, chat, storage, models, health
    ├── test/
    └── .env.example
```

Alur model:

```text
ml/checkpoints/best_model.pt
  -> ml/scripts/export_pte.py
  -> ml/exports/resnet50_padi.pte
  -> (lolos verify_parity.py)
  -> mobile/assets/models/resnet50_padi.pte
```

File `.pt` **tidak boleh** masuk `mobile/assets/`. Daftarkan aset di `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/models/
    - assets/catalog/
    - assets/images/diseases/
```

Masukkan `.pt`, `.pte`, dataset, dan `.env` ke `.gitignore` (atau pakai Git LFS untuk model).

## A5. Kontrak model

1. Periksa `.pt` dengan `inspect_checkpoint.py`: jenis isi, nama layer, bentuk classifier head, jumlah kelas. Hanya muat file `.pt` milik sendiri, karena pemuatan full model dapat menjalankan kode.
2. Ambil dari notebook, **jangan diasumsikan**: urutan kelas, ukuran input, resize/crop, urutan channel, normalisasi mean/std, dan apakah output berupa logits atau probabilitas.
3. Simpan hasilnya di `labels.json` (indeks, `id`, nama Indonesia, nama Inggris, kategori), `preprocessing_config.json`, `thresholds.json`, dan `model_manifest.json` (versi, SHA-256, versi ExecuTorch, backend, tanggal).
4. Gunakan `id` yang konsisten di Flutter, backend, dan database, misalnya `bacterial_leaf_blight` dan `bukan_daun`.
5. Ekspor: `model.eval()` -> `torch.export.export` -> `to_edge_transform_and_lower` dengan `XnnpackPartitioner` -> `.pte`.
6. Uji kesamaan pada minimal 10 gambar per kelas. Target awal: Top-1 sama 100% dan selisih probabilitas maksimal 0,01. Jika gagal, laporkan.
7. Uji preprocessing Dart terhadap Python dengan gambar yang sama.
8. Jika model hanya punya 9 kelas, berhenti dan laporkan. Training ulang butuh persetujuan dan data kelas `bukan_daun`.

## A6. Detail teknis mobile

- Inference dan konversi gambar tidak boleh memblokir UI thread.
- Model dimuat sekali, lalu dipakai ulang.
- Kamera: tangani konversi YUV420/BGRA ke RGB, rotasi sensor, dan lifecycle (pause/resume).
- Galeri: koreksi orientasi EXIF.
- Live prediction: maksimal satu inference berjalan, buang frame lain, rata-ratakan 3–5 hasil terakhir agar label stabil.
- Tangani: izin ditolak, model gagal dimuat, gambar rusak, penyimpanan penuh.
- Konfigurasi memakai `--dart-define`. Emulator Android mengakses komputer lewat `10.0.2.2`, HP fisik lewat IP LAN. HTTP biasa hanya untuk debug.

## A7. Backend dan AI online

- NestJS memvalidasi semua input dengan DTO dan memakai satu format error.
- `.env.example` berisi nama variabel tanpa nilai rahasia: database, JWT, object storage, dan variabel 9Router di Bagian B nomor 8.
- 9Router menyediakan API kompatibel OpenAI, default lokal `http://localhost:20128/v1`. Ambil nama model dari dashboard-nya.
- Sebelum dipakai untuk pengguna nyata, periksa ketentuan layanan provider di belakang 9Router, terutama kuota gratis atau langganan pribadi.
- Untuk pengembangan lokal, object storage boleh memakai layanan kompatibel S3 (tanyakan dulu).

## A8. Selesai per phase

Sebuah phase selesai jika: `flutter analyze` bersih, test lulus, sudah dijalankan di HP (untuk mobile), dan dokumentasi diperbarui.

Format laporan: (1) yang dikerjakan, (2) file yang berubah, (3) hasil test, (4) yang belum diuji, (5) masalah, (6) langkah berikutnya.

## A9. Dokumentasi resmi

| Teknologi | Link |
|---|---|
| Flutter | https://docs.flutter.dev |
| Flutter 3.50 (perubahan) | https://flutter.dev/blog/whats-new-in-flutter-3-50 |
| Breaking changes | https://docs.flutter.dev/release/breaking-changes |
| Arsitektur Flutter | https://docs.flutter.dev/app-architecture |
| Dart | https://dart.dev/guides |
| material_ui | https://pub.dev/packages/material_ui |
| Material 3 | https://m3.material.io |
| Riverpod | https://riverpod.dev |
| go_router | https://pub.dev/packages/go_router |
| camera | https://pub.dev/packages/camera |
| image_picker | https://pub.dev/packages/image_picker |
| executorch_flutter | https://pub.dev/packages/executorch_flutter |
| Drift | https://drift.simonbinder.eu |
| dio | https://pub.dev/packages/dio |
| connectivity_plus | https://pub.dev/packages/connectivity_plus |
| path_provider | https://pub.dev/packages/path_provider |
| uuid | https://pub.dev/packages/uuid |
| flutter_secure_storage | https://pub.dev/packages/flutter_secure_storage |
| PyTorch | https://docs.pytorch.org/docs/stable/index.html |
| ResNet50 | https://docs.pytorch.org/vision/stable/models/resnet.html |
| torch.export | https://docs.pytorch.org/docs/stable/export.html |
| ExecuTorch | https://docs.pytorch.org/executorch/stable/index.html |
| XNNPACK backend | https://docs.pytorch.org/executorch/stable/backends/xnnpack/xnnpack-overview.html |
| NestJS | https://docs.nestjs.com |
| Prisma | https://www.prisma.io/docs |
| MySQL | https://dev.mysql.com/doc/ |
| SQLite | https://www.sqlite.org/docs.html |
| 9Router | https://github.com/decolua/9router |
| Referensi penyakit padi (IRRI) | http://www.knowledgebank.irri.org |

Cocokkan versi dokumentasi dengan versi yang terpasang. Untuk Prisma, pastikan versinya mendukung MySQL.

## A10. Tugas pertama

Jalankan **hanya** langkah A1. Lalu laporkan: skill yang tersedia, versi lingkungan, isi repository, hasil pemeriksaan awal `.pt` (tanpa mengubahnya), rencana Phase 1, dan pertanyaan yang perlu saya jawab. Belum perlu membuat kode aplikasi.

---

# BAGIAN B: PRD

## Aplikasi Deteksi Penyakit Tanaman Padi Berbasis AI – Offline-First

**Status:** Spesifikasi fitur final  
**Platform:** Mobile Application (Flutter)  
**Nama kerja:** PadiCare  
**Target utama:** Pengguna dan petani tanaman padi  
**Model AI:** ResNet50 – PyTorch  
**Deployment AI:** ExecuTorch (`.pte`)  
**Backend:** NestJS REST API  
**Database:** SQLite (lokal) dan MySQL (cloud)  
**AI Assistant:** 9Router

---

# 1. Gambaran Umum Aplikasi

Aplikasi merupakan platform mobile untuk membantu pengguna mengenali kondisi tanaman padi menggunakan teknologi Artificial Intelligence. Pengguna dapat melakukan pemeriksaan melalui kamera secara langsung maupun mengunggah foto dari galeri. Model AI ResNet50 dijalankan secara lokal pada perangkat sehingga fungsi utama aplikasi tetap dapat digunakan tanpa koneksi internet.

Aplikasi menerapkan pendekatan Offline-First. Seluruh fungsi inti seperti scan, klasifikasi kondisi tanaman, katalog penyakit, dan penyimpanan riwayat tersedia secara offline. Ketika koneksi internet tersedia, aplikasi dapat melakukan sinkronisasi data, autentikasi pengguna, mendapatkan pembaruan informasi, serta menggunakan layanan AI 9Router untuk penjelasan hasil analisis dan chatbot pertanian.

Sistem akun bersifat opsional. Pengguna dapat langsung menggunakan aplikasi sebagai Guest tanpa registrasi. Tidak terdapat dashboard Admin pada tahap pengembangan ini.

# 2. Keputusan dan Batasan Produk

| Komponen | Keputusan |
|---|---|
| Mode aplikasi | Offline-First |
| Framework | Flutter |
| Bahasa | Dart |
| Model utama | ResNet50 |
| Model sumber | PyTorch `.pt` |
| Format deployment | ExecuTorch `.pte` |
| Model inference | On-device |
| Kamera | Live prediction + tombol scan final |
| Sumber gambar | Kamera dan galeri |
| Hasil scan | Top-3 prediksi |
| Jumlah kelas | 10 kelas |
| Database lokal | SQLite + Drift |
| Backend | NestJS |
| Database online | MySQL |
| ORM | Prisma |
| Autentikasi | Guest + Login opsional |
| AI tambahan | 9Router |
| Chatbot | Online |
| Penjelasan hasil scan | Online |
| Jurnal | Tidak dibuat |
| Dashboard Admin | Tidak dibuat |

# 3. Kategori dan Kelas Model AI

Model utama menggunakan klasifikasi multi-kelas berbasis ResNet50.

Sepuluh kelas yang menjadi target model:

| No. | Label | Keterangan |
|---:|---|---|
| 1 | Bacterial Leaf Blight | Hawar Daun Bakteri |
| 2 | Blast | Blas |
| 3 | Brown Spot | Bercak Cokelat |
| 4 | Harvest Stage | Fase Panen |
| 5 | Healthy | Sehat |
| 6 | Hispa Paddy | Hispa Padi |
| 7 | Neck Blast | Blas Leher |
| 8 | Sheath Blight | Busuk Pelepah |
| 9 | Tungro | Tungro |
| 10 | Bukan Daun | Objek selain daun padi |

Nama dan indeks kelas wajib menggunakan label mapping aktual dari notebook training. Jangan menyusun ulang indeks secara manual tanpa memeriksa checkpoint `.pt`.

**Ketentuan model:**

1. File `.pt` menjadi model sumber utama dan tidak boleh dihapus.
2. Model dikonversi menjadi `.pte` menggunakan ExecuTorch.
3. Model harus diuji kesesuaian prediksinya antara PyTorch dan ExecuTorch.
4. Preprocessing di Flutter harus sama dengan preprocessing training.
5. Confidence threshold harus ditentukan melalui evaluasi validation.
6. Sistem harus dapat mengenali kelas `bukan_daun`.
7. Jika model `.pt` yang tersedia masih memiliki sembilan output kelas, training atau fine-tuning harus dilakukan terlebih dahulu sebelum konversi menjadi model sepuluh kelas.

Model tidak boleh memberikan klaim bahwa semua gambar asing pasti dapat dikenali hanya dengan adanya kelas `bukan_daun`. Pengujian dengan gambar di luar dataset tetap diperlukan.

# 4. Spesifikasi Fitur Mobile

## 4.1. Onboarding dan Guest Mode

Saat pertama kali membuka aplikasi, pengguna diberikan halaman pengenalan fitur utama.

Pilihan penggunaan:
- Gunakan Tanpa Akun.
- Login.
- Registrasi.

Guest Mode menjadi jalur utama agar pengguna tidak diwajibkan membuat akun.

Ketentuan:
- Guest dapat melakukan seluruh fungsi inti offline.
- Guest dapat melihat katalog.
- Guest dapat menyimpan riwayat lokal.
- Guest dapat menggunakan chatbot ketika online sesuai batas pemakaian.
- Guest tidak mendapatkan backup cloud permanen.
- Pengguna dapat membuat akun kapan saja tanpa harus menghapus data lokal.

## 4.2. Dashboard Pengguna

Dashboard menjadi halaman utama setelah onboarding.

Komponen dashboard:

1. Header aplikasi dan sapaan pengguna.
2. Indikator status koneksi Online/Offline.
3. Indikator status AI lokal.
4. Tombol Scan Kamera.
5. Tombol Pilih dari Galeri.
6. Ringkasan jumlah pemeriksaan.
7. Akses Katalog Kondisi Padi.
8. Akses Riwayat Pemeriksaan.
9. Kartu AI Assistant ketika online.
10. Informasi pembaruan model jika tersedia.

Dashboard harus tetap informatif saat offline. Jangan menampilkan fitur yang membutuhkan internet sebagai fitur aktif apabila koneksi belum tersedia.

## 4.3. Scan melalui Kamera

Fitur kamera memiliki dua kemampuan utama:

**A. Live Prediction**

Ketika pengguna membuka kamera:

- Kamera menampilkan live preview.
- Sistem membaca frame kamera secara berkala.
- Frame dikirim ke model ResNet50 secara lokal.
- Prediksi sementara diperlihatkan pada antarmuka.
- Label dapat menampilkan Healthy, Brown Spot, Blast, atau kelas lain.
- Indikator menampilkan skor confidence sementara.
- Pengguna mendapat panduan posisi dan pencahayaan daun.
- Prediksi tidak boleh berubah terlalu agresif akibat perbedaan antarfoto atau frame.

Gunakan pengaturan inference awal sekitar 500–1.000 milidetik per frame dan lakukan optimasi berdasarkan kemampuan perangkat. Gunakan mekanisme throttling agar tidak ada proses inference yang menumpuk.

Prediksi live bersifat sementara, bukan hasil pemeriksaan final.

**B. Final Scan**

Ketika tombol Ambil Foto ditekan:

1. Ambil foto menggunakan kamera perangkat.
2. Hentikan pemrosesan live sementara.
3. Simpan foto pemeriksaan.
4. Jalankan preprocessing sesuai konfigurasi ResNet50.
5. Jalankan inference menggunakan model `.pte`.
6. Hitung skor seluruh kelas.
7. Terapkan confidence threshold.
8. Tampilkan hasil Top-3.
9. Simpan hasil pemeriksaan ke database lokal.

Tambahkan tombol:
- Ambil Foto.
- Scan Ulang.
- Gunakan Flash.
- Ganti Kamera, jika perangkat mendukung.
- Kembali.

Jangan menggambar bounding box karena model yang digunakan merupakan Image Classification, bukan Object Detection.

## 4.4. Scan melalui Galeri

Pengguna dapat memilih foto yang sudah tersedia di perangkat.

Fitur:
- Membuka galeri perangkat.
- Memilih satu gambar.
- Preview gambar.
- Crop atau penyesuaian posisi jika diperlukan.
- Pemeriksaan kualitas gambar.
- Menjalankan klasifikasi lokal.
- Menampilkan Top-3 prediksi.
- Menyimpan hasil ke riwayat.

Sumber gambar pada riwayat harus dicatat sebagai Kamera atau Galeri.

## 4.5. Hasil Analisis AI

Halaman hasil scan menjadi salah satu halaman terpenting dalam aplikasi.

Informasi yang ditampilkan:

- Foto yang diperiksa.
- Prediksi utama.
- Nama kondisi dalam bahasa Indonesia dan Inggris.
- Skor confidence.
- Top-3 prediksi.
- Waktu pemeriksaan.
- Sumber gambar.
- Versi model AI.
- Status penyimpanan lokal atau sinkronisasi.

Contoh struktur:

**Hasil Pemeriksaan**

Brown Spot (Bercak Cokelat)

Top-3 Prediksi:
1. Brown Spot: skor model tertinggi.
2. Blast: skor model kedua.
3. Neck Blast: skor model ketiga.

Tampilkan indikator visual menggunakan progress bar.

Jangan menyebut confidence sebagai akurasi model. Berikan keterangan bahwa confidence merupakan skor prediksi model, bukan persentase kepastian diagnosis.

**Penanganan hasil khusus:**

- Jika kelas utama `bukan_daun`, tampilkan pemberitahuan bahwa gambar bukan daun padi.
- Jika confidence di bawah ambang yang ditentukan, tampilkan hasil tidak meyakinkan.
- Jika gambar buram atau terlalu gelap, sarankan pengguna mengambil gambar ulang.
- Jangan memberikan rekomendasi penanganan penyakit jika gambar ditolak sebagai bukan daun padi.
- Jangan memberikan interpretasi tingkat keparahan penyakit tanpa model khusus yang mendukungnya.

Tombol pada halaman hasil:
- Jelaskan dengan AI.
- Lihat Detail Kondisi.
- Scan Ulang.
- Bagikan Hasil.
- Hapus Riwayat.

## 4.6. Penjelasan Hasil Menggunakan AI 9Router

Fitur ini hanya aktif ketika internet tersedia.

Tombol Jelaskan dengan AI mengirimkan hasil klasifikasi ke backend, kemudian backend meneruskannya ke 9Router.

Konteks yang diberikan kepada AI:

- Nama hasil prediksi.
- Skor confidence.
- Tiga kelas prediksi tertinggi.
- Informasi katalog penyakit.
- Pertanyaan pengguna.
- Informasi bahwa hasil berasal dari model klasifikasi gambar.

AI memberikan:
1. Penjelasan kondisi tanaman.
2. Ciri-ciri penyakit.
3. Penyebab atau organisme penyebab jika relevan.
4. Faktor lingkungan yang terkait.
5. Upaya pencegahan.
6. Rekomendasi penanganan berdasarkan sumber tepercaya.
7. Peringatan apabila prediksi model belum meyakinkan.

AI tidak boleh mengubah hasil prediksi ResNet50. Hasil model dan penjelasan AI harus ditampilkan sebagai dua informasi yang berbeda.

Pengiriman foto ke layanan AI tidak dilakukan secara otomatis. Pengiriman gambar hanya diperbolehkan jika memang diperlukan dan pengguna menyetujuinya.

## 4.7. Chatbot Pertanian

Chatbot merupakan fitur terpisah yang menggunakan 9Router.

Kemampuan chatbot:
- Menjawab pertanyaan seputar tanaman padi.
- Menjelaskan penyakit dan hama.
- Membantu memahami hasil pemeriksaan.
- Memberikan informasi pencegahan.
- Menjelaskan perbedaan antarkelas penyakit.
- Menjawab pertanyaan lanjutan berdasarkan konteks scan, apabila pengguna mengizinkan.

UI chatbot:
- Daftar percakapan.
- Area pesan.
- Input pertanyaan.
- Tombol kirim.
- Indikator proses.
- Status koneksi.
- Tombol hapus percakapan.
- Kartu konteks hasil scan, jika tersedia.

Chatbot hanya dapat memberikan jawaban ketika online. Ketika offline, tampilkan pemberitahuan dan arahkan pengguna ke katalog lokal.

Penggunaan AI oleh Guest diperbolehkan dengan rate limit. Percakapan yang tidak terhubung ke akun dapat disimpan sebagai sesi lokal sementara. Pengguna akun dapat menyinkronkan riwayat percakapannya jika fitur tersebut diaktifkan.

## 4.8. Katalog Kondisi Tanaman Padi

Katalog tetap tersedia offline.

Kategori katalog:

**Penyakit:**
- Bacterial Leaf Blight
- Blast
- Brown Spot
- Neck Blast
- Sheath Blight
- Tungro

**Hama:**
- Hispa Paddy

**Fase Pertumbuhan:**
- Harvest Stage

**Kondisi Normal:**
- Healthy

Setiap halaman detail katalog berisi:

- Foto contoh.
- Nama Indonesia.
- Nama Inggris.
- Kategori kondisi.
- Deskripsi.
- Ciri-ciri visual.
- Penyebab.
- Bagian tanaman yang terdampak.
- Faktor risiko.
- Pencegahan.
- Penanganan.
- Referensi sumber informasi.

Katalog menggunakan data awal lokal. Ketika online, aplikasi dapat mengambil pembaruan dari backend.

Jangan menggunakan informasi yang dihasilkan chatbot sebagai satu-satunya sumber katalog. Informasi katalog harus memiliki sumber rujukan yang dapat dipertanggungjawabkan.

## 4.9. Riwayat Pemeriksaan

Riwayat scan disimpan otomatis ketika pemeriksaan selesai.

Informasi:
- Foto pemeriksaan.
- Prediksi utama.
- Top-3 prediksi.
- Confidence.
- Tanggal dan waktu.
- Sumber foto.
- Versi model.
- Status sinkronisasi.

Fitur pengelolaan:
- Pencarian riwayat.
- Filter tanggal.
- Filter kondisi.
- Detail pemeriksaan.
- Hapus satu pemeriksaan.
- Hapus beberapa pemeriksaan.
- Hapus semua riwayat.
- Sinkronisasi data.

Riwayat harus dapat diakses secara offline.

## 4.10. Profil dan Pengaturan

Halaman profil dan pengaturan berisi:

- Guest atau informasi akun.
- Login dan logout.
- Registrasi.
- Pengaturan bahasa.
- Tema terang dan gelap.
- Pengaturan notifikasi.
- Pengelolaan penyimpanan foto.
- Status model AI.
- Versi model.
- Informasi aplikasi.
- Kebijakan privasi.
- Status sinkronisasi.
- Tombol sinkronisasi manual.
- Pengaturan penggunaan AI online.

Tidak perlu membuat fitur jurnal atau catatan kebun.

# 5. Arsitektur Offline dan Online

## 5.1. Fitur yang berjalan offline

| Fitur | Ketersediaan |
|---|---|
| Dashboard | Ya |
| Live camera prediction | Ya |
| Scan foto kamera | Ya |
| Scan foto galeri | Ya |
| Top-3 prediksi | Ya |
| Penolakan bukan daun padi | Ya |
| Katalog | Ya |
| Riwayat scan | Ya |
| Profil lokal/Guest | Ya |
| Pengaturan aplikasi | Ya |
| Login akun baru | Tidak |
| Registrasi akun baru | Tidak |
| Sinkronisasi cloud | Tidak |
| Penjelasan AI 9Router | Tidak |
| Chatbot | Tidak |
| Pembaruan model | Tidak |

## 5.2. Fitur online

Ketika internet tersedia:

- Registrasi dan login.
- Backup riwayat pemeriksaan.
- Sinkronisasi antarperangkat.
- Sinkronisasi katalog.
- Penggunaan penjelasan AI.
- Chatbot 9Router.
- Pemeriksaan pembaruan model.
- Pemulihan data pengguna.

Kegagalan internet tidak boleh menghambat fungsi inti.

# 6. Arsitektur Sistem

Sistem menggunakan pendekatan Clean Architecture dan Repository Pattern.

## 6.1. Flutter Mobile

Komponen:
- Presentation Layer: halaman dan widget.
- Application Layer: state management dan use case.
- Domain Layer: entity, repository interface, dan business rules.
- Data Layer: SQLite, REST API, file storage, dan repository implementation.
- AI Service: model inference dan preprocessing.
- Sync Service: sinkronisasi data.

Rekomendasi package:
- `flutter_riverpod` untuk state management.
- `go_router` untuk navigasi.
- `camera` untuk kamera dan image stream.
- `image_picker` untuk galeri.
- `executorch_flutter` sebagai kandidat runtime model.
- `drift` untuk SQLite.
- `dio` untuk HTTP client.
- `connectivity_plus` untuk indikasi status jaringan.
- `path_provider` untuk penyimpanan file.
- `uuid` untuk ID lokal.
- `flutter_secure_storage` untuk token autentikasi.

Pengecekan konektivitas harus dikombinasikan dengan pengujian request API. Status Wi-Fi atau data seluler aktif tidak otomatis menjamin server dapat diakses.

## 6.2. AI Runtime

Model sumber:
`best_model.pt`

Model deployment:
`resnet50_padi.pte`

File pendukung:
- `labels.json`
- `preprocessing_config.json`
- `thresholds.json`
- `model_manifest.json`

Tahap deployment:
1. Load checkpoint PyTorch.
2. Rekonstruksi arsitektur ResNet50 dan classifier head.
3. Pastikan jumlah kelas sepuluh.
4. Jalankan `.eval()`.
5. Siapkan example input sesuai bentuk tensor training.
6. Export melalui `torch.export`.
7. Lowering ke backend ExecuTorch.
8. Buat file `.pte`.
9. Uji inference Python ExecuTorch.
10. Uji inference pada Android.
11. Bandingkan hasil prediksi dengan PyTorch.
12. Dokumentasikan ukuran model, waktu inference, dan hasil pengujian.

Untuk tahap awal Android gunakan XNNPACK. Dukungan iOS perlu diverifikasi tersendiri, termasuk kebutuhan ekspor khusus backend Core ML.

Jangan menganggap satu file `.pte` otomatis optimal untuk semua perangkat dan backend.

## 6.3. Backend NestJS

Backend menyediakan REST API v1.

Modul:
- Auth Module
- Users Module
- Scans Module
- Sync Module
- Diseases Module
- AI Module
- Chat Module
- Storage Module
- Model Management Module
- Health Check Module

Tidak ada Admin Dashboard atau Admin UI pada tahap ini.

## 6.4. Database

**SQLite lokal:**

| Tabel | Fungsi |
|---|---|
| local_scans | Data riwayat scan |
| scan_predictions | Hasil klasifikasi dan skor |
| local_diseases | Katalog penyakit |
| sync_queue | Antrean sinkronisasi |
| local_settings | Pengaturan aplikasi |
| local_user | Informasi sesi dan profil lokal |
| local_chat_cache | Cache percakapan jika diperlukan |

Foto disimpan sebagai file pada penyimpanan aplikasi. SQLite hanya menyimpan path file dan metadata.

**MySQL server:**

| Tabel | Fungsi |
|---|---|
| users | Akun pengguna |
| refresh_sessions | Sesi dan refresh token |
| scan_histories | Riwayat hasil pemeriksaan |
| scan_predictions | Detail prediksi |
| disease_information | Informasi katalog |
| model_releases | Informasi versi AI |
| chat_conversations | Percakapan pengguna |
| chat_messages | Pesan chatbot |
| sync_devices | Identitas perangkat pengguna |

Foto di server disimpan melalui Object Storage, bukan BLOB MySQL.

# 7. Mekanisme Sinkronisasi

Setiap data pemeriksaan mendapatkan UUID sejak dibuat secara lokal.

Status:
- `pending_sync`
- `syncing`
- `synced`
- `failed`

Alur:

1. Pengguna melakukan scan tanpa internet.
2. SQLite menyimpan metadata dan foto lokal.
3. Scan masuk antrean sinkronisasi.
4. Aplikasi mendeteksi koneksi internet.
5. Jika pengguna sudah login, antrean diproses.
6. Foto diunggah jika pengguna menyetujui backup gambar.
7. Metadata dikirim ke backend.
8. Backend memvalidasi kepemilikan dan ID unik.
9. Backend menyimpan data ke MySQL.
10. Backend memberikan respons sukses.
11. Status lokal berubah menjadi `synced`.

Ketentuan:
- Sinkronisasi wajib idempotent.
- Jangan membuat riwayat ganda ketika request dikirim ulang.
- Terapkan retry dan exponential backoff.
- Riwayat pemeriksaan bersifat append-only.
- Penghapusan yang perlu disinkronkan menggunakan tombstone.
- Kegagalan sinkronisasi tidak boleh menghapus data lokal.

Guest tidak melakukan sinkronisasi cloud permanen. Ketika Guest membuat akun, aplikasi menawarkan sinkronisasi riwayat lokal.

# 8. Integrasi 9Router

Integrasi dilakukan melalui NestJS, bukan langsung dari Flutter.

Alur:

Flutter → NestJS → 9Router → AI Provider → NestJS → Flutter.

Endpoint:
- `POST /api/v1/ai/explain-scan`
- `POST /api/v1/ai/chat`
- `GET /api/v1/ai/status`

Konfigurasi server:
- `NINE_ROUTER_BASE_URL`
- `NINE_ROUTER_API_KEY`
- `NINE_ROUTER_MODEL`
- `AI_REQUEST_TIMEOUT`
- `AI_RATE_LIMIT`

Jangan menyimpan API Key 9Router pada Flutter atau aplikasi client.

Jika 9Router dijalankan pada perangkat komputer lokal, backend harus dapat menjangkaunya melalui jaringan yang aman. Alamat `localhost` milik HP dan alamat `localhost` milik server merupakan host yang berbeda.

Untuk deployment online, tempatkan 9Router pada host yang dapat dijangkau backend atau gunakan endpoint cloud yang sesuai.

Penjelasan AI harus memiliki:
- Pemisahan hasil klasifikasi dan interpretasi AI.
- Penanganan timeout.
- Penanganan provider error.
- Rate limit.
- Pengamanan prompt.
- Batas panjang percakapan.
- Konteks katalog yang sudah diverifikasi.

# 9. Daftar REST API

Prefix: `/api/v1`

**Authentication**
- `POST /auth/register`
- `POST /auth/login`
- `POST /auth/refresh`
- `POST /auth/logout`
- `GET /users/me`

**Scan History**
- `GET /scans`
- `GET /scans/:id`
- `POST /scans/sync`
- `DELETE /scans/:id`

**Catalog**
- `GET /diseases`
- `GET /diseases/:slug`
- `GET /catalog/version`

**Storage**
- `POST /storage/presign`
- `POST /storage/confirm`

**AI**
- `POST /ai/explain-scan`
- `POST /ai/chat`
- `GET /ai/status`

**Model**
- `GET /models/latest`
- `GET /models/:version`

**System**
- `GET /health`

Semua endpoint yang menyimpan data pengguna wajib memiliki validasi autentikasi dan otorisasi yang tepat. Endpoint publik hanya diberikan untuk fungsi yang memang diperbolehkan.

# 10. UI/UX Design System

Gunakan desain modern, profesional, sederhana, dan nyaman untuk penggunaan di area persawahan.

Arah desain:
- Material 3.
- Dominasi warna hijau natural.
- Background putih atau off-white.
- Dark mode.
- Kontras warna tinggi.
- Tipografi mudah dibaca.
- Rounded corners konsisten.
- Ikon sederhana.
- Animasi ringan.
- Tidak menggunakan gradient berlebihan.
- Menghindari tampilan dashboard administratif.

Warna awal:
- Primary: Forest Green.
- Secondary: Sage Green.
- Background: Off-white.
- Surface: White.
- Success: Green.
- Warning: Amber.
- Error: Red.

Navigasi bawah terdiri dari:
1. Beranda.
2. Scan.
3. Katalog.
4. Riwayat.
5. Profil.

Chatbot dapat diakses dari dashboard dan halaman hasil pemeriksaan.

UI harus memiliki:
- Loading state.
- Empty state.
- Error state.
- Offline state.
- No connection state.
- AI unavailable state.
- Permission denied state.
- Model unavailable state.
- Sync progress state.

Semua tulisan utama menggunakan Bahasa Indonesia. Nama ilmiah penyakit dapat tetap ditampilkan sebagai informasi tambahan.

# 11. Keamanan dan Privasi

1. Password hanya disimpan dalam bentuk hash di backend.
2. Token autentikasi disimpan menggunakan secure storage.
3. API Key 9Router hanya ada di server.
4. API menggunakan HTTPS pada deployment.
5. Foto pengguna tidak dikirim ke AI tanpa persetujuan.
6. Pengguna dapat menghapus riwayat lokal.
7. Pengguna dapat menghapus data cloud melalui mekanisme akun.
8. Setiap pengguna hanya boleh mengakses data miliknya.
9. Request sinkronisasi memiliki validasi UUID dan ownership.
10. Backend melakukan rate limiting pada endpoint AI.
11. File upload dibatasi tipe, ukuran, dan validasi kontennya.
12. Informasi privasi menjelaskan perbedaan data lokal dan data cloud.

# 12. Tahapan Pengembangan

## Phase 1 – Model Deployment Proof of Concept

Prioritas:
- Audit file `.pt`.
- Pastikan sepuluh kelas.
- Ekspor model ke `.pte`.
- Pengujian PyTorch versus ExecuTorch.
- Pengujian inference Android.
- Pengukuran ukuran dan kecepatan model.

Output: model berhasil berjalan pada perangkat Android secara offline.

## Phase 2 – Offline Mobile Core

- Struktur Flutter.
- Onboarding Guest.
- Dashboard.
- Kamera dan live prediction.
- Final scan.
- Galeri.
- Top-3.
- Penanganan bukan daun padi.
- Katalog.
- Riwayat lokal.
- Pengaturan.

Output: aplikasi mobile berfungsi tanpa backend.

## Phase 3 – Backend dan Akun

- NestJS.
- Prisma dan MySQL.
- Registrasi.
- Login.
- Profil.
- Scan API.
- Object Storage.
- Sinkronisasi.
- Backup dan pemulihan data.

Output: data dapat disinkronkan ketika online.

## Phase 4 – AI Online

- Integrasi 9Router.
- Penjelasan hasil scan.
- Chatbot pertanian.
- Konteks hasil scan.
- Rate limiting.
- Error handling.

Output: layanan AI tambahan tersedia ketika internet aktif.

## Phase 5 – Testing dan Penyempurnaan

- UI/UX testing.
- Model inference testing.
- Offline/online transition testing.
- Sync testing.
- Authentication testing.
- Device compatibility testing.
- Performance testing.
- Security testing.

Output: aplikasi siap untuk uji pengguna.

# 13. Acceptance Criteria

Aplikasi dianggap memenuhi kebutuhan awal apabila:

1. Pengguna dapat membuka aplikasi tanpa registrasi.
2. Pengguna bisa memindai daun padi menggunakan kamera.
3. Prediksi sementara dapat muncul ketika kamera diarahkan.
4. Pengguna dapat melakukan scan final.
5. Pengguna bisa memilih gambar dari galeri.
6. Model berjalan tanpa internet.
7. Model dapat mengenali sepuluh kelas sesuai mapping training.
8. Kelas bukan daun padi dapat ditolak.
9. Hasil scan menampilkan Top-3 prediksi.
10. Hasil scan tersimpan di SQLite.
11. Katalog dapat diakses tanpa internet.
12. Riwayat dapat diakses tanpa internet.
13. Login dan registrasi dapat dilakukan ketika online.
14. Riwayat dapat disinkronkan setelah login.
15. Penjelasan AI dapat digunakan ketika 9Router tersedia.
16. Chatbot dapat digunakan ketika online.
17. Semua fungsi inti tetap bekerja ketika koneksi internet hilang.
18. Tidak terdapat fitur jurnal.
19. Tidak terdapat dashboard Admin.
20. Kegagalan backend atau 9Router tidak menyebabkan crash pada aplikasi.

# 14. Prioritas Implementasi

| Prioritas | Modul |
|---|---|
| P0 | Model `.pt` ke `.pte` dan pengujian perangkat |
| P0 | Scan kamera dan galeri |
| P0 | Top-3 dan penolakan bukan daun |
| P0 | SQLite dan riwayat |
| P0 | Katalog offline |
| P1 | Guest dan akun opsional |
| P1 | NestJS, MySQL, dan sinkronisasi |
| P2 | Penjelasan scan melalui 9Router |
| P2 | Chatbot pertanian |
| P3 | Optimasi dan pembaruan model |

**P3 tidak boleh menghambat penyelesaian fungsi utama.**

---

# 15. Ketentuan Implementasi Umum

- Jangan mengubah file `.pt` asli.
- Jangan mengubah dataset training.
- Jangan membuat model AI palsu atau menggunakan prediksi statis.
- Jangan menampilkan hasil scan yang sebenarnya tidak berasal dari model.
- Jangan membuat fitur yang hanya berupa tampilan tanpa fungsi.
- Jangan memaksakan koneksi internet untuk scan.
- Jangan meletakkan secret key pada aplikasi Flutter.
- Jangan membuat dashboard Admin.
- Jangan membuat jurnal.
- Gunakan struktur kode modular.
- Gunakan environment configuration.
- Terapkan error handling.
- Buat dokumentasi teknis.
- Buat pengujian untuk fitur penting.
- Pastikan UI dan alur navigasi konsisten.

**Tujuan akhir:** menghasilkan aplikasi mobile deteksi penyakit padi yang dapat bekerja secara mandiri tanpa internet untuk semua kebutuhan pemeriksaan utama, serta memiliki kemampuan cloud synchronization dan AI Assistant ketika terhubung ke internet.