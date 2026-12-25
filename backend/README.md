# Backend PadiCare (NestJS)

Backend opsional untuk PadiCare. Menyediakan API autentikasi, sinkronisasi riwayat scan, upload gambar, metadata rilis model, dan proxy AI (9Router).

## Stack

- NestJS 12 (TypeScript)
- Prisma 7 + MySQL/MariaDB
- JWT auth (access/refresh)
- Swagger (`/api/docs`)
- Vitest (test)

## Struktur

```text
backend/
├── prisma/                 # schema.prisma + migrations
├── src/
│   ├── common/             # decorator/guard
│   ├── config/             # validasi env
│   ├── infrastructure/     # Prisma, storage
│   └── modules/            # auth, users, scans, sync, storage, ai-proxy, model-releases, health
├── test/                   # e2e test config/tests
├── .env.example            # contoh konfigurasi (aman)
└── package.json
```

## Setup

```powershell
cd backend
npm install
Copy-Item .env.example .env
# edit .env

npx prisma generate
npx prisma migrate dev
npm run start:dev
```

## Endpoint penting

- Base API: `http://localhost:3000/api/v1`
- Swagger: `http://localhost:3000/api/docs`
- Health: `GET /api/v1/health`

Dokumentasi endpoint: [`../docs/API_DOCUMENTATION.md`](../docs/API_DOCUMENTATION.md).

## Environment

Lihat `.env.example`. Jangan commit `.env`/credential.

Variabel utama:
- `DATABASE_URL`
- `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`
- `AI_PROXY_ENABLED`, `NINE_ROUTER_BASE_URL`, `NINE_ROUTER_API_KEY`, `NINE_ROUTER_MODEL`
- `STORAGE_DRIVER`, `STORAGE_LOCAL_PATH`

## Script

```powershell
npm run start:dev
npm run build
npm run test
npm run test:e2e
```

## Catatan

- API key 9Router hanya di backend.
- Endpoint AI yang mengirim konteks scan/chat mewajibkan consent.
- Folder `uploads/` untuk file lokal runtime (jangan di-commit).
