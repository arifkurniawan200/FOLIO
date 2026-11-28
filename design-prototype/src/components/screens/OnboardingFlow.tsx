import React, { useState } from 'react';
import {
  ArrowRight,
  Check,
  Fingerprint,
  KeyRound,
  Layers,
  Link2,
  Plus,
  ShieldCheck,
  TrendingUp,
  Upload,
} from 'lucide-react';
import { FolioButton } from '../ui/FolioPrimitives';

const SLIDES = [
  {
    badge: 'Satu Tempat',
    title: 'Semua asetmu dalam satu layar ringkas',
    desc: 'Pantau saham IDX, saham US, reksa dana, kripto, emas, hingga properti tanpa pindah-pindah aplikasi.',
    icon: Layers,
  },
  {
    badge: 'Real-Time',
    title: 'Nilai total & untung/rugi bergerak live',
    desc: 'Lihat pergerakan harga harian, benchmark IHSG & S&P 500, serta status koneksi pasar secara transparan.',
    icon: TrendingUp,
  },
  {
    badge: 'Kendali Penuh',
    title: 'Data aman & bukan aplikasi transaksi',
    desc: 'FOLIO adalah tracker portofolio independen. Kamu tetap bertransaksi di broker/exchange favoritmu.',
    icon: ShieldCheck,
  },
];

const GOALS = [
  { id: 'long', label: 'Jangka Panjang', sub: 'Bangun kekayaan bertahap' },
  { id: 'trade', label: 'Trading Aktif', sub: 'Pantau momentum & target' },
  { id: 'retire', label: 'Dana Pensiun', sub: 'Stabil & terukur' },
  { id: 'passive', label: 'Pendapatan Pasif', sub: 'Dividen & kupon rutin' },
];

export function SplashOnboardingScreen({
  onFinish,
}: {
  onFinish: (goal: string) => void;
}) {
  const [step, setStep] = useState(0); // 0,1,2 = slides; 3 = goal picker
  const [selectedGoal, setSelectedGoal] = useState('long');

  if (step < 3) {
    const slide = SLIDES[step];
    const Icon = slide.icon;
    return (
      <div className="h-full flex flex-col justify-between p-6 bg-white dark:bg-[#0B0F19]">
        <div className="flex items-center justify-between pt-2">
          <div className="flex items-center gap-2">
            <div className="w-8 h-8 rounded-xl bg-[#3B5BFF] flex items-center justify-center text-white font-extrabold text-sm">
              F
            </div>
            <span className="font-extrabold tracking-tight text-lg text-slate-900 dark:text-white">
              FOLIO
            </span>
          </div>
          <button
            type="button"
            onClick={() => setStep(3)}
            className="text-xs font-semibold text-slate-500 hover:text-slate-800 dark:text-slate-400 dark:hover:text-white px-2 py-1"
          >
            Lewati
          </button>
        </div>

        <div className="flex flex-col items-center text-center space-y-6 my-auto">
          <div className="w-24 h-24 rounded-[28px] bg-[#3B5BFF]/10 dark:bg-[#3B5BFF]/20 flex items-center justify-center text-[#3B5BFF] dark:text-[#849BFF]">
            <Icon className="w-11 h-11" />
          </div>
          <span className="px-3 py-1 rounded-full text-xs font-semibold bg-[#3B5BFF]/10 text-[#3B5BFF] dark:bg-[#3B5BFF]/20 dark:text-[#849BFF]">
            {slide.badge}
          </span>
          <div className="space-y-2.5 max-w-[300px]">
            <h1 className="text-2xl font-extrabold tracking-tight text-slate-900 dark:text-white leading-snug">
              {slide.title}
            </h1>
            <p className="text-sm text-slate-500 dark:text-slate-400 leading-relaxed">
              {slide.desc}
            </p>
          </div>
        </div>

        <div className="space-y-4 pb-2">
          <div className="flex items-center justify-center gap-2">
            {[0, 1, 2].map((i) => (
              <span
                key={i}
                className={`h-1.5 rounded-full transition-all ${
                  step === i ? 'w-6 bg-[#3B5BFF]' : 'w-1.5 bg-slate-200 dark:bg-slate-700'
                }`}
              />
            ))}
          </div>
          <FolioButton fullWidth size="lg" onClick={() => setStep(step + 1)}>
            <span>{step === 2 ? 'Pilih Tujuan Investasi' : 'Lanjut'}</span>
            <ArrowRight className="w-4 h-4" />
          </FolioButton>
        </div>
      </div>
    );
  }

  return (
    <div className="h-full flex flex-col justify-between p-6 bg-white dark:bg-[#0B0F19]">
      <div className="space-y-2 pt-4">
        <span className="text-xs font-semibold text-[#3B5BFF]">Langkah 1 dari 3</span>
        <h1 className="text-2xl font-extrabold text-slate-900 dark:text-white leading-tight">
          Apa fokus investasimu saat ini?
        </h1>
        <p className="text-xs text-slate-500 dark:text-slate-400">
          Kami akan menyesuaikan tampilan awal portofoliomu. Bisa diubah kapan saja.
        </p>
      </div>

      <div className="space-y-2.5 my-auto">
        {GOALS.map((g) => {
          const active = selectedGoal === g.id;
          return (
            <button
              key={g.id}
              type="button"
              onClick={() => setSelectedGoal(g.id)}
              className={`w-full text-left p-4 rounded-2xl border transition-all flex items-center justify-between ${
                active
                  ? 'border-[#3B5BFF] bg-[#3B5BFF]/6 dark:bg-[#3B5BFF]/15'
                  : 'border-slate-200 dark:border-slate-800 hover:border-slate-300 dark:hover:border-slate-700'
              }`}
            >
              <div>
                <div className="text-sm font-bold text-slate-900 dark:text-white">{g.label}</div>
                <div className="text-xs text-slate-500 dark:text-slate-400">{g.sub}</div>
              </div>
              <div
                className={`w-5 h-5 rounded-full flex items-center justify-center ${
                  active
                    ? 'bg-[#3B5BFF] text-white'
                    : 'border border-slate-300 dark:border-slate-600'
                }`}
              >
                {active && <Check className="w-3 h-3" />}
              </div>
            </button>
          );
        })}
      </div>

      <div className="pb-2">
        <FolioButton fullWidth size="lg" onClick={() => onFinish(selectedGoal)}>
          Lanjutkan
        </FolioButton>
      </div>
    </div>
  );
}

