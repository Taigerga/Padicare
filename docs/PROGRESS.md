# PadiCare â€” Progres Pekerjaan

| Tanggal | Phase | Kegiatan | Status | Catatan |
|---|---|---|---|---|
| 2026-12-24 | A1 | Audit repo, lingkungan, checkpoint `.pt`, notebook & metadata training | selesai | Model 10 kelas terverifikasi; `.pt` tidak diubah |
| 2026-12-24 | Perencanaan | Menulis `docs/PLAN.md`, `docs/DECISIONS.md`, `docs/PROGRESS.md` | selesai | Disetujui pengguna; keputusan tercatat di `DECISIONS.md` |
| 2026-12-24 | Phase 1 | Task 1: `inspect_checkpoint.py` + `padi_common.py` | selesai | 10 kelas, 320 tensor, 23.581.695 parameter; SHA-256 `.pt` `903e41c8...c033`; laporan `ml/exports/checkpoint_report.json` |
| 2026-12-24 | Phase 1 | Task 2: `generate_metadata.py` + `validate_metadata.py` | selesai | `labels.json`, `preprocessing_config.json`, `thresholds.json`, `model_manifest.json` valid terhadap checkpoint |
| 2026-12-24 | Phase 1 | Task 3: `export_pte.py` | selesai | `resnet50_padi.pte` 94.052.008 byte, SHA-256 `47f0ac5c...988b`, backend XNNPACK + fallback CPU; manifest ditulis |
| 2026-12-24 | Phase 1 | Task 4: `verify_parity.py` | selesai | 100/100 Top-1 & status sama, max prob diff 0,000005; laporan `ml/exports/parity_report.{json,md}` |
| 2026-12-24 | Phase 1 | Task 5: preprocessing Dart, postprocessing, layanan inference, UI diagnostik, widget test, verifikasi tensor Dart vs Python | selesai | 19 test lulus, `flutter analyze` bersih; parity Dart 16/16 Top-1 & status sama (max prob diff 0,025 pada fixture JPEG sintetis; PNG lossless 99,5% piksel identik) |
| 2026-12-24 | Phase 1 | Task 5: build APK + smoke test emulator x86_64 + HP fisik arm64 + laporan Android | selesai (PoC/gate fisik terpenuhi) | APK debug x86_64 196,1 MB (emulator) dan arm64 232,4 MB (HP fisik); model termuat XNNPACK (`load_ms=1524` emulator, `load_ms=818/867` vivo I2213 arm64 Android 15). Emulator: 15/15 fixture Top-1 & status sama. HP fisik vivo I2213: 7/7 fixture yang dicatat lognya sama Top-1 & status (kelas_02/03/04/05, rgba, grayscale, webp), inferensi 131â€“165 ms, total 207â€“451 ms. Laporan: `ml/exports/android_report.md`. |
| 2026-12-24 | Phase 2 | Refactor UI + alur scan galeri/kamera + debug screen | selesai | `ScanPage` (galeri+kamera) jadi alur utama; `DebugModelPage` dipisah (ikon info). `image_picker` mendukung kamera+galeri. Tes baru scan page (3) + tes lama disesuaikan; total 22 test lulus. Build arm64 debug terpasang di vivo I2213; model siap `load_ms=742`; scan galeri nyata menghasilkan hasil (`status=TIDAK_YAKIN`, infer 119.7 ms); tombol kamera membuka `com.android.camera`. |
| 2026-12-24 | Phase 2 (lanjutan) | Katalog offline 10 kelas + shell navigasi awal | selesai (slice) | `CatalogRepository` + `DiseaseInfo` statis 10 kelas (ID/EN/ilmiah, ciri, penanganan awal, referensi, disclaimer). Halaman `CatalogPage`+detail. `HomeShell` bottom nav (Beranda/Scan/Katalog). Tes katalog lulus; total 24 test lulus; `flutter analyze` bersih. APK arm64 terpasang di vivo I2213, model siap `load_ms=741`, navigasi katalog dibuka di perangkat (screenshot `C:\Users\user\AppData\Local\Temp\opencode\catalog*.png`). |
| 2026-12-24 | Phase 2 (lanjutan) | Riwayat lokal SQLite/Drift + simpan hasil scan | selesai (slice) | `AppDatabase` Drift (`scan_history_entries`) + `HistoryRepository` (simpan/list/soft delete/clear). `ScanPage` menyimpan hasil scan otomatis (callback). Tab Riwayat (list/detail/hapus/hapus semua). `main.dart` wiring DB+repo+penyimpanan file gambar ke `Documents/scans/`. Test repo riwayat lulus; total 25 test lulus; `flutter analyze` bersih. APK arm64 terpasang di vivo I2213, model siap `load_ms=756`, tab Riwayat/Beranda dibuka di perangkat (screenshot `C:\Users\user\AppData\Local\Temp\opencode\history.png`, `home.png`). |

