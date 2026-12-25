# Laporan Parity PyTorch vs ExecuTorch

- Gambar uji: 100 (10/kelas, seed 42)
- Top-1 sama: 100/100 (100.00%)
- Top-3 sama: 100.00%
- Status keputusan sama: 100.00%
- Selisih probabilitas maksimum: 0.000005 (target <= 0.01)
- Selisih logits maksimum: 0.000122
- Kegagalan: 0

## Uji input tambahan

| Input | Top-1 sama | Status sama | Max prob diff |
|---|---|---|---|
| grayscale_png | True | True | 0.000002 |
| rgba_png | True | True | 0.000000 |
| webp | True | True | 0.000001 |
| exif_rotated_jpg | True | True | 0.000001 |
| corrupt_jpg | ditolak: True | - | - |
