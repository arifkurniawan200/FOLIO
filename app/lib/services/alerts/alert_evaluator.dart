import '../../data/models/folio_models.dart';

class AlertEvaluationResult {
  const AlertEvaluationResult({
    required this.updatedRule,
    required this.shouldNotify,
    this.notificationTitle,
    this.notificationBody,
  });

  final AlertRule updatedRule;
  final bool shouldNotify;
  final String? notificationTitle;
  final String? notificationBody;
}

class AlertEvaluator {
  static const Duration defaultCooldown = Duration(hours: 4);

  /// Mengecek apakah waktu sekarang berada di dalam Quiet Hours (misal 22:00 - 06:00).
  static bool isInQuietHours(
    DateTime now, {
    int startHour = 22,
    int endHour = 6,
  }) {
    final h = now.hour;
    if (startHour > endHour) {
      return h >= startHour || h < endHour;
    }
    return h >= startHour && h < endHour;
  }

  /// Mengevaluasi 1 AlertRule terhadap harga terbaru.
  static AlertEvaluationResult evaluate({
    required AlertRule rule,
    required double currentPrice,
    required double prevClosePrice,
    DateTime? now,
    bool quietHoursEnabled = true,
    bool allowStopLossOverride = true,
  }) {
    final currentTime = now ?? DateTime.now();

    if (!rule.active) {
      return AlertEvaluationResult(updatedRule: rule, shouldNotify: false);
    }

    // Update trailing peak jika tipe trailingStop
    AlertRule workingRule = rule;
    if (rule.type == AlertType.trailingStop) {
      final peak = rule.referencePeak ?? currentPrice;
      if (currentPrice > peak) {
        workingRule = rule.copyWith(referencePeak: currentPrice);
      }
    }

    // Cek cooldown anti-spam
    if (workingRule.cooldownUntil != null &&
        currentTime.isBefore(workingRule.cooldownUntil!)) {
      return AlertEvaluationResult(
        updatedRule: workingRule,
        shouldNotify: false,
      );
    }

    final conditionMet = _isConditionMet(
      workingRule,
      currentPrice: currentPrice,
      prevClosePrice: prevClosePrice,
    );

    if (!conditionMet) {
      return AlertEvaluationResult(
        updatedRule: workingRule,
        shouldNotify: false,
      );
    }

    // Cek Quiet Hours (Stop-Loss bisa override jika diizinkan)
    final inQuiet = quietHoursEnabled && isInQuietHours(currentTime);
    final isUrgentSl =
        workingRule.type == AlertType.stopLoss && allowStopLossOverride;
    if (inQuiet && !isUrgentSl) {
      return AlertEvaluationResult(
        updatedRule: workingRule,
        shouldNotify: false,
      );
    }

    final updated = workingRule.copyWith(
      triggered: true,
      cooldownUntil: currentTime.add(defaultCooldown),
    );

    final label = _buildMessage(workingRule, currentPrice);
    return AlertEvaluationResult(
      updatedRule: updated,
      shouldNotify: true,
      notificationTitle: label.$1,
      notificationBody: label.$2,
    );
  }

  static bool _isConditionMet(
    AlertRule rule, {
    required double currentPrice,
    required double prevClosePrice,
  }) {
    switch (rule.type) {
      case AlertType.priceAbove:
      case AlertType.takeProfit:
        return currentPrice >= rule.targetValue;
      case AlertType.priceBelow:
      case AlertType.stopLoss:
        return currentPrice <= rule.targetValue;
      case AlertType.pctChange:
        if (prevClosePrice <= 0) return false;
        final pct = ((currentPrice - prevClosePrice) / prevClosePrice).abs() * 100;
        return pct >= rule.targetValue;
      case AlertType.trailingStop:
        final peak = rule.referencePeak ?? currentPrice;
        if (peak <= 0) return false;
        final stopThreshold = peak * (1 - (rule.targetValue / 100));
        return currentPrice <= stopThreshold;
      case AlertType.allocationDrift:
      case AlertType.dividend:
        return false;
    }
  }

  static (String, String) _buildMessage(AlertRule rule, double currentPrice) {
    final priceText = currentPrice >= 1000
        ? currentPrice.toStringAsFixed(0)
        : currentPrice.toStringAsFixed(2);
    switch (rule.type) {
      case AlertType.takeProfit:
        return (
          'Take-Profit ${rule.ticker} Tercapai!',
          '${rule.assetName} menyentuh $priceText (target ${rule.targetValue}). Pertimbangkan ambil profit.',
        );
      case AlertType.stopLoss:
        return (
          'PERINGATAN Stop-Loss ${rule.ticker}',
          '${rule.assetName} turun ke $priceText (batas SL ${rule.targetValue}). Segera evaluasi posisi.',
        );
      case AlertType.trailingStop:
        return (
          'Trailing Stop ${rule.ticker} Terpicu',
          '${rule.assetName} turun ${rule.targetValue}% dari puncak ke $priceText.',
        );
      case AlertType.pctChange:
        return (
          'Volatilitas ${rule.ticker}',
          '${rule.assetName} bergerak >= ${rule.targetValue}% hari ini ($priceText).',
        );
      default:
        return (
          'Alert Harga ${rule.ticker}',
          '${rule.assetName} mencapai $priceText (target ${rule.targetValue}).',
        );
    }
  }

  /// Helper konversi % SL/TP terhadap avgBuyPrice menjadi harga absolut.
  static double targetPriceFromPercent({
    required double avgBuyPrice,
    required double percent,
    required bool isTakeProfit,
  }) {
    if (isTakeProfit) {
      return avgBuyPrice * (1 + percent / 100);
    }
    return avgBuyPrice * (1 - percent / 100);
  }
}
