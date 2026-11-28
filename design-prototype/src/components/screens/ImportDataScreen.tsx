import React, { useState } from 'react';
import {
  Camera,
  CheckCircle2,
  ChevronLeft,
  FileSpreadsheet,
  Link2,
  Loader2,
  ShieldCheck,
} from 'lucide-react';
import { Asset } from '../../types/folio';
import { formatMoney } from '../../utils/format';
import { FolioButton } from '../ui/FolioPrimitives';

const SAMPLE_PARSED: Asset[] = [
  {
    id: 'imp-bbri',
    portfolioId: 'long-term',
    ticker: 'BBRI',
    name: 'Bank Rakyat Indonesia Tbk',
    category: 'Saham IDX',
    sector: 'Perbankan',
    platform: 'Stockbit',
    qty: 2000,
    unit: 'lembar',
    avgBuyPrice: 4320,
    currentPrice: 4480,
    prevClosePrice: 4410,
    currency: 'IDR',
    lastUpdated: 'Baru diimpor',
    history: [4250, 4290, 4340, 4380, 4410, 4440, 4480],
    transactions: [
      {
        id: 'tx-imp-1',
        type: 'buy',
        qty: 2000,
        price: 4320,
        date: 'Impor CSV',
        platform: 'Stockbit',
      },
    ],
    realizedPL: 0,
    dividendReceived: 0,
  },
  {
    id: 'imp-bmri',
    portfolioId: 'long-term',
    ticker: 'BMRI',
    name: 'Bank Mandiri Tbk',
    category: 'Saham IDX',
    sector: 'Perbankan',
    platform: 'Stockbit',
    qty: 1000,
    unit: 'lembar',
    avgBuyPrice: 5900,
    currentPrice: 6150,
    prevClosePrice: 6100,
    currency: 'IDR',
    lastUpdated: 'Baru diimpor',
    history: [5880, 5940, 6010, 6050, 6100, 6120, 6150],
    transactions: [
      {
        id: 'tx-imp-2',
        type: 'buy',
        qty: 1000,
        price: 5900,
        date: 'Impor CSV',
        platform: 'Stockbit',
      },
    ],
    realizedPL: 0,
    dividendReceived: 0,
  },
];

