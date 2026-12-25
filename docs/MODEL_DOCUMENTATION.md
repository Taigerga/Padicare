# Dokumentasi Model PadiCare

## Identitas Model

Sumber: `assets/models/model_manifest.json`

| Field | Nilai |
|---|---|
| Model name | `resnet50_padi` |
| Version | `1.0.0` |
| Arsitektur | ResNet50 |
| Source checkpoint | `ml/checkpoints/best_model.pt` |
| File deploy | `assets/models/resnet50_padi.pte` |
| Backend runtime | XNNPACK (ExecuTorch) |
| Quantization | none (float32) |
| Input shape | `[1, 3, 224, 224]` |
| Input dtype | float32 |
| Output | logits (10 kelas) |
| ExecuTorch | 1.6.0 |
| Torch | 2.15.0+cpu |
| TorchVision | 0.29.2 |

## Checkpoint `.pt` (Sumber)

- Lokasi: `ml/checkpoints/best_model.pt`
- Ukuran: ~90 MB (Git LFS)
- Format checkpoint: dictionary (`state_dict`, `val_loss`, `kelas`, `tahap`) sesuai dokumentasi proyek.
- **Jangan dimodifikasi.**

## Model Deploy `.pte`

- Lokasi: `assets/models/resnet50_padi.pte`
- Ukuran: ~90 MB (Git LFS)
- Dipakai langsung oleh aplikasi Flutter via `executorch_flutter`.
- SHA-256 dan metadata ada di `model_manifest.json`.

## Kontrak Label (`labels.json`)

- `version`: 1
- `negative_class_id`: `bukan_daun`
- `negative_class_index`: 9
- 10 kelas dengan field: `index`, `id`, `model_label`, `name_en`, `name_id`, `category`

## Kontrak Threshold (`thresholds.json`)

- `temperature`: 1.7600121995210045
- `confidence_threshold`: 0.795
- `energy_threshold`: -2.7554872035980225
- `top_k`: 3
- Prioritas keputusan: `BUKAN_DAUN` -> `TIDAK_YAKIN` -> `OBJEK_ASING` -> `DITERIMA`

## Kontrak Preprocessing (`preprocessing_config.json`)

- `input_size`: [224, 224]
- `resize`: direct_square_stretch
- `color_mode`: RGB
- `exif_transpose`: true
- `scale`: divide_by_255
- `mean/std`: ImageNet
- `layout`: NCHW
- `dtype`: float32

## Cara Pakai di Aplikasi

1. App memuat `model_manifest.json` + metadata JSON saat startup scan service.
2. Gambar diproses sesuai `preprocessing_config.json`.
3. Tensor dijalankan ke `resnet50_padi.pte`.
4. Output logits dipostprocess memakai `thresholds.json` + `labels.json`.
5. UI menampilkan label Indonesia/Inggris, top-3, confidence, energy, status.

## Batasan

- Confidence adalah skor keyakinan model, **bukan akurasi diagnosis**.
- Model dilatih untuk 10 kelas yang didefinisikan; objek di luar domain dapat masuk status `BUKAN_DAUN`/`OBJEK_ASING`/`TIDAK_YAKIN`.
- Kualitas foto (blur, pencahayaan, jarak, fokus daun) memengaruhi hasil.
