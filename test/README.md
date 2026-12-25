# test/

Test Flutter (unit/widget).

## Cakupan saat ini

- `test/core/` — kontrak model, preprocessing, postprocess, service inferensi (fake), repo DB.
- `test/features/` — test halaman/flow utama (home, scan, auth, settings, catalog, history).
- `test/fixtures/` — fixture gambar untuk test preprocessing/inferensi.

## Menjalankan

```powershell
flutter test
```

Test harus tetap hijau sebelum merge/perubahan besar.
