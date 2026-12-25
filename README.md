# PadiCare 🌾

**PadiCare** adalah aplikasi Android (offline-first) untuk membantu mendeteksi kondisi daun padi dari foto/gambar daun menggunakan model **ResNet50** yang dijalankan **on-device** (ExecuTorch/XNNPACK). Aplikasi ini juga menyediakan katalog penyakit, riwayat scan lokal, serta fitur akun/sinkronisasi dan AI online (opsional) melalui backend NestJS.

> Catatan penting: hasil model adalah **bantuan awal**, bukan diagnosis pasti. Untuk keputusan lapangan, tetap lakukan verifikasi dengan penyuluh/ahli pertanian.

## Download APK (Android)

- **Link download:** https://drive.google.com/drive/folders/1eKz3qNCEkrVu3x7ty7EDLCBkqRui4_5r?usp=sharing
- **Penjelasan:** Link di atas berisi file APK PadiCare yang bisa diunduh langsung untuk dicoba di HP Android tanpa perlu build dari source code. APK ini adalah build **debug** (untuk pengujian), jadi tetap bisa di-install secara manual di perangkat Android, tetapi belum ditandatangani sebagai rilis produksi/Play Store.
- **Cara install singkat:** unduh file `.apk` dari Google Drive, buka di HP Android, lalu izinkan instalasi dari sumber tidak dikenal (jika diminta). Setelah terpasang, aplikasi bisa dipakai untuk fitur offline (scan/katalog/riwayat).

## Dataset Pelatihan Model

- **Nama dataset:** Klasifikasi Penyakit Padi v2 (Roboflow Universe)
- **Sumber/link:** https://universe.roboflow.com/deteksi-penyakit-daun-padi/klasifikasi-penyakit-padi-v2-lusxn
- **Lisensi:** CC BY 4.0 (Creative Commons Attribution 4.0). Penggunaan dataset wajib memberikan atribusi kepada pemilik/sumber dataset sesuai ketentuan lisensi.
- **Penjelasan:** Dataset ini berisi citra/gambar daun padi untuk tugas klasifikasi kondisi/penyakit daun padi. Dataset ini digunakan sebagai sumber data pelatihan model machine learning PadiCare (ResNet50, 10 kelas) yang kemudian diekspor ke format ExecuTorch (`.pte`) untuk inferensi on-device di aplikasi.

## Ringkasan

| Item | Nilai |
|---|---|
| Nama aplikasi | PadiCare |
| Package / Application ID | `com.padicare.app` |
| Platform utama | Android (arm64), Flutter |
| Mode utama | Offline-first (scan, katalog, riwayat tanpa internet/login) |
| Model ML utama | `ml/checkpoints/best_model.pt` (ResNet50, 10 kelas) |
| Model deploy mobile | `assets/models/resnet50_padi.pte` (ExecuTorch, XNNPACK, float32) |
| Backend (opsional) | NestJS + Prisma + MySQL |
| AI online (opsional) | Proxy ke 9Router via backend (API key tidak di Flutter) |

## Fitur Utama

- **Scan daun padi on-device**: pilih gambar dari galeri/kamera, crop (opsional), lalu inferensi lokal tanpa upload.
- **Live scan kamera**: analisis frame kamera (mode manual/auto throttled).
- **Hasil prediksi aman**: menampilkan top-3 kelas, confidence (skor keyakinan, bukan akurasi), energy, dan status keputusan (`DITERIMA`, `TIDAK_YAKIN`, `OBJEK_ASING`, `BUKAN_DAUN`).
- **Katalog penyakit/kondisi daun padi**: 10 kelas (9 kondisi padi + `bukan_daun`) dengan gejala/penanganan awal/referensi ringkas.
- **Riwayat scan lokal**: tersimpan di SQLite (Drift) di perangkat; bisa dicari/filter/hapus.
- **Mode tamu**: seluruh fitur inti bisa dipakai tanpa login.
- **Akun & sinkronisasi (opsional)**: register/login JWT, sync riwayat ke backend MySQL, upload gambar scan (saat sync).
- **AI online (opsional, dengan persetujuan)**: jelaskan hasil scan / chat asisten padi melalui backend + 9Router. Foto/konteks sensitif tidak dikirim tanpa consent.
- **UI modern**: tema terang/gelap/sistem, navbar bawah dengan tombol Scan menonjol, font Plus Jakarta Sans.

## Screenshot / Ilustrasi

Screenshot uji Android (tersedia di `ml/exports/android_screenshots/`):

| Beranda | Hasil scan | Hasil (kelas lain) |
|---|---|---|
| ![Beranda](ml/exports/android_screenshots/01_beranda_model_siap.png) | ![Healthy](ml/exports/android_screenshots/02_hasil_kelas_04_healthy.png) | ![Bukan daun](ml/exports/android_screenshots/03_hasil_kelas_09_bukan_daun.png) |

> Screenshot di atas adalah bukti uji internal (emulator/perangkat uji). Tampilan dapat berbeda antar perangkat/versi.

