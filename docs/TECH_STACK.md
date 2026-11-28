# FOLIO — Tech Stack Selection (Lightweight-First)

Kebutuhan utama user: **aplikasi mobile tidak terlalu berat** (ukuran APK kecil, RAM rendah, hemat baterai, animasi harga real-time & chart tetap mulus 60fps, tanpa login).

---

## 1. Perbandingan & Pilihan Framework Mobile

| Kriteria | **Flutter (Dart)** — **PILIHAN UTAMA** | React Native (Hermes) | Native Kotlin (Jetpack Compose) |
| :--- | :--- | :--- | :--- |
| **Ukuran APK Rilis** | **~15–20 MB** (`--split-per-abi`) | ~25–35 MB (JS bundle + Hermes + native libs) | ~8–14 MB (paling kecil, tapi Android-only) |
| **Performa Chart & Live Tick** | **60–120 fps** (Skia/Impeller AOT native, zero JS bridge) | Bagus, namun update tick cepat di banyak list item butuh optimasi bridge/Reanimated | Sangat cepat (Android-only) |
| **Konsumsi RAM** | **~70–110 MB** | ~120–180 MB | ~60–90 MB |
| **Cross-Platform** | Android + iOS dari 1 codebase | Android + iOS | Android saja |
| **Kemiripan dengan Desain** | Kontrol pixel-perfect (`CustomPainter` untuk sparkline & chart) | Baik | Baik |

**Kesimpulan:** **Flutter (Dart)** dipilih karena memberikan keseimbangan terbaik antara **ukuran APK ringan (< 20 MB per ABI)**, **rendering chart & flash-tick 60fps tanpa bridge overhead**, **hemat baterai**, dan tetap siap untuk Android maupun iOS dari satu codebase.

---

## 2. Daftar Tech Stack Lengkap

### A. Mobile App (Client)
| Layer | Teknologi | Alasan Ringan & Efisien |
| :--- | :--- | :--- |
| **Framework** | Flutter (Stable, Impeller/Skia) | Kompilasi AOT ke machine code ARM64; cold start cepat (`< 1.5s`). |
| **State Management** | `flutter_riverpod` | Ringan, zero-boilerplate berlebih, reaktif per-widget sehingga hanya baris aset yang harganya berubah yang di-rebuild. |
| **Local Database** | `drift` (SQLite) | Tipis, type-safe, query cepat untuk ratusan transaksi & history, zero server dependency (mendukung **No-Login**). |
| **Preferences & Security** | `shared_preferences` + `flutter_secure_storage` + `local_auth` | Menyimpan tema, currency, `device_uuid`, dan mengaktifkan Biometric/PIN App Lock lokal. |
| **Networking** | `http` / `dio` (minimal) + `web_socket_channel` | Koneksi WebSocket native ringan untuk streaming harga live tanpa library berat. |
| **Charts & Sparklines** | **Custom `CustomPainter`** (tanpa library chart raksasa) | Menghemat ~2–4 MB ukuran bundle dan jauh lebih ringan untuk render 20+ sparkline sekaligus di `HomeScreen` & `Watchlist`. |
| **Background & Notif** | `flutter_local_notifications` + `workmanager` + `firebase_messaging` (FCM core only) | Cek harga berkala di background + terima push alert SL/TP instan tanpa menjaga koneksi WebSocket terus-menerus di background (hemat baterai!). |
| **Backup / Export** | `file_picker` + `share_plus` + `csv` | Export/import JSON & CSV langsung lewat OS Share Sheet. |

> **Catatan Anti-Bloat:** Hindari memasukkan SDK analitik berat, UI kit raksasa yang tidak dipakai, atau font/aset gambar beresolusi besar yang tidak dikompresi. Gunakan icon vector (`lucide_icons` / subset SVG) dan 1 font keluarga (`Plus Jakarta Sans` hanya weight 400, 500, 600, 700, 800).

---

### B. Lightweight Price & Alert Relay Backend (Opsional / Minimalis)
Mengapa tetap butuh backend ultra-ringan meski **tanpa login**?
1. **Android/iOS modern membatasi background process** (Doze mode, OEM battery killer). Jika hanya mengandalkan background polling di HP, notifikasi **Stop-Loss** bisa telat 15–60 menit.
2. **API Key & Rate Limit Protection**: Client tidak perlu menembak banyak API eksternal secara langsung; proxy worker melakukan *batching* & *caching* harga (hemat kuota data & baterai HP).

| Komponen | Teknologi yang Disarankan | Karakteristik |
| :--- | :--- | :--- |
| **API Proxy & Alert Watcher** | **Cloudflare Workers** (TypeScript) atau **Go (Fiber/Chi)** di VPS kecil | Stateless, cold start ~0ms (CF Workers) atau RAM ~20 MB (Go). |
| **Cache & Rule Store** | **Cloudflare KV / Upstash Redis** atau **SQLite/PostgreSQL ringan** | Hanya menyimpan rule alert anonim: `{ device_token, ticker, rule_type, target_value, cooldown_until }` — **tidak ada data jumlah aset/uang user!** |
| **Push Delivery** | **Firebase Cloud Messaging (FCM)** | Gratis, reliabel menembus Doze mode Android & APNs iOS dengan konsumsi baterai hampir nol. |

---

## 3. Target Anggaran Performa (Performance Budget)

- **Ukuran APK (ARM64 `app-arm64-v8a-release.apk`)**: `<= 20 MB`
- **Cold Start Time**: `<= 1.5 detik` pada perangkat mid-range Android
- **RAM Usage (Idle / Active Scrolling)**: `<= 120 MB`
- **Frame Rate**: Stabil `60 fps` saat scroll list aset dengan live price ticks
- **Background Battery Drain**: `< 1%` per hari (mengandalkan FCM push untuk alert kritis, bukan polling agresif)
