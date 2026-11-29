import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../../core/utils/formatters.dart';
import '../models/folio_models.dart';

class FolioDatabase {
  FolioDatabase._();
  static final FolioDatabase instance = FolioDatabase._();

  Database? _db;
  Future<Database>? _dbFuture;

  Future<Database> get database {
    if (_db != null && _db!.isOpen) return Future.value(_db!);
    return _dbFuture ??= _openDb();
  }

  Future<Database> _openDb() async {
    try {
      final dbPath = await getDatabasesPath();
      final fullPath = p.join(dbPath, 'folio_local.db');
      _db = await openDatabase(
        fullPath,
        version: 1,
        onCreate: _onCreate,
      );
      return _db!;
    } catch (e) {
      _dbFuture = null;
      _db = null;
      rethrow;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS portfolios (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        color_hex TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS assets (
        id TEXT PRIMARY KEY,
        portfolio_id TEXT NOT NULL,
        ticker TEXT NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        sector TEXT,
        platform TEXT,
        qty REAL NOT NULL,
        unit TEXT,
        avg_buy_price REAL NOT NULL,
        current_price REAL NOT NULL,
        prev_close_price REAL NOT NULL,
        currency TEXT NOT NULL,
        is_custom INTEGER DEFAULT 0,
        realized_pl REAL DEFAULT 0,
        dividend_received REAL DEFAULT 0,
        history_json TEXT,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS transactions (
        id TEXT PRIMARY KEY,
        asset_id TEXT NOT NULL,
        type TEXT NOT NULL,
        qty REAL NOT NULL,
        price REAL NOT NULL,
        tx_date TEXT NOT NULL,
        platform TEXT,
        note TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS alert_rules (
        id TEXT PRIMARY KEY,
        asset_id TEXT,
        ticker TEXT NOT NULL,
        asset_name TEXT,
        type TEXT NOT NULL,
        target_value REAL NOT NULL,
        reference_peak REAL,
        unit_label TEXT,
        channel_push INTEGER DEFAULT 1,
        active INTEGER DEFAULT 1,
        triggered INTEGER DEFAULT 0,
        cooldown_until TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS watchlist (
        id TEXT PRIMARY KEY,
        ticker TEXT NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        current_price REAL NOT NULL,
        prev_close_price REAL NOT NULL,
        currency TEXT NOT NULL,
        sparkline_json TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS price_cache (
        ticker TEXT PRIMARY KEY,
        current_price REAL NOT NULL,
        prev_close_price REAL NOT NULL,
        currency TEXT NOT NULL,
        status TEXT NOT NULL,
        last_updated TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS notifications_log (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        type TEXT NOT NULL,
        is_read INTEGER DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // Portfolios
  Future<List<Portfolio>> getPortfolios() async {
    final db = await database;
    final rows = await db.query('portfolios', orderBy: 'created_at ASC');
    return rows.map(Portfolio.fromMap).toList();
  }

  Future<void> upsertPortfolio(Portfolio portfolio) async {
    final db = await database;
    await db.insert(
      'portfolios',
      portfolio.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Assets
  Future<List<Asset>> getAssets() async {
    final db = await database;
    final rows = await db.query('assets', orderBy: 'updated_at DESC');
    return rows.map(Asset.fromDbMap).toList();
  }

  Future<void> upsertAsset(Asset asset) async {
    final db = await database;
    await db.insert(
      'assets',
      asset.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteAsset(String assetId) async {
    final db = await database;
    await db.delete('transactions', where: 'asset_id = ?', whereArgs: [assetId]);
    await db.delete('alert_rules', where: 'asset_id = ?', whereArgs: [assetId]);
    await db.delete('assets', where: 'id = ?', whereArgs: [assetId]);
  }

  // Transactions
  Future<List<AssetTransaction>> getTransactions({String? assetId}) async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      where: assetId != null ? 'asset_id = ?' : null,
      whereArgs: assetId != null ? [assetId] : null,
      orderBy: 'tx_date DESC',
    );
    return rows.map(AssetTransaction.fromMap).toList();
  }

  Future<void> insertTransaction(AssetTransaction tx) async {
    final db = await database;
    await db.insert(
      'transactions',
      tx.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Alert Rules
  Future<List<AlertRule>> getAlertRules() async {
    final db = await database;
    final rows = await db.query('alert_rules');
    return rows.map(AlertRule.fromDbMap).toList();
  }

  Future<void> upsertAlertRule(AlertRule rule) async {
    final db = await database;
    await db.insert(
      'alert_rules',
      rule.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteAlertRule(String id) async {
    final db = await database;
    await db.delete('alert_rules', where: 'id = ?', whereArgs: [id]);
  }

  // Watchlist
  Future<List<WatchlistItem>> getWatchlist() async {
    final db = await database;
    final rows = await db.query('watchlist');
    return rows.map((row) {
      final raw = row['sparkline_json'] as String?;
      final spark = raw != null && raw.isNotEmpty
          ? (jsonDecode(raw) as List<dynamic>)
              .map((e) => (e as num).toDouble())
              .toList()
          : <double>[];
      return WatchlistItem(
        id: row['id'] as String,
        ticker: row['ticker'] as String,
        name: row['name'] as String,
        category: AssetCategory.fromLabel(row['category'] as String),
        currentPrice: (row['current_price'] as num).toDouble(),
        prevClosePrice: (row['prev_close_price'] as num).toDouble(),
        currency: row['currency'] == 'usd' ? CurrencyCode.usd : CurrencyCode.idr,
        sparkline: spark,
      );
    }).toList();
  }

  Future<void> upsertWatchlistItem(WatchlistItem item) async {
    final db = await database;
    await db.insert(
      'watchlist',
      {
        'id': item.id,
        'ticker': item.ticker.toUpperCase(),
        'name': item.name,
        'category': item.category.label,
        'current_price': item.currentPrice,
        'prev_close_price': item.prevClosePrice,
        'currency': item.currency.name,
        'sparkline_json': jsonEncode(item.sparkline),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Price Cache
  Future<void> upsertPriceQuote(PriceQuote quote) async {
    final db = await database;
    await db.insert(
      'price_cache',
      {
        'ticker': quote.ticker.toUpperCase(),
        'current_price': quote.currentPrice,
        'prev_close_price': quote.prevClosePrice,
        'currency': quote.currency.name,
        'status': quote.status.name,
        'last_updated': quote.lastUpdated.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, PriceQuote>> getCachedPrices() async {
    final db = await database;
    final rows = await db.query('price_cache');
    final map = <String, PriceQuote>{};
    for (final row in rows) {
      final ticker = row['ticker'] as String;
      map[ticker] = PriceQuote(
        ticker: ticker,
        currentPrice: (row['current_price'] as num).toDouble(),
        prevClosePrice: (row['prev_close_price'] as num).toDouble(),
        currency: row['currency'] == 'usd' ? CurrencyCode.usd : CurrencyCode.idr,
        status: MarketDataStatus.values.firstWhere(
          (e) => e.name == row['status'],
          orElse: () => MarketDataStatus.offline,
        ),
        lastUpdated: DateTime.tryParse(row['last_updated'] as String) ??
            DateTime.now(),
      );
    }
    return map;
  }

  // Notifications Log
  Future<List<ActivityNotification>> getNotifications() async {
    final db = await database;
    final rows = await db.query(
      'notifications_log',
      orderBy: 'created_at DESC',
      limit: 100,
    );
    return rows.map(ActivityNotification.fromDbMap).toList();
  }

  Future<void> insertNotification(ActivityNotification notif) async {
    final db = await database;
    await db.insert(
      'notifications_log',
      notif.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> markAllNotificationsRead() async {
    final db = await database;
    await db.update('notifications_log', {'is_read': 1});
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('alert_rules');
      await txn.delete('assets');
      await txn.delete('portfolios');
      await txn.delete('watchlist');
      await txn.delete('notifications_log');
    });
  }

  Future<void> seedDemoDataIfEmpty() async {
    final existing = await getPortfolios();
    if (existing.isNotEmpty) return;

    final now = DateTime.now();
    final portfolios = [
      Portfolio(
        id: 'long-term',
        name: 'Jangka Panjang',
        description: 'Saham bluechip, ETF, dan emas',
        colorHex: '#12B76A',
        createdAt: now,
      ),
      Portfolio(
        id: 'trading',
        name: 'Trading',
        description: 'Kripto & saham momentum',
        colorHex: '#F79009',
        createdAt: now,
      ),
      Portfolio(
        id: 'retirement',
        name: 'Dana Pensiun',
        description: 'Reksa dana & SBN berisiko rendah',
        colorHex: '#7A5AF8',
        createdAt: now,
      ),
    ];
    for (final pt in portfolios) {
      await upsertPortfolio(pt);
    }

    final demoAssets = [
      Asset(
        id: 'asset-bbca',
        portfolioId: 'long-term',
        ticker: 'BBCA',
        name: 'Bank Central Asia Tbk',
        category: AssetCategory.sahamIdx,
        sector: 'Perbankan',
        platform: 'Stockbit',
        qty: 1500,
        unit: 'lembar',
        avgBuyPrice: 8850,
        currentPrice: 10125,
        prevClosePrice: 9975,
        currency: CurrencyCode.idr,
        realizedPl: 1250000,
        dividendReceived: 405000,
        history: [9650, 9720, 9800, 9760, 9880, 9940, 9975, 10025, 10075, 10125],
        updatedAt: now,
      ),
      Asset(
        id: 'asset-tlkm',
        portfolioId: 'long-term',
        ticker: 'TLKM',
        name: 'Telkom Indonesia Tbk',
        category: AssetCategory.sahamIdx,
        sector: 'Telekomunikasi',
        platform: 'IPOT',
        qty: 4000,
        unit: 'lembar',
        avgBuyPrice: 3420,
        currentPrice: 2980,
        prevClosePrice: 3020,
        currency: CurrencyCode.idr,
        dividendReceived: 712000,
        history: [3150, 3120, 3080, 3090, 3040, 3010, 3020, 3000, 2990, 2980],
        updatedAt: now,
      ),
      Asset(
        id: 'asset-btc',
        portfolioId: 'trading',
        ticker: 'BTC',
        name: 'Bitcoin',
        category: AssetCategory.kripto,
        sector: 'Kripto Layer-1',
        platform: 'Binance',
        qty: 0.045,
        unit: 'BTC',
        avgBuyPrice: 68500,
        currentPrice: 94250,
        prevClosePrice: 92800,
        currency: CurrencyCode.usd,
        history: [87200, 88500, 89100, 90400, 91200, 92000, 92800, 93100, 93900, 94250],
        updatedAt: now,
      ),
      Asset(
        id: 'asset-nvda',
        portfolioId: 'long-term',
        ticker: 'NVDA',
        name: 'NVIDIA Corporation',
        category: AssetCategory.sahamUs,
        sector: 'Semikonduktor',
        platform: 'Pluang',
        qty: 12,
        unit: 'shares',
        avgBuyPrice: 112.5,
        currentPrice: 141.8,
        prevClosePrice: 139.2,
        currency: CurrencyCode.usd,
        history: [128, 130, 132.5, 131, 135, 137.4, 139.2, 140.1, 141.0, 141.8],
        updatedAt: now,
      ),
      Asset(
        id: 'asset-emas',
        portfolioId: 'retirement',
        ticker: 'ANTM-AU',
        name: 'Emas Antam LM',
        category: AssetCategory.emas,
        sector: 'Logam Mulia',
        platform: 'Brankas LM',
        qty: 25,
        unit: 'gram',
        avgBuyPrice: 1280000,
        currentPrice: 1565000,
        prevClosePrice: 1558000,
        currency: CurrencyCode.idr,
        history: [1480000, 1495000, 1510000, 1525000, 1538000, 1550000, 1558000, 1565000],
        updatedAt: now,
      ),
    ];

    for (final a in demoAssets) {
      await upsertAsset(a);
    }

    await insertTransaction(AssetTransaction(
      id: 'tx-bbca-1',
      assetId: 'asset-bbca',
      type: TransactionType.buy,
      qty: 1500,
      price: 8850,
      txDate: now.subtract(const Duration(days: 120)),
      platform: 'Stockbit',
      note: 'Akumulasi bluechip',
    ));

    await upsertAlertRule(const AlertRule(
      id: 'rule-bbca-tp',
      assetId: 'asset-bbca',
      ticker: 'BBCA',
      assetName: 'Bank Central Asia Tbk',
      type: AlertType.takeProfit,
      targetValue: 10500,
      unitLabel: 'Rp',
      active: true,
    ));

    await upsertAlertRule(const AlertRule(
      id: 'rule-tlkm-sl',
      assetId: 'asset-tlkm',
      ticker: 'TLKM',
      assetName: 'Telkom Indonesia Tbk',
      type: AlertType.stopLoss,
      targetValue: 2900,
      unitLabel: 'Rp',
      active: true,
    ));

    await upsertAlertRule(const AlertRule(
      id: 'rule-btc-trail',
      assetId: 'asset-btc',
      ticker: 'BTC',
      assetName: 'Bitcoin',
      type: AlertType.trailingStop,
      targetValue: 5,
      referencePeak: 94250,
      unitLabel: '%',
      active: true,
    ));

    await upsertWatchlistItem(const WatchlistItem(
      id: 'wl-eth',
      ticker: 'ETH',
      name: 'Ethereum',
      category: AssetCategory.kripto,
      currentPrice: 3420,
      prevClosePrice: 3350,
      currency: CurrencyCode.usd,
      sparkline: [3210, 3250, 3290, 3310, 3350, 3390, 3420],
    ));

    await upsertWatchlistItem(const WatchlistItem(
      id: 'wl-bmri',
      ticker: 'BMRI',
      name: 'Bank Mandiri Tbk',
      category: AssetCategory.sahamIdx,
      currentPrice: 6425,
      prevClosePrice: 6350,
      currency: CurrencyCode.idr,
      sparkline: [6150, 6200, 6275, 6300, 6350, 6400, 6425],
    ));
  }
}
