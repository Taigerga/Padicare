# lib/

Kode sumber Dart aplikasi Flutter PadiCare.

## Struktur

- `main.dart` — entry point aplikasi, inisialisasi provider/repository/service.
- `app/` — bootstrap `MaterialApp`, tema, router/shell, widget navigasi.
- `core/` — kontrak model, preprocessing, inference, database lokal, util jaringan/config.
- `features/` — fitur per domain (scan, catalog, history, auth, settings, ai, onboarding).

## Konvensi

- Gunakan `package:material_ui/material_ui.dart`.
- Fitur inti scan/katalog/riwayat harus tetap offline-first.
- Jangan hardcode secret/API key.
