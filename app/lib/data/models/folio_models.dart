import 'dart:convert';
import '../../core/utils/formatters.dart';

enum AssetCategory {
  sahamIdx('Saham IDX'),
  sahamUs('Saham US'),
  reksaDana('Reksa Dana'),
  kripto('Kripto'),
  emas('Emas'),
  obligasiSbn('Obligasi/SBN'),
  deposito('Deposito'),
  properti('Properti'),
  asetKustom('Aset Kustom');

  const AssetCategory(this.label);
  final String label;

  static AssetCategory fromLabel(String value) {
    return AssetCategory.values.firstWhere(
      (e) => e.label == value || e.name == value,
      orElse: () => AssetCategory.asetKustom,
    );
  }
}

enum MarketDataStatus { live, delayed, closed, offline }

enum TickDirection { up, down, neutral }

enum TransactionType { buy, sell, dividend }

enum AlertType {
  priceAbove('Harga di atas'),
  priceBelow('Harga di bawah'),
  pctChange('Perubahan % harian'),
  takeProfit('Take-Profit (TP)'),
  stopLoss('Stop-Loss (SL)'),
  trailingStop('Trailing Stop'),
  allocationDrift('Alokasi menyimpang'),
  dividend('Pengumuman Dividen');

  const AlertType(this.label);
  final String label;

  static AlertType fromName(String value) {
    return AlertType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AlertType.priceAbove,
    );
  }
}

