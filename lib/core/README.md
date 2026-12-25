# lib/core/

Komponen inti yang dipakai lintas fitur.

## Subfolder

- `database/` — Drift/SQLite untuk riwayat scan lokal.
- `inference/` — service inferensi ExecuTorch + postprocess.
- `model/` — loader/kontrak model dan label/threshold/preprocessing.
- `network/` — API client, config, session store.
- `preprocessing/` — decode/resize/normalisasi gambar.

## Prinsip

- Kontrak preprocessing/postprocess harus sesuai Python/metadata model.
- Tidak boleh ada model tiruan/prediksi statis.
