# FOLIO — System Design & Architecture

Dokumen ini menjelaskan arsitektur teknis **FOLIO** dengan fokus pada:
1. **Zero-Login (Local-First)** namun data aman & bisa di-backup.
2. **Real-Time Asset Value** dengan konsumsi jaringan & baterai rendah.
3. **Trigger, Stop-Loss (SL) & Take-Profit (TP) Notification Engine** yang cepat dan anti-spam.

---

## 1. High-Level Architecture

```mermaid
flowchart TB
    subgraph Device["Mobile App (Flutter - Local-First)"]
        UI["UI Layer (Screens & CustomPainter Charts)"]
        State["Riverpod State & P&L Calculator"]
        DB[("SQLite / Drift\n(Portfolios, Assets, Tx, Rules, Cache)")]
        LocalEval["Foreground Alert Evaluator"]
        BGWorker["WorkManager (Fallback 15m Sync)"]
        Notif["Local Notifications"]
    end

    subgraph Cloud["Lightweight Price & Alert Relay (Stateless/Minimal)"]
        Proxy["Market Data Proxy & Batch Cache"]
        Watcher["Alert Watcher Cron / Stream"]
        RuleDB[("Anonymous Alert Rules\n(device_token, ticker, type, target)")]
        FCM["Firebase Cloud Messaging (FCM)"]
    end

    subgraph Sources["External Market Feeds"]
        CryptoWS["Crypto WS (Binance / CoinGecko)"]
        EquityFeed["IDX & US Stocks + FX (USD/IDR)"]
        LocalAsset["Emas / SBN / Reksa Dana Feed"]
    end

    UI <--> State
    State <--> DB
    State <--> LocalEval
    LocalEval --> Notif
    BGWorker --> Proxy
    BGWorker --> Notif

    State <-- "WebSocket (Foreground Only)" --> CryptoWS
    State <-- "Batched REST (Active Screen)" --> Proxy

    Proxy --> CryptoWS
    Proxy --> EquityFeed
    Proxy --> LocalAsset

    State -- "Sync Anonymous Alert Rules Only" --> RuleDB
    Watcher --> Proxy
    Watcher --> RuleDB
    Watcher -- "Trigger SL/TP/Price" --> FCM
    FCM -- "Instant Push (App Closed)" --> Notif
```

### Prinsip Privasi (Zero-Login Guarantee)
- **Data Portofolio (jumlah unit, avg buy price, nilai rupiah, catatan transaksi) TIDAK PERNAH dikirim ke server.** Semua kalkulasi P&L terjadi 100% di HP user.
- Jika user mengaktifkan notifikasi background real-time, app hanya mendaftarkan **FCM `device_token` anonim + `ticker` + `target_price` + `rule_type`** ke server relay. Server tidak tahu siapa user-nya maupun berapa banyak aset yang dimiliki.

---

## 2. Model Identitas Tanpa Login (No-Login Identity)

Saat pertama kali membuka aplikasi:
1. App menghasilkan `device_uuid` (UUID v4) yang disimpan di `flutter_secure_storage`.
2. User melewati 3 slide onboarding singkat + memilih fokus investasi (`long`, `trade`, `retire`, `passive`), lalu **langsung masuk ke `HomeScreen`**.
3. **Keamanan Lokal (Opsional)**: User dapat mengaktifkan Biometric (Sidik Jari / Face ID) atau 6-digit PIN di `Settings` untuk mengunci aplikasi saat dibuka.
4. **Backup & Restore**: User dapat mengekspor seluruh database ke file `.folio.json` (bisa diproteksi passphrase AES-256 opsional) dan mengimpornya kembali di HP baru.

---

## 3. Skema Database Lokal (SQLite / Drift)

```mermaid
erDiagram
    PORTFOLIOS ||--o{ ASSETS : contains
    ASSETS ||--o{ TRANSACTIONS : has
    ASSETS ||--o{ ALERT_RULES : monitors
    PRICE_CACHE ||--o{ ASSETS : prices

    PORTFOLIOS {
        string id PK
        string name
        string description
        string color_hex
        datetime created_at
    }

    ASSETS {
        string id PK
        string portfolio_id FK
        string ticker
        string name
        string category
        string sector
        string platform
        double qty
        string unit
        double avg_buy_price
        string currency
        boolean is_custom
        double realized_pl
        double dividend_received
        datetime updated_at
    }

    TRANSACTIONS {
        string id PK
        string asset_id FK
        string type "buy | sell | dividend"
        double qty
        double price
        datetime tx_date
        string platform
        string note
    }

    ALERT_RULES {
        string id PK
        string asset_id FK
        string ticker
        string type "price_above | price_below | pct_change | take_profit | stop_loss | trailing_stop | allocation_drift | dividend"
        double target_value
        double reference_peak "for trailing_stop"
        string unit_label "Rp | USD | %"
        boolean channel_push
        boolean active
        boolean triggered
        datetime cooldown_until
    }

    PRICE_CACHE {
        string ticker PK
        double current_price
        double prev_close_price
        string currency
        string status "live | delayed | closed | offline"
        string sparkline_json
        datetime last_updated
    }

    NOTIFICATIONS_LOG {
        string id PK
        string title
        string body
        string type "alert | dividend | sync | insight"
        boolean is_read
        datetime created_at
    }
```

