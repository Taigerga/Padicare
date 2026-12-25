# assets/

Aset yang dibundel ke aplikasi Flutter.

## Subfolder

- `fonts/` — font Plus Jakarta Sans (`.ttf`) dan lisensi `OFL.txt`.
- `models/` — model deploy ExecuTorch (`resnet50_padi.pte`) dan kontrak JSON (`labels.json`, `thresholds.json`, `preprocessing_config.json`, `model_manifest.json`).

## Catatan

- Aset model didaftarkan di `pubspec.yaml` (`assets/models/`).
- Jangan menambah file rahasia/`.env` di folder ini.
- Model `.pte` besar dilacak via Git LFS.
