export type AssetCategory =
  | 'Saham IDX'
  | 'Saham US'
  | 'Reksa Dana'
  | 'Kripto'
  | 'Emas'
  | 'Obligasi/SBN'
  | 'Deposito'
  | 'Properti'
  | 'Aset Kustom';

export type DataStatus = 'live' | 'delayed' | 'offline' | 'closed';

export type UIStateMode = 'normal' | 'loading' | 'empty' | 'error' | 'search-empty';

export type Currency = 'IDR' | 'USD';

export type ThemeMode = 'light' | 'dark';

export type PeriodKey = '1H' | '1M' | '3B' | '1T' | 'YTD' | 'Semua';

export type ScreenId =
  | 'splash'
  | 'auth'
  | 'setup'
  | 'home'
  | 'portfolio'
  | 'asset-detail'
  | 'add-asset'
  | 'import'
  | 'watchlist'
  | 'alerts'
  | 'analytics'
  | 'notifications'
  | 'settings'
  | 'paywall';

export type ViewMode = 'mobile' | 'tablet' | 'design-system';

export interface Portfolio {
  id: string;
  name: string;
  description: string;
  color: string;
}

export interface Transaction {
  id: string;
  type: 'buy' | 'sell' | 'dividend';
  qty: number;
  price: number;
  date: string;
  platform: string;
  note?: string;
}

export interface Asset {
  id: string;
  portfolioId: string;
  ticker: string;
  name: string;
  category: AssetCategory;
  sector: string;
  platform: string;
  qty: number;
  unit: string;
  avgBuyPrice: number;
  currentPrice: number;
  prevClosePrice: number;
  currency: Currency;
  isCustom?: boolean;
  lastUpdated: string;
  history: number[];
  transactions: Transaction[];
  realizedPL: number;
  dividendReceived: number;
  tickDirection?: 'up' | 'down' | 'neutral';
}

export type AlertType =
  | 'price_above'
  | 'price_below'
  | 'pct_change'
  | 'take_profit'
  | 'stop_loss'
  | 'allocation_drift'
  | 'dividend';

export interface AlertRule {
  id: string;
  ticker: string;
  assetName: string;
  type: AlertType;
  targetValue: number;
  unitLabel: string;
  channelPush: boolean;
  channelEmail: boolean;
  active: boolean;
  triggered?: boolean;
}

export interface WatchlistItem {
  id: string;
  ticker: string;
  name: string;
  category: AssetCategory;
  currentPrice: number;
  prevClosePrice: number;
  currency: Currency;
  sparkline: number[];
  tickDirection?: 'up' | 'down' | 'neutral';
}

export interface ActivityNotification {
  id: string;
  title: string;
  body: string;
  time: string;
  type: 'alert' | 'dividend' | 'sync' | 'insight';
  read: boolean;
}

export interface CatalogAsset {
  ticker: string;
  name: string;
  category: AssetCategory;
  sector: string;
  defaultPrice: number;
  currency: Currency;
  unit: string;
  popular?: boolean;
}
