# PadiCare — Panduan Agen

Acuan utama: `promtflutter_v2.md` (Bagian A aturan kerja, Bagian B PRD).
Rencana & keputusan: `docs/PLAN.md`, `docs/DECISIONS.md`, `docs/PROGRESS.md`.

## Perintah verifikasi wajib (setelah setiap perubahan)

```powershell
dart format .
flutter analyze
flutter test
```

Untuk script Python ML:

```powershell
ml\.venv\Scripts\python.exe ml\scripts\inspect_checkpoint.py
ml\.venv\Scripts\python.exe ml\scripts\validate_metadata.py
ml\.venv\Scripts\python.exe ml\scripts\export_pte.py
ml\.venv\Scripts\python.exe ml\scripts\verify_parity.py
```

## Aturan penting

- Jangan mengubah file `ml/checkpoints/best_model.pt`; tidak boleh ada model tiruan
  atau prediksi statis.
- Jangan menaruh `.pt`, dataset, atau `.env` ke aset aplikasi/commit (lihat `.gitignore`).
- `lib/` hanya untuk kode Dart aplikasi. Tooling Python/ekspor di `ml/` (tidak ikut APK).
  Hasil siap pakai model ada di `assets/models/` (`.pte` + JSON).
- Flutter 3.50.4: gunakan `package:material_ui/material_ui.dart`, **jangan**
  `package:flutter/material.dart`.
- Versi terkunci: `ml/requirements.txt`, `pubspec.yaml`, `pubspec.lock`.
- Cek pub.dev sebelum menambah package Flutter.
- Bahasa UI utama: Indonesia. Nama Inggris/ilmiah sebagai informasi tambahan.
- Tidak ada fitur jurnal dan tidak ada dashboard admin.
- Kerjakan per phase, berhenti di akhir phase, laporkan format A8 (yang dikerjakan,
  file berubah, hasil test, yang belum diuji, masalah, langkah berikutnya).
- Kegagalan perbaikan yang sama 3 kali → berhenti dan laporkan penyebab + opsi.
- Jangan klaim "berhasil" tanpa output perintah; tulis **belum diuji** bila belum diuji.

## Kontrak model (lihat docs/PLAN.md bagian 3)

- Input: RGB, EXIF transpose, resize langsung 224×224, normalisasi ImageNet
  mean `[0.485,0.456,0.406]`, std `[0.229,0.224,0.225]`, NCHW float32.
- 10 kelas, indeks 0–9, `bukan_daun` di indeks 9.
- Postprocessing: temperature 1.7600121995210045; confidence threshold 0.795;
  energy threshold -2.7554872035980225; prioritas `BUKAN_DAUN` → `TIDAK_YAKIN` →
  `OBJEK_ASING` → `DITERIMA`.
