# Arsitektur PadiCare

## Gambaran Umum

PadiCare adalah sistem **offline-first** dengan dua bagian utama:

1. **Aplikasi Flutter Android** (`lib/`) — fitur inti berjalan lokal: scan daun, preprocessing, inferensi ExecuTorch, katalog, riwayat SQLite.
2. **Backend NestJS** (`backend/`) — opsional untuk akun, sinkronisasi riwayat, upload gambar scan, release model, dan proxy AI 9Router.

## Diagram Komponen

```text
+-------------------------------------------------------------+
|                     Flutter App (Android)                   |
|  UI (material_ui + Riverpod + GoRouter)                     |
|    - Beranda / Scan / Katalog / Riwayat / Pengaturan / Chat |
|                                                             |
|  Core                                                       |
|    - preprocessing (image, isolate)                         |
|    - inference (executorch_flutter, XNNPACK)                |
|    - postprocess (softmax/temperature/energy/status)        |
|    - database lokal (Drift/SQLite)                          |
|    - network (ApiClient, AuthSessionStore)                  |
|                                                             |
|  Assets                                                     |
|    - assets/models/resnet50_padi.pte                       |
|    - labels.json / thresholds.json / preprocessing_config   |
+------------------------------+------------------------------+
                               | HTTPS/HTTP (opsional)
                               v
+-------------------------------------------------------------+
|                 Backend NestJS (/api/v1)                    |
|  Auth | Users | Scans | Sync | Storage | AI Proxy | Model   |
|                         |                                   |
|                    Prisma ORM                                |
+-------------------------+-----------------------------------+
                          |
                          v
                    +-----------+
                    |   MySQL   |
                    +-----------+

AI Proxy (opsional) -> 9Router / OpenAI-compatible endpoint
```

## Alur Scan Offline

1. Pengguna memilih gambar (galeri/kamera/live frame).
2. `ImagePreprocessor` memuat bytes, decode, EXIF transpose, resize 224x224, normalisasi ImageNet, output tensor NCHW float32.
3. `PadiScanService` menjalankan inferensi `.pte` via `executorch_flutter` (XNNPACK).
4. `PredictionPostprocessor` menghitung softmax+temperature, confidence, energy, status keputusan, top-3.
5. Hasil ditampilkan; bila disimpan, masuk ke Drift (SQLite) lokal.

## Alur Sinkronisasi (Opsional)

1. Pengguna login (JWT access/refresh).
2. App mengambil riwayat lokal `pending_sync/deleted`.
3. App mengirim metadata ke `POST /api/v1/sync/scans`.
4. Jika item punya gambar lokal dan belum ada `imagePath` server, app upload ke `POST /api/v1/storage/scans/image`.
5. App menandai item lokal sebagai `synced` / menerapkan tombstone.

## Alur AI Online (Opsional)

1. Pengguna mengaktifkan mode online + login + consent AI.
2. App mengirim request ke backend (`/api/v1/ai/explain-scan` atau `/api/v1/ai/chat`).
3. Backend memvalidasi request + consent, memanggil 9Router (jika aktif), menyimpan riwayat chat (untuk chat), mengembalikan respons.
4. API key 9Router tidak pernah disimpan di Flutter.

## Keputusan Arsitektur Penting

- **Offline-first**: fitur inti tidak bergantung backend.
- **Kontrak model dikunci**: preprocessing/postprocess harus sama dengan Python.
- **Backend sebagai gateway**: auth, sync, storage, AI proxy.
- **No secrets in app/repo**: `.env` dan kredensial tidak di-commit.
