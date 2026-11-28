import React, { useState } from 'react';
import {
  Award,
  Bell,
  Check,
  ChevronLeft,
  ChevronRight,
  Coins,
  Crown,
  Fingerprint,
  Globe,
  Lock,
  Moon,
  RefreshCw,
  Shield,
  Sparkles,
  Sun,
  Trash2,
} from 'lucide-react';
import { ActivityNotification, Currency, ScreenId, ThemeMode } from '../../types/folio';
import { FolioButton } from '../ui/FolioPrimitives';

export function NotificationsScreen({
  notifications,
  onBack,
  onMarkAllRead,
}: {
  notifications: ActivityNotification[];
  onBack: () => void;
  onMarkAllRead: () => void;
}) {
  return (
    <div className="px-5 pt-3 pb-24 space-y-4">
      <div className="flex items-center justify-between">
        <button
          type="button"
          onClick={onBack}
          className="w-9 h-9 rounded-full bg-slate-100 dark:bg-slate-800 flex items-center justify-center text-slate-700 dark:text-slate-200"
        >
          <ChevronLeft className="w-5 h-5" />
        </button>
        <div className="text-sm font-extrabold text-slate-900 dark:text-white">
          Aktivitas & Notifikasi
        </div>
        <button
          type="button"
          onClick={onMarkAllRead}
          className="text-xs font-semibold text-[#3B5BFF]"
        >
          Tandai dibaca
        </button>
      </div>

      <div className="space-y-2.5">
        {notifications.map((n) => {
          const Icon =
            n.type === 'alert'
              ? Bell
              : n.type === 'dividend'
                ? Coins
                : n.type === 'sync'
                  ? RefreshCw
                  : Sparkles;
          return (
            <div
              key={n.id}
              className={`p-3.5 rounded-2xl border flex items-start gap-3 ${
                n.read
                  ? 'bg-white dark:bg-[#131A29] border-slate-200/80 dark:border-slate-800'
                  : 'bg-[#3B5BFF]/6 dark:bg-[#3B5BFF]/12 border-[#3B5BFF]/25'
              }`}
            >
              <div className="w-9 h-9 rounded-xl bg-[#3B5BFF]/12 text-[#3B5BFF] flex items-center justify-center shrink-0">
                <Icon className="w-4 h-4" />
              </div>
              <div className="flex-1 min-w-0">
                <div className="flex items-center justify-between gap-2">
                  <span className="text-xs font-bold text-slate-900 dark:text-white">
                    {n.title}
                  </span>
                  <span className="text-[10px] text-slate-400 shrink-0">{n.time}</span>
                </div>
                <p className="text-xs text-slate-500 dark:text-slate-400 mt-0.5 leading-relaxed">
                  {n.body}
                </p>
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
}

export function SettingsScreen({
  theme,
  onToggleTheme,
  currency,
  onToggleCurrency,
  reduceMotion,
  onToggleReduceMotion,
  onNavigate,
}: {
  theme: ThemeMode;
  onToggleTheme: () => void;
  currency: Currency;
  onToggleCurrency: () => void;
  reduceMotion: boolean;
  onToggleReduceMotion: () => void;
  onNavigate: (screen: ScreenId) => void;
}) {
  const [biometric, setBiometric] = useState(true);
  const [showPrivacyModal, setShowPrivacyModal] = useState(false);

  return (
    <div className="px-5 pt-4 pb-24 space-y-4">
      <h1 className="text-xl font-extrabold text-slate-900 dark:text-white">Profil & Pengaturan</h1>

      {/* User Card */}
      <div className="p-4 rounded-[20px] bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 flex items-center justify-between">
        <div className="flex items-center gap-3">
          <div className="w-12 h-12 rounded-2xl bg-[#3B5BFF] text-white font-extrabold flex items-center justify-center text-base">
            RP
          </div>
          <div>
            <div className="text-sm font-bold text-slate-900 dark:text-white">Raka Pratama</div>
            <div className="text-xs text-slate-400">raka.pratama@gmail.com</div>
          </div>
        </div>
        <span className="px-2.5 py-1 rounded-full bg-slate-100 dark:bg-slate-800 text-[11px] font-bold text-slate-600 dark:text-slate-300">
          Gratis
        </span>
      </div>

      {/* Upgrade Banner */}
      <button
        type="button"
        onClick={() => onNavigate('paywall')}
        className="w-full text-left p-4 rounded-[20px] bg-gradient-to-r from-[#3B5BFF] to-[#637BFF] text-white flex items-center justify-between shadow-sm"
      >
        <div className="space-y-0.5">
          <div className="flex items-center gap-1.5 text-xs font-extrabold">
            <Crown className="w-4 h-4" />
            <span>Upgrade ke FOLIO Pro</span>
          </div>
          <div className="text-[11px] text-white/85">
            Sinkronisasi otomatis, OCR unlimited & alert tanpa batas
          </div>
        </div>
        <ChevronRight className="w-5 h-5 shrink-0" />
      </button>

      {/* Preferences */}
      <div className="rounded-[20px] bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 divide-y divide-slate-100 dark:divide-slate-800">
        <button
          type="button"
          onClick={onToggleCurrency}
          className="w-full px-4 py-3.5 flex items-center justify-between text-xs"
        >
          <span className="flex items-center gap-3 font-semibold text-slate-800 dark:text-slate-200">
            <Globe className="w-4 h-4 text-[#3B5BFF]" />
            Mata Uang Utama
          </span>
          <span className="font-bold text-[#3B5BFF]">{currency} (Konversi Otomatis)</span>
        </button>

        <button
          type="button"
          onClick={onToggleTheme}
          className="w-full px-4 py-3.5 flex items-center justify-between text-xs"
        >
          <span className="flex items-center gap-3 font-semibold text-slate-800 dark:text-slate-200">
            {theme === 'dark' ? (
              <Moon className="w-4 h-4 text-[#3B5BFF]" />
            ) : (
              <Sun className="w-4 h-4 text-[#F79009]" />
            )}
            Tema Tampilan
          </span>
          <span className="font-bold text-slate-600 dark:text-slate-300 capitalize">
            {theme === 'dark' ? 'Gelap (Dark)' : 'Terang (Light)'}
          </span>
        </button>

        <button
          type="button"
          onClick={() => setBiometric((b) => !b)}
          className="w-full px-4 py-3.5 flex items-center justify-between text-xs"
        >
          <span className="flex items-center gap-3 font-semibold text-slate-800 dark:text-slate-200">
            <Fingerprint className="w-4 h-4 text-[#12B76A]" />
            Kunci Biometrik / PIN
          </span>
          <span className="font-bold text-slate-600 dark:text-slate-300">
            {biometric ? 'Aktif' : 'Nonaktif'}
          </span>
        </button>

        <button
          type="button"
          onClick={onToggleReduceMotion}
          className="w-full px-4 py-3.5 flex items-center justify-between text-xs"
        >
          <span className="flex items-center gap-3 font-semibold text-slate-800 dark:text-slate-200">
            <Sparkles className="w-4 h-4 text-[#7A5AF8]" />
            Kurangi Animasi (Reduce Motion)
          </span>
          <span className="font-bold text-slate-600 dark:text-slate-300">
            {reduceMotion ? 'Aktif' : 'Standar'}
          </span>
        </button>

        <button
          type="button"
          onClick={() => setShowPrivacyModal(true)}
          className="w-full px-4 py-3.5 flex items-center justify-between text-xs"
        >
          <span className="flex items-center gap-3 font-semibold text-slate-800 dark:text-slate-200">
            <Shield className="w-4 h-4 text-slate-500" />
            Data, Privasi & Hapus Akun
          </span>
          <ChevronRight className="w-4 h-4 text-slate-400" />
        </button>
      </div>

      <button
        type="button"
        onClick={() => onNavigate('splash')}
        className="w-full py-3 rounded-2xl bg-slate-100 dark:bg-slate-800 text-xs font-bold text-slate-600 dark:text-slate-300"
      >
        Putar Ulang Onboarding
      </button>

      {showPrivacyModal && (
        <div className="fixed inset-0 z-50 bg-black/45 flex items-end justify-center p-3">
          <div className="w-full max-w-[366px] rounded-3xl bg-white dark:bg-slate-900 p-5 space-y-3 border border-slate-200 dark:border-slate-800 shadow-2xl">
            <div className="flex items-center gap-2 text-sm font-extrabold text-slate-900 dark:text-white">
              <Lock className="w-4 h-4 text-[#3B5BFF]" />
              <span>Privasi & Kontrol Data</span>
            </div>
            <p className="text-xs text-slate-500 dark:text-slate-400 leading-relaxed">
              Data portofoliomu dienkripsi dan hanya digunakan untuk menampilkan valuasi & alert.
              FOLIO tidak menjual data ke pihak ketiga dan tidak memiliki akses transaksi broker.
            </p>
            <div className="pt-2 space-y-2">
              <FolioButton
                variant="destructive"
                fullWidth
                onClick={() => setShowPrivacyModal(false)}
              >
                <Trash2 className="w-4 h-4" />
                <span>Hapus Akun & Semua Data</span>
              </FolioButton>
              <FolioButton
                variant="secondary"
                fullWidth
                onClick={() => setShowPrivacyModal(false)}
              >
                Tutup
              </FolioButton>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

export function PaywallScreen({ onBack }: { onBack: () => void }) {
  const [billing, setBilling] = useState<'yearly' | 'monthly'>('yearly');

  const features = [
    'Portofolio tak terbatas (Gratis maks. 2)',
    'Impor OCR Screenshot & CSV tanpa batas',
    'Alert harga & target profit real-time tanpa batas',
    'Analisis pajak, dividen kalender & benchmark global',
  ];

  return (
    <div className="px-5 pt-3 pb-24 space-y-5">
      <div className="flex items-center justify-between">
        <button
          type="button"
          onClick={onBack}
          className="w-9 h-9 rounded-full bg-slate-100 dark:bg-slate-800 flex items-center justify-center text-slate-700 dark:text-slate-200"
        >
          <ChevronLeft className="w-5 h-5" />
        </button>
        <span className="text-xs font-bold text-[#3B5BFF]">FOLIO PRO</span>
        <div className="w-9" />
      </div>

      <div className="text-center space-y-2">
        <div className="w-14 h-14 rounded-2xl bg-[#3B5BFF]/12 text-[#3B5BFF] flex items-center justify-center mx-auto">
          <Award className="w-7 h-7" />
        </div>
        <h1 className="text-2xl font-extrabold text-slate-900 dark:text-white">
          Kendali Penuh Semua Asetmu
        </h1>
        <p className="text-xs text-slate-500 dark:text-slate-400">
          Coba gratis 14 hari. Batalkan kapan saja tanpa biaya tersembunyi.
        </p>
      </div>

      <div className="grid grid-cols-2 gap-2 bg-slate-100 dark:bg-slate-800 p-1 rounded-2xl">
        <button
          type="button"
          onClick={() => setBilling('yearly')}
          className={`py-2.5 rounded-xl text-xs font-bold ${
            billing === 'yearly'
              ? 'bg-white dark:bg-slate-700 text-slate-900 dark:text-white shadow-xs'
              : 'text-slate-500'
          }`}
        >
          Tahunan (Hemat 35%)
        </button>
        <button
          type="button"
          onClick={() => setBilling('monthly')}
          className={`py-2.5 rounded-xl text-xs font-bold ${
            billing === 'monthly'
              ? 'bg-white dark:bg-slate-700 text-slate-900 dark:text-white shadow-xs'
              : 'text-slate-500'
          }`}
        >
          Bulanan
        </button>
      </div>

      <div className="p-5 rounded-[20px] bg-white dark:bg-[#131A29] border-2 border-[#3B5BFF] space-y-4">
        <div className="flex items-baseline justify-between">
          <div>
            <div className="text-xs font-bold text-[#3B5BFF]">Paket Pro</div>
            <div className="text-2xl font-extrabold text-slate-900 dark:text-white tabular-nums mt-0.5">
              {billing === 'yearly' ? 'Rp 39.000' : 'Rp 59.000'}
              <span className="text-xs font-normal text-slate-400"> / bulan</span>
            </div>
          </div>
          {billing === 'yearly' && (
            <span className="px-2.5 py-1 rounded-full bg-[#12B76A]/15 text-[#12B76A] text-[11px] font-bold">
              Rp 468 rb/thn
            </span>
          )}
        </div>

        <ul className="space-y-2.5">
          {features.map((f) => (
            <li key={f} className="flex items-start gap-2.5 text-xs text-slate-700 dark:text-slate-200">
              <Check className="w-4 h-4 text-[#12B76A] shrink-0 mt-0.5" />
              <span>{f}</span>
            </li>
          ))}
        </ul>

        <FolioButton fullWidth size="lg" onClick={onBack}>
          Mulai Uji Coba Gratis 14 Hari
        </FolioButton>
      </div>
    </div>
  );
}
