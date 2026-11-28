import 'package:flutter_test/flutter_test.dart';
import 'package:folio_app/core/utils/formatters.dart';
import 'package:folio_app/data/models/folio_models.dart';
import 'package:folio_app/data/services/pnl_calculator.dart';

void main() {
  group('PnlCalculator', () {
    test('calculates weighted average buy price and partial sell realized P&L', () {
      final now = DateTime(2026, 11, 28);
      final initial = Asset(
        id: 'a1',
        portfolioId: 'p1',
        ticker: 'BBCA',
        name: 'Bank Central Asia',
        category: AssetCategory.sahamIdx,
        sector: 'Perbankan',
        platform: 'Stockbit',
        qty: 1000,
        unit: 'lembar',
        avgBuyPrice: 8000,
        currentPrice: 10000,
        prevClosePrice: 9900,
        currency: CurrencyCode.idr,
        updatedAt: now,
      );

      final afterBuy = PnlCalculator.applyTransaction(
        initial,
        AssetTransaction(
          id: 't1',
          assetId: 'a1',
          type: TransactionType.buy,
          qty: 1000,
          price: 10000,
          txDate: now,
          platform: 'Stockbit',
        ),
      );
      expect(afterBuy.qty, 2000);
      expect(afterBuy.avgBuyPrice, 9000);

      final afterSell = PnlCalculator.applyTransaction(
        afterBuy,
        AssetTransaction(
          id: 't2',
          assetId: 'a1',
          type: TransactionType.sell,
          qty: 500,
          price: 10500,
          txDate: now,
          platform: 'Stockbit',
        ),
      );
      expect(afterSell.qty, 1500);
      expect(afterSell.avgBuyPrice, 9000);
      expect(afterSell.realizedPl, 750000);
    });

    test('summarizes multi-currency portfolio in IDR', () {
      final now = DateTime(2026, 11, 28);
      final assets = [
        Asset(
          id: '1',
          portfolioId: 'p1',
          ticker: 'BBCA',
          name: 'BCA',
          category: AssetCategory.sahamIdx,
          sector: 'Bank',
          platform: 'Stockbit',
          qty: 100,
          unit: 'lembar',
          avgBuyPrice: 9000,
          currentPrice: 10000,
          prevClosePrice: 10000,
          currency: CurrencyCode.idr,
          updatedAt: now,
        ),
        Asset(
          id: '2',
          portfolioId: 'p1',
          ticker: 'BTC',
          name: 'Bitcoin',
          category: AssetCategory.kripto,
          sector: 'Crypto',
          platform: 'Binance',
          qty: 1,
          unit: 'BTC',
          avgBuyPrice: 50000,
          currentPrice: 60000,
          prevClosePrice: 50000,
          currency: CurrencyCode.usd,
          updatedAt: now,
        ),
      ];

      final summary = PnlCalculator.summarize(
        assets,
        displayCurrency: CurrencyCode.idr,
        usdToIdrRate: 16000,
      );

      expect(summary.totalValue, 1000000 + 60000 * 16000);
      expect(summary.totalCostBasis, 900000 + 50000 * 16000);
      expect(summary.unrealizedPl, 100000 + 10000 * 16000);
    });

    test('simulates average down accurately', () {
      final sim = PnlCalculator.simulateAverageDown(
        currentQty: 1000,
        currentAvgPrice: 4000,
        currentMarketPrice: 3000,
        additionalQty: 1000,
        buyPrice: 3000,
      );
      expect(sim.newQty, 2000);
      expect(sim.newAvgPrice, 3500);
    });
  });
}
