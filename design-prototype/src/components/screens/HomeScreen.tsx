import React, { useMemo, useState } from 'react';
import {
  Bell,
  ChevronDown,
  Eye,
  EyeOff,
  MoreHorizontal,
  PieChart,
  Plus,
  RefreshCw,
  Trash2,
  Upload,
  BellPlus,
} from 'lucide-react';
import {
  AlertRule,
  Asset,
  Currency,
  DataStatus,
  PeriodKey,
  Portfolio,
  ScreenId,
  UIStateMode,
} from '../../types/folio';
import { formatMoney, formatPct, formatQty, toDisplayCurrency } from '../../utils/format';
import {
  AssetAvatar,
  EmptyStateCard,
  PriceTickerChip,
  SkeletonDashboard,
  StatusBadge,
} from '../ui/FolioPrimitives';
import { InteractivePerformanceChart } from '../charts/InteractiveChart';

const PERIODS: PeriodKey[] = ['1H', '1M', '3B', '1T', 'YTD', 'Semua'];

export function HomeScreen({
  assets,
  portfolios,
  activePortfolioId,
  onSelectPortfolio,
  currency,
  onToggleCurrency,
  hideBalance,
  onToggleHideBalance,
  dataStatus,
  onCycleDataStatus,
  uiState,
  onResetUiState,
  alerts,
  unreadNotifCount,
  onNavigate,
  onSelectAsset,
  onDeleteAsset,
  onRefresh,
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
  onCycleDataStatus: () => void;
  uiState: UIStateMode;
  onResetUiState: () => void;
  alerts: AlertRule[];
  unreadNotifCount: number;
  onNavigate: (screen: ScreenId) => void;
  onSelectAsset: (assetId: string) => void;
  onDeleteAsset: (assetId: string) => void;
  onRefresh: () => void;
}) {
  const [period, setPeriod] = useState<PeriodKey>('1M');
  const [showBenchmark, setShowBenchmark] = useState(true);
  const [benchmark, setBenchmark] = useState<'IHSG' | 'S&P 500'>('IHSG');
  const [showPortfolioMenu, setShowPortfolioMenu] = useState(false);
  const [actionAsset, setActionAsset] = useState<Asset | null>(null);
  const [refreshing, setRefreshing] = useState(false);

  const filteredAssets = useMemo(
    () =>
      activePortfolioId === 'all'
        ? assets
        : assets.filter((a) => a.portfolioId === activePortfolioId),
    [assets, activePortfolioId]
  );

  const activePortfolio =
    portfolios.find((p) => p.id === activePortfolioId) ?? portfolios[0];

  const summary = useMemo(() => {
    let totalVal = 0;
    let prevVal = 0;
    let costBasis = 0;
    filteredAssets.forEach((a) => {
      const cur = toDisplayCurrency(a.currentPrice * a.qty, a.currency, currency);
      const prev = toDisplayCurrency(a.prevClosePrice * a.qty, a.currency, currency);
      const cost = toDisplayCurrency(a.avgBuyPrice * a.qty, a.currency, currency);
      totalVal += cur;
      prevVal += prev;
      costBasis += cost;
    });
    const dayDiff = totalVal - prevVal;
    const dayPct = prevVal > 0 ? (dayDiff / prevVal) * 100 : 0;
    const totalPL = totalVal - costBasis;
    const totalPLPct = costBasis > 0 ? (totalPL / costBasis) * 100 : 0;
    return { totalVal, dayDiff, dayPct, totalPL, totalPLPct };
  }, [filteredAssets, currency]);

  const chartSeries = useMemo(() => {
    const base = summary.totalVal || 100000000;
    const multipliers: Record<PeriodKey, number[]> = {
      '1H': [0.988, 0.991, 0.99, 0.993, 0.996, 0.994, 0.997, 0.999, 1.0],
      '1M': [0.93, 0.945, 0.94, 0.96, 0.955, 0.975, 0.982, 0.991, 1.0],
      '3B': [0.87, 0.89, 0.88, 0.91, 0.93, 0.95, 0.965, 0.985, 1.0],
      '1T': [0.76, 0.79, 0.82, 0.81, 0.86, 0.9, 0.94, 0.97, 1.0],
      YTD: [0.89, 0.91, 0.9, 0.93, 0.95, 0.96, 0.98, 0.99, 1.0],
      Semua: [0.64, 0.69, 0.74, 0.78, 0.82, 0.88, 0.93, 0.96, 1.0],
    };
    return multipliers[period].map((m) => base * m);
  }, [summary.totalVal, period]);

  const benchmarkSeries = useMemo(() => {
    return benchmark === 'IHSG'
      ? [7120, 7145, 7130, 7180, 7165, 7210, 7225, 7240, 7255]
      : [5420, 5460, 5490, 5510, 5550, 5580, 5610, 5645, 5680];
  }, [benchmark]);

  const movers = useMemo(() => {
    return [...filteredAssets]
      .map((a) => ({
        ...a,
        dayPct: ((a.currentPrice - a.prevClosePrice) / (a.prevClosePrice || 1)) * 100,
      }))
      .sort((a, b) => Math.abs(b.dayPct) - Math.abs(a.dayPct))
      .slice(0, 4);
  }, [filteredAssets]);

  const allocationBars = useMemo(() => {
    const byCat: Record<string, number> = {};
    filteredAssets.forEach((a) => {
      const val = toDisplayCurrency(a.currentPrice * a.qty, a.currency, currency);
      byCat[a.category] = (byCat[a.category] || 0) + val;
    });
    const colors = ['#3B5BFF', '#12B76A', '#F79009', '#7A5AF8', '#06AED4', '#F04438'];
    const total = Object.values(byCat).reduce((s, v) => s + v, 0) || 1;
    return Object.entries(byCat)
      .sort((a, b) => b[1] - a[1])
      .map(([label, value], i) => ({
        label,
        pct: (value / total) * 100,
        color: colors[i % colors.length],
      }));
  }, [filteredAssets, currency]);

  const handlePullRefresh = () => {
    setRefreshing(true);
    onRefresh();
    setTimeout(() => setRefreshing(false), 600);
  };

  return (
    <div className="px-5 pt-3 pb-24 space-y-4">
      {/* Top Header */}
      <div className="flex items-center justify-between gap-2 relative">
        <button
          type="button"
          onClick={() => setShowPortfolioMenu((s) => !s)}
          className="flex items-center gap-1.5 py-1.5 px-3 rounded-full bg-slate-100 dark:bg-slate-800/90 text-xs font-bold text-slate-900 dark:text-white min-h-[36px]"
        >
          <span
            className="w-2 h-2 rounded-full"
            style={{ backgroundColor: activePortfolio?.color }}
          />
          <span className="truncate max-w-[130px]">{activePortfolio?.name}</span>
          <ChevronDown className="w-3.5 h-3.5 text-slate-500" />
        </button>

        {showPortfolioMenu && (
          <div className="absolute top-11 left-0 z-30 w-56 rounded-2xl bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-700 shadow-xl p-1.5">
            {portfolios.map((p) => (
              <button
                key={p.id}
                type="button"
                onClick={() => {
                  onSelectPortfolio(p.id);
                  setShowPortfolioMenu(false);
                }}
                className={`w-full text-left px-3 py-2 rounded-xl text-xs flex items-center gap-2 ${
                  p.id === activePortfolioId
                    ? 'bg-[#3B5BFF]/10 text-[#3B5BFF] font-bold'
                    : 'text-slate-700 dark:text-slate-200 hover:bg-slate-100 dark:hover:bg-slate-800'
                }`}
              >
                <span
                  className="w-2 h-2 rounded-full shrink-0"
                  style={{ backgroundColor: p.color }}
                />
                <span className="truncate">{p.name}</span>
              </button>
            ))}
          </div>
        )}

        <div className="flex items-center gap-1.5">
          <button
            type="button"
            onClick={onToggleCurrency}
            className="px-2.5 py-1.5 rounded-full bg-slate-100 dark:bg-slate-800 text-[11px] font-bold text-slate-700 dark:text-slate-200 min-h-[36px]"
            title="Ubah mata uang tampilan"
          >
            {currency}
          </button>
          <button
            type="button"
            onClick={handlePullRefresh}
            className="w-9 h-9 rounded-full bg-slate-100 dark:bg-slate-800 flex items-center justify-center text-slate-600 dark:text-slate-300"
            title="Muat ulang harga"
          >
            <RefreshCw className={`w-4 h-4 ${refreshing ? 'animate-spin text-[#3B5BFF]' : ''}`} />
          </button>
          <button
            type="button"
            onClick={() => onNavigate('notifications')}
            className="relative w-9 h-9 rounded-full bg-slate-100 dark:bg-slate-800 flex items-center justify-center text-slate-600 dark:text-slate-300"
            title="Notifikasi"
          >
            <Bell className="w-4 h-4" />
            {unreadNotifCount > 0 && (
              <span className="absolute top-1.5 right-1.5 w-2 h-2 rounded-full bg-[#F04438]" />
            )}
          </button>
        </div>
      </div>

      {/* State Branches */}
      {uiState === 'loading' ? (
        <SkeletonDashboard />
      ) : uiState === 'error' ? (
        <EmptyStateCard
          variant="error"
          title="Gagal memuat harga terbaru"
          description="Koneksi ke penyedia data pasar terganggu. Nilai terakhir yang tersimpan masih dapat dilihat."
          actionLabel="Coba Lagi"
          onAction={onResetUiState}
        />
      ) : uiState === 'empty' || filteredAssets.length === 0 ? (
        <EmptyStateCard
          variant="empty"
          title="Portofolio ini masih kosong"
          description="Tambahkan aset pertamamu—saham, reksa dana, kripto, emas, atau aset kustom—untuk mulai memantau secara live."
          actionLabel="Tambah Aset Pertama"
          onAction={() => {
            onResetUiState();
            onNavigate('add-asset');
          }}
        />
      ) : (
        <>
          {/* Hero Portfolio Card */}
          <div className="rounded-[20px] p-4 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 shadow-sm space-y-3">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <span className="text-xs font-medium text-slate-500 dark:text-slate-400">
                  Total Nilai Portofolio
                </span>
                <button
                  type="button"
                  onClick={onToggleHideBalance}
                  aria-label={hideBalance ? 'Tampilkan saldo' : 'Sembunyikan saldo'}
                  className="text-slate-400 hover:text-slate-600 dark:hover:text-slate-200 p-1"
                >
                  {hideBalance ? <EyeOff className="w-3.5 h-3.5" /> : <Eye className="w-3.5 h-3.5" />}
                </button>
              </div>
              <StatusBadge
                status={dataStatus}
                lastUpdated="14:32 WIB"
                onClick={onCycleDataStatus}
              />
            </div>

            <div>
              <div className="text-[28px] leading-tight font-extrabold tracking-tight text-slate-900 dark:text-white tabular-nums transition-all">
                {formatMoney(summary.totalVal, currency, { hide: hideBalance })}
              </div>
              <div className="flex flex-wrap items-center gap-2 mt-1.5">
                <PriceTickerChip pct={summary.dayPct} />
                <span className="text-xs font-semibold text-slate-600 dark:text-slate-300 tabular-nums">
                  {formatMoney(summary.dayDiff, currency, {
                    hide: hideBalance,
                    showSign: true,
                  })}{' '}
                  <span className="font-normal text-slate-400">hari ini</span>
                </span>
              </div>
              <div className="text-[11px] text-slate-500 dark:text-slate-400 mt-1 tabular-nums">
                Total Return:{' '}
                <span
                  className={`font-semibold ${
                    summary.totalPL >= 0 ? 'text-[#12B76A]' : 'text-[#F04438]'
                  }`}
                >
                  {formatMoney(summary.totalPL, currency, {
                    hide: hideBalance,
                    showSign: true,
                    compact: true,
                  })}{' '}
                  ({formatPct(summary.totalPLPct)})
                </span>
              </div>
            </div>

            {/* Interactive Chart */}
            <InteractivePerformanceChart
              series={chartSeries}
              benchmarkSeries={showBenchmark ? benchmarkSeries : undefined}
              benchmarkLabel={benchmark}
              labels={['09:00', '10:00', '11:00', '12:00', '13:00', '14:00', '14:30', '15:00', 'Kini']}
              currency={currency}
              hideBalance={hideBalance}
              height={132}
            />

            {/* Period & Benchmark Controls */}
            <div className="flex items-center justify-between gap-2 pt-1">
              <div className="flex items-center gap-0.5 bg-slate-100 dark:bg-slate-800/80 p-0.5 rounded-xl">
                {PERIODS.map((p) => (
                  <button
                    key={p}
                    type="button"
                    onClick={() => setPeriod(p)}
                    className={`px-2 py-1 rounded-lg text-[11px] font-bold transition-colors ${
                      period === p
                        ? 'bg-white dark:bg-slate-700 text-[#3B5BFF] dark:text-white shadow-xs'
                        : 'text-slate-500 dark:text-slate-400'
                    }`}
                  >
                    {p}
                  </button>
                ))}
              </div>
              <button
                type="button"
                onClick={() => {
                  if (!showBenchmark) setShowBenchmark(true);
                  else if (benchmark === 'IHSG') setBenchmark('S&P 500');
                  else setShowBenchmark(false);
                }}
                className={`px-2 py-1 rounded-lg text-[10px] font-semibold border transition-colors ${
                  showBenchmark
                    ? 'border-[#3B5BFF]/30 bg-[#3B5BFF]/8 text-[#3B5BFF] dark:text-[#849BFF]'
                    : 'border-slate-200 dark:border-slate-700 text-slate-400'
                }`}
              >
                {showBenchmark ? `vs ${benchmark}` : '+ Benchmark'}
              </button>
            </div>
          </div>

          {/* Quick Actions */}
          <div className="grid grid-cols-3 gap-2.5">
            <button
              type="button"
              onClick={() => onNavigate('add-asset')}
              className="flex flex-col items-center justify-center gap-1.5 py-3 rounded-2xl bg-[#3B5BFF]/10 hover:bg-[#3B5BFF]/15 text-[#3B5BFF] dark:bg-[#3B5BFF]/20 dark:text-[#849BFF] font-semibold text-xs transition-colors min-h-[44px]"
            >
              <Plus className="w-4 h-4" />
              <span>Tambah Aset</span>
            </button>
            <button
              type="button"
              onClick={() => onNavigate('import')}
              className="flex flex-col items-center justify-center gap-1.5 py-3 rounded-2xl bg-slate-100 hover:bg-slate-200 dark:bg-slate-800/80 dark:hover:bg-slate-800 text-slate-800 dark:text-slate-200 font-semibold text-xs transition-colors min-h-[44px]"
            >
              <Upload className="w-4 h-4" />
              <span>Impor Data</span>
            </button>
            <button
              type="button"
              onClick={() => onNavigate('analytics')}
              className="flex flex-col items-center justify-center gap-1.5 py-3 rounded-2xl bg-slate-100 hover:bg-slate-200 dark:bg-slate-800/80 dark:hover:bg-slate-800 text-slate-800 dark:text-slate-200 font-semibold text-xs transition-colors min-h-[44px]"
            >
              <PieChart className="w-4 h-4" />
              <span>Analisis</span>
            </button>
          </div>

          {/* Allocation Mini Summary */}
          <button
            type="button"
            onClick={() => onNavigate('analytics')}
            className="w-full text-left rounded-[18px] p-3.5 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-2"
          >
            <div className="flex items-center justify-between text-xs">
              <span className="font-bold text-slate-900 dark:text-white">Alokasi Aset</span>
              <span className="text-[#3B5BFF] font-semibold">Lihat detail →</span>
            </div>
            <div className="h-2.5 w-full rounded-full overflow-hidden flex gap-0.5">
              {allocationBars.map((b) => (
                <div
                  key={b.label}
                  style={{ width: `${b.pct}%`, backgroundColor: b.color }}
                  className="h-full"
                />
              ))}
            </div>
            <div className="flex flex-wrap gap-x-3 gap-y-1">
              {allocationBars.slice(0, 4).map((b) => (
                <span
                  key={b.label}
                  className="inline-flex items-center gap-1 text-[11px] text-slate-600 dark:text-slate-300 tabular-nums"
                >
                  <span
                    className="w-2 h-2 rounded-full"
                    style={{ backgroundColor: b.color }}
                  />
                  {b.label} {b.pct.toFixed(0)}%
                </span>
              ))}
            </div>
          </button>

          {/* Top Movers */}
          <div className="space-y-2">
            <div className="flex items-center justify-between">
              <h2 className="text-sm font-bold text-slate-900 dark:text-white">
                Penggerak Hari Ini
              </h2>
              <span className="text-[11px] text-slate-400">Top Gainers & Losers</span>
            </div>
            <div className="flex gap-2.5 overflow-x-auto no-scrollbar pb-1">
              {movers.map((m) => (
                <button
                  key={m.id}
                  type="button"
                  onClick={() => onSelectAsset(m.id)}
                  className="shrink-0 w-32 p-3 rounded-2xl bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 text-left space-y-1.5 hover:border-[#3B5BFF]/50 transition-colors"
                >
                  <div className="flex items-center justify-between">
                    <span className="text-xs font-extrabold text-slate-900 dark:text-white">
                      {m.ticker}
                    </span>
                  </div>
                  <PriceTickerChip
                    pct={m.dayPct}
                    tickDirection={m.tickDirection}
                    compact
                  />
                  <div className="text-[11px] text-slate-500 dark:text-slate-400 tabular-nums truncate">
                    {formatMoney(
                      toDisplayCurrency(m.currentPrice, m.currency, currency),
                      currency,
                      { compact: true }
                    )}
                  </div>
                </button>
              ))}
            </div>
          </div>

          {/* Holdings List */}
          <div className="space-y-2">
            <div className="flex items-center justify-between">
              <h2 className="text-sm font-bold text-slate-900 dark:text-white">
                Daftar Aset ({filteredAssets.length})
              </h2>
              <button
                type="button"
                onClick={() => onNavigate('portfolio')}
                className="text-xs font-semibold text-[#3B5BFF]"
              >
                Semua
              </button>
            </div>

            <div className="space-y-2">
              {filteredAssets.map((asset) => {
                const marketVal = toDisplayCurrency(
                  asset.currentPrice * asset.qty,
                  asset.currency,
                  currency
                );
                const costVal = toDisplayCurrency(
                  asset.avgBuyPrice * asset.qty,
                  asset.currency,
                  currency
                );
                const pl = marketVal - costVal;
                const plPct = costVal > 0 ? (pl / costVal) * 100 : 0;
                const dayPct =
                  ((asset.currentPrice - asset.prevClosePrice) / (asset.prevClosePrice || 1)) *
                  100;

                return (
                  <div
                    key={asset.id}
                    className="rounded-2xl p-3.5 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 flex items-center gap-3 hover:border-[#3B5BFF]/40 transition-colors"
                  >
                    <button
                      type="button"
                      onClick={() => onSelectAsset(asset.id)}
                      className="flex-1 flex items-center gap-3 text-left min-w-0"
                    >
                      <AssetAvatar ticker={asset.ticker} category={asset.category} />
                      <div className="flex-1 min-w-0">
                        <div className="flex items-center gap-1.5">
                          <span className="text-sm font-bold text-slate-900 dark:text-white truncate">
                            {asset.ticker}
                          </span>
                          <span className="text-[10px] px-1.5 py-0.5 rounded-md bg-slate-100 dark:bg-slate-800 text-slate-500 dark:text-slate-400">
                            {asset.platform}
                          </span>
                        </div>
                        <div className="text-[11px] text-slate-500 dark:text-slate-400 truncate">
                          {formatQty(asset.qty, asset.unit)} ·{' '}
                          <span className="tabular-nums">
                            {formatMoney(
                              toDisplayCurrency(asset.currentPrice, asset.currency, currency),
                              currency
                            )}
                          </span>
                        </div>
                      </div>
                      <div className="text-right shrink-0 space-y-0.5">
                        <div className="text-sm font-bold text-slate-900 dark:text-white tabular-nums">
                          {formatMoney(marketVal, currency, {
                            compact: true,
                            hide: hideBalance,
                          })}
                        </div>
                        <div className="flex items-center justify-end gap-1">
                          <PriceTickerChip
                            pct={dayPct}
                            tickDirection={asset.tickDirection}
                            compact
                          />
                        </div>
                        <div
                          className={`text-[10px] font-semibold tabular-nums ${
                            pl >= 0 ? 'text-[#12B76A]' : 'text-[#F04438]'
                          }`}
                        >
                          P/L {formatPct(plPct)}
                        </div>
                      </div>
                    </button>
                    <button
                      type="button"
                      onClick={() => setActionAsset(asset)}
                      aria-label={`Opsi untuk ${asset.ticker}`}
                      className="p-1.5 text-slate-400 hover:text-slate-700 dark:hover:text-slate-200 rounded-lg"
                    >
                      <MoreHorizontal className="w-4 h-4" />
                    </button>
                  </div>
                );
              })}
            </div>
          </div>

          {/* Active Alerts Summary */}
          <button
            type="button"
            onClick={() => onNavigate('alerts')}
            className="w-full text-left rounded-2xl p-3.5 bg-[#3B5BFF]/6 dark:bg-[#3B5BFF]/12 border border-[#3B5BFF]/20 flex items-center justify-between"
          >
            <div className="flex items-center gap-3">
              <div className="w-9 h-9 rounded-xl bg-[#3B5BFF] text-white flex items-center justify-center">
                <BellPlus className="w-4 h-4" />
              </div>
              <div>
                <div className="text-xs font-bold text-slate-900 dark:text-white">
                  {alerts.filter((a) => a.active).length} Alert Harga Aktif
                </div>
                <div className="text-[11px] text-slate-500 dark:text-slate-400">
                  Pantau target profit & stop-loss otomatis
                </div>
              </div>
            </div>
            <span className="text-xs font-bold text-[#3B5BFF]">Kelola</span>
          </button>

          {/* Disclaimer */}
          <p className="text-[10px] text-center text-slate-400 leading-relaxed px-2 pt-1">
            Disclaimer: FOLIO adalah alat pencatatan & pemantauan portofolio. Informasi yang
            ditampilkan bukan merupakan nasihat investasi atau rekomendasi jual/beli.
          </p>
        </>
      )}

      {/* Quick Swipe/Action Sheet for Asset */}
      {actionAsset && (
        <div className="fixed inset-0 z-50 bg-black/40 flex items-end justify-center p-3">
          <div className="w-full max-w-[366px] rounded-3xl bg-white dark:bg-slate-900 p-4 space-y-2 shadow-2xl border border-slate-200 dark:border-slate-800">
            <div className="flex items-center justify-between pb-2 border-b border-slate-100 dark:border-slate-800">
              <div>
                <div className="text-sm font-bold text-slate-900 dark:text-white">
                  {actionAsset.ticker} — {actionAsset.name}
                </div>
                <div className="text-[11px] text-slate-500">{actionAsset.platform}</div>
              </div>
              <button
                type="button"
                onClick={() => setActionAsset(null)}
                className="text-xs font-semibold text-slate-400 px-2 py-1"
              >
                Tutup
              </button>
            </div>
            <button
              type="button"
              onClick={() => {
                onSelectAsset(actionAsset.id);
                setActionAsset(null);
              }}
              className="w-full text-left px-3 py-3 rounded-xl text-sm font-semibold text-slate-800 dark:text-slate-200 hover:bg-slate-100 dark:hover:bg-slate-800"
            >
              Lihat Detail & Edit Posisi
            </button>
            <button
              type="button"
              onClick={() => {
                setActionAsset(null);
                onNavigate('alerts');
              }}
              className="w-full text-left px-3 py-3 rounded-xl text-sm font-semibold text-slate-800 dark:text-slate-200 hover:bg-slate-100 dark:hover:bg-slate-800"
            >
              Buat Alert Harga
            </button>
            <button
              type="button"
              onClick={() => {
                onDeleteAsset(actionAsset.id);
                setActionAsset(null);
              }}
              className="w-full text-left px-3 py-3 rounded-xl text-sm font-semibold text-[#F04438] hover:bg-[#F04438]/10 flex items-center gap-2"
            >
              <Trash2 className="w-4 h-4" />
              <span>Hapus dari Portofolio</span>
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
