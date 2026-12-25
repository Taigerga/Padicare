# Phase 4 — AI Online (9Router) + Hardening Integrasi

> Status: DRAFT (menunggu persetujuan)
> Prasyarat: Phase 3 code-complete; uji E2E login/sync/upload oleh user masih pending.
> Prinsip: offline-first tetap utama; AI online opsional, gagal aman.

## 1. Tujuan
- Mengaktifkan fitur AI online (9Router) secara aman lewat backend NestJS.
- Menyediakan "Jelaskan hasil scan" dan "Chatbot pertanian" di Flutter.
- Memastikan kegagalan jaringan/AI tidak merusak fitur offline.

## 2. Cakupan

### 4.1 Backend (NestJS)
- **AI status** (sudah ada): `GET /api/v1/ai/status`.
- **Explain scan**: `POST /api/v1/ai/explain-scan`
  - input: hasil prediksi (top1/top3/confidence/status/label), metadata model, bahasa.
  - backend membangun prompt terstruktur (tanpa mengubah prediksi model).
  - kirim ke 9Router (`/v1/chat/completions`), timeout + error mapping.
  - response: penjelasan, gejala umum, pencegahan, penanganan awal, disclaimer, sumber rujukan umum.
- **Chat**: `POST /api/v1/ai/chat`
  - input: `message`, optional `conversationId`, optional konteks scan.
  - simpan conversation/messages di MySQL (user login) / batasi untuk guest jika ada.
  - rate limit ketat.
- **Keamanan/kontrol**:
  - feature flag `AI_PROXY_ENABLED` (sudah ada).
  - timeout (`AI_REQUEST_TIMEOUT`), max tokens/prompt length, sanitasi input.
  - jangan log API key / prompt sensitif penuh.
  - jangan kirim foto ke AI tanpa consent eksplisit.
- **Test**:
  - e2e/controller test dengan mock fetch/9Router (success, timeout, 401, 500, disabled).
  - test validasi DTO.

### 4.2 Flutter
- **Service**: `AiService` (panggil backend `/ai/status`, `/ai/explain-scan`, `/ai/chat`).
- **UI Explain Scan**:
  - tombol "Jelaskan dengan AI" di halaman hasil scan.
  - tampilkan loading/error/offline/unavailable state.
  - tampilkan disclaimer: "Penjelasan AI bersifat edukasi, bukan diagnosis pasti".
  - hasil model tetap ditampilkan terpisah (tidak diubah AI).
- **UI Chatbot**:
  - layar chat sederhana (daftar pesan, input, kirim, indikator loading).
  - bisa dibuka dari dashboard/hasil scan.
  - offline: tampilkan pesan "butuh koneksi" + arahkan ke katalog lokal.
  - simpan cache lokal percakapan (minimal) atau hanya session; sinkron hanya jika login (opsional).
- **Pengaturan**:
  - toggle AI online (default OFF), tampilkan status backend AI.
  - consent sebelum kirim konteks/foto.

### 4.3 Konfigurasi (sudah diketahui)
- 9Router lokal: `http://localhost:20128` (dashboard Next.js terdeteksi).
- `backend/.env` lokal sudah diisi key + enabled (jangan commit).
- Tambah: `NINE_ROUTER_BASE_URL=http://localhost:20128` (sudah diisi), `NINE_ROUTER_MODEL` sesuai model yang tersedia di 9Router.

## 3. Urutan slice
1. **4.1 Backend explain-scan** (DTO, service, controller, mock test) — nilai paling langsung.
2. **4.2 Flutter explain-scan UI** + error states.
3. **4.3 Backend chat + persistence**.
4. **4.4 Flutter chat UI**.
5. **4.5 Hardening** (rate limit khusus AI, timeout, audit log minimal, consent flag, docs).

## 4. Acceptance criteria
- Dengan `AI_PROXY_ENABLED=false`: app/backend memberi pesan "AI belum aktif" tanpa crash.
- Dengan 9Router aktif: explain-scan mengembalikan penjelasan untuk hasil scan nyata.
- Saat offline/timeout/provider error: UI menampilkan error ramah, fitur scan offline tetap normal.
- API key tidak ada di Flutter/log publik.
- `flutter analyze`, `flutter test`, backend `npm run build/lint/test` lulus.

## 5. Risiko / catatan
- 9Router model name harus sesuai dashboard 9Router.
- API key sudah pernah tampil di chat; sebaiknya rotasi setelah pengujian.
- E2E nyata (emulator/HP -> backend PC -> 9Router) perlu diuji user.