class Portfolio {
  const Portfolio({
    required this.id,
    required this.name,
    required this.description,
    required this.colorHex,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String description;
  final String colorHex;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'color_hex': colorHex,
        'created_at': createdAt.toIso8601String(),
      };

  factory Portfolio.fromMap(Map<String, dynamic> map) => Portfolio(
        id: map['id'] as String,
        name: map['name'] as String,
        description: (map['description'] as String?) ?? '',
        colorHex: (map['color_hex'] as String?) ?? '#3B5BFF',
        createdAt: DateTime.tryParse((map['created_at'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class AssetTransaction {
  const AssetTransaction({
    required this.id,
    required this.assetId,
    required this.type,
    required this.qty,
    required this.price,
    required this.txDate,
    required this.platform,
    this.note,
  });

  final String id;
  final String assetId;
  final TransactionType type;
  final double qty;
  final double price;
  final DateTime txDate;
  final String platform;
  final String? note;

  Map<String, dynamic> toMap() => {
        'id': id,
        'asset_id': assetId,
        'type': type.name,
        'qty': qty,
        'price': price,
        'tx_date': txDate.toIso8601String(),
        'platform': platform,
        'note': note,
      };

  factory AssetTransaction.fromMap(Map<String, dynamic> map) => AssetTransaction(
        id: map['id'] as String,
        assetId: map['asset_id'] as String,
        type: TransactionType.values.firstWhere(
          (e) => e.name == map['type'],
          orElse: () => TransactionType.buy,
        ),
        qty: (map['qty'] as num).toDouble(),
        price: (map['price'] as num).toDouble(),
        txDate: DateTime.tryParse((map['tx_date'] as String?) ?? '') ??
            DateTime.now(),
        platform: (map['platform'] as String?) ?? 'Manual',
        note: map['note'] as String?,
      );
}

class Asset {
  const Asset({
    required this.id,
    required this.portfolioId,
    required this.ticker,
    required this.name,
    required this.category,
    required this.sector,
    required this.platform,
    required this.qty,
    required this.unit,
    required this.avgBuyPrice,
    required this.currentPrice,
    required this.prevClosePrice,
    required this.currency,
    this.isCustom = false,
    this.realizedPl = 0,
    this.dividendReceived = 0,
    this.history = const [],
    this.tickDirection = TickDirection.neutral,
    required this.updatedAt,
  });

  final String id;
  final String portfolioId;
  final String ticker;
  final String name;
  final AssetCategory category;
  final String sector;
  final String platform;
  final double qty;
  final String unit;
  final double avgBuyPrice;
  final double currentPrice;
  final double prevClosePrice;
  final CurrencyCode currency;
  final bool isCustom;
  final double realizedPl;
  final double dividendReceived;
  final List<double> history;
  final TickDirection tickDirection;
  final DateTime updatedAt;

  double get marketValue => qty * currentPrice;
  double get costBasis => qty * avgBuyPrice;
  double get unrealizedPl => marketValue - costBasis;
  double get unrealizedPlPct =>
      costBasis > 0 ? (unrealizedPl / costBasis) * 100 : 0;
  double get dayChangePct => prevClosePrice > 0
      ? ((currentPrice - prevClosePrice) / prevClosePrice) * 100
      : 0;

  Asset copyWith({
    double? qty,
    double? avgBuyPrice,
    double? currentPrice,
    double? prevClosePrice,
    double? realizedPl,
    double? dividendReceived,
    List<double>? history,
    TickDirection? tickDirection,
    DateTime? updatedAt,
  }) {
    return Asset(
      id: id,
      portfolioId: portfolioId,
      ticker: ticker,
      name: name,
      category: category,
      sector: sector,
      platform: platform,
      qty: qty ?? this.qty,
      unit: unit,
      avgBuyPrice: avgBuyPrice ?? this.avgBuyPrice,
      currentPrice: currentPrice ?? this.currentPrice,
      prevClosePrice: prevClosePrice ?? this.prevClosePrice,
      currency: currency,
      isCustom: isCustom,
      realizedPl: realizedPl ?? this.realizedPl,
      dividendReceived: dividendReceived ?? this.dividendReceived,
      history: history ?? this.history,
      tickDirection: tickDirection ?? this.tickDirection,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toDbMap() => {
        'id': id,
        'portfolio_id': portfolioId,
        'ticker': ticker.toUpperCase(),
        'name': name,
        'category': category.label,
        'sector': sector,
        'platform': platform,
        'qty': qty,
        'unit': unit,
        'avg_buy_price': avgBuyPrice,
        'current_price': currentPrice,
        'prev_close_price': prevClosePrice,
        'currency': currency.name,
        'is_custom': isCustom ? 1 : 0,
        'realized_pl': realizedPl,
        'dividend_received': dividendReceived,
        'history_json': jsonEncode(history),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory Asset.fromDbMap(Map<String, dynamic> map) {
    final rawHist = map['history_json'] as String?;
    List<double> parsedHist = [];
    if (rawHist != null && rawHist.isNotEmpty) {
      final decoded = jsonDecode(rawHist) as List<dynamic>;
      parsedHist = decoded.map((e) => (e as num).toDouble()).toList();
    }
    return Asset(
      id: map['id'] as String,
      portfolioId: map['portfolio_id'] as String,
      ticker: map['ticker'] as String,
      name: map['name'] as String,
      category: AssetCategory.fromLabel(map['category'] as String),
      sector: (map['sector'] as String?) ?? 'Umum',
      platform: (map['platform'] as String?) ?? 'Manual',
      qty: (map['qty'] as num).toDouble(),
      unit: (map['unit'] as String?) ?? 'unit',
      avgBuyPrice: (map['avg_buy_price'] as num).toDouble(),
      currentPrice: (map['current_price'] as num).toDouble(),
      prevClosePrice: (map['prev_close_price'] as num).toDouble(),
      currency: map['currency'] == 'usd' ? CurrencyCode.usd : CurrencyCode.idr,
      isCustom: (map['is_custom'] as int? ?? 0) == 1,
      realizedPl: (map['realized_pl'] as num? ?? 0).toDouble(),
      dividendReceived: (map['dividend_received'] as num? ?? 0).toDouble(),
      history: parsedHist,
      updatedAt: DateTime.tryParse((map['updated_at'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

class AlertRule {
  const AlertRule({
    required this.id,
    this.assetId,
    required this.ticker,
    required this.assetName,
    required this.type,
    required this.targetValue,
    this.referencePeak,
    required this.unitLabel,
    this.channelPush = true,
    this.active = true,
    this.triggered = false,
    this.cooldownUntil,
  });

  final String id;
  final String? assetId;
  final String ticker;
  final String assetName;
  final AlertType type;
  final double targetValue;
  final double? referencePeak;
  final String unitLabel;
  final bool channelPush;
  final bool active;
  final bool triggered;
  final DateTime? cooldownUntil;

  AlertRule copyWith({
    double? targetValue,
    double? referencePeak,
    bool? active,
    bool? triggered,
    DateTime? cooldownUntil,
    bool clearCooldown = false,
  }) {
    return AlertRule(
      id: id,
      assetId: assetId,
      ticker: ticker,
      assetName: assetName,
      type: type,
      targetValue: targetValue ?? this.targetValue,
      referencePeak: referencePeak ?? this.referencePeak,
      unitLabel: unitLabel,
      channelPush: channelPush,
      active: active ?? this.active,
      triggered: triggered ?? this.triggered,
      cooldownUntil:
          clearCooldown ? null : (cooldownUntil ?? this.cooldownUntil),
    );
  }

  Map<String, dynamic> toDbMap() => {
        'id': id,
        'asset_id': assetId,
        'ticker': ticker.toUpperCase(),
        'asset_name': assetName,
        'type': type.name,
        'target_value': targetValue,
        'reference_peak': referencePeak,
        'unit_label': unitLabel,
        'channel_push': channelPush ? 1 : 0,
        'active': active ? 1 : 0,
        'triggered': triggered ? 1 : 0,
        'cooldown_until': cooldownUntil?.toIso8601String(),
      };

  factory AlertRule.fromDbMap(Map<String, dynamic> map) => AlertRule(
        id: map['id'] as String,
        assetId: map['asset_id'] as String?,
        ticker: map['ticker'] as String,
        assetName: (map['asset_name'] as String?) ?? (map['ticker'] as String),
        type: AlertType.fromName(map['type'] as String),
        targetValue: (map['target_value'] as num).toDouble(),
        referencePeak: (map['reference_peak'] as num?)?.toDouble(),
        unitLabel: (map['unit_label'] as String?) ?? 'Rp',
        channelPush: (map['channel_push'] as int? ?? 1) == 1,
        active: (map['active'] as int? ?? 1) == 1,
        triggered: (map['triggered'] as int? ?? 0) == 1,
        cooldownUntil: map['cooldown_until'] != null
            ? DateTime.tryParse(map['cooldown_until'] as String)
            : null,
      );
}

class ActivityNotification {
  const ActivityNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String type; // 'alert' | 'dividend' | 'sync' | 'insight'
  final bool isRead;
  final DateTime createdAt;

  Map<String, dynamic> toDbMap() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type,
        'is_read': isRead ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory ActivityNotification.fromDbMap(Map<String, dynamic> map) =>
      ActivityNotification(
        id: map['id'] as String,
        title: map['title'] as String,
        body: map['body'] as String,
        type: (map['type'] as String?) ?? 'alert',
        isRead: (map['is_read'] as int? ?? 0) == 1,
        createdAt: DateTime.tryParse((map['created_at'] as String?) ?? '') ??
            DateTime.now(),
      );
}

class WatchlistItem {
  const WatchlistItem({
    required this.id,
    required this.ticker,
    required this.name,
    required this.category,
    required this.currentPrice,
    required this.prevClosePrice,
    required this.currency,
    required this.sparkline,
    this.tickDirection = TickDirection.neutral,
  });

  final String id;
  final String ticker;
  final String name;
  final AssetCategory category;
  final double currentPrice;
  final double prevClosePrice;
  final CurrencyCode currency;
  final List<double> sparkline;
  final TickDirection tickDirection;

  double get dayChangePct => prevClosePrice > 0
      ? ((currentPrice - prevClosePrice) / prevClosePrice) * 100
      : 0;

  WatchlistItem copyWith({
    double? currentPrice,
    double? prevClosePrice,
    List<double>? sparkline,
    TickDirection? tickDirection,
  }) {
    return WatchlistItem(
      id: id,
      ticker: ticker,
      name: name,
      category: category,
      currentPrice: currentPrice ?? this.currentPrice,
      prevClosePrice: prevClosePrice ?? this.prevClosePrice,
      currency: currency,
      sparkline: sparkline ?? this.sparkline,
      tickDirection: tickDirection ?? this.tickDirection,
    );
  }
}

class PriceQuote {
  const PriceQuote({
    required this.ticker,
    required this.currentPrice,
    required this.prevClosePrice,
    required this.currency,
    required this.status,
    required this.lastUpdated,
  });

  final String ticker;
  final double currentPrice;
  final double prevClosePrice;
  final CurrencyCode currency;
  final MarketDataStatus status;
  final DateTime lastUpdated;
}