---

## 4. Real-Time Asset Value Engine

Agar aplikasi tetap ringan namun terasa hidup (*live*):

1. **Multi-Tier Refresh Strategy**:
   - **Tier 1 (Crypto - 24/7)**: Saat `HomeScreen`, `Portfolio`, atau `Watchlist` aktif, app membuka **1 koneksi WebSocket gabungan** (multiplex stream untuk semua ticker kripto user).
   - **Tier 2 (Saham IDX & US)**: Menggunakan *batched REST polling* setiap **10–15 detik** **hanya saat jam bursa buka** (IDX: Senin–Jumat 09:00–16:00 WIB; US: 21:30–04:00 WIB). Di luar jam bursa, status otomatis berubah menjadi `closed` dan berhenti polling.
   - **Tier 3 (Reksa Dana, Emas, SBN/Obligasi)**: Polling 1–2x per hari atau saat user melakukan *pull-to-refresh*.
   - **Tier 4 (Deposito, Properti, Aset Kustom)**: Nilai statis/manual dari input user.
2. **Throttling UI Rebuild**:
   - Stream harga di-throttle per `500ms`–`1000ms` sebelum memicu UI update agar tidak terjadi *re-render storm* ketika harga kripto bergerak sangat cepat.
   - Hanya widget baris aset yang berubah nilainya yang memicu animasi `flash-up` (hijau `#12B76A`) atau `flash-down` (merah `#F04438`).
3. **Konversi Mata Uang (IDR ↔ USD)**:
   - Kurs `USD/IDR` di-cache lokal di `PRICE_CACHE` dan diperbarui tiap 5 menit saat online.
   - Semua agregasi total portofolio menghitung:
     `totalValue = sum(asset.qty * asset.currentPrice * fxRate(asset.currency, displayCurrency))`

---

## 5. Trigger, Stop-Loss & Take-Profit Notification Engine

### Jenis Aturan (Alert Rules)
1. **Price Trigger**: `price_above` (`currentPrice >= target`) dan `price_below` (`currentPrice <= target`).
2. **Daily Volatility**: `pct_change` (`|dayChangePct| >= target%`).
3. **Take-Profit (TP)**: Bisa diset berdasarkan harga absolut atau persentase profit dari `avgBuyPrice` (contoh: `+20%` dari modal → otomatis konversi ke target harga `avgBuyPrice * 1.20`).
4. **Stop-Loss (SL)**: Bisa diset berdasarkan harga absolut atau batas rugi maksimal dari `avgBuyPrice` (contoh: `-8%` → `avgBuyPrice * 0.92`).
5. **Trailing Stop (Rekomendasi Tambahan)**: Mencatat `reference_peak` tertinggi; memicu notifikasi jika `currentPrice <= reference_peak * (1 - trailPct/100)`.

### Alur Evaluasi & Anti-Spam
```mermaid
sequenceDiagram
    participant Feed as Price Feed (WS / Proxy)
    participant Eval as Alert Evaluator
    participant DB as Rule State
    participant Notif as FCM / Local Notif

    Feed->>Eval: New Price (BBCA = 10.500)
    Eval->>DB: Cek rule aktif untuk BBCA
    DB-->>Eval: Rule TP >= 10.500 (active=true, cooldown_until=null)
    Eval->>Eval: Cek Quiet Hours (misal 22:00 - 06:00 WIB)
    alt Di luar Quiet Hours (atau Urgent SL/TP override)
        Eval->>Notif: Kirim Notifikasi ("Take Profit BBCA Tercapai: Rp 10.500")
        Eval->>DB: Set triggered=true & cooldown_until = now + 4 jam
    else Dalam Quiet Hours
        Eval->>DB: Antrekan ke ringkasan pagi / tunda
    end
```

### Mengapa Hybrid (Local + Anonymous FCM Push)?
- **Saat App Dibuka**: `LocalEval` langsung memicu in-app banner & local notification dalam `< 1 detik`.
- **Saat App Ditutup**: `Alert Watcher` di server relay mengecek harga tiap 30–60 detik (batch untuk semua ticker unik) dan mengirim **FCM High-Priority Push** ke `device_token` terkait.
- **Fallback Offline / Tanpa Push**: `WorkManager` Android tetap berjalan tiap 15–30 menit sebagai cadangan jika user mematikan push relay.
