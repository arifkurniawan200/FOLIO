import React from 'react';
import {
  AlertTriangle,
  Clock,
  Loader2,
  RefreshCw,
  WifiOff,
  Plus,
  SearchX,
} from 'lucide-react';
import { AssetCategory, DataStatus } from '../../types/folio';
import { formatPct } from '../../utils/format';

export function PriceTickerChip({
  pct,
  tickDirection = 'neutral',
  compact = false,
  className = '',
}: {
  pct: number;
  tickDirection?: 'up' | 'down' | 'neutral';
  compact?: boolean;
  className?: string;
}) {
  const isUp = pct > 0.001;
  const isDown = pct < -0.001;

  const colorClass = isUp
    ? 'bg-[#12B76A]/12 text-[#12B76A] dark:bg-[#12B76A]/18 dark:text-[#32D583]'
    : isDown
      ? 'bg-[#F04438]/12 text-[#F04438] dark:bg-[#F04438]/18 dark:text-[#F97066]'
      : 'bg-slate-500/10 text-slate-600 dark:text-slate-300';

  const flashClass =
    tickDirection === 'up'
      ? 'animate-flash-up'
      : tickDirection === 'down'
        ? 'animate-flash-down'
        : '';

  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full font-semibold tabular-nums ${
        compact ? 'px-2 py-0.5 text-[11px]' : 'px-2.5 py-1 text-xs'
      } ${colorClass} ${flashClass} ${className}`}
    >
      <span aria-hidden="true" className="text-[9px] leading-none">
        {isUp ? '▲' : isDown ? '▼' : '•'}
      </span>
      <span>{formatPct(pct)}</span>
    </span>
  );
}

export function StatusBadge({
  status,
  lastUpdated,
  onClick,
}: {
  status: DataStatus;
  lastUpdated?: string;
  onClick?: () => void;
}) {
  const config = {
    live: {
      label: 'Live',
      dot: 'bg-[#12B76A]',
      bg: 'bg-[#12B76A]/10 text-[#027A48] dark:bg-[#12B76A]/15 dark:text-[#6CE9A6]',
      pulse: true,
      icon: null,
    },
    delayed: {
      label: 'Tertunda 15 mnt',
      dot: 'bg-[#F79009]',
      bg: 'bg-[#F79009]/10 text-[#B54708] dark:bg-[#F79009]/15 dark:text-[#FEC84B]',
      pulse: false,
      icon: <Clock className="w-3 h-3" />,
    },
    offline: {
      label: 'Offline',
      dot: 'bg-[#F04438]',
      bg: 'bg-[#F04438]/10 text-[#B42318] dark:bg-[#F04438]/15 dark:text-[#FDA29B]',
      pulse: false,
      icon: <WifiOff className="w-3 h-3" />,
    },
    closed: {
      label: 'Pasar tutup',
      dot: 'bg-slate-400',
      bg: 'bg-slate-500/10 text-slate-600 dark:bg-slate-500/20 dark:text-slate-300',
      pulse: false,
      icon: <Clock className="w-3 h-3" />,
    },
  }[status];

  return (
    <button
      type="button"
      onClick={onClick}
      title={lastUpdated ? `Pembaruan terakhir: ${lastUpdated}` : 'Status koneksi data'}
      className={`inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold transition-opacity hover:opacity-85 ${config.bg}`}
    >
      {config.icon ? (
        config.icon
      ) : (
        <span className="relative flex h-2 w-2">
          {config.pulse && (
            <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-[#12B76A] opacity-75" />
          )}
          <span className={`relative inline-flex rounded-full h-2 w-2 ${config.dot}`} />
        </span>
      )}
      <span>{config.label}</span>
      {lastUpdated && (
        <span className="opacity-70 font-normal hidden sm:inline">· {lastUpdated}</span>
      )}
    </button>
  );
}

export function AssetAvatar({
  ticker,
  category,
  size = 'md',
}: {
  ticker: string;
  category: AssetCategory;
  size?: 'sm' | 'md' | 'lg';
}) {
  const palette: Record<AssetCategory, string> = {
    'Saham IDX': 'bg-[#3B5BFF]/12 text-[#3B5BFF] dark:bg-[#3B5BFF]/20 dark:text-[#849BFF]',
    'Saham US': 'bg-[#7A5AF8]/12 text-[#7A5AF8] dark:bg-[#7A5AF8]/20 dark:text-[#BDB4FE]',
    'Reksa Dana': 'bg-[#12B76A]/12 text-[#027A48] dark:bg-[#12B76A]/20 dark:text-[#6CE9A6]',
    Kripto: 'bg-[#F79009]/12 text-[#B54708] dark:bg-[#F79009]/20 dark:text-[#FEC84B]',
    Emas: 'bg-amber-500/15 text-amber-700 dark:bg-amber-500/20 dark:text-amber-300',
    'Obligasi/SBN': 'bg-teal-500/12 text-teal-700 dark:bg-teal-500/20 dark:text-teal-300',
    Deposito: 'bg-cyan-500/12 text-cyan-700 dark:bg-cyan-500/20 dark:text-cyan-300',
    Properti: 'bg-rose-500/12 text-rose-700 dark:bg-rose-500/20 dark:text-rose-300',
    'Aset Kustom': 'bg-slate-500/12 text-slate-700 dark:bg-slate-500/20 dark:text-slate-300',
  };

  const sizeClass =
    size === 'sm'
      ? 'w-8 h-8 text-[11px] rounded-xl'
      : size === 'lg'
        ? 'w-12 h-12 text-sm rounded-2xl'
        : 'w-10 h-10 text-xs rounded-xl';

  const short = ticker.replace('-LM', '').replace('-MM', '').replace('-T4', '').slice(0, 4);

  return (
    <div
      className={`shrink-0 flex items-center justify-center font-bold tracking-tight ${sizeClass} ${palette[category]}`}
    >
      {short}
    </div>
  );
}

export function FolioButton({
  children,
  variant = 'primary',
  size = 'md',
  loading = false,
  disabled = false,
  fullWidth = false,
  onClick,
  type = 'button',
  className = '',
}: {
  children: React.ReactNode;
  variant?: 'primary' | 'secondary' | 'ghost' | 'destructive';
  size?: 'sm' | 'md' | 'lg';
  loading?: boolean;
  disabled?: boolean;
  fullWidth?: boolean;
  onClick?: () => void;
  type?: 'button' | 'submit';
  className?: string;
}) {
  const base =
    'inline-flex items-center justify-center gap-2 font-semibold rounded-2xl transition-all active:scale-[0.98] min-h-[44px] focus:outline-none focus-visible:ring-2 focus-visible:ring-[#3B5BFF] disabled:opacity-45 disabled:pointer-events-none';

  const variants = {
    primary: 'bg-[#3B5BFF] hover:bg-[#2F4CE6] text-white shadow-sm shadow-[#3B5BFF]/20',
    secondary:
      'bg-slate-100 hover:bg-slate-200 text-slate-900 dark:bg-slate-800 dark:hover:bg-slate-700 dark:text-white',
    ghost:
      'bg-transparent hover:bg-slate-100 text-slate-700 dark:hover:bg-slate-800/70 dark:text-slate-200',
    destructive: 'bg-[#F04438] hover:bg-[#D92D20] text-white',
  };

  const sizes = {
    sm: 'px-3.5 py-2 text-xs min-h-[36px] rounded-xl',
    md: 'px-4 py-2.5 text-sm',
    lg: 'px-5 py-3.5 text-base',
  };

  return (
    <button
      type={type}
      disabled={disabled || loading}
      onClick={onClick}
      className={`${base} ${variants[variant]} ${sizes[size]} ${
        fullWidth ? 'w-full' : ''
      } ${className}`}
    >
      {loading && <Loader2 className="w-4 h-4 animate-spin" />}
      {children}
    </button>
  );
}

export function SkeletonDashboard() {
  return (
    <div className="space-y-4 animate-pulse">
      <div className="rounded-[20px] p-5 bg-slate-100 dark:bg-slate-800/70 space-y-3">
        <div className="h-3 w-28 rounded-full bg-slate-200 dark:bg-slate-700" />
        <div className="h-9 w-52 rounded-xl bg-slate-200 dark:bg-slate-700" />
        <div className="h-5 w-36 rounded-full bg-slate-200 dark:bg-slate-700" />
        <div className="h-32 w-full rounded-2xl bg-slate-200/80 dark:bg-slate-700/60 mt-2" />
      </div>
      <div className="grid grid-cols-3 gap-2.5">
        {[1, 2, 3].map((i) => (
          <div key={i} className="h-16 rounded-2xl bg-slate-100 dark:bg-slate-800/70" />
        ))}
      </div>
      <div className="space-y-2.5">
        {[1, 2, 3, 4].map((i) => (
          <div
            key={i}
            className="h-16 rounded-2xl bg-slate-100 dark:bg-slate-800/70 flex items-center px-4 gap-3"
          >
            <div className="w-10 h-10 rounded-xl bg-slate-200 dark:bg-slate-700" />
            <div className="flex-1 space-y-2">
              <div className="h-3.5 w-24 rounded bg-slate-200 dark:bg-slate-700" />
              <div className="h-2.5 w-32 rounded bg-slate-200 dark:bg-slate-700" />
            </div>
            <div className="h-4 w-20 rounded bg-slate-200 dark:bg-slate-700" />
          </div>
        ))}
      </div>
    </div>
  );
}

export function EmptyStateCard({
  title,
  description,
  actionLabel,
  onAction,
  variant = 'empty',
}: {
  title: string;
  description: string;
  actionLabel?: string;
  onAction?: () => void;
  variant?: 'empty' | 'search' | 'error';
}) {
  return (
    <div className="rounded-[20px] border border-dashed border-slate-200 dark:border-slate-700 p-6 text-center flex flex-col items-center justify-center gap-3 bg-slate-50/70 dark:bg-slate-900/40">
      <div
        className={`w-12 h-12 rounded-2xl flex items-center justify-center ${
          variant === 'error'
            ? 'bg-[#F04438]/12 text-[#F04438]'
            : 'bg-[#3B5BFF]/12 text-[#3B5BFF]'
        }`}
      >
        {variant === 'error' ? (
          <AlertTriangle className="w-6 h-6" />
        ) : variant === 'search' ? (
          <SearchX className="w-6 h-6" />
        ) : (
          <Plus className="w-6 h-6" />
        )}
      </div>
      <div className="space-y-1 max-w-[260px]">
        <h3 className="text-sm font-bold text-slate-900 dark:text-white">{title}</h3>
        <p className="text-xs text-slate-500 dark:text-slate-400 leading-relaxed">{description}</p>
      </div>
      {actionLabel && onAction && (
        <FolioButton size="sm" onClick={onAction}>
          {variant === 'error' && <RefreshCw className="w-3.5 h-3.5" />}
          {actionLabel}
        </FolioButton>
      )}
    </div>
  );
}
