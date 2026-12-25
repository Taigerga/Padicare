# lib/app/

Layer aplikasi (komposisi root UI).

## Isi

- `padicare_app.dart` — konfigurasi `MaterialApp.router`, route GoRouter, penyambungan provider.
- `home_shell.dart` — shell utama dengan navbar bawah dan tab Beranda/Scan/Katalog/Riwayat/Pengaturan.
- `theme/` — tema warna/typography (`padicare_theme.dart`) dan komponen brand (`brand.dart`).
- `widgets/` — widget app-level (mis. `padicare_nav_bar.dart`).

## Tanggung jawab

- Menyatukan feature modules.
- Mengatur navigasi dan tema global.
- Tidak berisi logika inferensi model.
