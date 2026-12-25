# ml/checkpoints/

Berisi checkpoint model sumber.

## Isi

- `best_model.pt` — checkpoint ResNet50 PadiCare (sumber utama model). File ini **disertakan di repository** (Git LFS) dan **tidak boleh diubah**.

## Catatan

- Script ML membaca checkpoint ini untuk inspeksi/export.
- Jika perlu pembaruan model, lakukan lewat proses training/validasi terpisah dan dokumentasikan keputusannya.
