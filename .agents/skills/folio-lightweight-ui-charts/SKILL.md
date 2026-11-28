---
name: folio-lightweight-ui-charts
description: Translate the FOLIO Figma Make design system into lightweight Flutter widgets and CustomPainter sparklines/charts with 60fps performance and minimal bundle size.
---

# FOLIO Lightweight UI & Custom Charts Skill

Gunakan skill ini saat mengimplementasikan UI mobile berdasarkan referensi di `design-prototype/src/` agar visual tetap identik namun sangat ringan.

## Design System Tokens (Referensi: `design-prototype/src/index.css`)
- **Primary Brand Color**: `#3B5BFF`
- **Semantic Colors**:
  - Positive / Profit / Flash-Up: `#12B76A`
  - Negative / Loss / Flash-Down: `#F04438`
  - Warning / Pending: `#F79009`
  - Light Background: `#FFFFFF` / Surface `#F8FAFC`
  - Dark Background: `#0B0F19` / Card `#131A29`
- **Typography**:
  - Font: `Plus Jakarta Sans` (sertakan hanya weight `400, 500, 600, 700, 800` untuk menghemat ukuran APK).
  - **Wajib** gunakan `fontFeatures: [FontFeature.tabularFigures()]` (`tabular-nums`) untuk semua angka harga, persentase, dan nilai portofolio agar angka tidak bergeser saat live tick.

## CustomPainter Charts (Tanpa Library Chart Berat)
1. **Sparkline Widget**:
   - Gunakan `CustomPainter` ringan dengan `Path` sederhana + gradient fill tipis di bawah garis.
   - Set `shouldRepaint` hanya return `true` jika list data atau warna berubah.
2. **Interactive Performance Chart**:
   - Gambar garis performa portofolio + garis benchmark putus-putus (IHSG / S&P 500) menggunakan `CustomPainter`.
   - Tambahkan `GestureDetector` (`onHorizontalDragUpdate`, `onTapDown`) untuk scrub crosshair dan menampilkan nilai pada titik waktu tertentu.
3. **Allocation Donut Chart**:
   - Gambar dengan `canvas.drawArc` dan `StrokeCap.round`, jauh lebih ringan daripada library chart pihak ketiga.

## Optimasi Rendering List
- Gunakan `ListView.builder` dengan `itemExtent` jika tinggi item seragam.
- Hormati `MediaQuery.disableAnimations` (`prefers-reduced-motion`) untuk animasi flash tick.
