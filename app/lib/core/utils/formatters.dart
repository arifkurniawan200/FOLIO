import 'package:intl/intl.dart';

enum CurrencyCode { idr, usd }

class FolioFormatters {
  static final NumberFormat _idrWhole = NumberFormat('#,##0', 'id_ID');
  static final NumberFormat _usdDecimal = NumberFormat('#,##0.00', 'en_US');
  static final NumberFormat _qtyFormat = NumberFormat('#,##0.####', 'en_US');

  static double convertCurrency(
    double amount, {
    required CurrencyCode from,
    required CurrencyCode to,
    required double usdToIdrRate,
  }) {
    if (from == to) return amount;
    if (from == CurrencyCode.usd && to == CurrencyCode.idr) {
      return amount * usdToIdrRate;
    }
    return amount / (usdToIdrRate <= 0 ? 16000.0 : usdToIdrRate);
  }

  static String formatMoney(
    double amount,
    CurrencyCode currency, {
    bool compact = false,
    bool hidden = false,
  }) {
    if (hidden) {
      return currency == CurrencyCode.idr ? 'Rp •••••••' : '\$ •••••';
    }
    final absVal = amount.abs();
    final sign = amount < 0 ? '-' : '';

    if (compact) {
      if (currency == CurrencyCode.idr) {
        if (absVal >= 1e12) {
          return '${sign}Rp ${(absVal / 1e12).toStringAsFixed(2)} T';
        }
        if (absVal >= 1e9) {
          return '${sign}Rp ${(absVal / 1e9).toStringAsFixed(2)} M';
        }
        if (absVal >= 1e6) {
          return '${sign}Rp ${(absVal / 1e6).toStringAsFixed(1)} Jt';
        }
      } else {
        if (absVal >= 1e6) {
          return '$sign\$${(absVal / 1e6).toStringAsFixed(2)}M';
        }
        if (absVal >= 1e3) {
          return '$sign\$${(absVal / 1e3).toStringAsFixed(1)}K';
        }
      }
    }

    if (currency == CurrencyCode.idr) {
      return '${sign}Rp ${_idrWhole.format(absVal.round())}';
    }
    return '$sign\$${_usdDecimal.format(absVal)}';
  }

  static String formatPercent(double pct, {bool withSign = true}) {
    final sign = withSign && pct > 0 ? '+' : '';
    return '$sign${pct.toStringAsFixed(2)}%';
  }

  static String formatQty(double qty) => _qtyFormat.format(qty);
}
