import React, { useMemo, useState } from 'react';
import { CheckCircle2, ChevronLeft, Plus, Search, Sparkles } from 'lucide-react';
import { Asset, AssetCategory, CatalogAsset, Currency, Portfolio } from '../../types/folio';
import { CATALOG_ASSETS, PLATFORMS } from '../../data/mockData';
import { formatMoney } from '../../utils/format';
import { AssetAvatar, EmptyStateCard, FolioButton } from '../ui/FolioPrimitives';

const CATEGORIES: AssetCategory[] = [
  'Saham IDX',
  'Saham US',
  'Reksa Dana',
  'Kripto',
  'Emas',
  'Obligasi/SBN',
  'Deposito',
  'Properti',
  'Aset Kustom',
];

export function AddAssetScreen({
  portfolios,
  onBack,
  onAddAsset,
}: {
  portfolios: Portfolio[];
  onBack: () => void;
  onAddAsset: (asset: Asset) => void;
}) {
  const [step, setStep] = useState<1 | 2 | 3 | 4>(1);
  const [query, setQuery] = useState('');
  const [isCustom, setIsCustom] = useState(false);

  // Selected or Custom Fields
  const [ticker, setTicker] = useState('BBCA');
  const [name, setName] = useState('Bank Central Asia Tbk');
  const [category, setCategory] = useState<AssetCategory>('Saham IDX');
  const [sector, setSector] = useState('Perbankan');
  const [unit, setUnit] = useState('lembar');
  const [currency, setCurrency] = useState<Currency>('IDR');
  const [currentPrice, setCurrentPrice] = useState(10125);

  const [qty, setQty] = useState('500');
  const [avgPrice, setAvgPrice] = useState('9800');
  const [buyDate, setBuyDate] = useState('2025-02-15');
  const [platform, setPlatform] = useState('Stockbit');
  const [portfolioId, setPortfolioId] = useState(
    portfolios.find((p) => p.id !== 'all')?.id ?? 'long-term'
  );
  const [note, setNote] = useState('');

  const filteredCatalog = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return CATALOG_ASSETS;
    return CATALOG_ASSETS.filter(
      (c) =>
        c.ticker.toLowerCase().includes(q) ||
        c.name.toLowerCase().includes(q) ||
        c.category.toLowerCase().includes(q)
    );
  }, [query]);

  const selectCatalogAsset = (item: CatalogAsset) => {
    setIsCustom(false);
    setTicker(item.ticker);
    setName(item.name);
    setCategory(item.category);
    setSector(item.sector);
    setUnit(item.unit);
    setCurrency(item.currency);
    setCurrentPrice(item.defaultPrice);
    setAvgPrice(String(item.defaultPrice));
    setQty(item.unit === 'lembar' ? '500' : '1');
    setStep(2);
  };

  const startCustomAsset = () => {
    setIsCustom(true);
    setTicker(query ? query.toUpperCase().slice(0, 8) : 'KUSTOM');
    setName(query || 'Properti / Aset Kustom');
    setCategory('Aset Kustom');
    setSector('Kustom');
    setUnit('unit');
    setCurrency('IDR');
    setCurrentPrice(10000000);
    setAvgPrice('10000000');
    setQty('1');
    setStep(2);
  };

  const parsedQty = Math.max(0.0001, parseFloat(qty) || 0);
  const parsedAvg = Math.max(0, parseFloat(avgPrice) || 0);
  const totalCost = parsedQty * parsedAvg;
  const marketValue = parsedQty * (isCustom ? parsedAvg : currentPrice);

  const handleConfirm = () => {
    const newAsset: Asset = {
      id: `asset-${Date.now()}`,
      portfolioId,
      ticker: ticker.toUpperCase(),
      name,
      category,
      sector,
      platform,
      qty: parsedQty,
      unit,
      avgBuyPrice: parsedAvg,
      currentPrice: isCustom ? parsedAvg : currentPrice,
      prevClosePrice: isCustom ? parsedAvg : currentPrice * 0.992,
      currency,
      isCustom,
      lastUpdated: isCustom ? 'Pembaruan manual' : 'Baru saja',
      history: Array.from({ length: 10 }, (_, i) =>
        (isCustom ? parsedAvg : currentPrice) * (0.95 + i * 0.0055)
      ),
      transactions: [
        {
          id: `tx-${Date.now()}`,
          type: 'buy',
          qty: parsedQty,
          price: parsedAvg,
          date: buyDate,
          platform,
          note: note || undefined,
        },
      ],
      realizedPL: 0,
      dividendReceived: 0,
    };
    onAddAsset(newAsset);
    setStep(4);
  };

  return (
    <div className="px-5 pt-3 pb-24 space-y-4">
      {/* Header */}
      <div className="flex items-center justify-between">
        <button
          type="button"
          onClick={() => (step > 1 && step < 4 ? setStep((s) => (s - 1) as 1 | 2 | 3) : onBack())}
          className="w-9 h-9 rounded-full bg-slate-100 dark:bg-slate-800 flex items-center justify-center text-slate-700 dark:text-slate-200"
        >
          <ChevronLeft className="w-5 h-5" />
        </button>
        <div className="text-center">
          <div className="text-sm font-extrabold text-slate-900 dark:text-white">Tambah Aset</div>
          <div className="text-[11px] text-slate-400">Langkah {step} dari 4</div>
        </div>
        <div className="w-9" />
      </div>

      {/* Step Indicator */}
      <div className="grid grid-cols-4 gap-1.5">
        {[1, 2, 3, 4].map((s) => (
          <div
            key={s}
            className={`h-1.5 rounded-full transition-colors ${
              step >= s ? 'bg-[#3B5BFF]' : 'bg-slate-200 dark:bg-slate-800'
            }`}
          />
        ))}
      </div>

      {step === 1 && (
        <div className="space-y-4">
          <div className="relative">
            <Search className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Cari ticker (BBCA, BTC, NVDA, Emas)..."
              className="w-full h-12 pl-10 pr-4 rounded-2xl bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-700 text-sm text-slate-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-[#3B5BFF]"
            />
          </div>

          {!query && (
            <div className="space-y-2">
              <div className="text-xs font-bold text-slate-500 dark:text-slate-400">
                Aset Populer (Ketuk untuk langsung isi)
              </div>
              <div className="flex flex-wrap gap-2">
                {CATALOG_ASSETS.filter((c) => c.popular).map((c) => (
                  <button
                    key={c.ticker}
                    type="button"
                    onClick={() => selectCatalogAsset(c)}
                    className="px-3 py-2 rounded-xl bg-[#3B5BFF]/8 hover:bg-[#3B5BFF]/15 text-[#3B5BFF] dark:text-[#849BFF] text-xs font-bold transition-colors"
                  >
                    + {c.ticker}
                  </button>
                ))}
              </div>
            </div>
          )}

          <div className="space-y-2">
            {filteredCatalog.length === 0 ? (
              <EmptyStateCard
                variant="search"
                title="Ticker tidak ditemukan"
                description="Aset belum ada di katalog? Kamu tetap bisa mencatatnya sebagai Aset Kustom."
                actionLabel="Buat Aset Kustom"
                onAction={startCustomAsset}
              />
            ) : (
              filteredCatalog.map((item) => (
                <button
                  key={item.ticker}
                  type="button"
                  onClick={() => selectCatalogAsset(item)}
                  className="w-full text-left p-3 rounded-2xl bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 hover:border-[#3B5BFF] flex items-center justify-between gap-3"
                >
                  <div className="flex items-center gap-3 min-w-0">
                    <AssetAvatar ticker={item.ticker} category={item.category} size="sm" />
                    <div className="min-w-0">
                      <div className="text-sm font-bold text-slate-900 dark:text-white truncate">
                        {item.ticker}
                      </div>
                      <div className="text-[11px] text-slate-500 truncate">{item.name}</div>
                    </div>
                  </div>
                  <div className="text-right shrink-0">
                    <div className="text-xs font-bold text-slate-900 dark:text-white tabular-nums">
                      {formatMoney(item.defaultPrice, item.currency)}
                    </div>
                    <div className="text-[10px] text-slate-400">{item.category}</div>
                  </div>
                </button>
              ))
            )}
          </div>

          <button
            type="button"
            onClick={startCustomAsset}
            className="w-full p-3.5 rounded-2xl border border-dashed border-[#3B5BFF]/50 text-[#3B5BFF] dark:text-[#849BFF] text-xs font-bold flex items-center justify-center gap-2 hover:bg-[#3B5BFF]/5"
          >
            <Plus className="w-4 h-4" />
            <span>Input Aset Kustom (Properti, Koleksi, Piutang, dll.)</span>
          </button>
        </div>
      )}

      {step === 2 && (
        <div className="space-y-3">
          <div className="p-3.5 rounded-2xl bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-800 flex items-center gap-3">
            <AssetAvatar ticker={ticker} category={category} />
            <div className="flex-1 min-w-0">
              {isCustom ? (
                <input
                  type="text"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  className="w-full text-sm font-bold bg-transparent text-slate-900 dark:text-white border-b border-slate-200 dark:border-slate-700 pb-0.5 focus:outline-none"
                  placeholder="Nama aset kustom"
                />
              ) : (
                <>
                  <div className="text-sm font-bold text-slate-900 dark:text-white">{ticker}</div>
                  <div className="text-xs text-slate-500 truncate">{name}</div>
                </>
              )}
            </div>
          </div>

          {isCustom && (
            <div className="grid grid-cols-2 gap-2.5">
              <div>
                <label className="text-[11px] font-semibold text-slate-500">Kategori</label>
                <select
                  value={category}
                  onChange={(e) => setCategory(e.target.value as AssetCategory)}
                  className="w-full h-11 px-3 mt-1 rounded-xl bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-700 text-xs text-slate-900 dark:text-white"
                >
                  {CATEGORIES.map((c) => (
                    <option key={c} value={c}>
                      {c}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="text-[11px] font-semibold text-slate-500">Kode / Label</label>
                <input
                  type="text"
                  value={ticker}
                  onChange={(e) => setTicker(e.target.value)}
                  className="w-full h-11 px-3 mt-1 rounded-xl bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-700 text-xs text-slate-900 dark:text-white"
                />
              </div>
            </div>
          )}

          <div className="grid grid-cols-2 gap-2.5">
            <div>
              <label className="text-[11px] font-semibold text-slate-500">
                Jumlah ({unit})
              </label>
              <input
                type="number"
                step="any"
                value={qty}
                onChange={(e) => setQty(e.target.value)}
                className="w-full h-11 px-3 mt-1 rounded-xl bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-700 text-sm font-bold text-slate-900 dark:text-white tabular-nums"
              />
            </div>
            <div>
              <label className="text-[11px] font-semibold text-slate-500">
                {isCustom ? `Nilai Saat Ini (${currency})` : `Harga Beli Rata-rata (${currency})`}
              </label>
              <input
                type="number"
                step="any"
                value={avgPrice}
                onChange={(e) => setAvgPrice(e.target.value)}
                className="w-full h-11 px-3 mt-1 rounded-xl bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-700 text-sm font-bold text-slate-900 dark:text-white tabular-nums"
              />
            </div>
          </div>

          <div className="grid grid-cols-2 gap-2.5">
            <div>
              <label className="text-[11px] font-semibold text-slate-500">Tanggal Beli</label>
              <input
                type="date"
                value={buyDate}
                onChange={(e) => setBuyDate(e.target.value)}
                className="w-full h-11 px-3 mt-1 rounded-xl bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-700 text-xs text-slate-900 dark:text-white"
              />
            </div>
            <div>
              <label className="text-[11px] font-semibold text-slate-500">Platform / Broker</label>
              <select
                value={platform}
                onChange={(e) => setPlatform(e.target.value)}
                className="w-full h-11 px-3 mt-1 rounded-xl bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-700 text-xs text-slate-900 dark:text-white"
              >
                {PLATFORMS.map((p) => (
                  <option key={p} value={p}>
                    {p}
                  </option>
                ))}
              </select>
            </div>
          </div>

          <div>
            <label className="text-[11px] font-semibold text-slate-500">Simpan ke Portofolio</label>
            <select
              value={portfolioId}
              onChange={(e) => setPortfolioId(e.target.value)}
              className="w-full h-11 px-3 mt-1 rounded-xl bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-700 text-xs text-slate-900 dark:text-white"
            >
              {portfolios
                .filter((p) => p.id !== 'all')
                .map((p) => (
                  <option key={p.id} value={p.id}>
                    {p.name}
                  </option>
                ))}
            </select>
          </div>

          <div>
            <label className="text-[11px] font-semibold text-slate-500">Catatan (opsional)</label>
            <input
              type="text"
              value={note}
              onChange={(e) => setNote(e.target.value)}
              placeholder="Contoh: Cicil rutin bulanan"
              className="w-full h-11 px-3 mt-1 rounded-xl bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-700 text-xs text-slate-900 dark:text-white"
            />
          </div>

          <FolioButton fullWidth size="lg" onClick={() => setStep(3)}>
            Lanjut ke Review
          </FolioButton>
        </div>
      )}

      {step === 3 && (
        <div className="space-y-4">
          <div className="rounded-[20px] p-4 bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-800 space-y-3">
            <div className="flex items-center gap-3 pb-3 border-b border-slate-100 dark:border-slate-800">
              <AssetAvatar ticker={ticker} category={category} size="lg" />
              <div>
                <div className="text-base font-extrabold text-slate-900 dark:text-white">
                  {ticker}
                </div>
                <div className="text-xs text-slate-500">{name}</div>
              </div>
            </div>
            <div className="space-y-2 text-xs">
              <div className="flex justify-between">
                <span className="text-slate-500">Jumlah</span>
                <span className="font-bold text-slate-900 dark:text-white tabular-nums">
                  {parsedQty} {unit}
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-slate-500">Harga Beli Rata-rata</span>
                <span className="font-bold text-slate-900 dark:text-white tabular-nums">
                  {formatMoney(parsedAvg, currency)}
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-slate-500">Total Modal</span>
                <span className="font-bold text-slate-900 dark:text-white tabular-nums">
                  {formatMoney(totalCost, currency)}
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-slate-500">Nilai Pasar Saat Ini</span>
                <span className="font-bold text-[#3B5BFF] tabular-nums">
                  {formatMoney(marketValue, currency)}
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-slate-500">Platform</span>
                <span className="font-semibold text-slate-900 dark:text-white">{platform}</span>
              </div>
            </div>
          </div>

          <FolioButton fullWidth size="lg" onClick={handleConfirm}>
            Konfirmasi & Simpan Aset
          </FolioButton>
        </div>
      )}

      {step === 4 && (
        <div className="py-10 text-center space-y-4">
          <div className="w-16 h-16 rounded-full bg-[#12B76A]/15 text-[#12B76A] flex items-center justify-center mx-auto">
            <CheckCircle2 className="w-9 h-9" />
          </div>
          <div className="space-y-1">
            <h2 className="text-xl font-extrabold text-slate-900 dark:text-white">
              {ticker} Berhasil Ditambahkan!
            </h2>
            <p className="text-xs text-slate-500 dark:text-slate-400">
              Nilai portofolio total telah diperbarui secara otomatis.
            </p>
          </div>
          <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-slate-100 dark:bg-slate-800 text-[11px] text-slate-500">
            <Sparkles className="w-3.5 h-3.5 text-[#3B5BFF]" />
            <span>Haptic feedback: Success cue</span>
          </div>
          <div className="pt-4 space-y-2">
            <FolioButton fullWidth size="lg" onClick={onBack}>
              Lihat Dashboard Live
            </FolioButton>
            <FolioButton variant="secondary" fullWidth onClick={() => setStep(1)}>
              Tambah Aset Lainnya
            </FolioButton>
          </div>
        </div>
      )}
    </div>
  );
}
