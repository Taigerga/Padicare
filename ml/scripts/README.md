# ml/scripts/

Script operasional ML PadiCare.

## Script

- `inspect_checkpoint.py` — inspeksi checkpoint `.pt` dan struktur model.
- `validate_metadata.py` — validasi konsistensi metadata/kontrak JSON.
- `export_pte.py` — ekspor model ke `.pte` + metadata (ExecuTorch).
- `verify_parity.py` — verifikasi parity Python/runtime contract.

## Cara pakai

Jalankan dari root repo dengan Python venv ML:

```powershell
ml\.venv\Scripts\python.exe ml\scripts\<nama_script>.py
```
