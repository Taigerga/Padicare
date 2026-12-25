# backend/prisma/

Skema database Prisma untuk backend PadiCare.

## Isi

- `schema.prisma` — definisi model/enum MySQL.
- `migrations/` — riwayat migrasi SQL.

## Perintah

```powershell
cd backend
npx prisma generate
npx prisma migrate dev
npx prisma studio
```

Pastikan `DATABASE_URL` di `backend/.env` sudah benar.
