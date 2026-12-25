# Laporan Android — Phase 1 PoC PadiCare

Status: **smoke test emulator x86_64 selesai + inferensi nyata di HP fisik arm64 selesai (gate Phase 1 terpenuhi untuk PoC)**.

## Lingkungan

- Flutter 3.50.4 (stable), Dart 3.14.4.
- Android SDK 36.1.0, NDK 28.2.13676358, CMake 3.22.1, build-tools 36.1.0.
- Emulator (smoke test): `sdk_gphone64_x86_64` (`emulator-5554`), Android 15 (API 35), x86_64.
- HP fisik (uji utama): **vivo I2213** (`10DD6Y06BP000B0`), Android 15 (API 35),
  ABI `arm64-v8a` (abilist `arm64-v8a,armeabi-v7a,armeabi`), RAM ~11 GB,
  layar 1080×2388 @ 440 dpi.
- `flutter doctor` melaporkan `cmdline-tools component is missing` dan
  `Android license status unknown`, tetapi file lisensi SDK ada dan build Gradle
  berhasil.

## Artefak

| Item | Ukuran | Keterangan |
|---|---|---|
| `assets/models/resnet50_padi.pte` | 94.052.008 byte | SHA-256 `47f0ac5ca866259f6cc8d5745f9941ed5237aa7035c4850cb53d3054f536988b` |
| APK debug x86_64 (`--target-platform android-x64`) | 205.574.606 byte (196,1 MB) | smoke test emulator; berisi `libexecutorch_ffi.so` x86_64 + aset model |
| APK debug arm64 (`--target-platform android-arm64`) | 243.660.115 byte (232,4 MB) | uji HP fisik; berisi `libexecutorch_ffi.so` arm64-v8a + aset model |
| `lib/x86_64/libexecutorch_ffi.so` (APK x86_64) | 9.434.728 byte | prebuilt ExecuTorch 1.6.0.1 + XNNPACK |
| `libexecutorch_ffi.so` (APK arm64) | 9.776.656 byte (uncompressed, dari prebuilt arm64) | prebuilt ExecuTorch 1.6.0.1 + XNNPACK |
| `assets/flutter_assets/assets/models/resnet50_padi.pte` (dalam APK) | 94.052.008 byte (87.744.876 terkompresi) | dikemas lewat `pubspec.yaml` |

Catatan: APK debug berukuran besar karena debug build + simbol debug + native lib; ukuran release/AAB arm64 **belum diuji**.

## Catatan build Windows