## Teknologi & Versi (aktual)

### Mobile (Flutter)
Sumber: `pubspec.yaml` / `pubspec.lock` (terkunci).

- Flutter SDK: **3.50.4** (stable, `pubspec.lock`)
- Dart SDK: **^3.14.4** (constraint), lock memakai Dart 3.14.4
- `material_ui`: **1.1.0** (UI; proyek tidak memakai `package:flutter/material.dart`)
- `executorch_flutter`: **0.9.1** (runtime inferensi ExecuTorch, prebuilt XNNPACK `1.6.0.1`)
- `image`: 4.14.0 (preprocessing/decode/resize)
- `image_picker`: 1.2.4
- `camera`: 0.12.2
- `drift` / `drift_flutter` / `sqlite3_flutter_libs`: penyimpanan lokal SQLite
- `flutter_riverpod`: 3.5.0 (state)
- `go_router`: 18.2.1 (navigasi)
- `shared_preferences`: 2.5.6
- `connectivity_plus`: 7.3.2
- `http`: 1.7.0
- Dev: `flutter_lints` 6.0.0, `drift_dev` 2.36.0, `build_runner` 2.17.2

### Machine Learning / Export
Sumber: `ml/requirements.txt`, `assets/models/model_manifest.json`.

- Python (venv ML): **3.15.x** (`ml/.venv`, untuk ekspor/validasi; terpisah dari venv training)
- PyTorch: **2.15.0+cpu**
- TorchVision: **0.29.2**
- ExecuTorch: **1.6.0**
- NumPy: 2.4.4, Pillow: 12.2.0
- Arsitektur model: **ResNet50** (head `Sequential(Dropout(0.3), Linear(2048,10))`, 10 kelas)

### Backend (opsional)
Sumber: `backend/package.json`, `backend/package-lock.json`.

- Node.js: disarankan **>= 24** (sesuai engine lock/@types)
- NestJS: **^12.0.1** (`@nestjs/common/core`)
- Prisma: **^7.10.1** + `@prisma/adapter-mariadb`
- MySQL/MariaDB: via Laragon/local MySQL (dev)
- Auth: JWT (`@nestjs/jwt`, `passport-jwt`), bcryptjs
- Validasi/dok API: class-validator/transformer, Swagger (`/api/docs`)
- Test backend: Vitest

## Arsitektur Sistem

```text
[Pengguna]
   |
   v
[Flutter App PadiCare - Android]
   |-- Scan/Preprocess/Inference (on-device, offline)
   |      |-- assets/models/resnet50_padi.pte
   |      |-- labels/thresholds/preprocessing JSON
   |      `-- ExecuTorch XNNPACK
   |-- Katalog lokal (Dart data)
   |-- Riwayat lokal (SQLite/Drift)
   |
   | (opsional, online + login + consent)
   v
[Backend NestJS /api/v1] ----> [MySQL (Prisma)]
   |\
   | \--> [Local uploads / storage]
   \
    \--> [9Router / OpenAI-compatible API] (AI proxy)
```

Detail: lihat [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Struktur Direktori (ringkas)

```text
.
├── android/                 # Proyek Android Flutter (Gradle, manifest, resource)
├── assets/
│   ├── fonts/               # Font Plus Jakarta Sans + OFL
│   └── models/              # Model .pte + kontrak JSON (labels/thresholds/preprocess/manifest)
├── backend/                 # API NestJS + Prisma + MySQL (opsional)
├── docs/                    # Dokumentasi proyek
├── lib/                     # Kode Dart Flutter (app/core/features)
├── ml/                      # Checkpoint .pt, script ekspor/validasi, referensi, exports
├── test/                    # Unit/widget test Flutter
├── tool/                    # Utilitas dev (contoh: dev_proxy.dart)
├── pubspec.yaml             # Dependensi Flutter (terkunci via pubspec.lock)
└── README.md
```

Dokumentasi per folder: lihat `README.md` di folder terkait (`backend/`, `assets/`, `ml/`, `android/`, `lib/`, `test/`, `tool/`, `docs/`).

## Persyaratan Instalasi

### Untuk aplikasi Flutter (wajib untuk fitur utama)
- Flutter SDK **3.50.4** (Dart 3.14.4)
- Android SDK / Android Studio (untuk build Android)
- Perangkat Android arm64 (disarankan) atau emulator

### Untuk backend (opsional)
- Node.js + npm
- MySQL/MariaDB (mis. Laragon)

### Untuk ekspor/validasi model ML (opsional, hanya pengembangan model)
- Python 3.15 (sesuai `ml/.venv`)
- Dependensi `ml/requirements.txt`

## Menjalankan Aplikasi Flutter

```powershell
# 1) Pasang dependensi
flutter pub get

# 2) Jalankan analisis/test
dart format .
flutter analyze
flutter test

# 3) Jalankan di perangkat Android
flutter run -d <device-id>

