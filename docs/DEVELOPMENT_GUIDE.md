# Panduan Pengembangan (PadiCare)

## 1. Prasyarat

- Flutter 3.50.4 (Dart 3.14.4)
- Android SDK / platform-tools
- Node.js + npm (untuk backend)
- MySQL/MariaDB (untuk backend)
- Python 3.15 + `ml/.venv` (hanya untuk ekspor/validasi model)

## 2. Setup Cepat

```powershell
# root repo
flutter pub get
```

### Backend (opsional)
```powershell
cd backend
npm install
Copy-Item .env.example .env
# edit .env
npx prisma generate
npx prisma migrate dev
npm run start:dev
```

## 3. Menjalankan Flutter

```powershell
flutter run -d <device-id>
```

Build debug APK arm64:
```powershell
flutter build apk --debug --target-platform android-arm64
```

Jika gagal karena path Windows terlalu panjang untuk cache CMake ExecuTorch:
```powershell
subst X: E:\Padi\KodinganPadi
cd X:\
flutter build apk --debug --target-platform android-arm64
```

## 4. Quality Gate

```powershell
dart format .
flutter analyze
flutter test
```

Backend:
```powershell
cd backend
npm run build
npm run test
```

ML:
```powershell
ml\.venv\Scripts\python.exe ml\scripts\inspect_checkpoint.py
ml\.venv\Scripts\python.exe ml\scripts\validate_metadata.py
ml\.venv\Scripts\python.exe ml\scripts\export_pte.py
ml\.venv\Scripts\python.exe ml\scripts\verify_parity.py
```

## 5. Konvensi Proyek

- UI Flutter memakai `package:material_ui/material_ui.dart` (bukan `package:flutter/material.dart`).
- Jangan ubah `ml/checkpoints/best_model.pt`.
- Jangan commit `.env`, credential, dataset, `ml/.venv`, `node_modules`, build output.
- Model `.pt`/`.pte` yang dibutuhkan proyek dilacak via Git LFS (lihat `.gitattributes`).
- Fitur inti harus tetap offline-first.

## 6. Debugging Tips

- Backend health: `GET http://localhost:3000/api/v1/health`
- Swagger: `http://localhost:3000/api/docs`
- Cek log model di app: log `[PadiCare] model siap ...` / `[PadiCare] scan ...`
- Jika emulator/device tidak bisa akses backend lokal di PC: gunakan `adb reverse tcp:3000 tcp:3000` lalu set Base URL `http://127.0.0.1:3000/api/v1`.

## 7. Struktur Penting

- `lib/app/` — bootstrap app, tema, router shell, navigasi
- `lib/core/` — model contract, preprocessing, inference, DB lokal, network
- `lib/features/` — fitur UI/domain (scan, catalog, history, auth, settings, ai, onboarding)
- `backend/src/modules/` — modul API NestJS
- `ml/scripts/` — ekspor/validasi/parity model
