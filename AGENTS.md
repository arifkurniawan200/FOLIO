# AGENTS.md — FOLIO Development Guide

Repository ini berisi perencanaan arsitektur, desain prototipe (`design-prototype/`), dan agent skills (`.agents/skills/`) untuk mengembangkan aplikasi mobile **FOLIO**.

## Prinsip Utama Project

1. **No-Login / Local-First**: Jangan pernah memaksa user membuat akun atau login. Identitas perangkat menggunakan anonymous UUID lokal; keamanan menggunakan opsional Biometric/PIN app lock.
2. **Lightweight APK**: Jaga ukuran APK rilis `< 20 MB` (`--split-per-abi`), minimalkan dependensi berat, dan utamakan rendering chart custom yang ringan (`CustomPainter`).
3. **Design Fidelity**: Referensi visual, warna (`#3B5BFF`), tipografi (`Plus Jakarta Sans` + `tabular-nums`), dan struktur layar ada di `design-prototype/src/`.
4. **Reliable Alerts**: Notifikasi Trigger, Stop-Loss, dan Take-Profit harus memiliki *cooldown/hysteresis* agar tidak spam dan tetap bekerja di background.

## Project Skills (`.agents/skills/`)

Gunakan skill berikut sesuai fase pengembangan:

- `folio-local-first-storage`: Skema SQLite/Drift, migrasi, tanpa-login UUID, Biometric/PIN lock, dan backup JSON/CSV.
- `folio-realtime-market-data`: Aggregator harga multi-aset, WebSocket foreground, smart polling, jam bursa, dan FX IDR/USD.
- `folio-alert-sl-tp-engine`: Evaluator rule Trigger, Stop-Loss, Take-Profit, Trailing Stop, Quiet Hours, dan hybrid local + anonymous FCM push.
- `folio-lightweight-ui-charts`: Implementasi UI dari `design-prototype/` ke Flutter widget + `CustomPainter` sparkline/chart 60fps.
- `folio-testing-and-apk-optimization`: Unit test kalkulasi P&L, edge-case alert, dan optimasi ukuran APK & RAM.
- `folio-android-debug`: Debugging runtime Android (ADB multi-device, SQLite multi-isolate WorkManager contention, dan rendering emulator).
