---
name: folio-realtime-market-data
description: Implement lightweight real-time asset pricing, multi-tier refresh (WebSocket + batched REST), market hours awareness, FX IDR/USD conversion, and offline caching for FOLIO.
---

# FOLIO Real-Time Market Data Skill

Gunakan skill ini saat membangun atau mengoptimalkan pengambilan harga aset real-time agar tetap hemat baterai, hemat kuota, dan responsif.

## Multi-Tier Refresh Strategy
1. **Tier 1 — Kripto (24/7 Live)**:
   - Gunakan **1 koneksi WebSocket gabungan** hanya saat app berada di `AppLifecycleState.resumed` dan user berada di layar yang menampilkan harga (`Home`, `Portfolio`, `Watchlist`, `AssetDetail`).
   - Putuskan WebSocket otomatis saat `AppLifecycleState.paused`.
2. **Tier 2 — Saham IDX & US**:
   - Gunakan **batched REST request** (1 request untuk semua ticker saham milik user) setiap 10–15 detik **hanya pada jam bursa**:
     - IDX: Senin–Jumat `09:00–16:00 WIB` (kecuali hari libur bursa).
     - US (NYSE/NASDAQ): Senin–Jumat `09:30–16:00 EST` (21:30–04:00 WIB).
   - Di luar jam bursa, tandai status harga sebagai `closed` dan hentikan polling otomatis.
3. **Tier 3 — Reksa Dana, Emas, Obligasi/SBN**:
   - Refresh maksimal 1–2x sehari atau saat user melakukan *pull-to-refresh*.
4. **Tier 4 — Deposito, Properti, Aset Kustom**:
   - Gunakan nilai manual user tanpa request jaringan.

## Throttling & Anti-Bloat UI
- Gunakan `StreamTransformer` / debounce `500ms`–`1000ms` sebelum mengupdate state Riverpod agar list aset tidak mengalami *rebuild storm*.
- Gunakan `select()` di Riverpod per `asset.id` sehingga hanya kartu aset yang harganya berubah yang me-render animasi flash (`#12B76A` untuk naik, `#F04438` untuk turun).

## Offline Fallback & FX Rate
- Setiap pembaruan harga wajib ditulis ke tabel `price_cache` di SQLite.
- Jika jaringan terputus, tampilkan data terakhir dari `price_cache` dengan badge status `offline`.
- Simpan kurs `USD/IDR` di `price_cache` (TTL 5 menit) untuk konversi total portofolio lintas mata uang secara instan.
