import React from 'react';
import { Play } from 'lucide-react';
import {
  AssetAvatar,
  EmptyStateCard,
  FolioButton,
  PriceTickerChip,
  SkeletonDashboard,
  StatusBadge,
} from '../ui/FolioPrimitives';

export function DesignSystemView({
  onRunFlow,
}: {
  onRunFlow: (flow: 'onboarding' | 'import' | 'alert') => void;
}) {
  const colorTokens = [
    { name: 'Primary / Brand', hex: '#3B5BFF', role: 'Aksi utama, fokus, indikator aktif' },
    { name: 'Positive / Naik', hex: '#12B76A', role: 'Untung, naik (+ ▲), status Live' },
    { name: 'Negative / Turun', hex: '#F04438', role: 'Rugi, turun (− ▼), error, stop-loss' },
    { name: 'Warning / Tertunda', hex: '#F79009', role: 'Data tertunda 15 mnt, konsentrasi' },
    { name: 'Surface Light', hex: '#FFFFFF', role: 'Kartu bertingkat di atas #F8FAFC' },
    { name: 'Surface Dark', hex: '#131A29', role: 'Kartu bertingkat di atas #0B0F19' },
  ];

  return (
    <div className="max-w-6xl mx-auto p-6 space-y-8">
      {/* Cover */}
      <div className="rounded-[24px] p-6 bg-gradient-to-br from-[#3B5BFF] to-[#1E3299] text-white flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div className="space-y-2 max-w-xl">
          <span className="px-3 py-1 rounded-full bg-white/15 text-xs font-bold">
            Figma Design System & Handoff Spec · v1.0
          </span>
          <h1 className="text-2xl md:text-3xl font-extrabold tracking-tight">
            FOLIO — Cross-Platform Portfolio Tracker
          </h1>
          <p className="text-sm text-white/85 leading-relaxed">
            Sistem desain modular dengan Figma Variables (Light & Dark), tipografi tabular-nums,
            grid 4pt/8pt, serta 15 layar mobile (390×844) + Tablet/Web Dashboard.
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          <button
            type="button"
            onClick={() => onRunFlow('onboarding')}
            className="px-4 py-2.5 rounded-2xl bg-white text-[#3B5BFF] text-xs font-bold flex items-center gap-1.5 shadow-sm"
          >
            <Play className="w-3.5 h-3.5" />
            Flow 1: Onboarding → Aset Pertama
          </button>
          <button
            type="button"
            onClick={() => onRunFlow('import')}
            className="px-4 py-2.5 rounded-2xl bg-white/15 hover:bg-white/25 text-white text-xs font-bold flex items-center gap-1.5"
          >
            <Play className="w-3.5 h-3.5" />
            Flow 2: Impor CSV → Portofolio
          </button>
          <button
            type="button"
            onClick={() => onRunFlow('alert')}
            className="px-4 py-2.5 rounded-2xl bg-white/15 hover:bg-white/25 text-white text-xs font-bold flex items-center gap-1.5"
          >
            <Play className="w-3.5 h-3.5" />
            Flow 3: Buat Alert dari Detail Aset
          </button>
        </div>
      </div>

      {/* Foundations */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="rounded-[20px] p-5 bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-800 space-y-4">
          <h2 className="text-base font-extrabold text-slate-900 dark:text-white">
            1. Foundations — Warna & Variables
          </h2>
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            {colorTokens.map((t) => (
              <div
                key={t.name}
                className="p-3 rounded-2xl border border-slate-100 dark:border-slate-800 flex items-center gap-3"
              >
                <div
                  className="w-10 h-10 rounded-xl shrink-0 border border-black/10"
                  style={{ backgroundColor: t.hex }}
                />
                <div className="min-w-0">
                  <div className="text-xs font-bold text-slate-900 dark:text-white truncate">
                    {t.name}
                  </div>
                  <div className="text-[11px] font-mono text-slate-400">{t.hex}</div>
                  <div className="text-[10px] text-slate-500 truncate">{t.role}</div>
                </div>
              </div>
            ))}
          </div>
        </div>

        <div className="rounded-[20px] p-5 bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-800 space-y-4">
          <h2 className="text-base font-extrabold text-slate-900 dark:text-white">
            2. Foundations — Tipografi & Tabular Figures
          </h2>
          <div className="space-y-3 text-slate-900 dark:text-white">
            <div className="flex items-baseline justify-between border-b border-slate-100 dark:border-slate-800 pb-2">
              <span className="text-[32px] font-extrabold tabular-nums leading-none">
                Rp 284.520.000
              </span>
              <span className="text-[11px] text-slate-400 font-mono">Display 32 / tnum</span>
            </div>
            <div className="flex items-baseline justify-between border-b border-slate-100 dark:border-slate-800 pb-2">
              <span className="text-[20px] font-extrabold">Detail Portofolio</span>
              <span className="text-[11px] text-slate-400 font-mono">Title 20 / ExtraBold</span>
            </div>
            <div className="flex items-baseline justify-between border-b border-slate-100 dark:border-slate-800 pb-2">
              <span className="text-sm font-medium">
                Nilai aset bergerak live dengan animasi flash ≤600ms.
              </span>
              <span className="text-[11px] text-slate-400 font-mono">Body 14</span>
            </div>
            <div className="flex items-baseline justify-between">
              <span className="text-xs text-slate-500">
                Caption 12 · Grid 4pt/8pt · Margin 20px · Radius 16–20px · Target Sentuh ≥44px
              </span>
            </div>
          </div>
        </div>
      </div>

      {/* Components & Variants */}
      <div className="rounded-[20px] p-5 bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-800 space-y-5">
        <h2 className="text-base font-extrabold text-slate-900 dark:text-white">
          3. Component Variants & States
        </h2>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-5">
          <div className="space-y-3">
            <div className="text-xs font-bold text-slate-500 uppercase tracking-wider">
              Price Ticker & Status Badges
            </div>
            <div className="flex flex-wrap gap-2">
              <PriceTickerChip pct={2.45} tickDirection="up" />
              <PriceTickerChip pct={-1.32} tickDirection="down" />
              <PriceTickerChip pct={0} />
            </div>
            <div className="flex flex-wrap gap-2">
              <StatusBadge status="live" />
              <StatusBadge status="delayed" />
              <StatusBadge status="offline" />
              <StatusBadge status="closed" />
            </div>
            <div className="flex gap-2 pt-1">
              <AssetAvatar ticker="BBCA" category="Saham IDX" />
              <AssetAvatar ticker="BTC" category="Kripto" />
              <AssetAvatar ticker="NVDA" category="Saham US" />
              <AssetAvatar ticker="ANTM" category="Emas" />
            </div>
          </div>

          <div className="space-y-3">
            <div className="text-xs font-bold text-slate-500 uppercase tracking-wider">
              Buttons × States
            </div>
            <div className="flex flex-wrap gap-2">
              <FolioButton size="sm">Primary</FolioButton>
              <FolioButton size="sm" variant="secondary">
                Secondary
              </FolioButton>
              <FolioButton size="sm" variant="ghost">
                Ghost
              </FolioButton>
              <FolioButton size="sm" variant="destructive">
                Destructive
              </FolioButton>
            </div>
            <div className="flex flex-wrap gap-2">
              <FolioButton size="sm" loading>
                Loading
              </FolioButton>
              <FolioButton size="sm" disabled>
                Disabled
              </FolioButton>
            </div>
          </div>

          <div className="space-y-2">
            <div className="text-xs font-bold text-slate-500 uppercase tracking-wider">
              Empty & Error States
            </div>
            <EmptyStateCard
              variant="empty"
              title="Belum ada aset"
              description="Ajakan aksi jelas dengan target sentuh ≥44px."
              actionLabel="Tambah Aset"
              onAction={() => {}}
            />
          </div>
        </div>
      </div>

      {/* Handoff Notes */}
      <div className="rounded-[20px] p-5 bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-800 space-y-4">
        <h2 className="text-base font-extrabold text-slate-900 dark:text-white">
          4. Handoff Notes — Keputusan Desain & Alasan UX
        </h2>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4 text-xs text-slate-600 dark:text-slate-300 leading-relaxed">
          <div className="p-4 rounded-2xl bg-slate-50 dark:bg-slate-900/50 space-y-1.5">
            <div className="font-bold text-slate-900 dark:text-white">
              Hierarki & Kecepatan Scan (&lt; 2 Detik)
            </div>
            <p>
              Nilai total portofolio menggunakan Display 28–32px + <code>tabular-nums</code> agar
              angka tidak bergeser horizontal saat update live. Perubahan hari ini selalu disertai
              ikon ▲/▼ dan tanda +/− (tidak hanya warna) untuk memenuhi aksesibilitas WCAG AA.
            </p>
          </div>
          <div className="p-4 rounded-2xl bg-slate-50 dark:bg-slate-900/50 space-y-1.5">
            <div className="font-bold text-slate-900 dark:text-white">
              Input Portofolio ≤ 3 Ketukan
            </div>
            <p>
              Di Langkah 1 Tambah Aset, chip aset populer (BBCA, BBRI, BTC, Emas, NVDA) langsung
              mengisi harga pasar & satuan otomatis. Aset Kustom tersedia jika ticker tidak ada.
            </p>
          </div>
          <div className="p-4 rounded-2xl bg-slate-50 dark:bg-slate-900/50 space-y-1.5">
            <div className="font-bold text-slate-900 dark:text-white">
              Transparansi Status Data & Privasi
            </div>
            <p>
              Badge status koneksi (Live / Tertunda 15 mnt / Offline / Pasar tutup) ditempatkan
              tepat di kartu hero. Fitur "Sembunyikan saldo" (ikon mata) melindungi privasi pengguna
              saat membuka aplikasi di ruang publik.
            </p>
          </div>
          <div className="p-4 rounded-2xl bg-slate-50 dark:bg-slate-900/50 space-y-1.5">
            <div className="font-bold text-slate-900 dark:text-white">
              Motion & Haptic Guidelines
            </div>
            <p>
              Flash hijau/merah pada ticker dibatasi 550ms (≤600ms) dan menghormati preferensi{' '}
              <code>prefers-reduced-motion</code>. Haptic feedback (success cue) dipicu saat aset
              berhasil ditambahkan atau alert tercipta.
            </p>
          </div>
        </div>
      </div>

      {/* Skeleton Preview */}
      <div className="rounded-[20px] p-5 bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-800 space-y-3">
        <div className="text-xs font-bold text-slate-500 uppercase tracking-wider">
          Loading Skeleton State Preview
        </div>
        <div className="max-w-sm">
          <SkeletonDashboard />
        </div>
      </div>
    </div>
  );
}
