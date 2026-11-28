---
name: folio-alert-sl-tp-engine
description: Implement Trigger, Stop-Loss (SL), Take-Profit (TP), Trailing Stop, and % Change alert evaluation with Quiet Hours, cooldown anti-spam, and hybrid Local + Anonymous FCM Push notifications.
---

# FOLIO Trigger, Stop-Loss & Take-Profit Alert Skill

Gunakan skill ini saat mengimplementasikan logika notifikasi harga, Stop-Loss, Take-Profit, dan sinkronisasi push anonim.

## Jenis Rule yang Didukung
1. `price_above`: Memicu saat `currentPrice >= targetValue`.
2. `price_below`: Memicu saat `currentPrice <= targetValue`.
3. `pct_change`: Memicu saat `abs((currentPrice - prevClose) / prevClose * 100) >= targetValue`.
4. `take_profit`:
   - User dapat memasukkan target harga langsung **atau** persentase profit dari `avgBuyPrice` (konversi: `target = avgBuyPrice * (1 + pct/100)`).
   - Memicu saat `currentPrice >= target`.
5. `stop_loss`:
   - User dapat memasukkan harga batas rugi **atau** persentase rugi maksimal dari `avgBuyPrice` (konversi: `target = avgBuyPrice * (1 - pct/100)`).
   - Memicu saat `currentPrice <= target`.
6. `trailing_stop`:
   - Update `reference_peak = max(reference_peak, currentPrice)` setiap ada harga baru.
   - Memicu saat `currentPrice <= reference_peak * (1 - trailPct/100)`.

## Aturan Anti-Spam, Cooldown & Quiet Hours
- **Cooldown**: Setelah rule terpicu (`triggered = true`), set `cooldown_until = now + 4 hours` (atau nonaktifkan rule satu kali pakai untuk SL/TP kecuali user mengaktifkan ulang).
- **Quiet Hours**: Jika waktu lokal berada dalam rentang Quiet Hours (default `22:00–06:00`), tunda notifikasi non-kritis. Beri opsi agar **Stop-Loss** tetap bisa menembus Quiet Hours (*Urgent Override*).
- **Aksi Notifikasi**: Sertakan action button di `flutter_local_notifications`: `"Snooze 1 Jam"` dan `"Matikan Alert"`.

## Hybrid Delivery (Hemat Baterai & Reliabel)
- **Foreground**: Evaluasi langsung di client dari stream harga aktif (`< 1 detik`).
- **Background (App Ditutup)**:
  - **Jalur Utama**: Sync rule aktif ke relay server menggunakan `device_token` FCM anonim **tanpa mengirim jumlah unit atau nilai uang user**. Server relay memicu FCM high-priority push saat target tersentuh.
  - **Fallback Lokal**: Daftarkan `WorkManager` periodic task (interval 15 menit) untuk mengecek rule jika user menonaktifkan push relay.
