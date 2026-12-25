# backend/src/

Kode sumber backend NestJS.

## Struktur

- `main.ts` — bootstrap app (`/api/v1`, CORS, helmet, validation pipe, Swagger).
- `app.module.ts` — root module.
- `common/` — decorator/guard (JWT, roles, current user).
- `config/` — validasi env.
- `infrastructure/` — Prisma dan storage.
- `modules/` — modul fitur API.

## Modul

- `auth` — register/login/refresh/logout/me.
- `users` — profil user dan admin role management.
- `scans` — CRUD metadata scan.
- `sync` — sinkronisasi batch scan idempotent.
- `storage` — upload gambar scan.
- `ai-proxy` — status/interpret/explain/chat AI via 9Router.
- `model-releases` — metadata rilis model.
- `health` — health check.
