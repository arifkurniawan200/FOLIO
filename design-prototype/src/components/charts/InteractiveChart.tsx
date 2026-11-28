import React, { useState } from 'react';
import { Currency } from '../../types/folio';
import { formatMoney } from '../../utils/format';

export function Sparkline({
  data,
  positive,
  width = 64,
  height = 24,
}: {
  data: number[];
  positive: boolean;
  width?: number;
  height?: number;
}) {
  if (!data.length) return null;
  const min = Math.min(...data);
  const max = Math.max(...data);
  const range = max - min || 1;

  const points = data
    .map((val, i) => {
      const x = (i / Math.max(data.length - 1, 1)) * width;
      const y = height - ((val - min) / range) * (height - 4) - 2;
      return `${x.toFixed(1)},${y.toFixed(1)}`;
    })
    .join(' ');

  const stroke = positive ? '#12B76A' : '#F04438';

  return (
    <svg width={width} height={height} className="overflow-visible shrink-0" aria-hidden="true">
      <polyline
        fill="none"
        stroke={stroke}
        strokeWidth="1.75"
        strokeLinecap="round"
        strokeLinejoin="round"
        points={points}
      />
    </svg>
  );
}

export function InteractivePerformanceChart({
  series,
  benchmarkSeries,
  benchmarkLabel = 'IHSG',
  labels,
  currency,
  hideBalance = false,
  height = 160,
  mode = 'line',
}: {
  series: number[];
  benchmarkSeries?: number[];
  benchmarkLabel?: string;
  labels: string[];
  currency: Currency;
  hideBalance?: boolean;
  height?: number;
  mode?: 'line' | 'candlestick';
}) {
  const [hoverIdx, setHoverIdx] = useState<number | null>(null);
  const width = 340;
  const padY = 14;

  const min = Math.min(...series);
  const max = Math.max(...series);
  const range = max - min || 1;

  const isPositive = series[series.length - 1] >= series[0];
  const strokeColor = isPositive ? '#12B76A' : '#F04438';

  const coords = series.map((val, i) => {
    const x = (i / Math.max(series.length - 1, 1)) * width;
    const y = height - padY - ((val - min) / range) * (height - padY * 2);
    return { x, y, val };
  });

  const linePath = coords.map((p, i) => `${i === 0 ? 'M' : 'L'} ${p.x} ${p.y}`).join(' ');
  const areaPath = `${linePath} L ${width} ${height} L 0 ${height} Z`;

  let benchmarkPath = '';
  if (benchmarkSeries && benchmarkSeries.length === series.length) {
    const bMin = Math.min(...benchmarkSeries);
    const bMax = Math.max(...benchmarkSeries);
    const bRange = bMax - bMin || 1;
    benchmarkPath = benchmarkSeries
      .map((val, i) => {
        const x = (i / Math.max(benchmarkSeries.length - 1, 1)) * width;
        const y = height - padY - ((val - bMin) / bRange) * (height - padY * 2);
        return `${i === 0 ? 'M' : 'L'} ${x} ${y}`;
      })
      .join(' ');
  }

  const activePoint = hoverIdx !== null ? coords[hoverIdx] : null;

  const handlePointer = (e: React.MouseEvent<SVGSVGElement> | React.TouchEvent<SVGSVGElement>) => {
    const rect = e.currentTarget.getBoundingClientRect();
    const clientX = 'touches' in e ? e.touches[0].clientX : e.clientX;
    const relX = Math.max(0, Math.min(1, (clientX - rect.left) / rect.width));
    const idx = Math.round(relX * (series.length - 1));
    setHoverIdx(idx);
  };

  return (
    <div className="relative select-none">
      {activePoint && (
        <div className="flex items-center justify-between text-[11px] mb-1.5 px-1">
          <span className="font-semibold text-slate-900 dark:text-white tabular-nums">
            {formatMoney(activePoint.val, currency, { hide: hideBalance })}
          </span>
          <span className="text-slate-500 dark:text-slate-400">
            {labels[hoverIdx!] ?? ''}
            {benchmarkSeries ? ` · vs ${benchmarkLabel}` : ''}
          </span>
        </div>
      )}
      <svg
        viewBox={`0 0 ${width} ${height}`}
        className="w-full overflow-visible cursor-crosshair touch-pan-y"
        style={{ height }}
        onMouseMove={handlePointer}
        onTouchMove={handlePointer}
        onMouseLeave={() => setHoverIdx(null)}
        onTouchEnd={() => setHoverIdx(null)}
      >
        <defs>
          <linearGradient id="folioChartGrad" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor={strokeColor} stopOpacity="0.22" />
            <stop offset="100%" stopColor={strokeColor} stopOpacity="0.0" />
          </linearGradient>
        </defs>

        {[0.25, 0.5, 0.75].map((pct) => (
          <line
            key={pct}
            x1={0}
            x2={width}
            y1={height * pct}
            y2={height * pct}
            stroke="currentColor"
            className="text-slate-200 dark:text-slate-800"
            strokeDasharray="3 3"
            strokeWidth="1"
          />
        ))}

        {mode === 'line' ? (
          <>
            <path d={areaPath} fill="url(#folioChartGrad)" />
            {benchmarkPath && (
              <path
                d={benchmarkPath}
                fill="none"
                stroke="#94A3B8"
                strokeWidth="1.5"
                strokeDasharray="4 4"
              />
            )}
            <path
              d={linePath}
              fill="none"
              stroke={strokeColor}
              strokeWidth="2.25"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
          </>
        ) : (
          coords.map((p, i) => {
            const prev = coords[Math.max(0, i - 1)];
            const up = p.val >= prev.val;
            const color = up ? '#12B76A' : '#F04438';
            const bodyTop = Math.min(p.y, prev.y);
            const bodyHeight = Math.max(4, Math.abs(p.y - prev.y));
            return (
              <g key={i}>
                <line
                  x1={p.x}
                  x2={p.x}
                  y1={Math.max(4, bodyTop - 6)}
                  y2={Math.min(height - 4, bodyTop + bodyHeight + 6)}
                  stroke={color}
                  strokeWidth="1.5"
                />
                <rect
                  x={p.x - 5}
                  y={bodyTop}
                  width={10}
                  height={bodyHeight}
                  rx={2}
                  fill={color}
                />
              </g>
            );
          })
        )}

        {activePoint && (
          <g>
            <line
              x1={activePoint.x}
              x2={activePoint.x}
              y1={0}
              y2={height}
              stroke="#3B5BFF"
              strokeWidth="1"
              strokeDasharray="3 3"
            />
            <circle
              cx={activePoint.x}
              cy={activePoint.y}
              r="5"
              fill="#3B5BFF"
              stroke="#FFFFFF"
              strokeWidth="2"
            />
          </g>
        )}
      </svg>
    </div>
  );
}

