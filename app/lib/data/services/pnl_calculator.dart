import '../../core/utils/formatters.dart';
import '../models/folio_models.dart';

class PortfolioSummary {
  const PortfolioSummary({
    required this.totalValue,
    required this.totalCostBasis,
    required this.unrealizedPl,
    required this.unrealizedPlPct,
    required this.dayChangeValue,
    required this.dayChangePct,
    required this.realizedPl,
    required this.dividendReceived,
  });

  final double totalValue;
  final double totalCostBasis;
  final double unrealizedPl;
  final double unrealizedPlPct;
  final double dayChangeValue;
  final double dayChangePct;
  final double realizedPl;
  final double dividendReceived;
}

class AverageDownSimulation {
  const AverageDownSimulation({
    required this.newQty,
    required this.newAvgPrice,
    required this.newCostBasis,
    required this.breakevenChangePct,
  });

  final double newQty;
  final double newAvgPrice;
  final double newCostBasis;
  final double breakevenChangePct;
}

class PnlCalculator {
  /// Menghitung posisi aset setelah transaksi baru (buy / sell / dividend).
  static Asset applyTransaction(Asset asset, AssetTransaction tx) {
    switch (tx.type) {
      case TransactionType.buy:
        final newQty = asset.qty + tx.qty;
        final totalCost = (asset.qty * asset.avgBuyPrice) + (tx.qty * tx.price);
        final newAvg = newQty > 0 ? totalCost / newQty : 0.0;
        return asset.copyWith(
          qty: newQty,
          avgBuyPrice: newAvg,
          updatedAt: DateTime.now(),
        );
      case TransactionType.sell:
        final soldQty = tx.qty > asset.qty ? asset.qty : tx.qty;
        final realized = (tx.price - asset.avgBuyPrice) * soldQty;
        final newQty = (asset.qty - soldQty).clamp(0.0, double.infinity);
        return asset.copyWith(
          qty: newQty,
          realizedPl: asset.realizedPl + realized,
          updatedAt: DateTime.now(),
        );
      case TransactionType.dividend:
        final divAmount = tx.qty * tx.price;
        return asset.copyWith(
          dividendReceived: asset.dividendReceived + divAmount,
          updatedAt: DateTime.now(),
        );
    }
  }

  /// Menghitung ringkasan nilai portofolio teragregasi dalam mata uang display.
  static PortfolioSummary summarize(
    List<Asset> assets, {
    required CurrencyCode displayCurrency,
    required double usdToIdrRate,
  }) {
    double totalValue = 0;
    double totalCost = 0;
    double prevDayTotalValue = 0;
    double realizedPl = 0;
    double dividend = 0;

    for (final a in assets) {
      double toDisplay(double val) => FolioFormatters.convertCurrency(
            val,
            from: a.currency,
            to: displayCurrency,
            usdToIdrRate: usdToIdrRate,
          );

      final val = toDisplay(a.marketValue);
      final prevVal = toDisplay(a.qty * a.prevClosePrice);
      final cost = toDisplay(a.costBasis);

      totalValue += val;
      prevDayTotalValue += prevVal;
      totalCost += cost;
      realizedPl += toDisplay(a.realizedPl);
      dividend += toDisplay(a.dividendReceived);
    }

    final unrealized = totalValue - totalCost;
    final unrealizedPct = totalCost > 0 ? (unrealized / totalCost) * 100 : 0.0;
    final dayDiff = totalValue - prevDayTotalValue;
    final dayPct =
        prevDayTotalValue > 0 ? (dayDiff / prevDayTotalValue) * 100 : 0.0;

    return PortfolioSummary(
      totalValue: totalValue,
      totalCostBasis: totalCost,
      unrealizedPl: unrealized,
      unrealizedPlPct: unrealizedPct,
      dayChangeValue: dayDiff,
      dayChangePct: dayPct,
      realizedPl: realizedPl,
      dividendReceived: dividend,
    );
  }

  /// Simulasi What-If / Average Down Calculator.
  static AverageDownSimulation simulateAverageDown({
    required double currentQty,
    required double currentAvgPrice,
    required double currentMarketPrice,
    required double additionalQty,
    required double buyPrice,
  }) {
    final newQty = currentQty + additionalQty;
    final newCost = (currentQty * currentAvgPrice) + (additionalQty * buyPrice);
    final newAvg = newQty > 0 ? newCost / newQty : 0.0;
    final breakevenPct = currentMarketPrice > 0
        ? ((newAvg - currentMarketPrice) / currentMarketPrice) * 100
        : 0.0;
    return AverageDownSimulation(
      newQty: newQty,
      newAvgPrice: newAvg,
      newCostBasis: newCost,
      breakevenChangePct: breakevenPct,
    );
  }
}
