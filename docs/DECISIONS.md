# PadiCare — Catatan Keputusan Teknis

Format: `D-xxx` | tanggal | status (`diterima` / `diusulkan` / `terbuka`).

| ID | Tanggal | Status | Keputusan |
|---|---|---|---|
| D-001 | 2026-12-24 | diterima | Model `ml/checkpoints/best_model.pt` adalah checkpoint dict `{state_dict, val_loss, kelas, tahap}` berisi state_dict ResNet50 dengan head `Sequential(Dropout(0.3), Linear(2048, 10))`; **10 kelas** dan urutan `kelas` sama dengan `label_mapping.json`. Tidak perlu training ulang. |
| D-002 | 2026-12-24 | diterima | Ekspor `.pte` memakai venv terpisah `ml/.venv` dengan versi terbaru yang kompatibel: `torch==2.15.0`, `torchvision==0.29.2`, `executorch==1.6.0` (ExecuTorch 1.6.0 mem-pin torch 2.15.0). Venv training `E:\Padi\IPYNB\.venv` (torch 2.16.0+cu135) tidak diubah. `.pt` asli tidak pernah dimodifikasi. |
| D-003 | 2026-12-24 | diterima | Kontrak preprocessing mengikuti training: EXIF transpose → RGB → resize langsung 224×224 (tanpa center crop) → pixel 0–1 → normalisasi ImageNet mean `[0.485,0.456,0.406]` std `[0.229,0.224,0.225]` → NCHW float32. |
| D-004 | 2026-12-24 | diterima | Postprocessing mengikuti `padi_infer.putuskan`: `p = softmax(logits / T)`, `T = 1.7600121995210045`; `conf = max(p)`; `energy = -(max(logit) + logsumexp(logit - max))`; prioritas status akhir: `bukan_daun` → `TIDAK_YAKIN` (`conf < 0.795`) → `OBJEK_ASING` (`energy > -2.7554872035980225`) → `DITERIMA`. Top-3 dari `p`. |
| D-005 | 2026-12-24 | diterima | Runtime mobile memakai `executorch_flutter` ^0.9.1 (prebuilt XNNPACK, Flutter ≥3.38). Flutter 3.50.4 + `material_ui` (bukan `package:flutter/material.dart`). Target utama Android arm64; emulator x86_64 hanya untuk smoke test. |
| D-006 | 2026-12-24 | diterima | Struktur repo: proyek Flutter tetap di root + `ml/`, `docs/`, `backend/` (Opsi A). `lib/` hanya kode Dart aplikasi; Python/ekspor model di `ml/`; hasil siap pakai (`.pte` + JSON) disalin ke `assets/models/`. |
| D-007 | 2026-12-24 | diterima | Semua versi package Python dikunci di `ml/requirements.txt`; versi Flutter dikunci di `pubspec.yaml` + `pubspec.lock`. Sebelum menambah package Flutter, cek pub.dev dulu. |
| D-008 | 2026-12-24 | diterima | Offline-first: seluruh fungsi inti berjalan tanpa internet. Sinkronisasi hanya untuk pengguna login, idempotent, UUID lokal, antrean/tombstone. Guest tidak dapat backup cloud permanen. Tidak ada jurnal dan tidak ada dashboard admin. |
| D-009 | 2026-12-24 | diterima | 9Router hanya diakses melalui backend NestJS; API key tidak pernah di Flutter. Foto tidak dikirim ke AI tanpa persetujuan pengguna. |
| D-010 | 2026-12-24 | diterima | ID kelas konsisten lintas Flutter/backend/DB: `bacterial_leaf_blight`, `blast`, `brown_spot`, `harvest_stage`, `healthy`, `hispa_paddy`, `neck_blast`, `sheath_blight`, `tungro`, `bukan_daun` (urutan indeks 0–9). |
| D-011 | 2026-12-24 | diterima | Nama aplikasi PadiCare; applicationId `com.padicare.app` (menggantikan `com.example.kodinganpadi`). |
| D-012 | 2026-12-24 | diterima | Target HP: Android modern RAM ~8 GB (asumsi arm64). Emulator x86_64 API 35 untuk smoke test; gate Phase 1 menunggu HP fisik terhubung. |
| D-013 | 2026-12-24 | diterima | Git diinisialisasi; `.pt`, `.pte`, `.env`, dataset, dan `ml/.venv/` masuk `.gitignore`. Notebook/metadata training boleh disalin ke `ml/` sebagai referensi. |
| D-014 | 2026-12-24 | diterima | Preprocessing Dart memakai `image` 4.14.0 + resize BILINEAR dua-pass meniru filter segitiga antialias Pillow, dijalankan di isolate (`Isolate.run`). Toleransi parity tensor vs Python diuji ketat; perbedaan kecil pada JPEG berasal dari decoder JPEG Dart murni vs libjpeg Pillow (Top-1/status tetap 16/16 sama). Fixture uji disimpan di `test/fixtures/` dan tidak ikut APK. |
| D-015 | 2026-12-24 | diterima | Runtime Android memakai `executorch_flutter` 0.9.1 dengan prebuilt ExecuTorch `1.6.0.1` backend XNNPACK; `applicationId`/`namespace` `com.padicare.app`, label `PadiCare`, `minSdk` 24 (bawaan Flutter 3.50.4, memenuhi syarat minimal API 23 ExecuTorch). |
| D-016 | 2026-12-24 | diterima | Workaround build Windows: proyek dipetakan ke drive pendek (`subst X: E:\Padi\KodinganPadi`) agar cache CMake prebuilt ExecuTorch tidak melewati batas MAX_PATH 260 karakter, dan `kotlin.incremental=false` di `android/gradle.properties` agar cache inkremental Kotlin tidak gagal ditutup saat build lewat drive virtual. Untuk build arm64, prebuilt `libexecutorch_ffi-android-arm64-v8a-xnnpack-release.tar.gz` (SHA-256 diverifikasi) diunduh manual ke cache hook karena path CMake arm64 juga melewati MAX_PATH. Tidak memengaruhi kode aplikasi/APK. |

## Catatan lingkungan (2026-12-24)

- Flutter 3.50.4 stable, Dart 3.14.4, Android SDK 36.1.0.
- `flutter doctor`: cmdline-tools hilang, lisensi Android belum diketahui, komponen
  Visual Studio untuk Windows desktop belum lengkap (tidak relevan untuk target
  Android).
- Lokasi bahan training aktual: `E:\Padi\IPYNB` (di luar repo). Prompt menyebut
  `ml/notebooks/training.ipynb`; belum ada salinan di repo.
| D-017 | 2026-12-25 | diterima | Design system UI PadiCare: font Plus Jakarta Sans (TTF lokal, tanpa package font baru), tema PadiCareTheme light/dark berbasis seed hijau #15803D + aksen teal AI #0D9488 + amber panen, PadiCarePalette ThemeExtension untuk token warna status/nav/gradient. Navbar kustom PadiCareBottomNav (notch setengah lingkaran + tombol Scan melayang) dengan urutan Beranda/Katalog/Scan/Riwayat/Pengaturan. Ikon launcher/splash Android diganti emblem daun+spark AI. Perubahan hanya UI; tidak mengubah kontrak model, logika inferensi/sync/auth, atau dependensi pub. |