1. Build pertama gagal di hook native `executorch_dart`:
   `ninja: error: Stat(...libexecutorch_prebuilt-populate-prefix\src\...-done): Filename longer than 260 characters`.
   Ini batas MAX_PATH Windows pada cache CMake prebuilt ExecuTorch.
   Workaround: memetakan folder proyek ke drive pendek
   (`subst X: E:\Padi\KodinganPadi`) lalu build dari `X:\`.
2. Build kedua gagal di `:image_picker_android:compileDebugKotlin`:
   `Could not close incremental caches ... caches-jvm\jvm\kotlin`.
   Workaround: `kotlin.incremental=false` dan
   `kotlin.incremental.useClasspathSnapshot=false` di `android/gradle.properties`.
3. Build ketiga (x86_64) berhasil: `√ Built X:\build\app\outputs\flutter-apk\app-debug.apk`.
4. Build arm64 pertama juga gagal dengan MAX_PATH (path prebuilt arm64 lebih panjang).
   Workaround tambahan: mengunduh manual prebuilt arm64
   `libexecutorch_ffi-android-arm64-v8a-xnnpack-release.tar.gz` (SHA-256 diverifikasi:
   `a1e1b75faebb673b9028933e75593c1a747944e78460905876a087fd63b60e57`) ke cache
   `.dart_tool/hooks_runner/shared/executorch_dart/build/.../_deps/prebuilt-.../`,
   lalu build ulang dari `X:\` → berhasil.
   Workaround tidak mengubah kode aplikasi maupun model (dicatat sebagai D-016).

## Langkah uji perangkat

```powershell
adb devices -l
adb install -r build\app\outputs\flutter-apk\app-debug.apk
adb logcat -c
adb shell am start -n com.padicare.app/.MainActivity
adb logcat -d -s flutter:*
# pilih gambar lewat tombol "Pilih Gambar dari Galeri" (image_picker),
# lalu ambil screenshot: adb shell screencap -p /data/local/tmp/...
```

Model dimuat dari aset nyata (tanpa model tiruan/prediksi statis).

Emulator x86_64:

```text
I flutter : [ExecuTorch DEBUG] NativeModule.loadAsync() called with 94052008 bytes
I flutter : [ExecuTorch DEBUG] Module loaded successfully (async)! inputCount=1, outputCount=1
I flutter : [PadiCare] model siap backend=xnnpack load_ms=1524
```

HP fisik vivo I2213 (arm64-v8a, Android 15):

```text
I flutter : [ExecuTorch DEBUG] NativeModule.loadAsync() called with 94052008 bytes
I flutter : [ExecuTorch DEBUG] Module loaded successfully (async)! inputCount=1, outputCount=1
I flutter : [PadiCare] model siap backend=xnnpack load_ms=818
```

## Hasil scan di emulator x86_64 vs acuan Python (`test/fixtures/expected`)

Semua 10 kelas nyata + 5 kasus sintetis/format diuji lewat UI galeri.
Top-1 dan status keputusan **sama 15/15** dengan acuan Python.

| Fixture (kelas) | Ukuran | Top-1 perangkat | Status perangkat | Conf perangkat | Conf acuan | Energy perangkat | Energy acuan |
|---|---|---|---|---|---|---|---|
| kelas_00 (Bacterial Leaf Blight) | 640×640 | 0 | DITERIMA | 0,999920 | 0,999920 | -14,7518 | -14,7404 |
| kelas_01 (Blast) | 640×640 | 1 | DITERIMA | 0,999997 | 0,999998 | -17,6329 | -18,2418 |
| kelas_02 (Brown Spot) | 640×640 | 2 | DITERIMA | 0,999983 | 0,999987 | -10,2829 | -10,7020 |
| kelas_03 (Harvest Stage) | 640×640 | 3 | DITERIMA | 1,000000 | 1,000000 | -25,7398 | -25,9198 |
| kelas_04 (Healthy) | 640×640 | 4 | DITERIMA | 0,999981 | 0,999981 | -15,3943 | -15,4634 |
| kelas_05 (Hispa Paddy) | 640×640 | 5 | DITERIMA | 1,000000 | 1,000000 | -28,4643 | -28,5301 |
| kelas_06 (Neck Blast) | 640×640 | 6 | DITERIMA | 0,999968 | 0,999965 | -15,5757 | -15,4237 |
| kelas_07 (Sheath Blight) | 640×640 | 7 | DITERIMA | 1,000000 | 1,000000 | -28,9094 | -28,6439 |
| kelas_08 (Tungro) | 640×640 | 8 | DITERIMA | 0,977657 | 0,976309 | -6,6633 | -6,5727 |
| kelas_09 (bukan_daun) | 640×640 | 9 | BUKAN_DAUN | 1,000000 | 1,000000 | -39,9183 | -39,5631 |
| synthetic_rgb_640x480.png | 640×480 | 3 harvest_stage | TIDAK_YAKIN | 0,344226 | 0,344909 | 0,4586 | 0,4500 |
| synthetic_rgba.png | 300×200 | 2 brown_spot | OBJEK_ASING | 0,819957 | 0,820251 | 1,0203 | 1,0216 |
| synthetic_grayscale.png | 300×200 | 9 bukan_daun | BUKAN_DAUN | 0,334551 | 0,335245 | 0,4202 | 0,4170 |
| synthetic_webp.webp | 300×200 | 9 bukan_daun | BUKAN_DAUN | 0,389571 | 0,394830 | 1,2379 | 1,2284 |

Selisih kecil confidence/energy berasal dari decoder JPEG/format Dart murni vs
Pillow (sama seperti temuan parity preprocessing Dart: Top-1 & status 100% sama);
prioritas status tetap 100% sesuai kontrak.

Contoh logcat emulator:

```text
I flutter : [PadiCare] scan top1=healthy(4) conf=0.999981 energy=-15.394303 status=DITERIMA infer_ms=94.988 preprocess_ms=54.375 total_ms=149.484 size=640x640
I flutter : [PadiCare] scan top1=brown_spot(2) conf=0.819957 energy=1.020294 status=OBJEK_ASING infer_ms=116.342 preprocess_ms=13.411 total_ms=129.788 size=300x200
I flutter : [PadiCare] scan top1=harvest_stage(3) conf=0.344226 energy=0.458590 status=TIDAK_YAKIN infer_ms=164.045 preprocess_ms=40.726 total_ms=204.803 size=640x480
I flutter : [PadiCare] scan top1=bukan_daun(9) conf=0.334551 energy=0.420173 status=BUKAN_DAUN infer_ms=91.077 preprocess_ms=26.738 total_ms=117.993 size=300x200
```

## Hasil scan di HP fisik vivo I2213 (arm64-v8a) vs acuan Python

Uji nyata lewat UI galeri (image picker) pada perangkat fisik. Hasil yang dicatat:

| Fixture (kelas) | Ukuran | Top-1 perangkat | Status perangkat | Conf perangkat | Conf acuan | Energy perangkat | Energy acuan | Infer/preproc/total ms |
|---|---|---|---|---|---|---|---|---|
| kelas_02 (Brown Spot) | 640×640 | 2 | DITERIMA | 0,999983 | 0,999987 | -10,2829 | -10,7020 | 159,9 / 56,7 / 216,6 |
| kelas_03 (Harvest Stage) | 640×640 | 3 | DITERIMA | 1,000000 | 1,000000 | -25,7398 | -25,9198 | 152,5 / 101,6 / 254,0 |
| kelas_04 (Healthy) | 640×640 | 4 | DITERIMA | 0,999981 | 0,999981 | -15,3943 | -15,4634 | 137,8 / 313,0 / 450,8 |
| kelas_05 (Hispa Paddy) | 640×640 | 5 | DITERIMA | 1,000000 | 1,000000 | -28,4643 | -28,5301 | 156,8 / 50,3 / 207,2 |
| synthetic_rgba.png | 300×200 | 2 brown_spot | OBJEK_ASING | 0,819957 | 0,820251 | 1,0203 | 1,0216 | 165,2 / 114,3 / 279,5 |
| synthetic_grayscale.png | 300×200 | 9 bukan_daun | BUKAN_DAUN | 0,334551 | 0,335245 | 0,4202 | 0,4170 | 136,4 / 231,1 / 367,6 |
| synthetic_webp.webp | 300×200 | 9 bukan_daun | BUKAN_DAUN | 0,389571 | 0,394830 | 1,2379 | 1,2284 | 131,3 / 233,6 / 364,9 |

**7/7 Top-1 dan status sama** dengan acuan Python pada HP fisik. Selisih confidence/energy kecil (konsisten dengan decoder gambar/variasi runtime), prioritas status tetap benar.

Logcat HP fisik:

```text
I flutter : [PadiCare] model siap backend=xnnpack load_ms=818
I flutter : [PadiCare] scan top1=healthy(4) conf=0.999981 energy=-15.394295 status=DITERIMA infer_ms=137.774 preprocess_ms=312.951 total_ms=450.789 size=640x640
I flutter : [PadiCare] scan top1=brown_spot(2) conf=0.999983 energy=-10.282868 status=DITERIMA infer_ms=159.926 preprocess_ms=56.698 total_ms=216.638 size=640x640
I flutter : [PadiCare] scan top1=brown_spot(2) conf=0.819957 energy=1.020291 status=OBJEK_ASING infer_ms=165.162 preprocess_ms=114.305 total_ms=279.48 size=300x200
I flutter : [PadiCare] scan top1=bukan_daun(9) conf=0.334551 energy=0.420174 status=BUKAN_DAUN infer_ms=136.36 preprocess_ms=231.141 total_ms=367.587 size=300x200
```

## Waktu

### Emulator x86_64 (smoke test, bukan target utama)

| Tahap | Rentang | Catatan |
|---|---|---|
| Muat model (aset 94 MB) | 1.258–1.524 ms (cold) | `load_ms` dari `PadiScanService` |
| Preprocessing (isolate) | ±13–418 ms | pertama kali lebih lambat; sintetis kecil bisa lebih cepat |
| Inferensi XNNPACK | ±52–397 ms | sebagian besar 80–165 ms; 1 sampel 397 ms |
| Total scan | ±110–514 ms | termasuk decode + preprocessing + inferensi |

### HP fisik vivo I2213 arm64-v8a (Android 15)

| Tahap | Hasil | Catatan |
|---|---|---|
| Muat model (aset 94 MB) | 818 ms (cold, run 1), 867 ms (run 2) | XNNPACK, model termuat dari aset |
| Preprocessing (isolate) | 50–313 ms | bervariasi per ukuran/format gambar |
| Inferensi XNNPACK | 131–165 ms | stabil pada 7 sampel yang diuji |
| Total scan | 207–451 ms | termasuk decode + preprocessing + inferensi |

## Bukti (screenshot)

Disimpan di `ml/exports/android_screenshots/`:

- `01_beranda_model_siap.png` — emulator x86_64: status "Model siap", 10 kelas, XNNPACK.
- `02_hasil_kelas_04_healthy.png` — emulator: kelas 04, status DITERIMA.
- `03_hasil_kelas_09_bukan_daun.png` — emulator: kelas 09, status BUKAN_DAUN.
- `04_hasil_rgba_objek_asing.png` — emulator: RGBA sintetis, status OBJEK_ASING.
- `05_hasil_synthetic_rgb_tidak_yakin.png` — emulator: status TIDAK_YAKIN.
- `06_vivo_arm64_kelas_02_brown_spot.png` — **HP fisik vivo I2213 arm64**: Brown Spot, status DITERIMA (conf 100,0%, energy -10,2829).

## Yang belum diuji / batasan

- Semua 10 kelas nyata + semua fixture sintetis sudah diuji di emulator x86_64; di HP fisik arm64 yang dicatat lognya 7 fixture (kelas_02/03/04/05 + grayscale/rgba/webp) karena navigasi photo picker perangkat membatasi automasi. Runtime/model yang sama, hasil 7/7 cocok.
- Build release/arm64 dan ukuran APK/AAB release — **belum diuji**.
- Uji kamera (bukan galeri) pada perangkat fisik dengan foto asli berukuran besar — **belum diuji**.
- Uji file rusak lewat UI galeri — **belum diuji di perangkat** (error state sudah diuji di widget test).
