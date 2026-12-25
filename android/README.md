# android/

Proyek Android hasil integrasi Flutter untuk PadiCare.

## Isi penting

- `app/build.gradle.kts` — konfigurasi modul app Android (namespace/applicationId, build config).
- `app/src/main/AndroidManifest.xml` — manifest Android (permission, activity).
- `app/src/main/res/` — resource Android (ikon launcher, splash/drawable, style).
- `gradle/`, `build.gradle.kts`, `settings.gradle.kts` — konfigurasi Gradle.

## Catatan

- `local.properties` berisi path SDK lokal dan **tidak boleh di-commit**.
- Folder build output (`build/`, `.gradle/`) tidak perlu di-commit.
- Application ID: `com.padicare.app`; label aplikasi: `PadiCare`.
