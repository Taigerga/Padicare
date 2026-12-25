# PadiCare — Rencana Pengembangan

> Status: **DRAFT — menunggu persetujuan**
> Tanggal: 2026-12-24
> Acuan: `promtflutter_v2.md` (Bagian A = aturan kerja, Bagian B = PRD)
> Lokasi kerja: `E:\Padi\KodinganPadi` (Windows 11)

## 1. Ringkasan

PadiCare adalah aplikasi mobile Android untuk mendeteksi kondisi/penyakit daun padi
menggunakan model ResNet50 yang berjalan **on-device dan offline-first**. Model sudah
tersedia sebagai checkpoint PyTorch (`ml/checkpoints/best_model.pt`) dan **sudah
memiliki 10 kelas** (9 kelas padi + `bukan_daun`), sehingga **tidak perlu training
ulang**. Pekerjaan utama adalah mengonversi model ke ExecuTorch (`.pte`), membuktikan
inferensi di Android, lalu membangun aplikasi Flutter offline-first dan backend
opsional (NestJS + MySQL + 9Router).

Rencana ini mengikuti urutan 5 phase pada PRD nomor 12. Pengerjaan dilakukan per
phase, berhenti di akhir phase untuk laporan dan persetujuan.

---

## 2. Hasil Audit Awal (A1) — 2026-12-24

### 2.1 Repository

- Root `E:\Padi\KodinganPadi` adalah proyek Flutter baru hasil `flutter create`
  (nama paket `kodinganpadi`, `com.example.kodinganpadi`, template counter app).
- Sudah memakai `material_ui: ^1.1.0` (sesuai aturan Flutter 3.50).
- Belum ada: `docs/`, `ml/scripts/`, `ml/exports/`, `ml/notebooks/`,
  `ml/requirements.txt`, `backend/`, `AGENTS.md`, dan folder aset model.
- Bukan repository git (belum ada `.git`).
- Ada `.agents/skills/` (26 skill Dart/Flutter/UI) dan `opencode.json` (Dart MCP).
- `ml/` saat ini hanya berisi `ml/checkpoints/best_model.pt` (94.433.361 byte).
  File `.pt` **tidak diubah** selama audit (hanya dibaca dengan `torch.load(...,
  weights_only=True)` di venv training terpisah).

### 2.2 Lingkungan

| Komponen | Nilai terdeteksi |
|---|---|
| OS | Windows 11 (10.0.26300) |
| Flutter | 3.50.4 stable |
| Dart | 3.14.4 |
| Android SDK | 36.1.0 |
| Android toolchain | ⚠ `cmdline-tools` hilang, status lisensi belum diketahui |
| Perangkat terhubung | Emulator `sdk gphone64 x86_64`, Android 15 (API 35) |
| Perangkat fisik arm64 | **belum terhubung / belum diketahui** |
| Python sistem | 3.15.2 (python utama), tersedia juga 3.14 |
| Venv training `E:\Padi\IPYNB\.venv` | Python 3.15.2, torch 2.16.0+cu135, torchvision 0.29.2; **executorch belum terpasang** |
| ExecuTorch Python terbaru (PyPI) | `1.6.0`, wheel `cp315-win_amd64` tersedia; **pin `torch==2.15.0`** |
| torch 2.15.0 | wheel `cp315-win_amd64` tersedia di PyPI |
| torchvision 0.29.2 | cocok dengan torch >= 2.14.0 |
| `executorch_flutter` (pub.dev) | versi terbaru **0.9.1** (15 Nov 2026), syarat Flutter 3.38+, Android API 23+, arm64-v8a/x86_64/x86 |

### 2.3 Model `.pt`

| Item | Hasil |
|---|---|
| Path | `ml/checkpoints/best_model.pt` |
| Ukuran | 94.433.361 byte |
| SHA-256 | `903e41c8c1613ff78fb955ea0f2f46522affa2960b9901222230656d5543c033` |
| Format | dict checkpoint: `{state_dict, val_loss, kelas, tahap}` |
| `tahap` | `ft1` |
| `val_loss` | `0.07463135540381419` |
| Jumlah tensor | 320 |
| Total parameter | 23.581.695 |
| Classifier head | `fc.1.weight` bentuk `[10, 2048]`, `fc.1.bias` `[10]` (float32) |
| Arsitektur | ResNet50 + `fc = Sequential(Dropout(0.3), Linear(2048, 10))` |
| Kelas (urutan indeks) | 10 kelas — lihat bagian 3 |
| SHA-256 file di `E:\Padi\IPYNB\hasil_padi_10kelas_v2\best_model.pt` | sama persis |

