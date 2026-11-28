---
name: folio-testing-and-apk-optimization
description: Write unit/widget tests for P&L calculations and SL/TP alert edge cases, and optimize Android APK size (< 20 MB), RAM, and battery consumption.
---

# FOLIO Testing & APK Size Optimization Skill

Gunakan skill ini untuk memastikan akurasi finansial, keandalan alert, serta menjaga aplikasi tetap sangat ringan saat rilis.

## Wajib Unit Test (Financial & Alert Accuracy)
1. **P&L & Average Cost Tests**:
   - Multi-buy averaging, partial sell (realized vs unrealized P&L), full sell (`qty == 0`), dividend accumulation, dan konversi `IDR <-> USD` dengan pembulatan yang konsisten.
2. **Alert Engine Edge Cases**:
   - `take_profit` dan `stop_loss` berbasis harga absolut maupun `%` dari `avgBuyPrice`.
   - `trailing_stop` saat harga naik lalu turun menembus batas trail.
   - Cooldown anti-spam dan Quiet Hours override.
3. **Backup & Restore Integrity**:
   - Round-trip test: Export SQLite ke JSON -> Clear DB -> Import JSON -> Verifikasi jumlah aset, transaksi, dan P&L identik.

## Checklist Optimasi Ukuran APK (`<= 20 MB`)
1. Selalu build rilis dengan split ABI:
   ```bash
   flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/debug-info
   ```
2. Aktifkan R8 code shrinking & resource shrinking di `android/app/build.gradle`:
   - `minifyEnabled true`
   - `shrinkResources true`
3. Gunakan `--tree-shake-icons` (otomatis di `flutter build apk --release`) dan hindari mengimpor paket icon ganda.
4. Kompres aset gambar (gunakan WebP atau SVG vector, hindari PNG resolusi tinggi).
5. Jalankan `flutter build apk --analyze-size --target-platform android-arm64` jika ukuran APK melebihi `20 MB` untuk mengaudit paket/aset terbesar.