# 4) Build APK debug (arm64)
flutter build apk --debug --target-platform android-arm64
```

Catatan Windows (path panjang/CMake): jika build gagal karena path cache ExecuTorch terlalu panjang, gunakan drive pendek (subst) sesuai catatan proyek:

```powershell
subst X: E:\Padi\KodinganPadi
cd X:\
flutter build apk --debug --target-platform android-arm64
```

## Menjalankan Backend (Opsional)

```powershell
cd backend
npm install
Copy-Item .env.example .env
# Edit .env (DATABASE_URL, JWT secrets, 9Router bila dipakai)

npx prisma generate
npx prisma migrate dev
npm run start:dev
```

- API base: `http://localhost:3000/api/v1`
- Swagger: `http://localhost:3000/api/docs`

> Jangan commit file `.env`. Gunakan `.env.example`.

## Konfigurasi Environment

### Backend (`backend/.env`)
Lihat contoh: [`backend/.env.example`](backend/.env.example).

Variabel penting:
- `DATABASE_URL` — koneksi MySQL
- `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET` — rahasia JWT (ganti untuk produksi)
- `AI_PROXY_ENABLED` — aktifkan proxy AI (`true/false`)
- `NINE_ROUTER_BASE_URL`, `NINE_ROUTER_API_KEY`, `NINE_ROUTER_MODEL` — konfigurasi 9Router (rahasia, jangan commit)
- `CORS_ORIGIN`, `PORT`, `STORAGE_*`

### Mobile
Konfigurasi runtime utama disimpan lokal di perangkat (SharedPreferences) melalui halaman Pengaturan:
- Base URL backend (default `http://localhost:3000/api/v1`)
- Mode online/backend
- Persetujuan kirim konteks scan ke AI online

## Model Machine Learning (`.pt`) & Penggunaannya

Model utama proyek:
- **Checkpoint sumber (wajib ada di repo):** `ml/checkpoints/best_model.pt`
- **Model deploy mobile (ExecuTorch):** `assets/models/resnet50_padi.pte`
- **Kontrak model:** `assets/models/model_manifest.json`, `labels.json`, `thresholds.json`, `preprocessing_config.json`

### Kontrak inferensi (harus konsisten)
- Input: RGB, EXIF transpose, resize langsung **224x224**, normalisasi ImageNet mean `[0.485,0.456,0.406]` std `[0.229,0.224,0.225]`, layout **NCHW float32**.
- Output: logits 10 kelas (urutan indeks 0–9 sesuai `labels.json`).
- Postprocess: temperature `1.7600121995210045`, confidence threshold `0.795`, energy threshold `-2.7554872035980225`.
- Prioritas status: `BUKAN_DAUN` → `TIDAK_YAKIN` → `OBJEK_ASING` → `DITERIMA`.

### Cara memvalidasi / mengekspor ulang model

```powershell
# Dari root repo (pastikan ml/.venv siap)
ml\.venv\Scripts\python.exe ml\scripts\inspect_checkpoint.py
ml\.venv\Scripts\python.exe ml\scripts\validate_metadata.py
ml\.venv\Scripts\python.exe ml\scripts\export_pte.py
ml\.venv\Scripts\python.exe ml\scripts\verify_parity.py
```

Script ekspor membaca `ml/checkpoints/best_model.pt` dan menghasilkan artefak deploy (`.pte` + metadata) ke `ml/exports/` lalu menyalin ke `assets/models/`.

## Pengujian

```powershell
# Flutter
dart format .
flutter analyze
flutter test

# Backend
cd backend
npm run build
npm run test

# ML parity/validasi
ml\.venv\Scripts\python.exe ml\scripts\validate_metadata.py
ml\.venv\Scripts\python.exe ml\scripts\verify_parity.py
```

## Keamanan & Privasi

- Jangan commit `.env`, API key, token, password, atau kredensial.
- API key 9Router hanya disimpan di backend (`backend/.env`), **tidak pernah** di aplikasi Flutter.
- Fitur AI online membutuhkan persetujuan pengguna sebelum mengirim konteks scan.
- Scan on-device berjalan offline; foto tidak dikirim ke server kecuali fitur sinkronisasi/upload backend digunakan oleh pengguna login.

## Dokumentasi Tambahan

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- [docs/API_DOCUMENTATION.md](docs/API_DOCUMENTATION.md)
- [docs/MACHINE_LEARNING.md](docs/MACHINE_LEARNING.md)
- [docs/MODEL_DOCUMENTATION.md](docs/MODEL_DOCUMENTATION.md)
- [docs/DATABASE.md](docs/DATABASE.md)
- [docs/DEVELOPMENT_GUIDE.md](docs/DEVELOPMENT_GUIDE.md)
- [docs/PLAN.md](docs/PLAN.md) / [docs/DECISIONS.md](docs/DECISIONS.md) / [docs/PROGRESS.md](docs/PROGRESS.md)

## Status

Phase 0–4 telah diimplementasikan (model+mobile+backend+AI). Phase 5 (testing/penyempurnaan lanjutan) masih berisi pekerjaan verifikasi/manual QA dan hardening. Lihat `docs/PROGRESS.md`.
