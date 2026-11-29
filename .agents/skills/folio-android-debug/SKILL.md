---
name: folio-android-debug
description: Debug Android runtime crashes, ADB multi-device issues, SQLite multi-isolate contention with WorkManager, and emulator GPU/Impeller rendering issues in FOLIO.
---

# FOLIO Android Debug Skill

Gunakan skill ini saat mendiagnosis error runtime di perangkat Android fisik atau emulator (LDPlayer, MuMu, Android Emulator).

## 1. Multi-Device ADB & Install Bersih
Jika muncul `adb.exe: more than one device/emulator`:
- Jalankan `adb devices` untuk melihat daftar ID (`127.0.0.1:5555`, `emulator-5554`, dll.).
- Selalu gunakan `-s <device_id>` untuk `adb`:
  ```bash
  adb -s <device_id> uninstall id.folio.tracker.folio_app
  flutter run -d <device_id>
  ```

## 2. SQLite Multi-Isolate Contention (`WorkManager` vs Main Isolate)
Gejala di logcat:
- `DatabaseException(table ... already exists)` atau `Cannot perform this operation because there is no current transaction. sql 'COMMIT'` atau `database_closed`.
- Penyebab: `WorkManager` menjalankan `BackgroundWorker` di isolate terpisah tepat saat aplikasi dibuka, sehingga dua isolate membuka `folio_local.db` bersamaan.
- Solusi wajib:
  - `registerPeriodicTask` wajib memakai `initialDelay: const Duration(minutes: 15)` dan `existingWorkPolicy: ExistingPeriodicWorkPolicy.keep`.
  - `FolioDatabase.database` wajib memvalidasi `_db != null && _db!.isOpen` dan me-memoize `_dbFuture` (reset ke `null` jika catch error).

## 3. Emulator GPU / OpenGL / Impeller
- Log `E/EGL_emulation: eglSurfaceAttrib` atau `W/Choreographer: Frame time is ... in the future` adalah log normal driver grafis virtual emulator (bukan crash).
- Jika layar blank pada emulator Windows lama, uji dengan `flutter run --no-enable-impeller -d <device_id>`.
- Untuk melihat log crash Flutter saja tanpa noise GPU emulator:
  ```bash
  adb -s <device_id> logcat -s flutter:V AndroidRuntime:E
  ```
