import 'package:flutter_test/flutter_test.dart';
import 'package:folio_app/data/models/folio_models.dart';
import 'package:folio_app/services/alerts/alert_evaluator.dart';

void main() {
  group('AlertEvaluator', () {
    test('triggers Take-Profit and applies 4h cooldown', () {
      const rule = AlertRule(
        id: 'r1',
        ticker: 'BBCA',
        assetName: 'Bank Central Asia',
        type: AlertType.takeProfit,
        targetValue: 10500,
        unitLabel: 'Rp',
      );
      final daytime = DateTime(2026, 11, 28, 10, 0);

      final res1 = AlertEvaluator.evaluate(
        rule: rule,
        currentPrice: 10550,
        prevClosePrice: 10200,
        now: daytime,
      );
      expect(res1.shouldNotify, isTrue);
      expect(res1.updatedRule.triggered, isTrue);
      expect(res1.updatedRule.cooldownUntil, isNotNull);

      // Next tick 10 minutes later should NOT spam
      final res2 = AlertEvaluator.evaluate(
        rule: res1.updatedRule,
        currentPrice: 10600,
        prevClosePrice: 10200,
        now: daytime.add(const Duration(minutes: 10)),
      );
      expect(res2.shouldNotify, isFalse);
    });

    test('Stop-Loss overrides Quiet Hours when allowStopLossOverride is true', () {
      const slRule = AlertRule(
        id: 'r2',
        ticker: 'TLKM',
        assetName: 'Telkom Indonesia',
        type: AlertType.stopLoss,
        targetValue: 2900,
        unitLabel: 'Rp',
      );
      final nightTime = DateTime(2026, 11, 28, 23, 30);

      final res = AlertEvaluator.evaluate(
        rule: slRule,
        currentPrice: 2850,
        prevClosePrice: 2950,
        now: nightTime,
        quietHoursEnabled: true,
        allowStopLossOverride: true,
      );
      expect(res.shouldNotify, isTrue);
    });

    test('Trailing Stop updates peak and triggers on drawdown', () {
      const trailRule = AlertRule(
        id: 'r3',
        ticker: 'BTC',
        assetName: 'Bitcoin',
        type: AlertType.trailingStop,
        targetValue: 10, // 10% trailing stop
        referencePeak: 90000,
        unitLabel: '%',
      );
      final daytime = DateTime(2026, 11, 28, 14, 0);

      // Price rises to 100,000 -> peak updates, no alert
      final rise = AlertEvaluator.evaluate(
        rule: trailRule,
        currentPrice: 100000,
        prevClosePrice: 90000,
        now: daytime,
      );
      expect(rise.shouldNotify, isFalse);
      expect(rise.updatedRule.referencePeak, 100000);

      // Price drops 11% to 89,000 -> triggers trailing stop
      final drop = AlertEvaluator.evaluate(
        rule: rise.updatedRule,
        currentPrice: 89000,
        prevClosePrice: 100000,
        now: daytime.add(const Duration(minutes: 5)),
      );
      expect(drop.shouldNotify, isTrue);
    });
  });
}
