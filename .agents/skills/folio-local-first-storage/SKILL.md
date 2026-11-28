---
name: folio-local-first-storage
description: Implement local-first SQLite (Drift) storage, zero-login anonymous device identity, optional Biometric/PIN app lock, and JSON/CSV backup & import for FOLIO.
---

# FOLIO Local-First Storage & Zero-Login Skill

Gunakan skill ini saat mengimplementasikan layer penyimpanan lokal, onboarding tanpa login, keamanan lokal, dan fitur backup/restore.

## Aturan Wajib (Zero-Login)
1. **Jangan pernah membuat flow login, register, atau OAuth wajib.**
2. Saat pertama kali app dijalankan:
   - Generate `device_uuid` (UUID v4) dan simpan di `flutter_secure_storage`.
   - Setelah onboarding singkat (`Splash` -> `Goal Picker`), langsung arahkan user ke `HomeScreen`.
3. **Biometric / PIN App Lock** bersifat **opsional** di menu `Settings` menggunakan `local_auth` + hash PIN lokal di `flutter_secure_storage`.

## Skema Database (Drift / SQLite)
Implementasikan tabel berikut sesuai `docs/SYSTEM_DESIGN.md`:
- `portfolios`: `id`, `name`, `description`, `color_hex`, `created_at`
- `assets`: `id`, `portfolio_id`, `ticker`, `name`, `category`, `sector`, `platform`, `qty`, `unit`, `avg_buy_price`, `currency`, `is_custom`, `realized_pl`, `dividend_received`, `updated_at`
- `transactions`: `id`, `asset_id`, `type` (`buy` | `sell` | `dividend`), `qty`, `price`, `tx_date`, `platform`, `note`
- `alert_rules`: `id`, `asset_id`, `ticker`, `type`, `target_value`, `reference_peak`, `unit_label`, `channel_push`, `active`, `triggered`, `cooldown_until`
- `price_cache`: `ticker`, `current_price`, `prev_close_price`, `currency`, `status`, `sparkline_json`, `last_updated`
- `notifications_log`: `id`, `title`, `body`, `type`, `is_read`, `created_at`

## Kalkulasi P&L & Average Price
- Saat transaksi `buy`:
  - `newAvg = ((oldQty * oldAvg) + (buyQty * buyPrice)) / (oldQty + buyQty)`
  - `newQty = oldQty + buyQty`
- Saat transaksi `sell`:
  - `realizedPL += (sellPrice - oldAvg) * sellQty`
  - `newQty = max(0, oldQty - sellQty)` (`avgBuyPrice` tidak berubah saat jual)
- Saat transaksi `dividend`:
  - `dividendReceived += qty * price`

## Backup & Import
- **Export JSON**: Serialize seluruh tabel ke format `.folio.json` (sertakan `schemaVersion` untuk kompatibilitas migrasi ke depan) dan bagikan via OS Share Sheet (`share_plus`).
- **Import CSV**: Parse CSV transaksi (`date,ticker,category,type,qty,price,currency,platform,note`) dengan validasi baris dan preview sebelum commit ke SQLite.