**Jumlah kelas sudah 10** dan urutan `kelas` di checkpoint sama dengan
`label_mapping.json`. Tidak ada alasan untuk training ulang.

### 2.4 Notebook, script, dan metadata training ditemukan di `E:\Padi\IPYNB`

Lokasi yang disebut di prompt (`ml/notebooks/training.ipynb`) belum ada di repo.
Bahan training sebenarnya ada di luar repo:

- Notebook: `E:\Padi\IPYNB\ResNet50_Klasifikasi_Penyakit_Padi_10_Kelas_perbaikan.ipynb`
  (12,2 MB, 49 sel; berisi training 10 kelas, kalibrasi threshold, evaluasi, Grad-CAM).
- Script/artefak: `E:\Padi\IPYNB\hasil_padi_10kelas_v2\` (`padi_model.py`,
  `padi_infer.py`, `padi_data.py`, `padi_negatif.py`, `label_mapping.json`,
  `model_config.json`, `metrics.json`, `classification_report.txt`, dll.).
- Dataset: `E:\Padi\IPYNB\KlasifikasiPenyakitPadi` (split `train`/`valid`/`test`)
  dan negatif `E:\Padi\IPYNB\bukan_daun_padi`.

### 2.5 Kontrak model dari metadata training

Dari `label_mapping.json`, `model_config.json`, `padi_model.py`, `padi_infer.py`:

- Input: RGB, **resize langsung ke 224×224** (stretch persegi, tanpa center crop),
  antialias; nilai pixel 0–1; normalisasi ImageNet
  mean `[0.485, 0.456, 0.406]`, std `[0.229, 0.224, 0.225]`; layout NCHW float32.
- Orientasi EXIF diterapkan dulu (`ImageOps.exif_transpose`) lalu konversi RGB.
- Output: **logits** 10 kelas (bukan probabilitas).
- Kalibrasi: temperature scaling `T = 1.7600121995210045`.
- Ambang: confidence `0.795`, energy `-2.7554872035980225`.
- Aturan keputusan (`padi_infer.putuskan`, urutan prioritas akhir):
  1. `p = softmax(logits / T)`, `conf = max(p)`.
  2. `energy = -(max(logit) + log(sum(exp(logit - max(logit)))))` dari logits mentah.
  3. Jika `argmax(p) == bukan_daun` → **BUKAN_DAUN**.
  4. Lainnya, jika `conf < 0.795` → **TIDAK_YAKIN**.
  5. Lainnya, jika `energy > -2.7554872035980225` → **OBJEK_ASING**.
  6. Lainnya → **DITERIMA**.
- Top-3 dihitung dari `p` (softmax setelah temperature scaling).
- Metrik dari artefak training (test set 3.248 gambar): akurasi 97,11%; pada test
  padi diterima 93,15% dengan akurasi 99,19%; `bukan_daun` test ditolak 100%;
  OOD ditolak 100%. Angka ini adalah hasil dataset, **bukan jaminan akurasi dunia
  nyata** — aplikasi tidak boleh mengklaim confidence sebagai akurasi.

### 2.6 Skill yang tersedia / dibaca

- Tersedia di repo (`.agents/skills/`): 26 skill Dart/Flutter/UI
  (`flutter-apply-architecture-best-practices`, `flutter-add-widget-test`,
  `flutter-add-integration-test`, `flutter-fix-layout-issues`,
  `flutter-setup-declarative-routing`, `flutter-setup-localization`,
  `flutter-use-http-package`, `flutter-build-responsive-layout`,
  `dart-add-unit-test`, `dart-run-static-analysis`, `ui-ux-pro-max`, dll.).
- Skill global yang sudah dibaca & dipakai pada tahap perencanaan:
  - `brainstorming` — menggali kebutuhan dan menghasilkan dokumen rencana.
  - `writing-plans` — format rencana per task.
  - `flutter-apply-architecture-best-practices` — pemisahan presentation /
    application / domain / data (diadaptasi ke Riverpod sesuai PRD).
- Saat implementasi tiap phase, skill yang relevan (testing, routing, UI, JSON,
  layout) akan dibaca dulu sebelum menulis kode.

---

## 3. Kontrak Kelas dan Metadata

ID dipakai konsisten di Flutter, backend, dan database.

| Indeks | `id` | Label model (Inggris) | Nama Indonesia | Kategori |
|---:|---|---|---|---|
| 0 | `bacterial_leaf_blight` | Bacterial Leaf Blight | Hawar Daun Bakteri | `penyakit` |
| 1 | `blast` | Blast | Blas | `penyakit` |
| 2 | `brown_spot` | Brown Spot | Bercak Cokelat | `penyakit` |
| 3 | `harvest_stage` | Harvest Stage | Fase Panen | `fase_pertumbuhan` |
| 4 | `healthy` | Healthy | Sehat | `normal` |
| 5 | `hispa_paddy` | Hispa Paddy | Hispa Padi | `hama` |
| 6 | `neck_blast` | Neck Blast | Blas Leher | `penyakit` |
| 7 | `sheath_blight` | Sheath Blight | Busuk Pelepah Daun | `penyakit` |
| 8 | `tungro` | Tungro | Tungro | `penyakit` |
| 9 | `bukan_daun` | bukan_daun | Bukan Daun Padi | `bukan_daun` |

File kontrak di aset aplikasi:

- `labels.json` — indeks, `id`, label Inggris, nama Indonesia, kategori, urutan wajib
  sama dengan `kelas` di checkpoint.
- `preprocessing_config.json` — ukuran 224, resize persegi, channel RGB, mean/std,
  layout NCHW, dtype float32, sumber EXIF transpose.
- `thresholds.json` — temperature, ambang confidence, ambang energy, urutan aturan.
- `model_manifest.json` — nama file `.pte`, versi model, SHA-256 `.pte`, versi
  ExecuTorch, backend `xnnpack`, tanggal ekspor, ukuran file.

Semua file dihasilkan oleh script dan divalidasi terhadap checkpoint (tidak ditulis
manual tanpa verifikasi).

---

## 4. Arsitektur dan Keputusan Teknis yang Diusulkan

### 4.1 Mobile (Flutter)

- Flutter 3.50.4, `material_ui` (bukan `package:flutter/material.dart`), Material 3.
- Struktur per fitur: `features/<fitur>/{presentation,application,domain,data}`,
  `core/` (config, error, database, network, utils), `services/` (inference,
  preprocessing, sync), `app/` (router, theme, bootstrap).
- State management: `flutter_riverpod`; navigasi: `go_router`.
- Database lokal: SQLite + `drift`; HTTP: `dio`; konektivitas: `connectivity_plus`
  (dikombinasikan dengan uji request nyata, bukan hanya status radio);
  `path_provider`, `uuid`, `flutter_secure_storage`, `camera`, `image_picker`.
- Inference: `executorch_flutter` (kandidat utama, versi terbaru 0.9.1) + XNNPACK.
- Preprocessing gambar di isolate terpisah (tidak memblokir UI thread), model
  dimuat sekali dan dipakai ulang.
- Semua versi package dikunci di `pubspec.yaml` + `pubspec.lock`; sebelum menambah
  package, halaman pub.dev dicek dulu.
- Tema: Material 3, hijau natural, off-white, dark mode, kontras tinggi; seluruh
  teks utama Bahasa Indonesia, nama Inggris/ilmiah sebagai informasi tambahan.
- Navigasi bawah: Beranda, Scan, Katalog, Riwayat, Profil. Tidak ada jurnal dan
  tidak ada dashboard admin.

### 4.2 Alur model

```text
ml/checkpoints/best_model.pt (tidak diubah)
  -> ml/scripts/inspect_checkpoint.py   (audit)
  -> ml/scripts/export_pte.py           (rekonstruksi ResNet50 -> torch.export -> XNNPACK)
  -> ml/exports/resnet50_padi.pte
  -> ml/scripts/verify_parity.py        (PyTorch vs ExecuTorch, 10 gambar/kelas)
  -> assets/models/resnet50_padi.pte + labels.json + preprocessing_config.json
     + thresholds.json + model_manifest.json
