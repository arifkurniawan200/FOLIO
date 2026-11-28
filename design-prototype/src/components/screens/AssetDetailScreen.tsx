import React, { useState } from 'react';
import { BellPlus, ChevronLeft, Newspaper, Plus } from 'lucide-react';
import { Asset, Currency, DataStatus, Transaction } from '../../types/folio';
import { formatMoney, formatPct, formatQty, toDisplayCurrency } from '../../utils/format';
import {
  AssetAvatar,
  FolioButton,
  PriceTickerChip,
  StatusBadge,
} from '../ui/FolioPrimitives';
import { InteractivePerformanceChart } from '../charts/InteractiveChart';

export function AssetDetailScreen({
  asset,
  currency,
  hideBalance,
  dataStatus,
  onBack,
  onCreateAlert,
  onAddTransaction,
}: {
  asset: Asset;
  currency: Currency;
  hideBalance: boolean;
  dataStatus: DataStatus;
  onBack: () => void;
  onCreateAlert: (asset: Asset) => void;
  onAddTransaction: (assetId: string, tx: Omit<Transaction, 'id'>) => void;
}) {
  const [chartMode, setChartMode] = useState<'line' | 'candlestick'>('line');
  const [showTxModal, setShowTxModal] = useState(false);
  const [txType, setTxType] = useState<'buy' | 'sell' | 'dividend'>('buy');
  const [txQty, setTxQty] = useState('100');
  const [txPrice, setTxPrice] = useState(String(asset.currentPrice));

  const dayPct =
    ((asset.currentPrice - asset.prevClosePrice) / (asset.prevClosePrice || 1)) * 100;
  const totalValue = toDisplayCurrency(asset.currentPrice * asset.qty, asset.currency, currency);
  const totalCost = toDisplayCurrency(asset.avgBuyPrice * asset.qty, asset.currency, currency);
  const unrealizedPL = totalValue - totalCost;
  const unrealizedPct = totalCost > 0 ? (unrealizedPL / totalCost) * 100 : 0;

  const handleSaveTx = (e: React.FormEvent) => {
    e.preventDefault();
    const q = parseFloat(txQty) || 0;
    const p = parseFloat(txPrice) || asset.currentPrice;
    if (q <= 0) return;
    onAddTransaction(asset.id, {
      type: txType,
      qty: q,
      price: p,
      date: 'Hari ini',
      platform: asset.platform,
      note: 'Ditambahkan dari Detail Aset',
    });
    setShowTxModal(false);
  };

  return (
    <div className="px-5 pt-3 pb-24 space-y-4">
      {/* Header */}
      <div className="flex items-center justify-between">
        <button
          type="button"
          onClick={onBack}
          className="w-9 h-9 rounded-full bg-slate-100 dark:bg-slate-800 flex items-center justify-center text-slate-700 dark:text-slate-200"
          aria-label="Kembali"
        >
          <ChevronLeft className="w-5 h-5" />
        </button>
        <div className="text-center">
          <div className="text-sm font-extrabold text-slate-900 dark:text-white">
            {asset.ticker}
          </div>
          <div className="text-[11px] text-slate-500 dark:text-slate-400 truncate max-w-[180px]">
            {asset.name}
          </div>
        </div>
        <StatusBadge status={dataStatus} />
      </div>

      {/* Live Price & Chart Card */}
      <div className="rounded-[20px] p-4 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-3">
        <div className="flex items-start justify-between">
          <div>
            <div className="text-[26px] font-extrabold text-slate-900 dark:text-white tabular-nums">
              {formatMoney(
                toDisplayCurrency(asset.currentPrice, asset.currency, currency),
                currency
              )}
            </div>
            <div className="flex items-center gap-2 mt-1">
              <PriceTickerChip pct={dayPct} tickDirection={asset.tickDirection} />
              <span className="text-[11px] text-slate-400">{asset.category}</span>
            </div>
          </div>
          <div className="flex bg-slate-100 dark:bg-slate-800 p-0.5 rounded-xl">
            <button
              type="button"
              onClick={() => setChartMode('line')}
              className={`px-2.5 py-1 rounded-lg text-[11px] font-bold ${
                chartMode === 'line'
                  ? 'bg-white dark:bg-slate-700 text-slate-900 dark:text-white'
                  : 'text-slate-500'
              }`}
            >
              Line
            </button>
            <button
              type="button"
              onClick={() => setChartMode('candlestick')}
              className={`px-2.5 py-1 rounded-lg text-[11px] font-bold ${
                chartMode === 'candlestick'
                  ? 'bg-white dark:bg-slate-700 text-slate-900 dark:text-white'
                  : 'text-slate-500'
              }`}
            >
              Candle
            </button>
          </div>
        </div>

        <InteractivePerformanceChart
          series={asset.history.map((p) => toDisplayCurrency(p, asset.currency, currency))}
          labels={['H-9', 'H-8', 'H-7', 'H-6', 'H-5', 'H-4', 'H-3', 'H-2', 'Kemarin', 'Kini']}
          currency={currency}
          mode={chartMode}
          height={145}
        />
      </div>

      {/* CTA Pair */}
      <div className="grid grid-cols-2 gap-2.5">
        <FolioButton variant="secondary" onClick={() => onCreateAlert(asset)}>
          <BellPlus className="w-4 h-4 text-[#3B5BFF]" />
          <span>Buat Alert</span>
        </FolioButton>
        <FolioButton onClick={() => setShowTxModal(true)}>
          <Plus className="w-4 h-4" />
          <span>+ Transaksi</span>
        </FolioButton>
      </div>

      {/* Posisi Saya */}
      <div className="rounded-[20px] p-4 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-3">
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2.5">
            <AssetAvatar ticker={asset.ticker} category={asset.category} size="sm" />
            <div>
              <div className="text-xs font-bold text-slate-900 dark:text-white">Posisi Saya</div>
              <div className="text-[11px] text-slate-400">Platform: {asset.platform}</div>
            </div>
          </div>
          <span className="text-sm font-extrabold text-slate-900 dark:text-white tabular-nums">
            {formatMoney(totalValue, currency, { hide: hideBalance })}
          </span>
        </div>

        <div className="grid grid-cols-2 gap-3 pt-2 border-t border-slate-100 dark:border-slate-800 text-xs">
          <div>
            <div className="text-[11px] text-slate-400">Jumlah Kepemilikan</div>
            <div className="font-bold text-slate-900 dark:text-white tabular-nums">
              {formatQty(asset.qty, asset.unit)}
            </div>
          </div>
          <div>
            <div className="text-[11px] text-slate-400">Harga Beli Rata-rata</div>
            <div className="font-bold text-slate-900 dark:text-white tabular-nums">
              {formatMoney(
                toDisplayCurrency(asset.avgBuyPrice, asset.currency, currency),
                currency
              )}
            </div>
          </div>
          <div>
            <div className="text-[11px] text-slate-400">Unrealized P/L</div>
            <div
              className={`font-bold tabular-nums ${
                unrealizedPL >= 0 ? 'text-[#12B76A]' : 'text-[#F04438]'
              }`}
            >
              {formatMoney(unrealizedPL, currency, {
                compact: true,
                hide: hideBalance,
                showSign: true,
              })}{' '}
              ({formatPct(unrealizedPct)})
            </div>
          </div>
          <div>
            <div className="text-[11px] text-slate-400">Dividen / Realized P/L</div>
            <div className="font-bold text-slate-900 dark:text-white tabular-nums">
              {formatMoney(
                toDisplayCurrency(
                  asset.dividendReceived + asset.realizedPL,
                  asset.currency,
                  currency
                ),
                currency,
                { compact: true, hide: hideBalance, showSign: true }
              )}
            </div>
          </div>
        </div>
      </div>

      {/* Riwayat Transaksi */}
      <div className="space-y-2">
        <div className="text-xs font-bold text-slate-900 dark:text-white">
          Riwayat Transaksi ({asset.transactions.length})
        </div>
        <div className="space-y-2">
          {asset.transactions.map((tx) => (
            <div
              key={tx.id}
              className="p-3 rounded-2xl bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 flex items-center justify-between text-xs"
            >
              <div>
                <div className="font-bold text-slate-900 dark:text-white capitalize">
                  {tx.type === 'buy' ? 'Beli' : tx.type === 'sell' ? 'Jual' : 'Dividen'} ·{' '}
                  {tx.qty} {asset.unit}
                </div>
                <div className="text-[11px] text-slate-400">
                  {tx.date} · {tx.platform}
                </div>
              </div>
              <div className="text-right tabular-nums">
                <div className="font-bold text-slate-900 dark:text-white">
                  {formatMoney(
                    toDisplayCurrency(tx.price, asset.currency, currency),
                    currency
                  )}
                </div>
                <div className="text-[10px] text-slate-400">per {asset.unit}</div>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Berita Singkat */}
      <div className="rounded-[20px] p-4 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-2.5">
        <div className="flex items-center gap-2 text-xs font-bold text-slate-900 dark:text-white">
          <Newspaper className="w-4 h-4 text-[#3B5BFF]" />
          <span>Berita Terkait {asset.ticker}</span>
        </div>
        <div className="space-y-2 text-xs">
          <div className="p-2.5 rounded-xl bg-slate-50 dark:bg-slate-800/60">
            <div className="font-semibold text-slate-800 dark:text-slate-100">
              Kinerja {asset.ticker} tetap solid di tengah volatilitas pasar kuartal ini
            </div>
            <div className="text-[10px] text-slate-400 mt-1">Kontan · 3 jam lalu</div>
          </div>
        </div>
      </div>

      {/* Add Transaction Sheet */}
      {showTxModal && (
        <div className="fixed inset-0 z-50 bg-black/45 flex items-end justify-center p-3">
          <form
            onSubmit={handleSaveTx}
            className="w-full max-w-[366px] rounded-3xl bg-white dark:bg-slate-900 p-4 space-y-3 shadow-2xl border border-slate-200 dark:border-slate-800"
          >
            <div className="flex items-center justify-between">
              <h3 className="text-sm font-bold text-slate-900 dark:text-white">
                Catat Transaksi {asset.ticker}
              </h3>
              <button
                type="button"
                onClick={() => setShowTxModal(false)}
                className="text-xs text-slate-400"
              >
                Batal
              </button>
            </div>
            <div className="grid grid-cols-3 gap-1.5 bg-slate-100 dark:bg-slate-800 p-1 rounded-xl">
              {(['buy', 'sell', 'dividend'] as const).map((t) => (
                <button
                  key={t}
                  type="button"
                  onClick={() => setTxType(t)}
                  className={`py-1.5 rounded-lg text-xs font-bold ${
                    txType === t
                      ? 'bg-white dark:bg-slate-700 text-[#3B5BFF] dark:text-white'
                      : 'text-slate-500'
                  }`}
                >
                  {t === 'buy' ? 'Beli' : t === 'sell' ? 'Jual' : 'Dividen'}
                </button>
              ))}
            </div>
            <div className="grid grid-cols-2 gap-2">
              <div>
                <label className="text-[11px] font-semibold text-slate-500">
                  Jumlah ({asset.unit})
                </label>
                <input
                  type="number"
                  step="any"
                  value={txQty}
                  onChange={(e) => setTxQty(e.target.value)}
                  className="w-full h-10 px-3 mt-1 rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800 text-xs text-slate-900 dark:text-white tabular-nums"
                />
              </div>
              <div>
                <label className="text-[11px] font-semibold text-slate-500">
                  Harga ({asset.currency})
                </label>
                <input
                  type="number"
                  step="any"
                  value={txPrice}
                  onChange={(e) => setTxPrice(e.target.value)}
                  className="w-full h-10 px-3 mt-1 rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800 text-xs text-slate-900 dark:text-white tabular-nums"
                />
              </div>
            </div>
            <FolioButton type="submit" fullWidth>
              Simpan & Hitung Ulang Rata-rata
            </FolioButton>
          </form>
        </div>
      )}
    </div>
  );
}
