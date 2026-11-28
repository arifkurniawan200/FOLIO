import React, { useMemo, useState } from 'react';
import {
  AlertTriangle,
  Bell,
  BellPlus,
  Calendar,
  ChevronLeft,
  Moon,
  Plus,
  Sparkles,
  Trash2,
} from 'lucide-react';
import {
  AlertRule,
  AlertType,
  Asset,
  Currency,
  ScreenId,
  WatchlistItem,
} from '../../types/folio';
import { formatMoney, toDisplayCurrency } from '../../utils/format';
import { AssetAvatar, FolioButton, PriceTickerChip } from '../ui/FolioPrimitives';
import {
  AllocationDonut,
  InteractivePerformanceChart,
  Sparkline,
} from '../charts/InteractiveChart';

export function WatchlistScreen({
  watchlist,
  currency,
  onNavigate,
  onQuickAddTicker,
}: {
  watchlist: WatchlistItem[];
  currency: Currency;
  onNavigate: (screen: ScreenId) => void;
  onQuickAddTicker: (item: WatchlistItem) => void;
}) {
  return (
    <div className="px-5 pt-4 pb-24 space-y-4">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-xl font-extrabold text-slate-900 dark:text-white">Watchlist</h1>
          <p className="text-xs text-slate-500 dark:text-slate-400">
            Pantau aset incaran secara live sebelum membeli
          </p>
        </div>
        <button
          type="button"
          onClick={() => onNavigate('alerts')}
          className="px-3 py-1.5 rounded-full bg-[#3B5BFF]/10 text-[#3B5BFF] text-xs font-bold"
        >
          Kelola Alert
        </button>
      </div>

      <div className="space-y-2.5">
        {watchlist.map((item) => {
          const dayPct =
            ((item.currentPrice - item.prevClosePrice) / (item.prevClosePrice || 1)) * 100;
          const up = dayPct >= 0;
          return (
            <div
              key={item.id}
              className="p-3.5 rounded-2xl bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 flex items-center gap-3"
            >
              <AssetAvatar ticker={item.ticker} category={item.category} />
              <div className="flex-1 min-w-0">
                <div className="text-sm font-bold text-slate-900 dark:text-white">
                  {item.ticker}
                </div>
                <div className="text-[11px] text-slate-400 truncate">{item.name}</div>
              </div>
              <Sparkline data={item.sparkline} positive={up} />
              <div className="text-right shrink-0 space-y-1">
                <div className="text-xs font-bold text-slate-900 dark:text-white tabular-nums">
                  {formatMoney(
                    toDisplayCurrency(item.currentPrice, item.currency, currency),
                    currency
                  )}
                </div>
                <PriceTickerChip pct={dayPct} tickDirection={item.tickDirection} compact />
              </div>
              <button
                type="button"
                onClick={() => onQuickAddTicker(item)}
                title="Tambah ke Portofolio"
                className="w-8 h-8 rounded-xl bg-slate-100 dark:bg-slate-800 flex items-center justify-center text-[#3B5BFF] hover:bg-[#3B5BFF] hover:text-white transition-colors shrink-0"
              >
                <Plus className="w-4 h-4" />
              </button>
            </div>
          );
        })}
      </div>
    </div>
  );
}

const ALERT_TYPE_LABELS: Record<AlertType, string> = {
  price_above: 'Harga di atas',
  price_below: 'Harga di bawah',
  pct_change: 'Perubahan % harian',
  take_profit: 'Target Profit',
  stop_loss: 'Stop-Loss',
  allocation_drift: 'Alokasi menyimpang',
  dividend: 'Pengumuman Dividen',
};

