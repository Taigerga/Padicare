# ml/

Folder tooling Machine Learning untuk PadiCare (di luar runtime Flutter).

## Fungsi

- Menyimpan checkpoint sumber model (`checkpoints/best_model.pt`).
- Menyimpan script inspeksi/validasi/export/parity (`scripts/`).
- Menyimpan referensi training/inferensi (`reference/`, `notebooks/`).
- Menyimpan hasil ekspor/laporan (`exports/`).

## Struktur

```text
ml/
├── checkpoints/    # checkpoint .pt (sumber)
├── exports/        # hasil export .pte + report parity/manifest
├── notebooks/      # notebook referensi
├── reference/      # script referensi (padi_infer.py, label_mapping.json)
├── scripts/        # script operasional proyek
└── requirements.txt
```

## Perintah umum

```powershell
ml\.venv\Scripts\python.exe ml\scripts\inspect_checkpoint.py
ml\.venv\Scripts\python.exe ml\scripts\validate_metadata.py
ml\.venv\Scripts\python.exe ml\scripts\export_pte.py
ml\.venv\Scripts\python.exe ml\scripts\verify_parity.py
```

## Catatan

- `ml/.venv/` bersifat lokal dan tidak di-commit.
- Jangan mengubah `best_model.pt`.
