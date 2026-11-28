import React, { useEffect, useState } from 'react';
import {
  Bookmark,
  Briefcase,
  Home,
  LayoutGrid,
  Monitor,
  Moon,
  Plus,
  Smartphone,
  Sun,
  User,
} from 'lucide-react';
import {
  ActivityNotification,
  AlertRule,
  Asset,
  Currency,
  DataStatus,
  ScreenId,
  ThemeMode,
  Transaction,
  UIStateMode,
  ViewMode,
  WatchlistItem,
} from './types/folio';
import {
  INITIAL_ALERTS,
  INITIAL_ASSETS,
  INITIAL_NOTIFICATIONS,
  INITIAL_PORTFOLIOS,
  INITIAL_WATCHLIST,
} from './data/mockData';
import {
  AuthScreen,
  SetupFirstPortfolioScreen,
  SplashOnboardingScreen,
} from './components/screens/OnboardingFlow';
import { HomeScreen } from './components/screens/HomeScreen';
import { PortfolioDetailScreen } from './components/screens/PortfolioDetailScreen';
import { AssetDetailScreen } from './components/screens/AssetDetailScreen';
import { AddAssetScreen } from './components/screens/AddAssetScreen';
import { ImportDataScreen } from './components/screens/ImportDataScreen';
import {
  AlertsScreen,
  AnalyticsScreen,
  WatchlistScreen,
} from './components/screens/WatchlistAlertsAnalytics';
import {
  NotificationsScreen,
  PaywallScreen,
  SettingsScreen,
} from './components/screens/NotificationsSettingsScreens';
import { TabletDashboard } from './components/screens/TabletDashboard';
import { DesignSystemView } from './components/screens/DesignSystemView';

const SCREEN_LIST: { id: ScreenId; label: string }[] = [
  { id: 'home', label: '4. Home' },
  { id: 'splash', label: '1. Onboarding' },
  { id: 'auth', label: '2. Masuk/PIN' },
  { id: 'setup', label: '3. Setup Awal' },
  { id: 'portfolio', label: '5. Portofolio' },
  { id: 'asset-detail', label: '6. Detail Aset' },
  { id: 'add-asset', label: '7. Tambah Aset' },
  { id: 'import', label: '8. Impor Data' },
  { id: 'watchlist', label: '9. Watchlist' },
  { id: 'alerts', label: '10. Alert' },
  { id: 'analytics', label: '11. Analisis' },
  { id: 'notifications', label: '12. Notifikasi' },
  { id: 'settings', label: '13. Pengaturan' },
  { id: 'paywall', label: '14. Paywall' },
];