export function AuthScreen({ onAuthenticated }: { onAuthenticated: () => void }) {
  const [mode, setMode] = useState<'login' | 'biometric'>('login');
  const [email, setEmail] = useState('raka.pratama@gmail.com');
  const [pin, setPin] = useState('');

  if (mode === 'biometric') {
    return (
      <div className="h-full flex flex-col justify-between p-6 bg-white dark:bg-[#0B0F19]">
        <div className="pt-6 text-center space-y-2">
          <div className="w-12 h-12 rounded-2xl bg-[#3B5BFF]/10 text-[#3B5BFF] flex items-center justify-center mx-auto">
            <KeyRound className="w-6 h-6" />
          </div>
          <h2 className="text-xl font-extrabold text-slate-900 dark:text-white">
            Keamanan Biometrik & PIN
          </h2>
          <p className="text-xs text-slate-500 dark:text-slate-400">
            Aktifkan Face ID / Sidik Jari agar data portofoliomu tetap privat.
          </p>
        </div>

        <div className="flex flex-col items-center gap-4 my-auto">
          <button
            type="button"
            onClick={onAuthenticated}
            className="w-24 h-24 rounded-full bg-[#3B5BFF]/10 hover:bg-[#3B5BFF]/15 text-[#3B5BFF] flex items-center justify-center transition-transform active:scale-95"
          >
            <Fingerprint className="w-12 h-12" />
          </button>
          <span className="text-xs font-medium text-slate-500 dark:text-slate-400">
            Ketuk ikon untuk simulasi Face ID / Sidik Jari
          </span>

          <div className="flex items-center gap-3 mt-2">
            {[0, 1, 2, 3, 4, 5].map((i) => (
              <div
                key={i}
                className={`w-3 h-3 rounded-full ${
                  pin.length > i ? 'bg-[#3B5BFF]' : 'bg-slate-200 dark:bg-slate-700'
                }`}
              />
            ))}
          </div>
          <div className="grid grid-cols-3 gap-2 w-56 mt-2">
            {['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '⌫'].map((k, idx) =>
              k === '' ? (
                <div key={idx} />
              ) : (
                <button
                  key={idx}
                  type="button"
                  onClick={() => {
                    if (k === '⌫') setPin((p) => p.slice(0, -1));
                    else {
                      const next = pin + k;
                      setPin(next);
                      if (next.length >= 6) onAuthenticated();
                    }
                  }}
                  className="h-11 rounded-xl bg-slate-100 dark:bg-slate-800 text-slate-900 dark:text-white font-bold text-sm hover:bg-slate-200 dark:hover:bg-slate-700"
                >
                  {k}
                </button>
              )
            )}
          </div>
        </div>

        <FolioButton variant="ghost" fullWidth onClick={onAuthenticated}>
          Lewati untuk sekarang
        </FolioButton>
      </div>
    );
  }

  return (
    <div className="h-full flex flex-col justify-between p-6 bg-white dark:bg-[#0B0F19]">
      <div className="pt-4 space-y-2">
        <div className="flex items-center gap-2">
          <div className="w-7 h-7 rounded-lg bg-[#3B5BFF] flex items-center justify-center text-white font-extrabold text-xs">
            F
          </div>
          <span className="font-extrabold text-base text-slate-900 dark:text-white">FOLIO</span>
        </div>
        <h1 className="text-2xl font-extrabold text-slate-900 dark:text-white pt-2">
          Masuk atau Daftar
        </h1>
        <p className="text-xs text-slate-500 dark:text-slate-400">
          Sinkronkan portofolio di semua perangkatmu dengan enkripsi end-to-end.
        </p>
      </div>

      <div className="space-y-3 my-auto">
        <div className="space-y-1.5">
          <label className="text-xs font-semibold text-slate-700 dark:text-slate-300">Email</label>
          <input
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            className="w-full h-12 px-4 rounded-2xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-900 text-sm text-slate-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-[#3B5BFF]"
            placeholder="nama@email.com"
          />
        </div>
        <FolioButton fullWidth size="lg" onClick={() => setMode('biometric')}>
          Lanjut dengan Email
        </FolioButton>

        <div className="relative py-2 flex items-center">
          <div className="flex-grow border-t border-slate-200 dark:border-slate-800" />
          <span className="px-3 text-[11px] text-slate-400">atau</span>
          <div className="flex-grow border-t border-slate-200 dark:border-slate-800" />
        </div>

        <FolioButton variant="secondary" fullWidth onClick={() => setMode('biometric')}>
          <span className="font-bold">G</span>
          <span>Lanjutkan dengan Google</span>
        </FolioButton>
        <FolioButton variant="secondary" fullWidth onClick={() => setMode('biometric')}>
          <span className="font-bold"></span>
          <span>Lanjutkan dengan Apple</span>
        </FolioButton>
      </div>

      <p className="text-[11px] text-center text-slate-400 leading-relaxed">
        Dengan masuk, kamu menyetujui Kebijakan Privasi. FOLIO tidak pernah menjual data
        portofoliomu.
      </p>
    </div>
  );
}

