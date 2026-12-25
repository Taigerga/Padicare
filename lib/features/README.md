# lib/features/

Modul fitur aplikasi (dipisah per domain).

## Modul

- `scan/` — scan galeri/kamera/live, hasil prediksi, debug model.
- `catalog/` — katalog penyakit/kondisi daun padi.
- `history/` — riwayat scan lokal.
- `auth/` — login/register/session UI & data.
- `settings/` — pengaturan tema, backend URL, mode online, consent AI, akun.
- `ai/` — chat/penjelasan AI via backend.
- `onboarding/` — onboarding awal.

## Pola umum

Setiap feature dapat memiliki `data/`, `domain/`, `presentation/` sesuai kebutuhan.