## Ringkasan audit A1

- Repo: proyek Flutter `kodinganpadi` (template), `material_ui` ^1.1.0, belum ada
  `docs/`, `backend/`, `ml/scripts`, `ml/exports`, notebook di repo, atau `.git`.
- Model: `ml/checkpoints/best_model.pt`, 94.433.361 byte,
  SHA-256 `903e41c8c1613ff78fb955ea0f2f46522affa2960b9901222230656d5543c033`,
  checkpoint `{state_dict, val_loss, kelas, tahap}`; 320 tensor; 23.581.695 parameter;
  `fc.1.weight` `[10, 2048]`; 10 kelas (9 padi + `bukan_daun`).
- Bahan training: `E:\Padi\IPYNB\ResNet50_Klasifikasi_Penyakit_Padi_10_Kelas_perbaikan.ipynb`
  dan `E:\Padi\IPYNB\hasil_padi_10kelas_v2\`; dataset di
  `E:\Padi\IPYNB\KlasifikasiPenyakitPadi` + `bukan_daun_padi`.
- Lingkungan: Flutter 3.50.4 / Dart 3.14.4; Android SDK 36.1.0 (cmdline-tools &
  lisensi perlu dibereskan); emulator x86_64 Android 15 API 35 terhubung; HP fisik
  arm64 belum ada.
- Python: sistem 3.15.2; venv training `E:\Padi\IPYNB\.venv` punya torch 2.16.0+cu135
  & torchvision 0.29.2, belum ada executorch. Rencana venv ekspor: torch 2.15.0 +
  torchvision 0.29.2 + executorch 1.6.0.

## Rincian Phase 1

- **Model:** `ml/checkpoints/best_model.pt` tidak diubah (SHA-256 tetap
  `903e41c8c1613ff78fb955ea0f2f46522affa2960b9901222230656d5543c033`).
- **Ekspor:** `ml/.venv` (Python 3.15.2) dengan versi terkunci
  `torch==2.15.0`, `torchvision==0.29.2`, `executorch==1.6.0`, `pillow==13.0.0`,
  `numpy==2.5.5`. Workaround bug ExecuTorch 1.6.0 Windows: `export_pte.py`
  menyetel `FLATC_EXECUTABLE` ke `flatc.exe` agar ekspor bisa berjalan.
- **Parity Python:** `verify_parity.py` 100 gambar (10 per kelas), Top-1 sama
  100/100, status sama 100/100, max prob diff 0,000005; termasuk uji grayscale
  PNG, RGBA PNG, WebP, JPEG EXIF-rotated, dan file rusak.
- **Dart core:** `lib/core/model/padi_model_config.dart` +
  `padi_model_contract.dart` (validasi 10 kelas/urutan/threshold/manifest),
  `lib/core/preprocessing/image_preprocessor.dart` (EXIF transpose, RGB,
  resize BILINEAR ala Pillow dua-pass, normalisasi NCHW float32, di isolate),
  `lib/core/inference/prediction_postprocessor.dart` (softmax/T, Top-3,
  confidence, energy, prioritas status), `padi_scan_service.dart` (wrapper
  `executorch_flutter` + pengukuran waktu).
- **Parity preprocessing Dart:** `ml/scripts/make_dart_fixtures.py` +
  `tool/export_dart_tensors.dart` + `ml/scripts/verify_dart_preprocessing.py`.
  16 fixture (10 kelas nyata + 6 sintetis/format/EXIF): Top-1 sama 16/16,
  status sama 16/16, max prob diff 0,024989 (JPEG sintetis EXIF; decoder JPEG
  Dart murni vs libjpeg Pillow), PNG/RGBA/grayscale selisih tensor maks <= 0,02
  (99,4â€“99,97% piksel identik). Laporan `ml/exports/dart_parity_report.json`.
- **UI PoC:** `lib/features/scan/presentation/padi_diagnostic_page.dart` â€”
  Bahasa Indonesia, status model, pilih galeri (`image_picker`), preview,
  status keputusan, Top-3, confidence + catatan "bukan akurasi", energy,
  waktu inferensi/preprocessing/total, analisis ulang, error state; tanpa
  prediksi statis.
- **Verifikasi Dart:** `dart format .` (bersih), `flutter analyze` (No issues
  found), `flutter test` 19/19 lulus.
- **Build & smoke test Android:** `flutter build apk --debug --target-platform
  android-x64` berhasil lewat drive virtual pendek `subst X:` (workaround
  MAX_PATH cache prebuilt ExecuTorch, D-016) dengan `kotlin.incremental=false`;
  APK debug 205.574.606 byte (196,1 MB, build akhir). Di emulator x86_64 Android 15:
  `[PadiCare] model siap backend=xnnpack load_ms=1524`; 10 kelas nyata + 4
  fixture sintetis/format (rgb, rgba, grayscale, webp) diuji lewat galeri â€”
  Top-1 dan status 15/15 sama dengan acuan Python; inferensi 52â€“397 ms,
  preprocessing 13â€“412 ms, total 110â€“470 ms (angka emulator, bukan HP fisik).
  Bukti: `ml/exports/android_report.md` + `ml/exports/android_screenshots/`.

## Yang belum diuji / tersisa

- **Phase 2 PLAN masih belum lengkap** (yang sudah: scan galeri/kamera dasar, debug screen, katalog offline, shell nav awal, riwayat lokal SQLite/Drift dasar + simpan otomatis, onboarding+mode tamu, pengaturan tema dasar, dashboard status model+koneksi). Belum: Riverpod+go_router penuh, dashboard ringkasan riwayat lengkap, live camera prediction, quality check/crop galeri, pencarian/filter riwayat, pengaturan penyimpanan/bahasa tambahan, metadata sumber+versi model lebih lengkap di UI riwayat.
- **Phase 3â€“5 belum dikerjakan** (backend NestJS+Prisma+MySQL, auth/sync/storage/model release/AI 9Router, hardening/testing/UX polish).
- Build release/arm64 dan ukuran APK/AAB release â€” **belum diuji**.
- Uji kamera (capture langsung) dengan foto asli berukuran besar di HP fisik â€” **belum diuji** (intent kamera sudah terbuka; galeri end-to-end lulus).
- End-to-end â€œscan â†’ tersimpan â†’ muncul di Riwayatâ€ di HP fisik â€” **belum diuji** otomatis (komponen DB/repo sudah lulus unit test; tab Riwayat terbuka di perangkat).
- File rusak lewat UI galeri â€” **belum diuji di perangkat** (error state sudah diuji di widget test).

## Rincian Phase 2 (slice lanjutan â€” 1 & 2)

- **Onboarding + guest mode:** `OnboardingRepository` (SharedPreferences, flag `onboarding_completed`) dan `OnboardingPage` dibuat; `main.dart` memuat flag saat start dan menampilkan onboarding sekali, lalu masuk mode tamu (tanpa login). Tombol "Mulai" menyimpan flag selesai.
- **Pengaturan:** `SettingsRepository` (persist `theme_mode`: system/light/dark) dan `SettingsPage` (pilihan tema + info bahasa/default + catatan privasi/offline) dibuat.
- **Dashboard/status koneksi-model:** tab Beranda (`HomeShell`) menampilkan status model lokal (siap/belum siap + backend/versi/load ms), status koneksi perangkat via `connectivity_plus` (online/offline), dan indikator mode tamu. Scan tetap berjalan offline.
- **Wiring:** `PadiCareScanApp` mendukung `initialThemeMode/onThemeModeChanged/showOnboarding/onOnboardingDone`; `HomeShell` mendapat tab Pengaturan; `ScanPage` tidak lagi dispose service shared.
- **Verifikasi:** `dart format .` (4 file berubah), `flutter analyze` (No issues found), `flutter test` 27/27 lulus. Build `flutter build apk --debug --target-platform android-arm64` sukses dari `X:\` (workaround MAX_PATH). APK terpasang ke vivo I2213 (`10DD6Y06BP000B0`) dan logcat menunjukkan `[PadiCare] model siap backend=xnnpack load_ms=756`.
- **Belum diuji manual di HP:** alur onboarding pertama kali, toggle tema terang/gelap/sistem, tampilan status koneksi online/offline, dan navigasi tab Pengaturan/Beranda end-to-end di perangkat (baru dibuktikan build+install+model load logcat).


## Penutupan Phase 2 (slice final)

- Navigasi GoRouter: route /onboarding, /home, /scan, /catalog, /history, /settings, /scan/live, /scan/debug, /history/detail (extra). Tab shell juga sinkron dengan route.
- Riverpod: ProviderScope + override provider (	hemeMode, scanService, historyRepository, settingsRepository, onboardingRepository, ppDatabase) di main.dart; tema via provider.
- Crop galeri: toggle "Crop sebelum analisis (galeri)", tombol "Crop & Analisis" pada hasil, dan opsi crop di dialog quality check.
- Live camera: mode manual + auto throttled 2 detik (skip jika inferensi sibuk) sebagai evaluasi/mitigasi performa HP kelas menengah; bukan inferensi kontinu tanpa jeda.
- Verifikasi final: dart format . OK, lutter analyze No issues found, lutter test 30/30 lulus. APK debug arm64 dibuild+install ke vivo I2213; logcat menunjukkan model siap (ackend=xnnpack load_ms=1178).
- Belum diuji manual di HP: interaksi UI final (crop mandiri, route tab/detail, live auto 2 detik, filter/hapus riwayat) kecuali launch+model load.

## Phase 3/4 status
- Phase 3: implementasi backend+integrasi Flutter dasar selesai (code-complete). Sisa: uji E2E nyata login/sync/upload dari emulator/HP ke backend PC, isi/verifikasi 9Router base URL, tes AI nyata. Base URL 9Router lokal terdeteksi: http://localhost:20128.
- Phase 4: rencana dibuat di docs/PLAN_PHASE4.md (menunggu persetujuan).
## Phase 4 progres (slice 4.1-4.2)
- 2026-12-25: Backend AI explain-scan ditambah (`POST /api/v1/ai/explain-scan`, DTO validasi, timeout, error mapping, guard JWT + throttle). Endpoint interpret tetap ada.
- 2026-12-25: Flutter tambah `AiService` + tombol "Jelaskan dengan AI (online)" di hasil scan (bottom sheet, disclaimer, error state). Offline-first tetap (butuh toggle online + login).
- 2026-12-25: 9Router lokal terdeteksi di `http://localhost:20128`; `.env` lokal diset (gitignored). Smoke test 9Router sukses dengan model `kerja1` (respons 200). Default model contoh di `.env.example` diubah ke `kerja1`.
- Belum: chatbot UI+endpoint chat/persistensi (4.3/4.4), hardening consent upload foto ke AI, e2e mock test khusus explain-scan, uji E2E nyata oleh user.
- 2026-12-25: Uji API nyata (register/login/me/sync/upload/explain-scan/interpret/akses tolak) terhadap backend lokal + MySQL + 9Router lulus. Perbaikan bug: (1) `NINE_ROUTER_MODEL` diset ke model tersedia `kerja1` (default lama `gpt-4o-mini` = 404 dari 9Router), (2) `AiService` clamp confidence/top3 ke 0..1 dan DTO toleran `1.000001` (mencegah 400 saat confidence float32 sedikit >1), (3) Settings otomatis simpan Base URL/toggle online saat toggle/login/register/sync, (4) pesan error validasi API dirapikan. APK debug x64 rebuild+install emulator.
- 2026-12-25: Uji nyata di HP vivo I2213 (arm64) via USB + `adb reverse tcp:3000 tcp:3000` (Base URL app `http://127.0.0.1:3000/api/v1`): Register di app sukses + auto-login, Sync sukses (15 riwayat), Logout lokal sukses, Login sukses, Scan galeri sukses, tombol "Jelaskan dengan AI (online)" sukses menampilkan penjelasan AI di bottom sheet.
- Perbaikan upload multipart dari app: sebelumnya `http.MultipartFile.fromPath` mengirim `application/octet-stream` dan backend menolak (500 "Tipe file tidak didukung"; error ditelan SyncService sehingga foto tidak terupload). Backend `StorageService` sekarang mendeteksi tipe asli dari magic bytes (JPG/PNG/WebP), menerima octet-stream bila isinya valid, memakai ekstensi sesuai tipe, dan mengembalikan `BadRequestException` (400) untuk file tidak valid. Hasil uji ulang: 15/15 gambar riwayat HP terupload ke `backend/uploads/scans/`, DB `Scan` 15 baris dengan `imagePath` uploads, server log 0 error.
- 2026-12-25: Perbaikan bug UX dari feedback user (beranda, akun, tema, performa):
  - Status login kini global via `authStateProvider` (diinisialisasi dari `AuthSessionStore` di `main.dart`, di-update saat login/register/logout). Beranda menampilkan `Mode: Login` + nama/email saat sesi aktif, dan `Mode: Tamu` saat benar-benar belum login (tidak lagi selalu tamu).
  - Pengaturan tidak lagi berisi field email/password. Tombol `Login` dan `Register` membuka halaman terpisah `/settings/login` dan `/settings/register`.
  - Form login/register punya validasi (nama/email/password/konfirmasi, minimal 8 karakter), banner error server/koneksi, loading state, dan panel "Anda sudah login" bila sesi aktif. Login berhasil menyimpan email/nama/role sesi; logout mencabut token server best-effort.
  - Bug checkmark tema: `SettingsPage` kini membaca `themeModeProvider` langsung via Riverpod (tidak lagi lewat prop lama), pilihan `Terang/Gelap/Sistem` berpindah bening dan tersimpan; `themeMode`/`onThemeModeChanged` dihapus dari `HomeShell`.
  - Performa navigasi tab: `HomeShell` memakai halaman lazy + cache widget per tab (tidak membangun 5 halaman sekaligus dan tidak lagi `context.go` tiap ganti tab), ringkasan riwayat di-cache dan hanya dimuat ulang saat kembali ke Beranda. Status lama di Pengaturan dibersihkan saat membuka halaman login/register.
  - Verifikasi otomatis: `dart format .`, `flutter analyze` No issues found, `flutter test` 47/47 lulus (termasuk test baru validators, AuthSessionStore, SettingsPage tema, Login/Register validation, HomeShell mode login/tamu & lazy tab).
  - Uji HP vivo I2213 (arm64): Beranda `Mode: Login` untuk sesi mrizkiaksel; logout -> Beranda `Mode: Tamu` + Pengaturan menampilkan tombol Login/Register; halaman Login/Register terpisah; validasi kosong/format/wrong password tampil; register akun uji + auto-login + kembali ke Pengaturan; tema Gelap -> ceklis pindah ke Gelap (screenshot), kembali Terang; login lagi sukses tanpa pesan lama. Prefs asli HP (sesi mrizkiaksel) dibackup dan direstore; akun uji `h1@padicare.local` dihapus dari MySQL.
