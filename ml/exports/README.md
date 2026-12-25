# ml/exports/

Berisi artefak hasil ekspor dan laporan validasi/parity.

## Isi umum

- `resnet50_padi.pte` — hasil export ExecuTorch.
- `model_manifest.json` / `labels.json` / `thresholds.json` / `preprocessing_config.json` — metadata kontrak.
- `parity_report.json` / `parity_report.md` / `dart_parity_report.json` — laporan parity.
- `checkpoint_report.json` — hasil inspeksi checkpoint.
- `android_report.md` / `android_screenshots/` — bukti uji perangkat/emulator.

## Catatan

- File di sini adalah artefak kerja/validasi.
- Aset runtime aplikasi yang dipakai Flutter ada di `assets/models/`.
