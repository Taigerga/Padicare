# Dokumentasi Database PadiCare

## 1. Database Backend (MySQL + Prisma)

Sumber: `backend/prisma/schema.prisma`.

### Enum

- `UserRole`: `USER`, `ADMIN`
- `ScanSource`: `camera`, `gallery`, `camera_live`
- `SyncStatus`: `pending_sync`, `synced`
- `ChatRole`: `user`, `assistant`, `system`

### Tabel/Model

#### `User`
- `id` (UUID, PK)
- `email` (unique)
- `passwordHash`
- `name` (nullable)
- `role` (default `USER`)
- timestamps

Relasi: punya banyak `Scan`, `RefreshToken`, `AiConversation`.

#### `RefreshToken`
- token hash + expiry + revokedAt
- relasi ke `User` (cascade)

#### `Scan`
- `clientScanId` (ID lokal dari client) + unique composite `(userId, clientScanId)` untuk idempotensi sync
- metadata gambar/sumber (`imagePath`, `source`, ukuran)
- hasil model (`top1*`, `confidence`, `energy`, `status`, `top3Json`)
- metadata performa (`inferenceMs`, `preprocessMs`, `totalMs`)
- metadata model (`modelVersion`, `backend`)
- sync/consent (`syncStatus`, `consentUpload`, `deletedAt`)

#### `ModelRelease`
- metadata rilis model (`version`, `ptePath`, `sha256`, `backend`, `inputShapeJson`, dll.)

#### `AiConversation` / `AiMessage`
- percakapan AI per user
- pesan chat dengan role + content + metadata JSON

## 2. Database Lokal Mobile (SQLite/Drift)

Sumber: `lib/core/database/`.

- Tabel lokal utama: `scan_history_entries` (riwayat scan).
- Menyimpan metadata hasil scan, path gambar lokal, status sync (`pending_sync`/`synced`), dan soft-delete/tombstone untuk sinkronisasi.
- ID scan lokal memakai UUID (`clientScanId`) agar bisa dipetakan ke server.

## 3. Konfigurasi Koneksi

Backend memakai `DATABASE_URL` di `backend/.env` (lihat `.env.example`).

Contoh lokal (Laragon MySQL):
```env
DATABASE_URL="mysql://root:@localhost:3306/padicare"
```

## 4. Migrasi

```powershell
cd backend
npx prisma generate
npx prisma migrate dev
```

Migrasi SQL tersimpan di `backend/prisma/migrations/`.
