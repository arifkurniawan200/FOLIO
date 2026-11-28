# FOLIO — Lightweight Mobile Investment Tracker

**FOLIO** adalah aplikasi mobile investment tracker berbasis **Local-First (tanpa login)** yang dirancang ringan, cepat, dan fokus pada pemantauan nilai aset secara **real-time** serta notifikasi cerdas untuk **Trigger Harga, Stop-Loss (SL), dan Take-Profit (TP)**.

> **Catatan:** FOLIO adalah *portfolio tracker* independen, bukan aplikasi transaksi/broker. User tetap bertransaksi di broker atau exchange favoritnya.

---

## Fitur Utama

1. **Zero-Login / Local-First**
   - Langsung pakai tanpa registrasi akun, email, atau password.
   - Seluruh data portofolio tersimpan lokal di perangkat (SQLite terenkripsi/lokal) dengan opsi **Biometric / PIN App Lock** dan **Export/Import Backup (JSON/CSV)**.
2. **Real-Time Asset Value**
   - Mendukung multi-aset: Saham IDX, Saham US, Kripto, Reksa Dana, Emas, Obligasi/SBN, Deposito, Properti, dan Aset Kustom.
   - Pembaruan harga live via WebSocket (saat aplikasi aktif) + smart polling sesuai jam bursa, lengkap dengan indikator flash tick (`up`/`down`), status pasar (`live`, `delayed`, `closed`, `offline`), serta konversi otomatis `IDR` ↔ `USD`.
3. **Smart Trigger, Stop-Loss (SL) & Take-Profit (TP) Notifications**
   - Notifikasi saat harga menembus target tertentu (`price_above`, `price_below`, `pct_change`).
   - Notifikasi aksi **Stop-Loss** dan **Take-Profit** (mendukung target harga maupun persentase dari `avgBuyPrice`, plus rekomendasi **Trailing Stop**).
   - Mekanisme *Hybrid Alert* (Local Background Worker + Anonymous Push Relay via FCM) agar notifikasi tetap masuk tepat waktu meski aplikasi ditutup, tanpa menguras baterai.
4. **Ringan & Hemat Resource**
   - Target ukuran APK rilis `< 20 MB` (per ABI), konsumsi RAM `< 120 MB`, dan cold start `< 1.5 detik`.

---

## Struktur Repository

```text
FOLIO/
├── README.md                          # Ringkasan project & navigasi dokumen
├── AGENTS.md                          # Panduan AI agent & daftar skill project
├── docs/
│   ├── PLANNING.md                    # Roadmap, gap analysis desain, & rekomendasi fitur tambahan
│   ├── TECH_STACK.md                  # Pemilihan tech stack & justifikasi performa ringan
│   └── SYSTEM_DESIGN.md               # Arsitektur sistem, skema DB, real-time & alert engine
├── .agents/
│   └── skills/                        # Agent skills khusus pengembangan FOLIO
│       ├── folio-local-first-storage/
│       ├── folio-realtime-market-data/
│       ├── folio-alert-sl-tp-engine/
│       ├── folio-lightweight-ui-charts/
│       └── folio-testing-and-apk-optimization/
└── design-prototype/                  # Prototipe UI/UX (Figma Make React + Vite) sebagai referensi visual
```

---

## Dokumen Perencanaan

- [Product & Engineering Planning](docs/PLANNING.md)
- [Tech Stack Selection (Lightweight Mobile)](docs/TECH_STACK.md)
- [System Design & Architecture](docs/SYSTEM_DESIGN.md)