- 2026-12-25: Phase 4 diselesaikan (4.3-4.5):
  - Backend: tambah model Prisma `AiConversation` + `AiMessage` + migration `20261225141802_add_ai_chat`; endpoint baru `POST /api/v1/ai/chat`, `GET /api/v1/ai/conversations`, `GET /api/v1/ai/conversations/:id/messages` (JWT + throttle). Riwayat chat disimpan per user di MySQL.
  - Hardening AI: consent wajib (`consent=true`) untuk `explain-scan` dan `chat`; batas panjang pesan (2000), batas history 20 pesan, timeout 9Router, error mapping, audit log minimal (tanpa isi prompt sensitif/API key), rate limit endpoint AI.
  - Flutter: `AiService` mendukung chat+load messages+consent; toggle Pengaturan "Izinkan kirim konteks scan ke AI online" (default OFF); halaman Chat Asisten Padi (`/chat`) dengan disclaimer, state offline/nonaktif, tombol ke Pengaturan/Katalog; entry point dari Beranda dan tombol "Tanya AI tentang hasil ini" di hasil scan.
  - Verifikasi otomatis: backend `npm run build`, `npm run test` (2 file, 6 test) lulus; `dart format .`, `flutter analyze` No issues found, `flutter test` 47/47 lulus; APK debug arm64 build+install HP sukses.
  - Smoke API nyata: consent ditolak benar (400) saat consent false/kosong; chat dengan consent true sukses ke 9Router (`kerja1`) dan tersimpan (conversationId + jawaban assistant); explain-scan dengan consent true sukses.
  - Smoke HP vivo I2213: tombol Chat Asisten muncul di Beranda, halaman chat tampil dengan disclaimer + warning consent/offline + shortcut Pengaturan/Katalog, toggle consent tampil di Pengaturan. Uji kirim chat dari HP menampilkan "Unauthorized" karena token sesi lama di HP sudah kadaluarsa (keterbatasan refresh token otomatis; bukan regresi Phase 4). Backend/chat API sendiri terverifikasi sukses via smoke API.