export interface AllocationSlice {
  label: string;
  value: number;
  color: string;
}

export function AllocationDonut({
  slices,
  currency,
  hideBalance = false,
}: {
  slices: AllocationSlice[];
  currency: Currency;
  hideBalance?: boolean;
}) {
  const [selected, setSelected] = useState<number | null>(null);
  const total = slices.reduce((acc, s) => acc + s.value, 0) || 1;
  const radius = 52;
  const circumference = 2 * Math.PI * radius;

  let cumulative = 0;
  const activeSlice = selected !== null ? slices[selected] : null;

  return (
    <div className="flex items-center gap-4">
      <div className="relative w-32 h-32 shrink-0">
        <svg viewBox="0 0 132 132" className="w-full h-full -rotate-90">
          {slices.map((slice, idx) => {
            const pct = slice.value / total;
            const dash = pct * circumference;
            const offset = -cumulative * circumference;
            cumulative += pct;
            const isSelected = selected === idx;
            return (
              <circle
                key={slice.label}
                cx="66"
                cy="66"
                r={radius}
                fill="transparent"
                stroke={slice.color}
                strokeWidth={isSelected ? 18 : 14}
                strokeDasharray={`${Math.max(0, dash - 2)} ${circumference}`}
                strokeDashoffset={offset}
                className="cursor-pointer transition-all"
                onClick={() => setSelected(isSelected ? null : idx)}
              />
            );
          })}
        </svg>
        <div className="absolute inset-0 flex flex-col items-center justify-center text-center px-2 pointer-events-none">
          <span className="text-[10px] font-medium text-slate-500 dark:text-slate-400 truncate max-w-[84px]">
            {activeSlice ? activeSlice.label : 'Total Aset'}
          </span>
          <span className="text-xs font-bold text-slate-900 dark:text-white tabular-nums">
            {activeSlice
              ? `${((activeSlice.value / total) * 100).toFixed(1)}%`
              : formatMoney(total, currency, { compact: true, hide: hideBalance })}
          </span>
        </div>
      </div>
      <div className="flex-1 space-y-1.5 min-w-0">
        {slices.slice(0, 5).map((slice, idx) => {
          const pct = (slice.value / total) * 100;
          return (
            <button
              key={slice.label}
              type="button"
              onClick={() => setSelected(selected === idx ? null : idx)}
              className={`w-full flex items-center justify-between text-xs py-1 px-2 rounded-lg transition-colors ${
                selected === idx
                  ? 'bg-slate-100 dark:bg-slate-800'
                  : 'hover:bg-slate-50 dark:hover:bg-slate-800/50'
              }`}
            >
              <span className="flex items-center gap-2 truncate">
                <span
                  className="w-2.5 h-2.5 rounded-full shrink-0"
                  style={{ backgroundColor: slice.color }}
                />
                <span className="truncate text-slate-700 dark:text-slate-200 font-medium">
                  {slice.label}
                </span>
              </span>
              <span className="font-semibold text-slate-900 dark:text-white tabular-nums ml-2">
                {pct.toFixed(1)}%
              </span>
            </button>
          );
        })}
      </div>
    </div>
  );
}
