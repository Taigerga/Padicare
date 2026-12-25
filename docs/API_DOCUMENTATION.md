# Dokumentasi API Backend (PadiCare)

Dokumentasi ini merangkum endpoint aktual berdasarkan controller NestJS (`backend/src/modules/*`). Untuk skema detail request/response terbaru, jalankan backend dan buka Swagger:

- Swagger UI: `http://localhost:3000/api/docs`
- Base URL: `http://localhost:3000/api/v1`

## Autentikasi

- JWT Bearer (`Authorization: Bearer <accessToken>`).
- Endpoint bertanda **Public** tidak butuh JWT.
- Beberapa endpoint memakai role guard (`ADMIN`).

## Endpoint

### Health
| Method | Path | Auth | Keterangan |
|---|---|---|---|
| GET | `/health` | Public | Cek status API |

### Auth
| Method | Path | Auth | Keterangan |
|---|---|---|---|
| POST | `/auth/register` | Public | Register user baru |
| POST | `/auth/login` | Public | Login, mengembalikan token |
| POST | `/auth/refresh` | Public (refresh token payload) | Refresh access token |
| POST | `/auth/logout` | Public/JWT (sesuai implementasi service) | Logout/revoke token |
| GET | `/auth/me` | JWT | Profil user saat ini |

### Users
| Method | Path | Auth | Keterangan |
|---|---|---|---|
| GET | `/users/me` | JWT | Profil user saat ini |
| GET | `/users` | JWT + ADMIN | Daftar user |
| PATCH | `/users/:id/role` | JWT + ADMIN | Ubah role user |

### Scans
| Method | Path | Auth | Keterangan |
|---|---|---|---|
| POST | `/scans` | JWT | Simpan metadata scan |
| GET | `/scans` | JWT | List scan user |
| GET | `/scans/:id` | JWT | Detail scan |
| DELETE | `/scans/:id` | JWT | Hapus/tombstone scan |

### Sync
| Method | Path | Auth | Keterangan |
|---|---|---|---|
| POST | `/sync/scans` | JWT | Sinkronisasi batch scan (idempotent by `clientScanId`) |

### Storage
| Method | Path | Auth | Keterangan |
|---|---|---|---|
| POST | `/storage/scans/image` | JWT | Upload gambar scan (multipart) |

### Model Releases
| Method | Path | Auth | Keterangan |
|---|---|---|---|
| GET | `/model-releases/latest` | Public | Info rilis model terbaru |
| GET | `/model-releases` | Public | Daftar rilis model |
| GET | `/model-releases/:version` | Public | Detail rilis model |
| POST | `/model-releases` | JWT + ADMIN | Buat rilis model |

### AI Proxy
| Method | Path | Auth | Keterangan |
|---|---|---|---|
| GET | `/ai/status` | Public | Status konfigurasi AI proxy |
| POST | `/ai/interpret` | JWT | Interpretasi hasil scan (AI) |
| POST | `/ai/explain-scan` | JWT + consent | Penjelasan hasil scan |
| POST | `/ai/chat` | JWT + consent | Chat AI (tersimpan per user) |
| GET | `/ai/conversations` | JWT | Daftar percakapan user |
| GET | `/ai/conversations/:id/messages` | JWT | Pesan dalam percakapan |

## Catatan Penting

- Endpoint AI membutuhkan backend dikonfigurasi (`AI_PROXY_ENABLED=true`, `NINE_ROUTER_*` valid).
- `explain-scan` dan `chat` mewajibkan consent eksplisit (`consent: true`).
- Upload gambar menolak tipe file tidak valid; backend mendeteksi magic bytes (JPG/PNG/WebP).
- Error response mengikuti exception NestJS (400/401/403/404/500) dengan pesan yang aman.