- 2026-12-25: Redesign UI/UX mobile (Phase polish, tanpa ubah fungsi utama/model):
  - Design system baru: font Plus Jakarta Sans (assets/fonts, OFL, pubspec fonts family PlusJakartaSans w400-800), palet hijau/teal pertanian modern + aksen AI (PadiCarePalette ThemeExtension, PadiCareTheme.light/dark), komponen brand (PadiCareLogo/Wordmark/IconBadge/AppPill/SectionHeader/PressableScale/BrandGradientPanel), transisi halaman fade+slide ringan (hormati reduce motion).
  - Navbar bawah kustom (PadiCareBottomNav): bar rounded-top + notch setengah lingkaran, tombol Scan bulat menonjol (gradient, cincin, ikon kamera, label "Scan"), urutan menu Beranda-Katalog-Scan-Riwayat-Pengaturan, item aktif dengan pill + animasi halus, touch target besar + semantics.
  - Halaman dipoles: Beranda (hero gradient, akses cepat, status perangkat, ringkasan riwayat), Onboarding, Login/Register terpisah, Pengaturan, Katalog+detail, Riwayat+detail, Scan (kartu model, sumber gambar, hasil/top-3/confidence bar, aksi AI), Live Scan, Debug Model, Chat AI (bubble, saran bisa diketuk). Teks/kontrak yang diuji dipertahankan; logika scan/inferensi/threshold/sync tidak diubah.
  - Aset branding: ikon launcher Android baru (daun+spark AI, hijau-teal) dan splash Android (launch_background + alues-v31).
  - Verifikasi: dart format . OK; lutter analyze No issues found; lutter test 48/48 lulus (termasuk test navbar urutan/tab). APK debug arm64 dibuild (X:\build\app\outputs\flutter-apk\app-debug.apk) dan diinstall ke vivo I2213 (10DD6Y06BP000B0) via ADB; smoke UI HP: Beranda/Katalog/Riwayat/Pengaturan/Scan/Live/Debug/Chat/Detail katalog tampil, tombol Scan menonjol di tengah, tema gelap bisa dipilih.
  - Belum diuji manual end-to-end di HP: alur scan foto nyata sampai hasil tersimpan setelah redesign (logika tidak berubah, test scan lulus), upload/sync/AI nyata pasca-redesign, dan tampilan pada ukuran layar sangat kecil/tablet.
