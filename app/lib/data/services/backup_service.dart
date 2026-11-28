import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/formatters.dart';
import '../db/folio_database.dart';
import '../models/folio_models.dart';

class BackupService {
  static const int currentSchemaVersion = 1;
  static const _uuid = Uuid();

  /// Export seluruh database lokal ke JSON string (.folio.json).
  static Future<String> exportToJson(FolioDatabase db) async {
    final portfolios = await db.getPortfolios();
    final assets = await db.getAssets();
    final transactions = await db.getTransactions();
    final rules = await db.getAlertRules();
    final watchlist = await db.getWatchlist();

    final payload = {
      'schemaVersion': currentSchemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'portfolios': portfolios.map((e) => e.toMap()).toList(),
      'assets': assets.map((e) => e.toDbMap()).toList(),
      'transactions': transactions.map((e) => e.toMap()).toList(),
      'alert_rules': rules.map((e) => e.toDbMap()).toList(),
      'watchlist': watchlist
          .map((w) => {
                'id': w.id,
                'ticker': w.ticker,
                'name': w.name,
                'category': w.category.label,
                'current_price': w.currentPrice,
                'prev_close_price': w.prevClosePrice,
                'currency': w.currency.name,
                'sparkline_json': jsonEncode(w.sparkline),
              })
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Import backup JSON dan memulihkan tabel SQLite.
  static Future<int> importFromJson(FolioDatabase db, String rawJson) async {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final version = decoded['schemaVersion'] as int? ?? 1;
    if (version > currentSchemaVersion) {
      throw FormatException('Versi backup ($version) tidak didukung.');
    }

    await db.clearAllData();

    final portfolios = (decoded['portfolios'] as List<dynamic>? ?? [])
        .map((e) => Portfolio.fromMap(e as Map<String, dynamic>))
        .toList();
    for (final p in portfolios) {
      await db.upsertPortfolio(p);
    }

    final assets = (decoded['assets'] as List<dynamic>? ?? [])
        .map((e) => Asset.fromDbMap(e as Map<String, dynamic>))
        .toList();
    for (final a in assets) {
      await db.upsertAsset(a);
    }

    final txs = (decoded['transactions'] as List<dynamic>? ?? [])
        .map((e) => AssetTransaction.fromMap(e as Map<String, dynamic>))
        .toList();
    for (final t in txs) {
      await db.insertTransaction(t);
    }

    final rules = (decoded['alert_rules'] as List<dynamic>? ?? [])
        .map((e) => AlertRule.fromDbMap(e as Map<String, dynamic>))
        .toList();
    for (final r in rules) {
      await db.upsertAlertRule(r);
    }

    return assets.length;
  }

  /// Parse CSV transaksi format:
  /// ticker,name,category,qty,avgBuyPrice,currentPrice,currency,platform
  static List<Asset> parseAssetsCsv(String csvContent, {String portfolioId = 'long-term'}) {
    final rows = const CsvToListConverter(eol: '\n').convert(csvContent);
    if (rows.isEmpty) return [];

    final assets = <Asset>[];
    final startIdx = rows.first.isNotEmpty &&
            rows.first.first.toString().toLowerCase().contains('ticker')
        ? 1
        : 0;

    for (var i = startIdx; i < rows.length; i++) {
      final row = rows[i];
      if (row.length < 5) continue;
      final ticker = row[0].toString().trim().toUpperCase();
      if (ticker.isEmpty) continue;
      final name = row[1].toString().trim();
      final category = AssetCategory.fromLabel(row[2].toString().trim());
      final qty = double.tryParse(row[3].toString().trim()) ?? 0;
      final avgBuy = double.tryParse(row[4].toString().trim()) ?? 0;
      final curPrice = row.length > 5
          ? (double.tryParse(row[5].toString().trim()) ?? avgBuy)
          : avgBuy;
      final currencyStr =
          row.length > 6 ? row[6].toString().trim().toLowerCase() : 'idr';
      final platform = row.length > 7 ? row[7].toString().trim() : 'Import CSV';

      assets.add(Asset(
        id: 'asset-${_uuid.v4()}',
        portfolioId: portfolioId,
        ticker: ticker,
        name: name.isEmpty ? ticker : name,
        category: category,
        sector: 'Umum',
        platform: platform.isEmpty ? 'Import CSV' : platform,
        qty: qty,
        unit: category == AssetCategory.kripto ? ticker : 'unit',
        avgBuyPrice: avgBuy,
        currentPrice: curPrice,
        prevClosePrice: curPrice,
        currency: currencyStr == 'usd' ? CurrencyCode.usd : CurrencyCode.idr,
        history: [curPrice],
        updatedAt: DateTime.now(),
      ));
    }
    return assets;
  }
}