export function SetupFirstPortfolioScreen({
  onSelectMethod,
}: {
  onSelectMethod: (method: 'manual' | 'import' | 'demo') => void;
}) {
  const methods = [
    {
      id: 'manual' as const,
      title: 'Tambah Aset Pertama (≤ 3 Ketukan)',
      desc: 'Cari ticker BBCA, BTC, Emas, atau buat aset kustom secara cepat.',
      badge: 'Paling Populer',
      icon: Plus,
    },
    {
      id: 'import' as const,
      title: 'Impor CSV / Screenshot Broker',
      desc: 'Unggah laporan Stockbit, Bibit, Ajaib, atau foto portofolio (OCR).',
      badge: 'Hemat Waktu',
      icon: Upload,
    },
    {
      id: 'demo' as const,
      title: 'Sambungkan Akun / Lihat Demo Live',
      desc: 'Hubungkan API read-only atau langsung jelajahi dengan data realistis.',
      badge: 'Instan',
      icon: Link2,
    },
  ];

  return (
    <div className="h-full flex flex-col justify-between p-6 bg-white dark:bg-[#0B0F19]">
      <div className="pt-4 space-y-2">
        <span className="text-xs font-semibold text-[#3B5BFF]">Langkah Terakhir</span>
        <h1 className="text-2xl font-extrabold text-slate-900 dark:text-white leading-tight">
          Mulai bangun portofoliomu
        </h1>
        <p className="text-xs text-slate-500 dark:text-slate-400">
          Pilih cara paling nyaman untuk memasukkan aset pertamamu.
        </p>
      </div>

      <div className="space-y-3 my-auto">
        {methods.map((m) => {
          const Icon = m.icon;
          return (
            <button
              key={m.id}
              type="button"
              onClick={() => onSelectMethod(m.id)}
              className="w-full text-left p-4 rounded-[20px] border border-slate-200 dark:border-slate-800 hover:border-[#3B5BFF] bg-slate-50/70 dark:bg-slate-900/60 transition-all flex items-start gap-3.5 group"
            >
              <div className="w-11 h-11 rounded-2xl bg-[#3B5BFF]/10 text-[#3B5BFF] flex items-center justify-center shrink-0 group-hover:bg-[#3B5BFF] group-hover:text-white transition-colors">
                <Icon className="w-5 h-5" />
              </div>
              <div className="flex-1 min-w-0">
                <div className="flex items-center justify-between gap-2">
                  <span className="text-sm font-bold text-slate-900 dark:text-white">
                    {m.title}
                  </span>
                </div>
                <p className="text-xs text-slate-500 dark:text-slate-400 mt-1 leading-relaxed">
                  {m.desc}
                </p>
                <span className="inline-block mt-2 text-[10px] font-semibold px-2 py-0.5 rounded-full bg-[#3B5BFF]/10 text-[#3B5BFF] dark:text-[#849BFF]">
                  {m.badge}
                </span>
              </div>
            </button>
          );
        })}
      </div>

      <div className="text-center text-[11px] text-slate-400 pb-2">
        Catatan: FOLIO hanya mencatat aset, tidak mengeksekusi transaksi jual/beli.
      </div>
    </div>
  );
}