export function ImportDataScreen({
  onBack,
  onImportComplete,
}: {
  onBack: () => void;
  onImportComplete: (imported: Asset[]) => void;
}) {
  const [method, setMethod] = useState<'csv' | 'ocr' | 'api'>('csv');
  const [stage, setStage] = useState<'pick' | 'processing' | 'review' | 'done'>('pick');
  const [progress, setProgress] = useState(0);

  const startImport = (selected: 'csv' | 'ocr' | 'api') => {
    setMethod(selected);
    setStage('processing');
    setProgress(25);
    setTimeout(() => setProgress(70), 350);
    setTimeout(() => {
      setProgress(100);
      setStage('review');
    }, 850);
  };

  const confirmImport = () => {
    onImportComplete(SAMPLE_PARSED);
    setStage('done');
  };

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
        <div className="text-sm font-extrabold text-slate-900 dark:text-white">Impor Data</div>
        <div className="w-9" />
      </div>

      {stage === 'pick' && (
        <div className="space-y-3">
          <p className="text-xs text-slate-500 dark:text-slate-400">
            Masukkan banyak aset sekaligus tanpa input manual satu per satu.
          </p>

          <button
            type="button"
            onClick={() => startImport('csv')}
            className="w-full text-left p-4 rounded-[20px] bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-800 hover:border-[#3B5BFF] flex items-start gap-3.5"
          >
            <div className="w-11 h-11 rounded-2xl bg-[#3B5BFF]/10 text-[#3B5BFF] flex items-center justify-center shrink-0">
              <FileSpreadsheet className="w-5 h-5" />
            </div>
            <div>
              <div className="text-sm font-bold text-slate-900 dark:text-white">
                Unggah CSV / Excel
              </div>
              <div className="text-xs text-slate-500 dark:text-slate-400 mt-0.5">
                Mendukung format laporan Stockbit, IPOT, Ajaib, Bibit, & template FOLIO.
              </div>
            </div>
          </button>

          <button
            type="button"
            onClick={() => startImport('ocr')}
            className="w-full text-left p-4 rounded-[20px] bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-800 hover:border-[#3B5BFF] flex items-start gap-3.5"
          >
            <div className="w-11 h-11 rounded-2xl bg-[#12B76A]/10 text-[#12B76A] flex items-center justify-center shrink-0">
              <Camera className="w-5 h-5" />
            </div>
            <div>
              <div className="text-sm font-bold text-slate-900 dark:text-white">
                Scan Screenshot Portofolio (OCR)
              </div>
              <div className="text-xs text-slate-500 dark:text-slate-400 mt-0.5">
                Ambil atau unggah tangkapan layar aplikasi broker; AI membaca ticker & jumlah otomatis.
              </div>
            </div>
          </button>

          <button
            type="button"
            onClick={() => startImport('api')}
            className="w-full text-left p-4 rounded-[20px] bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-800 hover:border-[#3B5BFF] flex items-start gap-3.5"
          >
            <div className="w-11 h-11 rounded-2xl bg-[#7A5AF8]/10 text-[#7A5AF8] flex items-center justify-center shrink-0">
              <Link2 className="w-5 h-5" />
            </div>
            <div>
              <div className="text-sm font-bold text-slate-900 dark:text-white">
                Sambungkan Akun Broker / Exchange
              </div>
              <div className="text-xs text-slate-500 dark:text-slate-400 mt-0.5">
                Koneksi API read-only (hanya baca, tidak bisa melakukan transaksi).
              </div>
              <span className="inline-block mt-1.5 text-[10px] font-semibold px-2 py-0.5 rounded-full bg-slate-100 dark:bg-slate-800 text-slate-500">
                Pintu · Indodax · Binance · Pluang (Beta)
              </span>
            </div>
          </button>

          <div className="p-3.5 rounded-2xl bg-slate-100 dark:bg-slate-800/60 flex items-center gap-2.5 text-[11px] text-slate-600 dark:text-slate-300">
            <ShieldCheck className="w-4 h-4 text-[#12B76A] shrink-0" />
            <span>File diproses terenkripsi & tidak disimpan di pihak ketiga.</span>
          </div>
        </div>
      )}

      {stage === 'processing' && (
        <div className="py-16 text-center space-y-4">
          <Loader2 className="w-10 h-10 text-[#3B5BFF] animate-spin mx-auto" />
          <div className="space-y-1">
            <div className="text-sm font-bold text-slate-900 dark:text-white">
              {method === 'csv'
                ? 'Membaca file CSV...'
                : method === 'ocr'
                  ? 'Mengekstrak teks dari screenshot...'
                  : 'Menghubungkan API Read-Only...'}
            </div>
            <div className="text-xs text-slate-400">Memvalidasi ticker & harga rata-rata</div>
          </div>
          <div className="w-56 h-2 rounded-full bg-slate-200 dark:bg-slate-800 mx-auto overflow-hidden">
            <div
              className="h-full bg-[#3B5BFF] transition-all duration-300"
              style={{ width: `${progress}%` }}
            />
          </div>
        </div>
      )}

      {stage === 'review' && (
        <div className="space-y-4">
          <div className="p-3.5 rounded-2xl bg-[#12B76A]/10 text-[#027A48] dark:text-[#6CE9A6] text-xs font-semibold">
            Ditemukan {SAMPLE_PARSED.length} aset siap diimpor ke portofolio Jangka Panjang.
          </div>

          <div className="space-y-2">
            {SAMPLE_PARSED.map((item) => (
              <div
                key={item.id}
                className="p-3.5 rounded-2xl bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-800 flex items-center justify-between"
              >
                <div>
                  <div className="text-sm font-bold text-slate-900 dark:text-white">
                    {item.ticker}
                  </div>
                  <div className="text-[11px] text-slate-400">
                    {item.qty} {item.unit} · Avg {formatMoney(item.avgBuyPrice, item.currency)}
                  </div>
                </div>
                <div className="text-right">
                  <div className="text-xs font-bold text-slate-900 dark:text-white tabular-nums">
                    {formatMoney(item.qty * item.currentPrice, item.currency)}
                  </div>
                  <span className="text-[10px] text-[#12B76A] font-semibold">Valid ✓</span>
                </div>
              </div>
            ))}
          </div>

          <FolioButton fullWidth size="lg" onClick={confirmImport}>
            Tambahkan ke Portofolio
          </FolioButton>
        </div>
      )}

      {stage === 'done' && (
        <div className="py-12 text-center space-y-4">
          <div className="w-14 h-14 rounded-full bg-[#12B76A]/15 text-[#12B76A] flex items-center justify-center mx-auto">
            <CheckCircle2 className="w-8 h-8" />
          </div>
          <div>
            <h2 className="text-lg font-extrabold text-slate-900 dark:text-white">
              Impor Berhasil!
            </h2>
            <p className="text-xs text-slate-500 mt-1">
              {SAMPLE_PARSED.length} aset telah digabungkan dan dipantau secara live.
            </p>
          </div>
          <FolioButton fullWidth size="lg" onClick={onBack}>
            Kembali ke Dashboard
          </FolioButton>
        </div>
      )}
    </div>
  );
}
