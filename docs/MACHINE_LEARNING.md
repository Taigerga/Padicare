# Dokumentasi Machine Learning (PadiCare)

## Tujuan

Menyiapkan model klasifikasi daun padi yang bisa dijalankan **on-device** di Android dengan hasil yang konsisten terhadap implementasi Python.

## Artefak Utama

- Checkpoint sumber: `ml/checkpoints/best_model.pt` (**disertakan di repo**, LFS)
- Script ML: `ml/scripts/`
- Kontrak & output ekspor: `ml/exports/` (JSON/report) dan `assets/models/`
- Model deploy mobile: `assets/models/resnet50_padi.pte`
- Metadata deploy: `assets/models/model_manifest.json`, `labels.json`, `thresholds.json`, `preprocessing_config.json`

## Pipeline

```text
best_model.pt (checkpoint)
   -> inspect_checkpoint.py      (validasi struktur/state_dict)
   -> validate_metadata.py       (validasi labels/thresholds/preprocess/manifest)
   -> export_pte.py              (export ExecuTorch .pte + salin metadata)
   -> verify_parity.py           (uji parity logits/postprocess vs Python)
   -> Flutter app loads .pte + JSON kontrak
```

## Preprocessing (Kontrak)

Harus sama dengan training/inferensi Python:

1. Baca bytes gambar.
2. EXIF transpose.
3. Konversi RGB.
4. Resize langsung ke **224x224** (tanpa center crop).
5. Skala pixel 0..1.
6. Normalisasi ImageNet:
   - mean `[0.485, 0.456, 0.406]`
   - std `[0.229, 0.224, 0.225]`
7. Layout tensor **NCHW float32**.

## Postprocessing (Kontrak)

- `p = softmax(logits / T)`, `T = 1.7600121995210045`
- `confidence = max(p)`
- `energy = -logsumexp(logits)` (ekuivalen bentuk stabil yang dipakai implementasi)
- Prioritas status:
  1. `BUKAN_DAUN` jika argmax adalah kelas `bukan_daun` (indeks 9)
  2. `TIDAK_YAKIN` jika `confidence < 0.795`
  3. `OBJEK_ASING` jika `energy > -2.7554872035980225`
  4. `DITERIMA` selain itu

## Label Kelas (10)

Urutan indeks 0–9:
1. `bacterial_leaf_blight` (Hawar Daun Bakteri)
2. `blast` (Blas)
3. `brown_spot` (Bercak Cokelat)
4. `harvest_stage` (Fase Panen)
5. `healthy` (Sehat)
6. `hispa_paddy` (Hama Hispa)
7. `neck_blast` (Blas Leher)
8. `sheath_blight` (Hawar Pelepah)
9. `tungro` (Tungro)
10. `bukan_daun` (Bukan Daun)

## Menjalankan Script ML

```powershell
# dari root repo
ml\.venv\Scripts\python.exe ml\scripts\inspect_checkpoint.py
ml\.venv\Scripts\python.exe ml\scripts\validate_metadata.py
ml\.venv\Scripts\python.exe ml\scripts\export_pte.py
ml\.venv\Scripts\python.exe ml\scripts\verify_parity.py
```

## Catatan Lingkungan

- Jangan ubah `ml/checkpoints/best_model.pt`.
- Venv ekspor (`ml/.venv`) terpisah dari venv training.
- Versi Python package dikunci di `ml/requirements.txt`.
- Hasil parity tersedia di `ml/exports/parity_report.json` dan `ml/exports/dart_parity_report.json`.
