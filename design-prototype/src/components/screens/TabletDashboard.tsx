import React, { useMemo, useState } from 'react';
import { BellPlus, Eye, EyeOff, Plus, Upload } from 'lucide-react';
import {
  AlertRule,
  Asset,
  Currency,
  DataStatus,
  PeriodKey,
  Portfolio,
} from '../../types/folio';
import { formatMoney, formatPct, formatQty, toDisplayCurrency } from '../../utils/format';
import { AssetAvatar, FolioButton, PriceTickerChip, StatusBadge } from '../ui/FolioPrimitives';
import { AllocationDonut, InteractivePerformanceChart } from '../charts/InteractiveChart';

const PERIODS: PeriodKey[] = ['1H', '1M', '3B', '1T', 'YTD', 'Semua'];

export function TabletDashboard({
  assets,
  portfolios,
  activePortfolioId,
  onSelectPortfolio,
  currency,
  onToggleCurrency,
  hideBalance,
  onToggleHideBalance,
  dataStatus,
  alerts,
  onOpenMobileScreen,
}: {
  assets: Asset[];
  portfolios: Portfolio[];
  activePortfolioId: string;
  onSelectPortfolio: (id: string) => void;
  currency: Currency;
  onToggleCurrency: () => void;
  hideBalance: boolean;
  onToggleHideBalance: () => void;
  dataStatus: DataStatus;
  alerts: AlertRule[];
  onOpenMobileScreen: (screen: 'add-asset' | 'import' | 'alerts') => void;
}) {
  const [period, setPeriod] = useState<PeriodKey>('1M');

  const filteredAssets = useMemo(
    () =>
      activePortfolioId === 'all'
        ? assets
        : assets.filter((a) => a.portfolioId === activePortfolioId),
    [assets, activePortfolioId]
  );

  const summary = useMemo(() => {
    let total = 0;
    let prev = 0;
    let cost = 0;
    filteredAssets.forEach((a) => {
      total += toDisplayCurrency(a.currentPrice * a.qty, a.currency, currency);
      prev += toDisplayCurrency(a.prevClosePrice * a.qty, a.currency, currency);
      cost += toDisplayCurrency(a.avgBuyPrice * a.qty, a.currency, currency);
    });
    const dayDiff = total - prev;
    const dayPct = prev > 0 ? (dayDiff / prev) * 100 : 0;
    const totalPL = total - cost;
    const totalPLPct = cost > 0 ? (totalPL / cost) * 100 : 0;
    return { total, dayDiff, dayPct, totalPL, totalPLPct };
  }, [filteredAssets, currency]);

  const allocationSlices = useMemo(() => {
    const map: Record<string, number> = {};
    filteredAssets.forEach((a) => {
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
  }, [filteredAssets, currency]);

  const chartSeries = useMemo(() => {
    const base = summary.total || 100000000;
    return [0.91, 0.93, 0.925, 0.95, 0.96, 0.975, 0.985, 0.992, 1.0].map((m) => base * m);
  }, [summary.total, period]);

  return (
    <div className="max-w-6xl mx-auto p-6 space-y-6">
      {/* Top Bar */}
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <div className="w-9 h-9 rounded-xl bg-[#3B5BFF] text-white font-extrabold flex items-center justify-center">
            F
          </div>
          <div>
            <h1 className="text-lg font-extrabold text-slate-900 dark:text-white">
              FOLIO Web & Tablet Dashboard
            </h1>
            <p className="text-xs text-slate-500 dark:text-slate-400">
              Layout multi-kolom dengan sinkronisasi real-time
            </p>
          </div>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <div className="flex bg-slate-100 dark:bg-slate-800 p-1 rounded-xl">
            {portfolios.map((p) => (
              <button
                key={p.id}
                type="button"
                onClick={() => onSelectPortfolio(p.id)}
                className={`px-3 py-1.5 rounded-lg text-xs font-bold transition-colors ${
                  p.id === activePortfolioId
                    ? 'bg-white dark:bg-slate-700 text-[#3B5BFF] dark:text-white shadow-xs'
                    : 'text-slate-500'
                }`}
              >
                {p.name}
              </button>
            ))}
          </div>
          <button
            type="button"
            onClick={onToggleCurrency}
            className="px-3 py-2 rounded-xl bg-slate-100 dark:bg-slate-800 text-xs font-bold text-slate-700 dark:text-slate-200"
          >
            {currency}
          </button>
          <FolioButton size="sm" variant="secondary" onClick={() => onOpenMobileScreen('import')}>
            <Upload className="w-3.5 h-3.5" />
            Impor
          </FolioButton>
          <FolioButton size="sm" onClick={() => onOpenMobileScreen('add-asset')}>
            <Plus className="w-3.5 h-3.5" />
            Tambah Aset
          </FolioButton>
        </div>
      </div>

      {/* Multi-Column Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
        {/* Left 8 Cols: Chart & Holdings Table */}
        <div className="lg:col-span-8 space-y-5">
          <div className="rounded-[20px] p-5 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-4">
            <div className="flex flex-wrap items-start justify-between gap-3">
              <div>
                <div className="flex items-center gap-2">
                  <span className="text-xs font-medium text-slate-500">Total Nilai Portofolio</span>
                  <button
                    type="button"
                    onClick={onToggleHideBalance}
                    className="text-slate-400 hover:text-slate-600"
                  >
                    {hideBalance ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                  </button>
                </div>
                <div className="text-3xl font-extrabold text-slate-900 dark:text-white tabular-nums mt-1">
                  {formatMoney(summary.total, currency, { hide: hideBalance })}
                </div>
                <div className="flex items-center gap-2 mt-1.5">
                  <PriceTickerChip pct={summary.dayPct} />
                  <span className="text-xs font-semibold text-slate-600 dark:text-slate-300 tabular-nums">
                    {formatMoney(summary.dayDiff, currency, { hide: hideBalance, showSign: true })}{' '}
                    hari ini
                  </span>
                </div>
              </div>
              <div className="flex flex-col items-end gap-2">
                <StatusBadge status={dataStatus} lastUpdated="14:32 WIB" />
                <div className="flex gap-1 bg-slate-100 dark:bg-slate-800 p-0.5 rounded-xl">
                  {PERIODS.map((p) => (
                    <button
                      key={p}
                      type="button"
                      onClick={() => setPeriod(p)}
                      className={`px-2.5 py-1 rounded-lg text-xs font-bold ${
                        period === p
                          ? 'bg-white dark:bg-slate-700 text-[#3B5BFF] dark:text-white'
                          : 'text-slate-500'
                      }`}
                    >
                      {p}
                    </button>
                  ))}
                </div>
              </div>
            </div>

            <InteractivePerformanceChart
              series={chartSeries}
              benchmarkSeries={[7120, 7140, 7135, 7170, 7190, 7205, 7220, 7240, 7255]}
              benchmarkLabel="IHSG"
              labels={['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Kini']}
              currency={currency}
              hideBalance={hideBalance}
              height={180}
            />
          </div>

          {/* Holdings Table */}
          <div className="rounded-[20px] bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 overflow-hidden">
            <div className="px-5 py-4 border-b border-slate-100 dark:border-slate-800 flex items-center justify-between">
              <h2 className="text-sm font-bold text-slate-900 dark:text-white">
                Posisi Aset ({filteredAssets.length})
              </h2>
              <span className="text-xs text-slate-400">Update otomatis</span>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full text-left text-xs">
                <thead className="bg-slate-50 dark:bg-slate-900/50 text-slate-500">
                  <tr>
                    <th className="py-3 px-5 font-semibold">Aset</th>
                    <th className="py-3 px-4 font-semibold">Platform</th>
                    <th className="py-3 px-4 font-semibold text-right">Jumlah</th>
                    <th className="py-3 px-4 font-semibold text-right">Harga Live</th>
                    <th className="py-3 px-4 font-semibold text-right">Nilai Pasar</th>
                    <th className="py-3 px-5 font-semibold text-right">Return Total</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100 dark:divide-slate-800">
                  {filteredAssets.map((a) => {
                    const val = toDisplayCurrency(a.currentPrice * a.qty, a.currency, currency);
                    const cost = toDisplayCurrency(a.avgBuyPrice * a.qty, a.currency, currency);
                    const plPct = cost > 0 ? ((val - cost) / cost) * 100 : 0;
                    const dayPct =
                      ((a.currentPrice - a.prevClosePrice) / (a.prevClosePrice || 1)) * 100;
                    return (
                      <tr key={a.id} className="hover:bg-slate-50/70 dark:hover:bg-slate-800/40">
                        <td className="py-3 px-5">
                          <div className="flex items-center gap-2.5">
                            <AssetAvatar ticker={a.ticker} category={a.category} size="sm" />
                            <div>
                              <div className="font-bold text-slate-900 dark:text-white">
                                {a.ticker}
                              </div>
                              <div className="text-[11px] text-slate-400">{a.category}</div>
                            </div>
                          </div>
                        </td>
                        <td className="py-3 px-4 text-slate-600 dark:text-slate-300">
                          {a.platform}
                        </td>
                        <td className="py-3 px-4 text-right tabular-nums text-slate-700 dark:text-slate-300">
                          {formatQty(a.qty, a.unit)}
                        </td>
                        <td className="py-3 px-4 text-right tabular-nums">
                          <div className="font-semibold text-slate-900 dark:text-white">
                            {formatMoney(
                              toDisplayCurrency(a.currentPrice, a.currency, currency),
                              currency
                            )}
                          </div>
                          <PriceTickerChip
                            pct={dayPct}
                            tickDirection={a.tickDirection}
                            compact
                          />
                        </td>
                        <td className="py-3 px-4 text-right font-bold text-slate-900 dark:text-white tabular-nums">
                          {formatMoney(val, currency, { compact: true, hide: hideBalance })}
                        </td>
                        <td
                          className={`py-3 px-5 text-right font-bold tabular-nums ${
                            plPct >= 0 ? 'text-[#12B76A]' : 'text-[#F04438]'
                          }`}
                        >
                          {formatPct(plPct)}
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          </div>
        </div>

        {/* Right 4 Cols: Allocation, Diversification, Active Alerts */}
        <div className="lg:col-span-4 space-y-5">
          <div className="rounded-[20px] p-5 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-3">
            <h2 className="text-sm font-bold text-slate-900 dark:text-white">Alokasi Aset</h2>
            <AllocationDonut
              slices={allocationSlices}
              currency={currency}
              hideBalance={hideBalance}
            />
          </div>

          <div className="rounded-[20px] p-5 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-3">
            <div className="flex items-center justify-between">
              <h2 className="text-sm font-bold text-slate-900 dark:text-white">Skor Diversifikasi</h2>
              <span className="px-2.5 py-0.5 rounded-full bg-[#12B76A]/15 text-[#12B76A] text-xs font-bold">
                82 / 100
              </span>
            </div>
            <p className="text-xs text-slate-500 dark:text-slate-400 leading-relaxed">
              Eksposur sehat di saham domestik, saham global, kripto, emas, dan SBN.
            </p>
          </div>

          <div className="rounded-[20px] p-5 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-3">
            <div className="flex items-center justify-between">
              <h2 className="text-sm font-bold text-slate-900 dark:text-white">Alert Aktif</h2>
              <button
                type="button"
                onClick={() => onOpenMobileScreen('alerts')}
                className="text-xs font-bold text-[#3B5BFF] flex items-center gap-1"
              >
                <BellPlus className="w-3.5 h-3.5" />
                Kelola
              </button>
            </div>
            <div className="space-y-2">
              {alerts.slice(0, 3).map((al) => (
                <div
                  key={al.id}
                  className="p-2.5 rounded-xl bg-slate-50 dark:bg-slate-900/60 flex items-center justify-between text-xs"
                >
                  <span className="font-bold text-slate-900 dark:text-white">{al.ticker}</span>
                  <span className="text-slate-500 tabular-nums">
                    {al.targetValue.toLocaleString('id-ID')} {al.unitLabel}
                  </span>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
