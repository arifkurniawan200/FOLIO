# FOLIO — Product & Engineering Planning

Dokumen ini merinci rencana pengembangan **FOLIO** dari prototipe desain (`design-prototype/`) menjadi aplikasi mobile Android/iOS yang ringan, cepat, tanpa login (*local-first*), dengan fitur unggulan **Real-Time Asset Value** dan **Smart Trigger / Stop-Loss / Take-Profit Notifications**.

---

## 1. Gap Analysis: Prototipe Desain vs Kebutuhan Produksi

Berdasarkan inspeksi pada `design-prototype/src/`:

| Aspek | Kondisi di `design-prototype/` | Penyesuaian untuk Produksi |
| :--- | :--- | :--- |
| **Autentikasi** | `OnboardingFlow.tsx` memiliki `AuthScreen` (login email + biometric/PIN). | **Hapus layar login email/daftar.** User langsung masuk ke app setelah onboarding singkat / pilih fokus investasi. Pertahankan **Biometric / PIN App Lock** sebagai fitur privasi opsional di `Settings`. |
| **Penyimpanan Data** | State React in-memory (`mockData.ts`). | **SQLite Lokal (Drift)** + `SharedPreferences` untuk preferensi (mata uang `IDR`/`USD`, tema `light`/`dark`, *Quiet Hours*). |
| **Harga Aset** | Simulasi tick acak di client. | **Real-Time Market Engine**: WebSocket (Kripto/US) + batch REST polling + FX rate `USD/IDR` live + cache lokal agar tetap tampil saat *offline*. |
| **Alert & SL/TP** | UI `AlertsScreen` sudah ada (`price_above`, `price_below`, `pct_change`, `take_profit`, `stop_loss`, `allocation_drift`, `dividend`), namun belum ada engine evaluator. | **Hybrid Alert Engine**: Evaluator lokal (foreground & `WorkManager`) + **Anonymous Push Relay (FCM)** untuk alert kritis (SL/TP/Trigger) saat app ditutup. |
| **Backup & Migrasi** | `ImportDataScreen.tsx` baru simulasi UI. | **Export/Import JSON (Full Backup)** & **Import CSV** (format template Stockbit/Ajaib/Binance/umum) karena tidak ada cloud account. |

---

## 2. Fitur Tambahan yang Direkomendasikan ("Apa yang Perlu Ditambahkan?")

Agar FOLIO unggul sebagai *no-login investment tracker* yang ringan namun powerful:

1. **Trailing Stop-Loss Alert**
   - Selain SL statis (misal harga turun ke Rp 8.500), user bisa set *Trailing Stop* (misal: *"Ingatkan jika turun 5% dari harga tertinggi sejak dibeli/diatur"*). Sangat berguna untuk menjaga profit saat aset sedang uptrend.
2. **One-Tap Backup & Restore (JSON Terenkripsi / Plain) + Auto-Reminder Backup**
   - Karena **tanpa login**, risiko terbesar adalah HP hilang/ganti HP. Tambahkan reminder berkala (misal sebulan sekali) untuk export file `.folio.json` ke Google Drive/iCloud/penyimpanan lokal (menggunakan OS Share Sheet, tanpa perlu integrasi OAuth berat).
3. **Home Screen Widget (Android AppWidget / iOS WidgetKit)**
   - Menampilkan total nilai portofolio & P&L hari ini secara ringkas di layar utama HP tanpa harus membuka aplikasi.
4. **Simulasi "What-If" & Average Down Calculator**
   - Fitur kalkulator ringan di halaman `AssetDetail`: *"Jika saya beli lagi X lembar di harga sekarang, berapa average buy price baru saya?"* — sangat sering dipakai investor ritel.
5. **Privacy Mode (Blur Nominal / Hide Balance)**
   - Satu ketukan ikon mata di `HomeScreen` untuk menyembunyikan angka rupiah/dolar (hanya menampilkan `%` perubahan) saat membuka app di tempat umum.
6. **Market Hours & Holiday Awareness (WIB / EST / 24-7)**
   - Mencegah alert palsu atau polling sia-sia saat IDX tutup (Sabtu/Minggu/hari libur bursa) sambil tetap membiarkan Kripto berjalan 24/7.
7. **Alert Cooldown & Snooze**
   - Saat Stop-Loss atau Trigger tersentuh, beri tombol aksi di notifikasi: *"Tandai Sudah Eksekusi"*, *"Snooze 1 Jam"*, atau *"Nonaktifkan Rule"* agar user tidak terkena spam notifikasi setiap menit.

---

## 3. Roadmap Pengembangan (Phased Milestones)

### Phase 1: Foundation & Local-First Core (Minggu 1–2)
- Setup project Flutter dengan arsitektur feature-first yang ramping.
- Implementasi skema SQLite (Drift): `portfolios`, `assets`, `transactions`, `alert_rules`, `price_cache`, `notifications_log`.
- Implementasi **No-Login Onboarding** (Splash → Pilih Tujuan Investasi → Langsung masuk Home; opsi tambah aset pertama atau lihat mode demo).
- Implementasi Design System dari `design-prototype/src/index.css` & `FolioPrimitives.tsx` (warna `#3B5BFF`, `Plus Jakarta Sans`, `tabular-nums`, Dark/Light mode).
- CRUD Portofolio, Aset, dan Transaksi (`buy`, `sell`, `dividend`) dengan kalkulasi akurat *Average Buy Price*, *Unrealized P&L*, dan *Realized P&L*.

### Phase 2: Real-Time Asset Value & Charts (Minggu 3–4)
- Integrasi Market Data Adapter:
  - Kripto: Binance / CoinGecko public WebSocket & REST.
  - Saham US & IDX + Kurs USD/IDR: Yahoo Finance / lightweight market proxy worker.
  - Emas & SBN/Reksa Dana/Aset Kustom: Scraper/API ringan + input manual NAV.
- Implementasi **Live Price Stream** di foreground (flash animation up/down) + status badge (`live`, `delayed`, `closed`, `offline`).
- Implementasi chart ringan via `CustomPainter` (Sparkline & Interactive Performance Chart dengan scrub gesture & benchmark comparison IHSG/S&P 500).

### Phase 3: Trigger, Stop-Loss & Take-Profit Engine (Minggu 5–6)
- Rule builder UI untuk:
  - `price_above`, `price_below`, `pct_change`
  - `take_profit` & `stop_loss` (input by harga absolut atau `%` dari `avgBuyPrice`)
  - `trailing_stop` (opsional lanjutan)
- Implementasi **Local Evaluator** (foreground stream + `WorkManager` periodic 15 menit).
- Implementasi **Lightweight Anonymous Push Relay** (Cloudflare Worker / Go service + FCM) untuk mengirim push notification real-time menggunakan `device_token` anonim (tanpa data portofolio sensitif, hanya pair `ticker + condition + target`).
- Quiet Hours, Cooldown, & Notification History log.

### Phase 4: Polish, Backup, & APK Optimization (Minggu 7–8)
- Export/Import Backup `.json` & Import `.csv`.
- Privacy Mode (hide balance), Biometric/PIN App Lock lokal.
- Home Screen Widget ringan (opsional v1.0 / v1.1).
- Profiling ukuran APK (`--split-per-abi`, R8 shrinker, tree-shake icons), memory leak check, dan battery drain test.
- Release Candidate APK (< 20 MB) & internal testing.