```

`.pt` tidak pernah dimasukkan ke aset aplikasi. `.pte`, `.pt`, dataset, dan `.env`
masuk `.gitignore`.

### 4.3 Arsitektur offline-first dan backend

- Semua fitur inti (scan kamera, live prediction, scan final, galeri, Top-3,
  penolakan non-daun, katalog, riwayat, pengaturan) berjalan offline.
- Riwayat lokal di SQLite dengan UUID sejak dibuat, status
  `pending_sync`/`syncing`/`synced`/`failed`, antrean sinkronisasi, retry +
  exponential backoff, idempotent, append-only, tombstone untuk penghapusan.
- Guest dapat memakai semua fitur inti; akun opsional (registrasi/login online).
- Backend NestJS + Prisma + MySQL hanya untuk online: auth, scan sync, katalog,
  object storage (S3-compatible, presign/confirm), model releases, AI.
- Integrasi 9Router **hanya melalui NestJS** (`/api/v1/ai/explain-scan`,
  `/api/v1/ai/chat`, `/api/v1/ai/status`); API key tidak pernah di Flutter.
- Foto tidak dikirim ke layanan AI tanpa persetujuan eksplisit pengguna.

### 4.4 Struktur folder yang diusulkan

Kondisi sekarang proyek Flutter berada di root repo. Dua opsi:

- **Opsi A (disarankan sementara):** pertahankan proyek Flutter di root
  (`lib/`, `android/`, `assets/`, `test/`), tambahkan `docs/`, `ml/`, `backend/`
  sejajar. Tidak memindahkan file yang sudah dibuat Flutter.
- **Opsi B:** pindahkan proyek Flutter ke `mobile/` agar persis seperti skeleton A4
  pada prompt.

Rencana ini memakai asumsi Opsi A sampai ada keputusan. Bagian yang belum ada
(`ml/scripts`, `ml/exports`, `docs`, `backend`) tetap mengikuti skeleton A4.

---

## 5. Rencana per Phase

### Phase 1 — Model Deployment Proof of Concept (P0)

**Tujuan:** membuktikan `.pte` hasil ekspor menjalankan inferensi offline di Android
dengan hasil setara PyTorch, sebelum membangun UI.

**Alur kerja:** audit -> metadata -> ekspor -> parity Python -> PoC Android ->
laporan dan persetujuan Phase 2.

**Tech stack Phase 1:** Python 3.15 di `ml/.venv` baru (torch 2.15.0, torchvision
0.29.2, executorch 1.6.0, pillow, numpy), Flutter 3.50.4, `executorch_flutter`
0.9.1, `image`, `image_picker`.

**Batasan global:** `best_model.pt` tidak boleh diubah; tidak boleh ada model tiruan
atau prediksi statis; semua output harus dari model nyata; target utama Android
arm64; package/material memakai `material_ui`; setelah setiap perubahan jalankan
`dart format .`, `flutter analyze`, `flutter test`; laporkan apa yang belum diuji.

**Fokus review (risiko yang harus ditangani sejak Phase 1):**

1. Foto galeri dengan orientasi EXIF harus diproses dengan orientasi sama seperti
   Python (tidak terbalik/miring).
2. Gambar non-RGB (grayscale, RGBA/PNG, WebP) harus dikonversi ke RGB dengan benar.
3. File rusak/terpotong atau path tidak valid harus menghasilkan error state, bukan
   crash.
4. Model gagal dimuat / aset hilang harus ditangani dengan pesan jelas.
5. Aturan penolakan (`bukan_daun`, confidence di bawah ambang, energy tinggi) harus
   identik dengan `padi_infer.py`, termasuk urutan prioritasnya.

#### Task 1 — Setup dokumen, lingkungan Python, dan audit checkpoint

- **Files:** `ml/requirements.txt`, `ml/.venv/` (baru), `ml/scripts/inspect_checkpoint.py`,
  `ml/exports/checkpoint_report.json`, `AGENTS.md`, update `docs/DECISIONS.md`,
  `docs/PROGRESS.md`.
- **Work:**
  - Buat `ml/.venv` memakai Python 3.15.2, pasang versi terkunci di
    `ml/requirements.txt` (dengan persetujuan pengguna; venv training
    `E:\Padi\IPYNB\.venv` tidak disentuh).
  - `inspect_checkpoint.py`: load dengan `weights_only=True`, verifikasi dict
    checkpoint, 10 kelas cocok dengan `label_mapping.json`, bentuk `fc.1.weight`
    `[10, 2048]`, hitung SHA-256/parameter, tulis laporan JSON; exit code non-zero
    bila tidak valid.
  - Buat `AGENTS.md` berisi perintah, konvensi, dan batasan proyek.
- **Verifikasi:** script selesai dengan exit 0 dan laporan berisi 10 kelas, 320 tensor,
  23.581.695 parameter, SHA-256 `903e41c8...5543c033`.

#### Task 2 — Metadata kontrak model

- **Files:** `ml/scripts/generate_metadata.py`, `ml/scripts/validate_metadata.py`,
  output `ml/exports/metadata/{labels,preprocessing_config,thresholds,model_manifest}.json`.
- **Work:**
  - Hasilkan `labels.json` (indeks, `id`, nama Inggris, nama Indonesia, kategori)
    dari `label_mapping.json` + tabel kontrak bagian 3; jangan mengubah urutan.
  - Salin nilai preprocessing dan threshold dari `model_config.json` ke metadata
    aplikasi; tulis urutan aturan keputusan.
  - `validate_metadata.py` membandingkan urutan kelas metadata dengan `kelas` di
    checkpoint, memeriksa `id` unik, dan tipe nilai threshold.
- **Verifikasi:** validator exit 0; 10 kelas, urutan sama dengan checkpoint.

#### Task 3 — Ekspor model ke `.pte`

- **Files:** `ml/scripts/export_pte.py`, output `ml/exports/resnet50_padi.pte`,
  update `model_manifest.json`.
- **Work:**
  - Rekonstruksi arsitektur persis seperti `padi_model.py`:
    `torchvision.models.resnet50(weights=None)` lalu ganti
    `fc = nn.Sequential(nn.Dropout(0.3), nn.Linear(2048, 10))`; `load_state_dict(...,
    strict=True)`; `.eval()`.
  - Export dengan `torch.export.export` untuk input statis `[1, 3, 224, 224]`;
    lower dengan ExecuTorch `to_edge_transform_and_lower` + `XnnpackPartitioner`;
    simpan `.pte`; catat versi torch/executorch, ukuran, SHA-256.
  - Jangan gunakan pretrained weights/download apa pun saat ekspor.
- **Verifikasi:** `.pte` terbentuk, dapat dimuat runtime ExecuTorch Python, ukuran dan
  sha256 tercatat di manifest.

#### Task 4 — Verifikasi parity Python (PyTorch vs ExecuTorch)

- **Files:** `ml/scripts/verify_parity.py`, output
  `ml/exports/parity_report.json` dan ringkasan Markdown.
- **Work:**
  - Pilih deterministik 10 gambar per kelas (100 total) dari test set
    `E:\Padi\IPYNB\KlasifikasiPenyakitPadi\test` + `bukan_daun` dengan mapping folder
    yang sudah ada.
  - Jalankan preprocessing training (EXIF transpose, RGB, resize 224×224, normalize)
    dan inferensi dengan model PyTorch dan runtime ExecuTorch Python pada tensor
    input yang sama.
  - Bandingkan top-1, probabilitas softmax/T, status keputusan, dan Top-3.
  - Uji tambahan: gambar grayscale/PNG/WebP dan file rusak.
- **Verifikasi:** Top-1 sama 100% (100/100), selisih probabilitas maksimal ≤ 0,01,
  status sama 100%. Jika gagal, laporkan penyebab dan berhenti sebelum Flutter.

#### Task 5 — PoC inference Android + preprocessing Dart

- **Files:** `pubspec.yaml`, `assets/models/*` (`.pte` + 4 JSON),
  `lib/main.dart` (layar diagnostik PoC), layanan preprocessing/inference,
  `test/` unit test, `test/fixtures/parity/` (sampel uji, tidak dirilis ke aset),
  `ml/exports/android_report.md`.
- **Work:**
  - Cek pub.dev untuk `executorch_flutter`, `image`, `image_picker`; tambahkan
    versi terkunci; arahkan aset model di `pubspec.yaml`.
  - Implementasi preprocessing Dart di isolate: EXIF transpose, konversi RGB,
    resize 224×224, normalisasi mean/std, tensor NCHW float32. Bandingkan dengan
    tensor/ hasil Python pada gambar yang sama.
  - Layar PoC: pilih gambar dari galeri (atau fixture), tampilkan status model,
    Top-3, confidence, status keputusan, waktu inferensi; tangani loading/error.
  - Muat model sekali, jalankan via `executorch_flutter` (prebuilt/XNNPACK), ukur
    waktu muat dingin, waktu inferensi rata-rata, ukuran APK/aset.
  - Build dan jalankan di emulator x86_64 untuk smoke test, lalu di HP Android
    arm64 fisik untuk gate Phase 1.
  - Integrasikan aturan postprocessing (temperature, confidence, energy, urutan
    prioritas) dan uji dengan fixture.
- **Verifikasi:** `dart format .`, `flutter analyze` bersih, `flutter test` lulus,
  inferensi nyata di HP (bukti log/screenshot), top-1 pada fixture uji setara
  Python, laporan ukuran & kecepatan ditulis. Bila perangkat fisik belum tersedia,
  laporkan sebagai **belum diuji** dan Phase 1 belum boleh ditutup.

#### Gate Phase 1

Phase 1 selesai jika: `.pte` tervalidasi parity, inference berjalan di Android
nyata secara offline, preprocessing Dart setara Python, `flutter analyze` bersih,
test lulus, dokumen `DECISIONS.md`/`PROGRESS.md`/`android_report.md` diperbarui, dan
laporan phase dikirim untuk persetujuan.

**Risiko Phase 1 & mitigasi:**

| Risiko | Mitigasi |
|---|---|
| ExecuTorch 1.6.0 mem-pin torch 2.15.0, checkpoint disimpan dengan torch 2.16.0 | Venv ekspor terpisah; verifikasi load `state_dict` di torch 2.15.0; bila gagal, re-save state_dict bersih dengan venv training lalu muat di 2.15.0 tanpa mengubah file asli |
| Operator ResNet50 tidak didukung XNNPACK | Partitioner fallback ke CPU untuk op yang tidak didukung; laporkan bila gagal |
| Preprocessing Dart (resize/antialias) berbeda dari torchvision | Uji tensor & prediksi pada gambar yang sama; sesuaikan interpolasi; target selisih probabilitas ≤ 0,01 |
| Android SDK cmdline-tools/lisensi belum beres | Perbaiki dengan persetujuan; emulator x86_64 tersedia untuk smoke test |
| HP fisik arm64 belum ada | Minta data perangkat; gate Phase 1 menunggu uji di perangkat |
| APK/aset besar (`.pte` ~ukuran bobot) | Ukur dulu; kuantisasi (fp16/int8) hanya dipertimbangkan setelah baseline parity terbukti |

### Phase 2 — Offline Mobile Core (P0)

- Fondasi Flutter modular + Riverpod + go_router + theme Material 3 (hijau natural,
  off-white, dark mode).
- Onboarding + Guest mode; pengaturan bahasa/tema/penyimpanan.
- Dashboard (status koneksi, status model AI lokal, ringkasan pemeriksaan, akses
  katalog/riwayat, kartu AI saat online).
- Kamera: live preview + live prediction (throttle satu inferensi, rata-rata 3–5
  hasil, indikator confidence sementara), tombol Ambil Foto untuk final scan, flash,
  ganti kamera, ganti lifecycle pause/resume, izin kamera ditolak.
- Galeri: image picker, EXIF, quality check, crop/penyesuaian bila perlu.
- Hasil final: Top-3, confidence + penjelasan bahwa confidence bukan akurasi,
  waktu, sumber (Kamera/Galeri), versi model, status simpan; penanganan khusus
  `bukan_daun`, confidence rendah, gambar buram/gelap.
- Katalog offline (data lokal dari sumber tepercaya, referensi IRRI/dll.),
  riwayat lokal SQLite/Drift (cari, filter tanggal/kondisi, hapus satu/banyak/semua),
  pengaturan.
- Acceptance: seluruh fitur inti berjalan tanpa internet; tidak ada jurnal/admin.
- Test: unit test preprocessing/postprocessing/repository, widget test layar utama,
  integration test alur scan offline; uji di HP fisik.

### Phase 3 — Backend dan Akun (P1)

- Scaffold NestJS + Prisma + MySQL; modul auth, users, scans, sync, diseases, AI,
  chat, storage, models, health; DTO validation + format error seragam.
- Endpoint sesuai PRD (auth, `/users/me`, scans, sync, diseases/catalog version,
  storage presign/confirm, models, health).
- JWT access + refresh, password hash, rate limiting, otorisasi kepemilikan data.
- Object storage S3-compatible untuk foto; MySQL tidak menyimpan BLOB foto.
- Sinkronisasi Flutter: antrean, UUID, idempotent, retry/backoff, tombstone,
  status sinkronisasi; sinkronisasi hanya untuk pengguna login; Guest → daftar
  akun menawarkan sinkronisasi riwayat lokal.
- `.env.example` tanpa rahasia; konfigurasi base URL lewat `--dart-define`
  (`10.0.2.2` emulator, IP LAN untuk HP).
- Test: unit/integration backend, e2e auth + sync, test idempotensi, uji offline→online.

### Phase 4 — AI Online 9Router (P2)

- Integrasi NestJS → 9Router untuk `explain-scan`, `chat`, `status`; konfigurasi
  server (`NINE_ROUTER_BASE_URL`, `NINE_ROUTER_API_KEY`, `NINE_ROUTER_MODEL`,
  timeout, rate limit); API key tidak pernah di Flutter.
- Penjelasan hasil scan sebagai informasi terpisah dari hasil model; konteks dari
  katalog terverifikasi; tidak mengubah prediksi.
- Chatbot pertanian dengan riwayat lokal/tersinkron, konteks scan bila diizinkan;
  saat offline arahkan ke katalog.
- Penanganan timeout/provider error/rate limit/prompt panjang; persetujuan pengguna
  sebelum mengirim gambar ke AI.
- Test: mock provider untuk unit test, uji timeout/error/rate limit, uji UI online/offline.

### Phase 5 — Testing dan Penyempurnaan (P3)

- UI/UX review (skill ui-ux-pro-max), aksesibilitas, responsive, dark mode.
- Testing model & preprocessing dengan foto lapangan di HP, transisi offline/online,
  sinkronisasi, autentikasi, kompatibilitas perangkat, performa, keamanan.
- Perbaikan bug, dokumentasi akhir (`docs/API.md`, dll.), optimasi/kuantisasi model
  bila perlu tanpa menurunkan parity.

---

## 6. Perintah Verifikasi yang Akan Dijalankan

```powershell
# Python
ml\.venv\Scripts\python.exe ml\scripts\inspect_checkpoint.py
ml\.venv\Scripts\python.exe ml\scripts\validate_metadata.py
ml\.venv\Scripts\python.exe ml\scripts\export_pte.py
ml\.venv\Scripts\python.exe ml\scripts\verify_parity.py

# Flutter
dart format .
flutter analyze
flutter test
flutter build apk --debug
flutter run -d <device>
```

Bukti yang dilampirkan di laporan: output perintah, hasil parity JSON, laporan
ukuran/waktu, screenshot/log inferensi di perangkat. Hal yang belum diuji ditulis
**belum diuji**.

---

## 7. Keputusan yang Sudah Dikonfirmasi (2026-12-24)

1. **Perangkat target:** HP Android modern dengan RAM ~8 GB (kelas mid-range atas;
   asumsi arsitektur arm64). Emulator x86_64 API 35 tetap dipakai untuk smoke test;
   gate Phase 1 tetap menunggu HP fisik terhubung.
2. **Struktur repo:** Opsi A — proyek Flutter tetap di root (`lib/`, `android/`,
   `assets/`, `test/`), ditambah `docs/`, `ml/`, `backend/`. `lib/` hanya berisi kode
   Dart aplikasi; tooling Python/ekspor model berada di `ml/` dan tidak ikut APK.
   Hasil siap pakai model (`.pte` + JSON) disalin ke `assets/models/`.
3. **Instalasi:** diizinkan membuat `ml/.venv` dan memasang versi terbaru yang
   kompatibel; venv training `E:\Padi\IPYNB\.venv` hanya sebagai referensi dan tidak
   diubah. Notebook/metadata training boleh disalin ke `ml/` sebagai referensi.
4. **Identitas aplikasi:** nama tampilan **PadiCare**; applicationId
   `com.padicare.app` (menggantikan `com.example.kodinganpadi`).
5. **Aturan keputusan:** memakai rekomendasi — ketiga aturan `padi_infer.py`
   (temperature 1.7600121995210045, confidence 0.795, energy -2.7554872035980225,
   prioritas `bukan_daun` → `TIDAK_YAKIN` → `OBJEK_ASING` → `DITERIMA`).
6. **Git:** `git init` sekarang; `.pt`, `.pte`, `.env`, dataset, dan `ml/.venv/`
   di-ignore.

Setelah persetujuan ini, mulai Phase 1 Task 1 dan berhenti di gate Phase 1 untuk
laporan.
