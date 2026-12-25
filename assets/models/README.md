# assets/models/

Artefak model yang dipakai aplikasi Flutter saat runtime.

## Isi

- `resnet50_padi.pte` — model ExecuTorch (XNNPACK) untuk inferensi on-device.
- `model_manifest.json` — metadata model (versi, hash, backend, shape, versi export).
- `labels.json` — daftar 10 kelas (id/label Indonesia/Inggris/urutan indeks).
- `thresholds.json` — parameter postprocess (temperature, confidence/energy threshold, aturan status).
- `preprocessing_config.json` — kontrak preprocessing (resize 224x224, mean/std, NCHW).

## Aturan

- File-file ini harus konsisten satu sama lain (divalidasi oleh script ML).
- Jangan mengubah urutan label/threshold tanpa regenerasi dan verifikasi parity.
- `resnet50_padi.pte` adalah file besar (Git LFS).
