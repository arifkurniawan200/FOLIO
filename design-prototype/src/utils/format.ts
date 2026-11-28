import { Currency } from '../types/folio';

export const USD_IDR_RATE = 15850;

export function toDisplayCurrency(
  amount: number,
  assetCurrency: Currency,
  displayCurrency: Currency
): number {
  if (assetCurrency === displayCurrency) return amount;
  if (assetCurrency === 'USD' && displayCurrency === 'IDR') {
    return amount * USD_IDR_RATE;
  }
  return amount / USD_IDR_RATE;
}

export function formatMoney(
  amount: number,
  currency: Currency = 'IDR',
  options?: { compact?: boolean; hide?: boolean; showSign?: boolean }
): string {
  if (options?.hide) {
    return currency === 'IDR' ? 'Rp ••••••••' : '$••••••';
  }

  const sign = options?.showSign ? (amount > 0 ? '+' : amount < 0 ? '−' : '') : amount < 0 ? '−' : '';
  const abs = Math.abs(amount);

  if (options?.compact) {
    if (currency === 'IDR') {
      if (abs >= 1_000_000_000) {
        return `${sign}Rp ${(abs / 1_000_000_000).toFixed(2).replace('.', ',')} M`;
      }
      if (abs >= 1_000_000) {
        return `${sign}Rp ${(abs / 1_000_000).toFixed(1).replace('.', ',')} jt`;
      }
      if (abs >= 1_000) {
        return `${sign}Rp ${(abs / 1_000).toFixed(0)} rb`;
      }
    } else {
      if (abs >= 1_000_000) return `${sign}$${(abs / 1_000_000).toFixed(2)}M`;
      if (abs >= 1_000) return `${sign}$${(abs / 1_000).toFixed(1)}K`;
    }
  }

  if (currency === 'IDR') {
    const formatted = Math.round(abs).toLocaleString('id-ID');
    return `${sign}Rp ${formatted}`;
  }

  return `${sign}$${abs.toLocaleString('en-US', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  })}`;
}

export function formatPct(value: number, showSign = true): string {
  const sign = showSign ? (value > 0 ? '+' : value < 0 ? '−' : '') : '';
  return `${sign}${Math.abs(value).toFixed(2).replace('.', ',')}%`;
}

export function formatQty(qty: number, unit: string): string {
  if (unit === 'lembar' && qty >= 100 && qty % 100 === 0) {
    return `${(qty / 100).toLocaleString('id-ID')} lot`;
  }
  if (qty < 1) {
    return `${qty.toFixed(4)} ${unit}`;
  }
  return `${qty.toLocaleString('id-ID')} ${unit}`;
}
