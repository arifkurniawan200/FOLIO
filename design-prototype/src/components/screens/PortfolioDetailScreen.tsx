import React, { useMemo, useState } from 'react';
import { Plus, Search } from 'lucide-react';
import { Asset, Currency, Portfolio, ScreenId, UIStateMode } from '../../types/folio';
import { formatMoney, formatPct, formatQty, toDisplayCurrency } from '../../utils/format';
import { AssetAvatar, EmptyStateCard, PriceTickerChip } from '../ui/FolioPrimitives';
import { AllocationDonut } from '../charts/InteractiveChart';

export function PortfolioDetailScreen({
  assets,
  portfolios,
  activePortfolioId,
  onSelectPortfolio,
  currency,
  hideBalance,
  uiState,
  onResetUiState,
  onSelectAsset,
  onNavigate,
}: {
  assets: Asset[];
  portfolios: Portfolio[];
  activePortfolioId: string;
  onSelectPortfolio: (id: string) => void;
  currency: Currency;
  hideBalance: boolean;
  uiState: UIStateMode;
  onResetUiState: () => void;
  onSelectAsset: (assetId: string) => void;
  onNavigate: (screen: ScreenId) => void;
}) {
  const [tab, setTab] = useState<'Ringkasan' | 'Aset' | 'Transaksi' | 'Analisis'>('Ringkasan');
  const [query, setQuery] = useState('');

  const scopedAssets = useMemo(
    () =>
      activePortfolioId === 'all'
        ? assets
        : assets.filter((a) => a.portfolioId === activePortfolioId),
    [assets, activePortfolioId]
  );

  const searchedAssets = useMemo(() => {
    if (uiState === 'search-empty') return [];
    if (!query.trim()) return scopedAssets;
    const q = query.toLowerCase();
    return scopedAssets.filter(
      (a) =>
        a.ticker.toLowerCase().includes(q) ||
        a.name.toLowerCase().includes(q) ||
        a.platform.toLowerCase().includes(q)
    );
  }, [scopedAssets, query, uiState]);

  const metrics = useMemo(() => {
    let total = 0;
    let cost = 0;
    let realized = 0;
    let dividend = 0;
    scopedAssets.forEach((a) => {
      total += toDisplayCurrency(a.currentPrice * a.qty, a.currency, currency);
      cost += toDisplayCurrency(a.avgBuyPrice * a.qty, a.currency, currency);
      realized += toDisplayCurrency(a.realizedPL, a.currency, currency);
      dividend += toDisplayCurrency(a.dividendReceived, a.currency, currency);
    });
    const unrealized = total - cost;
    return { total, cost, unrealized, realized, dividend };
  }, [scopedAssets, currency]);

  const allTransactions = useMemo(() => {
    return scopedAssets
      .flatMap((a) =>
        a.transactions.map((t) => ({
          ...t,
          ticker: a.ticker,
          currency: a.currency,
          category: a.category,
        }))
      )
      .slice(0, 12);
  }, [scopedAssets]);

  const allocationSlices = useMemo(() => {
    const map: Record<string, number> = {};
    scopedAssets.forEach((a) => {
      const val = toDisplayCurrency(a.currentPrice * a.qty, a.currency, currency);
      map[a.category] = (map[a.category] || 0) + val;
    });
    const colors = ['#3B5BFF', '#12B76A', '#F79009', '#7A5AF8', '#06AED4', '#F04438'];
    return Object.entries(map)
      .sort((a, b) => b[1] - a[1])
      .map(([label, value], i) => ({
        label,
        value,
        color: colors[i % colors.length],
      }));
  }, [scopedAssets, currency]);

  return (
    <div className="px-5 pt-4 pb-24 space-y-4">
      <div className="flex items-center justify-between">
        <h1 className="text-xl font-extrabold text-slate-900 dark:text-white">Portofolio</h1>
        <button
          type="button"
          onClick={() => onNavigate('add-asset')}
          className="inline-flex items-center gap-1 px-3 py-1.5 rounded-full bg-[#3B5BFF] text-white text-xs font-semibold"
        >
          <Plus className="w-3.5 h-3.5" />
          <span>Tambah</span>
        </button>
      </div>

      {/* Portfolio Switcher Pills */}
      <div className="flex gap-2 overflow-x-auto no-scrollbar">
        {portfolios.map((p) => {
          const active = p.id === activePortfolioId;
          return (
            <button
              key={p.id}
              type="button"
              onClick={() => onSelectPortfolio(p.id)}
              className={`shrink-0 px-3 py-1.5 rounded-full text-xs font-semibold border transition-colors ${
                active
                  ? 'bg-[#3B5BFF] text-white border-[#3B5BFF]'
                  : 'bg-white dark:bg-[#131A29] text-slate-600 dark:text-slate-300 border-slate-200 dark:border-slate-800'
              }`}
            >
              {p.name}
            </button>
          );
        })}
      </div>

      {/* 4 Tabs */}
      <div className="grid grid-cols-4 bg-slate-100 dark:bg-slate-800/80 p-1 rounded-2xl">
        {(['Ringkasan', 'Aset', 'Transaksi', 'Analisis'] as const).map((t) => (
          <button
            key={t}
            type="button"
            onClick={() => setTab(t)}
            className={`py-2 rounded-xl text-xs font-bold transition-colors ${
              tab === t
                ? 'bg-white dark:bg-slate-700 text-slate-900 dark:text-white shadow-xs'
                : 'text-slate-500 dark:text-slate-400'
            }`}
          >
            {t}
          </button>
        ))}
      </div>

      {tab === 'Ringkasan' && (
        <div className="space-y-3">
          <div className="rounded-[20px] p-4 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-3">
            <div>
              <span className="text-xs text-slate-500 dark:text-slate-400">Nilai Pasar</span>
              <div className="text-2xl font-extrabold text-slate-900 dark:text-white tabular-nums mt-0.5">
                {formatMoney(metrics.total, currency, { hide: hideBalance })}
              </div>
            </div>
            <div className="grid grid-cols-2 gap-3 pt-2 border-t border-slate-100 dark:border-slate-800">
              <div>
                <div className="text-[11px] text-slate-400">Unrealized P/L</div>
                <div
                  className={`text-sm font-bold tabular-nums ${
                    metrics.unrealized >= 0 ? 'text-[#12B76A]' : 'text-[#F04438]'
                  }`}
                >
                  {formatMoney(metrics.unrealized, currency, {
                    compact: true,
                    hide: hideBalance,
                    showSign: true,
                  })}
                </div>
              </div>
              <div>
                <div className="text-[11px] text-slate-400">Realized P/L</div>
                <div className="text-sm font-bold text-slate-900 dark:text-white tabular-nums">
                  {formatMoney(metrics.realized, currency, {
                    compact: true,
                    hide: hideBalance,
                    showSign: true,
                  })}
                </div>
              </div>
              <div>
                <div className="text-[11px] text-slate-400">Dividen & Kupon</div>
                <div className="text-sm font-bold text-[#12B76A] tabular-nums">
                  {formatMoney(metrics.dividend, currency, {
                    compact: true,
                    hide: hideBalance,
                    showSign: true,
                  })}
                </div>
              </div>
              <div>
                <div className="text-[11px] text-slate-400">Modal Pokok</div>
                <div className="text-sm font-bold text-slate-900 dark:text-white tabular-nums">
                  {formatMoney(metrics.cost, currency, { compact: true, hide: hideBalance })}
                </div>
              </div>
            </div>
          </div>

          <div className="rounded-[20px] p-4 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800">
            <div className="text-xs font-bold text-slate-900 dark:text-white mb-3">
              Komposisi Kelas Aset
            </div>
            <AllocationDonut
              slices={allocationSlices}
              currency={currency}
              hideBalance={hideBalance}
            />
          </div>
        </div>
      )}

      {tab === 'Aset' && (
        <div className="space-y-3">
          <div className="relative">
            <Search className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              value={query}
              onChange={(e) => {
                setQuery(e.target.value);
                if (uiState === 'search-empty') onResetUiState();
              }}
              placeholder="Cari ticker, nama, atau platform..."
              className="w-full h-11 pl-10 pr-4 rounded-2xl bg-white dark:bg-[#131A29] border border-slate-200 dark:border-slate-800 text-xs text-slate-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-[#3B5BFF]"
            />
          </div>

          {searchedAssets.length === 0 ? (
            <EmptyStateCard
              variant="search"
              title="Aset tidak ditemukan"
              description={`Tidak ada aset yang cocok dengan "${query || 'pencarianmu'}". Coba kata kunci lain atau tambah sebagai Aset Kustom.`}
              actionLabel="Reset Pencarian"
              onAction={() => {
                setQuery('');
                onResetUiState();
              }}
            />
          ) : (
            <div className="space-y-2">
              {searchedAssets.map((a) => {
                const val = toDisplayCurrency(a.currentPrice * a.qty, a.currency, currency);
                const dayPct =
                  ((a.currentPrice - a.prevClosePrice) / (a.prevClosePrice || 1)) * 100;
                return (
                  <button
                    key={a.id}
                    type="button"
                    onClick={() => onSelectAsset(a.id)}
                    className="w-full text-left p-3.5 rounded-2xl bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 flex items-center gap-3"
                  >
                    <AssetAvatar ticker={a.ticker} category={a.category} />
                    <div className="flex-1 min-w-0">
                      <div className="text-sm font-bold text-slate-900 dark:text-white truncate">
                        {a.ticker} · <span className="font-normal text-slate-500">{a.name}</span>
                      </div>
                      <div className="text-[11px] text-slate-400">
                        {formatQty(a.qty, a.unit)} · {a.platform}
                      </div>
                    </div>
                    <div className="text-right shrink-0">
                      <div className="text-sm font-bold text-slate-900 dark:text-white tabular-nums">
                        {formatMoney(val, currency, { compact: true, hide: hideBalance })}
                      </div>
                      <PriceTickerChip pct={dayPct} tickDirection={a.tickDirection} compact />
                    </div>
                  </button>
                );
              })}
            </div>
          )}
        </div>
      )}

      {tab === 'Transaksi' && (
        <div className="space-y-2">
          {allTransactions.map((tx) => (
            <div
              key={tx.id}
              className="p-3.5 rounded-2xl bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 flex items-center justify-between"
            >
              <div className="flex items-center gap-3">
                <span
                  className={`px-2 py-1 rounded-lg text-[10px] font-bold uppercase ${
                    tx.type === 'buy'
                      ? 'bg-[#3B5BFF]/12 text-[#3B5BFF]'
                      : tx.type === 'dividend'
                        ? 'bg-[#12B76A]/12 text-[#12B76A]'
                        : 'bg-[#F04438]/12 text-[#F04438]'
                  }`}
                >
                  {tx.type === 'buy' ? 'Beli' : tx.type === 'dividend' ? 'Dividen' : 'Jual'}
                </span>
                <div>
                  <div className="text-xs font-bold text-slate-900 dark:text-white">
                    {tx.ticker} · {tx.platform}
                  </div>
                  <div className="text-[11px] text-slate-400">{tx.date}</div>
                </div>
              </div>
              <div className="text-right tabular-nums">
                <div className="text-xs font-bold text-slate-900 dark:text-white">
                  {formatMoney(
                    toDisplayCurrency(tx.qty * tx.price, tx.currency, currency),
                    currency,
                    { compact: true, hide: hideBalance }
                  )}
                </div>
                <div className="text-[10px] text-slate-400">
                  {tx.qty} × {formatMoney(tx.price, tx.currency)}
                </div>
              </div>
            </div>
          ))}
        </div>
      )}

      {tab === 'Analisis' && (
        <div className="space-y-3">
          <div className="rounded-[20px] p-4 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-2">
            <div className="flex items-center justify-between">
              <span className="text-xs font-bold text-slate-900 dark:text-white">
                Skor Diversifikasi
              </span>
              <span className="px-2.5 py-0.5 rounded-full bg-[#12B76A]/12 text-[#12B76A] text-xs font-bold">
                82 / 100 · Baik
              </span>
            </div>
            <p className="text-xs text-slate-500 dark:text-slate-400 leading-relaxed">
              Portofolio tersebar di {allocationSlices.length} kelas aset berbeda. Konsentrasi
              terbesar berada di {allocationSlices[0]?.label ?? '-'}.
            </p>
          </div>
          <button
            type="button"
            onClick={() => onNavigate('analytics')}
            className="w-full py-3 rounded-2xl bg-[#3B5BFF]/10 text-[#3B5BFF] text-xs font-bold"
          >
            Buka Halaman Analisis Lengkap →
          </button>
        </div>
      )}
    </div>
  );
}