export function AlertsScreen({
  alerts,
  onBack,
  onToggleAlert,
  onDeleteAlert,
  onCreateAlert,
  prefillTicker,
}: {
  alerts: AlertRule[];
  onBack: () => void;
  onToggleAlert: (id: string) => void;
  onDeleteAlert: (id: string) => void;
  onCreateAlert: (rule: Omit<AlertRule, 'id'>) => void;
  prefillTicker?: string;
}) {
  const [showForm, setShowForm] = useState(Boolean(prefillTicker));
  const [ticker, setTicker] = useState(prefillTicker || 'BBCA');
  const [type, setType] = useState<AlertType>('price_above');
  const [target, setTarget] = useState('10500');
  const [push, setPush] = useState(true);
  const [email, setEmail] = useState(false);
  const [quietHours, setQuietHours] = useState(true);

  const handleSave = (e: React.FormEvent) => {
    e.preventDefault();
    onCreateAlert({
      ticker: ticker.toUpperCase(),
      assetName: ticker.toUpperCase(),
      type,
      targetValue: parseFloat(target) || 0,
      unitLabel: type === 'pct_change' || type === 'allocation_drift' ? '%' : 'Rp',
      channelPush: push,
      channelEmail: email,
      active: true,
    });
    setShowForm(false);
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
        <div className="text-sm font-extrabold text-slate-900 dark:text-white">
          Alert & Pengingat
        </div>
        <button
          type="button"
          onClick={() => setShowForm((s) => !s)}
          className="w-9 h-9 rounded-full bg-[#3B5BFF] text-white flex items-center justify-center"
        >
          <BellPlus className="w-4 h-4" />
        </button>
      </div>

      {/* Quiet Hours Setting */}
      <div className="p-3.5 rounded-2xl bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 flex items-center justify-between">
        <div className="flex items-center gap-2.5">
          <Moon className="w-4 h-4 text-[#3B5BFF]" />
          <div>
            <div className="text-xs font-bold text-slate-900 dark:text-white">
              Jam Tenang (22:00 – 06:00)
            </div>
            <div className="text-[11px] text-slate-400">Tunda notifikasi push saat malam</div>
          </div>
        </div>
        <button
          type="button"
          onClick={() => setQuietHours((q) => !q)}
          className={`w-11 h-6 rounded-full transition-colors p-0.5 ${
            quietHours ? 'bg-[#3B5BFF]' : 'bg-slate-300 dark:bg-slate-700'
          }`}
        >
          <div
            className={`w-5 h-5 rounded-full bg-white transition-transform ${
              quietHours ? 'translate-x-5' : 'translate-x-0'
            }`}
          />
        </button>
      </div>

      {showForm && (
        <form
          onSubmit={handleSave}
          className="p-4 rounded-[20px] bg-white dark:bg-[#131A29] border border-[#3B5BFF]/40 space-y-3"
        >
          <div className="text-xs font-bold text-slate-900 dark:text-white">Buat Alert Baru</div>
          <div className="grid grid-cols-2 gap-2">
            <div>
              <label className="text-[11px] text-slate-500">Ticker Aset</label>
              <input
                type="text"
                value={ticker}
                onChange={(e) => setTicker(e.target.value)}
                className="w-full h-10 px-3 mt-1 rounded-xl bg-slate-50 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 text-xs font-bold text-slate-900 dark:text-white"
              />
            </div>
            <div>
              <label className="text-[11px] text-slate-500">Kondisi</label>
              <select
                value={type}
                onChange={(e) => setType(e.target.value as AlertType)}
                className="w-full h-10 px-2 mt-1 rounded-xl bg-slate-50 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 text-xs text-slate-900 dark:text-white"
              >
                {Object.entries(ALERT_TYPE_LABELS).map(([k, lbl]) => (
                  <option key={k} value={k}>
                    {lbl}
                  </option>
                ))}
              </select>
            </div>
          </div>
          <div>
            <label className="text-[11px] text-slate-500">Nilai Target</label>
            <input
              type="number"
              step="any"
              value={target}
              onChange={(e) => setTarget(e.target.value)}
              className="w-full h-10 px-3 mt-1 rounded-xl bg-slate-50 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 text-sm font-bold text-slate-900 dark:text-white tabular-nums"
            />
          </div>
          <div className="flex items-center gap-4 text-xs text-slate-700 dark:text-slate-300">
            <label className="flex items-center gap-1.5">
              <input
                type="checkbox"
                checked={push}
                onChange={(e) => setPush(e.target.checked)}
                className="accent-[#3B5BFF]"
              />
              Push Notif
            </label>
            <label className="flex items-center gap-1.5">
              <input
                type="checkbox"
                checked={email}
                onChange={(e) => setEmail(e.target.checked)}
                className="accent-[#3B5BFF]"
              />
              Email
            </label>
          </div>
          <FolioButton type="submit" fullWidth>
            Simpan Alert (Haptic Cue)
          </FolioButton>
        </form>
      )}

      {/* Alerts List */}
      <div className="space-y-2">
        {alerts.map((al) => (
          <div
            key={al.id}
            className="p-3.5 rounded-2xl bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 flex items-center justify-between gap-3"
          >
            <div className="min-w-0">
              <div className="flex items-center gap-2">
                <span className="text-sm font-bold text-slate-900 dark:text-white">
                  {al.ticker}
                </span>
                <span className="text-[10px] px-2 py-0.5 rounded-full bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300 font-medium">
                  {ALERT_TYPE_LABELS[al.type]}
                </span>
                {al.triggered && (
                  <span className="text-[10px] px-2 py-0.5 rounded-full bg-[#12B76A]/15 text-[#12B76A] font-bold">
                    Terpicu
                  </span>
                )}
              </div>
              <div className="text-xs text-slate-500 mt-0.5 tabular-nums">
                Target: {al.targetValue.toLocaleString('id-ID')} {al.unitLabel} ·{' '}
                {[al.channelPush && 'Push', al.channelEmail && 'Email'].filter(Boolean).join(', ')}
              </div>
            </div>
            <div className="flex items-center gap-2 shrink-0">
              <button
                type="button"
                onClick={() => onToggleAlert(al.id)}
                className={`w-10 h-5.5 rounded-full p-0.5 transition-colors ${
                  al.active ? 'bg-[#12B76A]' : 'bg-slate-300 dark:bg-slate-700'
                }`}
              >
                <div
                  className={`w-4.5 h-4.5 rounded-full bg-white transition-transform ${
                    al.active ? 'translate-x-4.5' : 'translate-x-0'
                  }`}
                />
              </button>
              <button
                type="button"
                onClick={() => onDeleteAlert(al.id)}
                className="p-1.5 text-slate-400 hover:text-[#F04438]"
              >
                <Trash2 className="w-4 h-4" />
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

export function AnalyticsScreen({
  assets,
  currency,
  hideBalance,
  onBack,
}: {
  assets: Asset[];
  currency: Currency;
  hideBalance: boolean;
  onBack: () => void;
}) {
  const [groupBy, setGroupBy] = useState<'category' | 'sector' | 'platform'>('category');
  const [chartType, setChartType] = useState<'donut' | 'treemap'>('donut');

  const slices = useMemo(() => {
    const map: Record<string, number> = {};
    assets.forEach((a) => {
      const key =
        groupBy === 'category' ? a.category : groupBy === 'sector' ? a.sector : a.platform;
      const val = toDisplayCurrency(a.currentPrice * a.qty, a.currency, currency);
      map[key] = (map[key] || 0) + val;
    });
    const colors = ['#3B5BFF', '#12B76A', '#F79009', '#7A5AF8', '#06AED4', '#F04438'];
    return Object.entries(map)
      .sort((a, b) => b[1] - a[1])
      .map(([label, value], i) => ({
        label,
        value,
        color: colors[i % colors.length],
      }));
  }, [assets, groupBy, currency]);

  const totalVal = slices.reduce((s, x) => s + x.value, 0) || 1;
  const topSlice = slices[0];
  const topPct = topSlice ? (topSlice.value / totalVal) * 100 : 0;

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
          Analisis & Insight
        </div>
        <div className="w-9" />
      </div>

      {/* Insight Ringkas */}
      <div className="rounded-[20px] p-4 bg-[#3B5BFF]/8 dark:bg-[#3B5BFF]/15 border border-[#3B5BFF]/20 space-y-2.5">
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2 text-xs font-bold text-[#3B5BFF] dark:text-[#849BFF]">
            <Sparkles className="w-4 h-4" />
            <span>Ringkasan Mingguan & Skor Diversifikasi</span>
          </div>
          <span className="px-2 py-0.5 rounded-full bg-[#12B76A] text-white text-[11px] font-bold">
            82/100
          </span>
        </div>
        <p className="text-xs text-slate-700 dark:text-slate-200 leading-relaxed">
          Minggu ini portofoliomu tumbuh <strong>+2,84%</strong>, unggul dibanding IHSG (+0,91%).
        </p>
        {topPct > 40 && (
          <div className="flex items-start gap-2 p-2.5 rounded-xl bg-amber-500/10 text-amber-800 dark:text-amber-200 text-[11px]">
            <AlertTriangle className="w-4 h-4 shrink-0 mt-0.5" />
            <span>
              Konsentrasi Risiko: {topPct.toFixed(0)}% portofolio berada di{' '}
              <strong>{topSlice.label}</strong>. Pertimbangkan penyeimbangan berkala.
            </span>
          </div>
        )}
      </div>

      {/* Allocation Card */}
      <div className="rounded-[20px] p-4 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-3">
        <div className="flex items-center justify-between">
          <div className="flex gap-1 bg-slate-100 dark:bg-slate-800 p-0.5 rounded-xl">
            {(
              [
                ['category', 'Kelas'],
                ['sector', 'Sektor'],
                ['platform', 'Platform'],
              ] as const
            ).map(([k, lbl]) => (
              <button
                key={k}
                type="button"
                onClick={() => setGroupBy(k)}
                className={`px-2.5 py-1 rounded-lg text-[11px] font-bold ${
                  groupBy === k
                    ? 'bg-white dark:bg-slate-700 text-slate-900 dark:text-white'
                    : 'text-slate-500'
                }`}
              >
                {lbl}
              </button>
            ))}
          </div>
          <div className="flex gap-1 bg-slate-100 dark:bg-slate-800 p-0.5 rounded-xl">
            <button
              type="button"
              onClick={() => setChartType('donut')}
              className={`px-2 py-1 rounded-lg text-[11px] font-bold ${
                chartType === 'donut'
                  ? 'bg-white dark:bg-slate-700 text-[#3B5BFF]'
                  : 'text-slate-500'
              }`}
            >
              Donut
            </button>
            <button
              type="button"
              onClick={() => setChartType('treemap')}
              className={`px-2 py-1 rounded-lg text-[11px] font-bold ${
                chartType === 'treemap'
                  ? 'bg-white dark:bg-slate-700 text-[#3B5BFF]'
                  : 'text-slate-500'
              }`}
            >
              Treemap
            </button>
          </div>
        </div>

        {chartType === 'donut' ? (
          <AllocationDonut slices={slices} currency={currency} hideBalance={hideBalance} />
        ) : (
          <div className="grid grid-cols-6 gap-1.5 h-36">
            {slices.slice(0, 6).map((s, idx) => {
              const pct = (s.value / totalVal) * 100;
              const colSpan = idx === 0 ? 'col-span-3 row-span-2' : idx === 1 ? 'col-span-3' : 'col-span-2';
              return (
                <div
                  key={s.label}
                  style={{ backgroundColor: s.color }}
                  className={`${colSpan} rounded-xl p-2.5 text-white flex flex-col justify-between overflow-hidden`}
                >
                  <span className="text-[11px] font-bold truncate">{s.label}</span>
                  <span className="text-xs font-extrabold tabular-nums">{pct.toFixed(1)}%</span>
                </div>
              );
            })}
          </div>
        )}
      </div>

      {/* Benchmark Comparison */}
      <div className="rounded-[20px] p-4 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-2">
        <div className="flex items-center justify-between text-xs">
          <span className="font-bold text-slate-900 dark:text-white">
            Performa Portofolio vs IHSG (YTD)
          </span>
          <span className="text-[#12B76A] font-bold tabular-nums">+14,2% vs +4,1%</span>
        </div>
        <InteractivePerformanceChart
          series={[100, 102, 101, 105, 107, 109, 111, 113, 114.2]}
          benchmarkSeries={[100, 100.5, 99.8, 101.2, 102, 102.5, 103, 103.6, 104.1]}
          benchmarkLabel="IHSG"
          labels={['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep']}
          currency={currency}
          hideBalance={hideBalance}
          height={120}
        />
      </div>

      {/* Dividen Kalender */}
      <div className="rounded-[20px] p-4 bg-white dark:bg-[#131A29] border border-slate-200/80 dark:border-slate-800 space-y-2.5">
        <div className="flex items-center gap-2 text-xs font-bold text-slate-900 dark:text-white">
          <Calendar className="w-4 h-4 text-[#12B76A]" />
          <span>Kalender Dividen & Kupon Mendatang</span>
        </div>
        <div className="space-y-2 text-xs">
          <div className="flex items-center justify-between py-1.5 border-b border-slate-100 dark:border-slate-800">
            <div>
              <div className="font-bold text-slate-900 dark:text-white">SBR013-T4 (Kupon)</div>
              <div className="text-[11px] text-slate-400">Estimasi cair 10 Mar</div>
            </div>
            <span className="font-bold text-[#12B76A] tabular-nums">+Rp 137.500</span>
          </div>
          <div className="flex items-center justify-between py-1.5">
            <div>
              <div className="font-bold text-slate-900 dark:text-white">BBCA (Dividen Final)</div>
              <div className="text-[11px] text-slate-400">Cum-date est. April</div>
            </div>
            <span className="font-bold text-[#12B76A] tabular-nums">+Rp 405.000</span>
          </div>
        </div>
      </div>

      <p className="text-[10px] text-center text-slate-400">
        Disclaimer: Skor diversifikasi bersifat informatif dan bukan nasihat investasi.
      </p>
    </div>
  );
}