export default function App() {
  const [viewMode, setViewMode] = useState<ViewMode>('mobile');
  const [theme, setTheme] = useState<ThemeMode>('light');
  const [screen, setScreen] = useState<ScreenId>('home');
  const [currency, setCurrency] = useState<Currency>('IDR');
  const [hideBalance, setHideBalance] = useState(false);
  const [dataStatus, setDataStatus] = useState<DataStatus>('live');
  const [uiState, setUiState] = useState<UIStateMode>('normal');
  const [reduceMotion, setReduceMotion] = useState(false);

  const [portfolios] = useState(INITIAL_PORTFOLIOS);
  const [activePortfolioId, setActivePortfolioId] = useState('all');
  const [assets, setAssets] = useState<Asset[]>(INITIAL_ASSETS);
  const [selectedAssetId, setSelectedAssetId] = useState<string>(INITIAL_ASSETS[0].id);
  const [watchlist, setWatchlist] = useState<WatchlistItem[]>(INITIAL_WATCHLIST);
  const [alerts, setAlerts] = useState<AlertRule[]>(INITIAL_ALERTS);
  const [alertPrefillTicker, setAlertPrefillTicker] = useState<string | undefined>(undefined);
  const [notifications, setNotifications] = useState<ActivityNotification[]>(INITIAL_NOTIFICATIONS);
  const [toast, setToast] = useState<string | null>(null);

  const showToast = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 2600);
  };

  // Real-time price tick simulation
  useEffect(() => {
    if (dataStatus !== 'live') return;
    const interval = setInterval(() => {
      setAssets((prev) => {
        const idx = Math.floor(Math.random() * prev.length);
        return prev.map((a, i) => {
          if (i !== idx || a.isCustom || a.category === 'Obligasi/SBN') {
            return a.tickDirection ? { ...a, tickDirection: 'neutral' } : a;
          }
          const deltaPct = (Math.random() - 0.48) * 0.006;
          const nextPrice = Math.max(1, a.currentPrice * (1 + deltaPct));
          const dir = nextPrice >= a.currentPrice ? 'up' : 'down';
          return {
            ...a,
            currentPrice: nextPrice,
            tickDirection: reduceMotion ? 'neutral' : dir,
          };
        });
      });

      setWatchlist((prev) => {
        const idx = Math.floor(Math.random() * prev.length);
        return prev.map((w, i) => {
          if (i !== idx) return w.tickDirection ? { ...w, tickDirection: 'neutral' } : w;
          const deltaPct = (Math.random() - 0.48) * 0.006;
          const nextPrice = Math.max(1, w.currentPrice * (1 + deltaPct));
          return {
            ...w,
            currentPrice: nextPrice,
            tickDirection: reduceMotion ? 'neutral' : nextPrice >= w.currentPrice ? 'up' : 'down',
          };
        });
      });
    }, 2800);
    return () => clearInterval(interval);
  }, [dataStatus, reduceMotion]);

  const cycleDataStatus = () => {
    const order: DataStatus[] = ['live', 'delayed', 'closed', 'offline'];
    const next = order[(order.indexOf(dataStatus) + 1) % order.length];
    setDataStatus(next);
  };

  const handleAddAsset = (newAsset: Asset) => {
    setAssets((prev) => [newAsset, ...prev]);
    showToast(`${newAsset.ticker} ditambahkan ke portofolio`);
  };

  const handleDeleteAsset = (assetId: string) => {
    const target = assets.find((a) => a.id === assetId);
    setAssets((prev) => prev.filter((a) => a.id !== assetId));
    if (target) showToast(`${target.ticker} dihapus`);
  };

  const handleAddTransaction = (assetId: string, tx: Omit<Transaction, 'id'>) => {
    setAssets((prev) =>
      prev.map((a) => {
        if (a.id !== assetId) return a;
        const newTx: Transaction = { ...tx, id: `tx-${Date.now()}` };
        let nextQty = a.qty;
        let nextAvg = a.avgBuyPrice;
        let nextDiv = a.dividendReceived;
        if (tx.type === 'buy') {
          const totalCost = a.qty * a.avgBuyPrice + tx.qty * tx.price;
          nextQty = a.qty + tx.qty;
          nextAvg = nextQty > 0 ? totalCost / nextQty : a.avgBuyPrice;
        } else if (tx.type === 'sell') {
          nextQty = Math.max(0, a.qty - tx.qty);
        } else if (tx.type === 'dividend') {
          nextDiv += tx.qty * tx.price;
        }
        return {
          ...a,
          qty: nextQty,
          avgBuyPrice: nextAvg,
          dividendReceived: nextDiv,
          transactions: [newTx, ...a.transactions],
        };
      })
    );
    showToast('Transaksi dicatat & rata-rata diperbarui');
  };

  const handleImportComplete = (imported: Asset[]) => {
    setAssets((prev) => [...imported, ...prev]);
    showToast(`${imported.length} aset berhasil diimpor`);
  };

  const handleCreateAlert = (rule: Omit<AlertRule, 'id'>) => {
    setAlerts((prev) => [{ ...rule, id: `al-${Date.now()}` }, ...prev]);
    showToast(`Alert ${rule.ticker} aktif (Haptic cue)`);
  };

  const handleRunFlow = (flow: 'onboarding' | 'import' | 'alert') => {
    setViewMode('mobile');
    if (flow === 'onboarding') setScreen('splash');
    if (flow === 'import') setScreen('import');
    if (flow === 'alert') {
      setSelectedAssetId(assets[0]?.id ?? 'asset-bbca');
      setScreen('asset-detail');
    }
  };

  const selectedAsset = assets.find((a) => a.id === selectedAssetId) ?? assets[0];
  const unreadCount = notifications.filter((n) => !n.read).length;
  const showBottomBar = ['home', 'portfolio', 'watchlist', 'settings', 'analytics'].includes(
    screen
  );

  return (
    <div className={theme === 'dark' ? 'dark' : ''}>
      <div className="min-h-screen bg-[#F1F5F9] dark:bg-[#060911] text-slate-900 dark:text-slate-100 transition-colors">
        {/* Studio Control Bar */}
        <header className="sticky top-0 z-40 border-b border-slate-200 dark:border-slate-800 bg-white/90 dark:bg-[#0B0F19]/90 backdrop-blur-md">
          <div className="max-w-7xl mx-auto px-4 py-2.5 flex flex-wrap items-center justify-between gap-3">
            <div className="flex items-center gap-2.5">
              <div className="w-8 h-8 rounded-xl bg-[#3B5BFF] text-white font-extrabold flex items-center justify-center text-sm">
                F
              </div>
              <div>
                <div className="text-sm font-extrabold tracking-tight text-slate-900 dark:text-white leading-none">
                  FOLIO
                </div>
                <div className="text-[10px] text-slate-500 dark:text-slate-400">
                  Interactive Prototype & Design Spec
                </div>
              </div>
            </div>

            {/* View Mode Switcher */}
            <div className="flex items-center gap-1 bg-slate-100 dark:bg-slate-800 p-1 rounded-xl">
              <button
                type="button"
                onClick={() => setViewMode('mobile')}
                className={`px-3 py-1.5 rounded-lg text-xs font-bold flex items-center gap-1.5 transition-colors ${
                  viewMode === 'mobile'
                    ? 'bg-white dark:bg-slate-700 text-[#3B5BFF] dark:text-white shadow-xs'
                    : 'text-slate-500 dark:text-slate-400'
                }`}
              >
                <Smartphone className="w-3.5 h-3.5" />
                <span>Mobile (390×844)</span>
              </button>
              <button
                type="button"
                onClick={() => setViewMode('tablet')}
                className={`px-3 py-1.5 rounded-lg text-xs font-bold flex items-center gap-1.5 transition-colors ${
                  viewMode === 'tablet'
                    ? 'bg-white dark:bg-slate-700 text-[#3B5BFF] dark:text-white shadow-xs'
                    : 'text-slate-500 dark:text-slate-400'
                }`}
              >
                <Monitor className="w-3.5 h-3.5" />
                <span>Tablet / Web</span>
              </button>
              <button
                type="button"
                onClick={() => setViewMode('design-system')}
                className={`px-3 py-1.5 rounded-lg text-xs font-bold flex items-center gap-1.5 transition-colors ${
                  viewMode === 'design-system'
                    ? 'bg-white dark:bg-slate-700 text-[#3B5BFF] dark:text-white shadow-xs'
                    : 'text-slate-500 dark:text-slate-400'
                }`}
              >
                <LayoutGrid className="w-3.5 h-3.5" />
                <span>Figma Spec & Handoff</span>
              </button>
            </div>

            {/* Theme & State Controls */}
            <div className="flex items-center gap-2">
              {viewMode === 'mobile' && (
                <>
                  <select
                    aria-label="Pilih layar"
                    value={screen}
                    onChange={(e) => setScreen(e.target.value as ScreenId)}
                    className="h-8 px-2.5 rounded-xl bg-slate-100 dark:bg-slate-800 text-xs font-semibold text-slate-700 dark:text-slate-200 border border-slate-200 dark:border-slate-700"
                  >
                    {SCREEN_LIST.map((s) => (
                      <option key={s.id} value={s.id}>
                        {s.label}
                      </option>
                    ))}
                  </select>
                  <select
                    aria-label="Simulasi state UI"
                    value={uiState}
                    onChange={(e) => setUiState(e.target.value as UIStateMode)}
                    className="h-8 px-2.5 rounded-xl bg-slate-100 dark:bg-slate-800 text-xs font-semibold text-slate-700 dark:text-slate-200 border border-slate-200 dark:border-slate-700"
                  >
                    <option value="normal">State: Normal</option>
                    <option value="loading">State: Loading</option>
                    <option value="empty">State: Empty</option>
                    <option value="error">State: Error</option>
                    <option value="search-empty">State: Cari Kosong</option>
                  </select>
                </>
              )}

              <button
                type="button"
                onClick={() => setTheme((t) => (t === 'light' ? 'dark' : 'light'))}
                className="h-8 px-3 rounded-xl bg-slate-100 dark:bg-slate-800 text-xs font-bold flex items-center gap-1.5 text-slate-700 dark:text-slate-200"
              >
                {theme === 'dark' ? (
                  <>
                    <Sun className="w-3.5 h-3.5 text-amber-400" />
                    <span>Light</span>
                  </>
                ) : (
                  <>
                    <Moon className="w-3.5 h-3.5 text-[#3B5BFF]" />
                    <span>Dark</span>
                  </>
                )}
              </button>
            </div>
          </div>
        </header>

        {/* Main Stage */}
        {viewMode === 'mobile' && (
          <div className="py-6 px-4 flex flex-col items-center justify-center">
            {/* 390x844 Device Frame */}
            <div className="relative w-[390px] h-[844px] max-w-full rounded-[44px] bg-[#F8FAFC] dark:bg-[#0B0F19] border-[8px] border-slate-900 dark:border-slate-800 shadow-2xl overflow-hidden flex flex-col">
              {/* Mobile Status Bar */}
              <div className="shrink-0 h-11 px-6 flex items-center justify-between text-[11px] font-bold text-slate-900 dark:text-white bg-transparent select-none">
                <span>14:32</span>
                <div className="w-24 h-5 rounded-full bg-slate-900 dark:bg-black" />
                <span>5G · 92%</span>
              </div>

              {/* Scrollable Screen Body */}
              <div className="flex-1 overflow-y-auto no-scrollbar relative">
                {screen === 'splash' && (
                  <SplashOnboardingScreen onFinish={() => setScreen('auth')} />
                )}
                {screen === 'auth' && (
                  <AuthScreen onAuthenticated={() => setScreen('setup')} />
                )}
                {screen === 'setup' && (
                  <SetupFirstPortfolioScreen
                    onSelectMethod={(m) => {
                      if (m === 'manual') setScreen('add-asset');
                      else if (m === 'import') setScreen('import');
                      else setScreen('home');
                    }}
                  />
                )}
                {screen === 'home' && (
                  <HomeScreen
                    assets={assets}
                    portfolios={portfolios}
                    activePortfolioId={activePortfolioId}
                    onSelectPortfolio={setActivePortfolioId}
                    currency={currency}
                    onToggleCurrency={() => setCurrency((c) => (c === 'IDR' ? 'USD' : 'IDR'))}
                    hideBalance={hideBalance}
                    onToggleHideBalance={() => setHideBalance((h) => !h)}
                    dataStatus={dataStatus}
                    onCycleDataStatus={cycleDataStatus}
                    uiState={uiState}
                    onResetUiState={() => setUiState('normal')}
                    alerts={alerts}
                    unreadNotifCount={unreadCount}
                    onNavigate={setScreen}
                    onSelectAsset={(id) => {
                      setSelectedAssetId(id);
                      setScreen('asset-detail');
                    }}
                    onDeleteAsset={handleDeleteAsset}
                    onRefresh={() => showToast('Harga diperbarui')}
                  />
                )}
                {screen === 'portfolio' && (
                  <PortfolioDetailScreen
                    assets={assets}
                    portfolios={portfolios}
                    activePortfolioId={activePortfolioId}
                    onSelectPortfolio={setActivePortfolioId}
                    currency={currency}
                    hideBalance={hideBalance}
                    uiState={uiState}
                    onResetUiState={() => setUiState('normal')}
                    onSelectAsset={(id) => {
                      setSelectedAssetId(id);
                      setScreen('asset-detail');
                    }}
                    onNavigate={setScreen}
                  />
                )}
                {screen === 'asset-detail' && selectedAsset && (
                  <AssetDetailScreen
                    asset={selectedAsset}
                    currency={currency}
                    hideBalance={hideBalance}
                    dataStatus={dataStatus}
                    onBack={() => setScreen('home')}
                    onCreateAlert={(a) => {
                      setAlertPrefillTicker(a.ticker);
                      setScreen('alerts');
                    }}
                    onAddTransaction={handleAddTransaction}
                  />
                )}
                {screen === 'add-asset' && (
                  <AddAssetScreen
                    portfolios={portfolios}
                    onBack={() => setScreen('home')}
                    onAddAsset={handleAddAsset}
                  />
                )}
                {screen === 'import' && (
                  <ImportDataScreen
                    onBack={() => setScreen('home')}
                    onImportComplete={handleImportComplete}
                  />
                )}
                {screen === 'watchlist' && (
                  <WatchlistScreen
                    watchlist={watchlist}
                    currency={currency}
                    onNavigate={setScreen}
                    onQuickAddTicker={(w) => {
                      showToast(`Membuka Tambah Aset untuk ${w.ticker}`);
                      setScreen('add-asset');
                    }}
                  />
                )}
                {screen === 'alerts' && (
                  <AlertsScreen
                    alerts={alerts}
                    prefillTicker={alertPrefillTicker}
                    onBack={() => {
                      setAlertPrefillTicker(undefined);
                      setScreen('home');
                    }}
                    onToggleAlert={(id) =>
                      setAlerts((prev) =>
                        prev.map((a) => (a.id === id ? { ...a, active: !a.active } : a))
                      )
                    }
                    onDeleteAlert={(id) =>
                      setAlerts((prev) => prev.filter((a) => a.id !== id))
                    }
                    onCreateAlert={handleCreateAlert}
                  />
                )}
                {screen === 'analytics' && (
                  <AnalyticsScreen
                    assets={assets}
                    currency={currency}
                    hideBalance={hideBalance}
                    onBack={() => setScreen('home')}
                  />
                )}
                {screen === 'notifications' && (
                  <NotificationsScreen
                    notifications={notifications}
                    onBack={() => setScreen('home')}
                    onMarkAllRead={() =>
                      setNotifications((prev) => prev.map((n) => ({ ...n, read: true })))
                    }
                  />
                )}
                {screen === 'settings' && (
                  <SettingsScreen
                    theme={theme}
                    onToggleTheme={() => setTheme((t) => (t === 'light' ? 'dark' : 'light'))}
                    currency={currency}
                    onToggleCurrency={() => setCurrency((c) => (c === 'IDR' ? 'USD' : 'IDR'))}
                    reduceMotion={reduceMotion}
                    onToggleReduceMotion={() => setReduceMotion((r) => !r)}
                    onNavigate={setScreen}
                  />
                )}
                {screen === 'paywall' && <PaywallScreen onBack={() => setScreen('settings')} />}
              </div>

              {/* Toast Feedback */}
              {toast && (
                <div className="absolute top-14 left-1/2 -translate-x-1/2 z-50 px-4 py-2 rounded-full bg-slate-900 dark:bg-white text-white dark:text-slate-900 text-xs font-bold shadow-lg whitespace-nowrap">
                  {toast}
                </div>
              )}

              {/* Bottom Tab Bar (5 Items: Beranda, Portofolio, (+) Tambah, Watchlist, Profil) */}
              {showBottomBar && (
                <nav className="shrink-0 h-20 pb-3 px-3 bg-white/95 dark:bg-[#0F1523]/95 backdrop-blur-md border-t border-slate-200/80 dark:border-slate-800 flex items-center justify-around">
                  <button
                    type="button"
                    onClick={() => setScreen('home')}
                    className={`flex flex-col items-center gap-1 min-w-[56px] ${
                      screen === 'home' ? 'text-[#3B5BFF]' : 'text-slate-400'
                    }`}
                  >
                    <Home className="w-5 h-5" />
                    <span className="text-[10px] font-bold">Beranda</span>
                  </button>

                  <button
                    type="button"
                    onClick={() => setScreen('portfolio')}
                    className={`flex flex-col items-center gap-1 min-w-[56px] ${
                      screen === 'portfolio' ? 'text-[#3B5BFF]' : 'text-slate-400'
                    }`}
                  >
                    <Briefcase className="w-5 h-5" />
                    <span className="text-[10px] font-bold">Portofolio</span>
                  </button>

                  <button
                    type="button"
                    onClick={() => setScreen('add-asset')}
                    aria-label="Tambah Aset"
                    className="-mt-5 w-13 h-13 rounded-2xl bg-[#3B5BFF] hover:bg-[#2F4CE6] text-white shadow-lg shadow-[#3B5BFF]/30 flex items-center justify-center transition-transform active:scale-95"
                  >
                    <Plus className="w-6 h-6" />
                  </button>

                  <button
                    type="button"
                    onClick={() => setScreen('watchlist')}
                    className={`flex flex-col items-center gap-1 min-w-[56px] ${
                      screen === 'watchlist' ? 'text-[#3B5BFF]' : 'text-slate-400'
                    }`}
                  >
                    <Bookmark className="w-5 h-5" />
                    <span className="text-[10px] font-bold">Watchlist</span>
                  </button>

                  <button
                    type="button"
                    onClick={() => setScreen('settings')}
                    className={`flex flex-col items-center gap-1 min-w-[56px] ${
                      screen === 'settings' ? 'text-[#3B5BFF]' : 'text-slate-400'
                    }`}
                  >
                    <User className="w-5 h-5" />
                    <span className="text-[10px] font-bold">Profil</span>
                  </button>
                </nav>
              )}
            </div>
          </div>
        )}

        {viewMode === 'tablet' && (
          <TabletDashboard
            assets={assets}
            portfolios={portfolios}
            activePortfolioId={activePortfolioId}
            onSelectPortfolio={setActivePortfolioId}
            currency={currency}
            onToggleCurrency={() => setCurrency((c) => (c === 'IDR' ? 'USD' : 'IDR'))}
            hideBalance={hideBalance}
            onToggleHideBalance={() => setHideBalance((h) => !h)}
            dataStatus={dataStatus}
            alerts={alerts}
            onOpenMobileScreen={(s) => {
              setViewMode('mobile');
              setScreen(s);
            }}
          />
        )}

        {viewMode === 'design-system' && <DesignSystemView onRunFlow={handleRunFlow} />}
      </div>
    </div>
  );
}
