import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../core/l10n/folio_strings.dart';
import '../../core/utils/formatters.dart';
import '../../data/db/folio_database.dart';
import '../../data/models/folio_models.dart';
import '../../data/services/app_lock_service.dart';
import '../../data/services/backup_service.dart';
import '../../data/services/pnl_calculator.dart';
import '../../services/alerts/alert_evaluator.dart';
import '../../services/alerts/notification_service.dart';
import '../../services/market/market_data_service.dart';

class FolioAppState {
  const FolioAppState({
    this.loading = true,
    this.onboardingDone = false,
    this.isLocked = false,
    this.darkMode = false,
    this.liteMode = false,
    this.language = AppLanguage.id,
    this.currency = CurrencyCode.idr,
    this.hideBalance = false,
    this.quietHoursEnabled = true,
    this.usdToIdrRate = 16150.0,
    this.dataStatus = MarketDataStatus.live,
    this.activePortfolioId = 'all',
    this.portfolios = const [],
    this.assets = const [],
    this.alertRules = const [],
    this.watchlist = const [],
    this.notifications = const [],
  });

  final bool loading;
  final bool onboardingDone;
  final bool isLocked;
  final bool darkMode;
  final bool liteMode;
  final AppLanguage language;
  final CurrencyCode currency;
  final bool hideBalance;
  final bool quietHoursEnabled;
  final double usdToIdrRate;
  final MarketDataStatus dataStatus;
  final String activePortfolioId;
  final List<Portfolio> portfolios;
  final List<Asset> assets;
  final List<AlertRule> alertRules;
  final List<WatchlistItem> watchlist;
  final List<ActivityNotification> notifications;

  FolioStrings get l10n => FolioStrings(language);

  List<Asset> get filteredAssets => activePortfolioId == 'all'
      ? assets
      : assets.where((a) => a.portfolioId == activePortfolioId).toList();

  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  FolioAppState copyWith({
    bool? loading,
    bool? onboardingDone,
    bool? isLocked,
    bool? darkMode,
    bool? liteMode,
    AppLanguage? language,
    CurrencyCode? currency,
    bool? hideBalance,
    bool? quietHoursEnabled,
    double? usdToIdrRate,
    MarketDataStatus? dataStatus,
    String? activePortfolioId,
    List<Portfolio>? portfolios,
    List<Asset>? assets,
    List<AlertRule>? alertRules,
    List<WatchlistItem>? watchlist,
    List<ActivityNotification>? notifications,
  }) {
    return FolioAppState(
      loading: loading ?? this.loading,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      isLocked: isLocked ?? this.isLocked,
      darkMode: darkMode ?? this.darkMode,
      liteMode: liteMode ?? this.liteMode,
      language: language ?? this.language,
      currency: currency ?? this.currency,
      hideBalance: hideBalance ?? this.hideBalance,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      usdToIdrRate: usdToIdrRate ?? this.usdToIdrRate,
      dataStatus: dataStatus ?? this.dataStatus,
      activePortfolioId: activePortfolioId ?? this.activePortfolioId,
      portfolios: portfolios ?? this.portfolios,
      assets: assets ?? this.assets,
      alertRules: alertRules ?? this.alertRules,
      watchlist: watchlist ?? this.watchlist,
      notifications: notifications ?? this.notifications,
    );
  }
}

class FolioNotifier extends StateNotifier<FolioAppState> {
  FolioNotifier() : super(const FolioAppState()) {
    _init();
  }

  final _db = FolioDatabase.instance;
  final _market = MarketDataService();
  final _uuid = const Uuid();
  StreamSubscription<PriceQuote>? _wsSub;
  Timer? _pollTimer;

  Future<void> _init() async {
    await AppLockService.instance.getOrCreateDeviceUuid();
    final prefs = await SharedPreferences.getInstance();
    final onboardingDone = prefs.getBool('folio_onboarding_done') ?? false;
    final darkMode = prefs.getBool('folio_dark_mode') ?? false;
    final liteMode = prefs.getBool('folio_lite_mode') ?? false;
    final langStr = prefs.getString('folio_language') ?? 'id';
    final hideBalance = prefs.getBool('folio_hide_balance') ?? false;
    final quietHours = prefs.getBool('folio_quiet_hours') ?? true;
    final currencyStr = prefs.getString('folio_currency') ?? 'idr';
    final locked = await AppLockService.instance.isLockEnabled();

    await _db.seedDemoDataIfEmpty();
    await _reloadFromDb(
      onboardingDone: onboardingDone,
      darkMode: darkMode,
      liteMode: liteMode,
      language: langStr == 'en' ? AppLanguage.en : AppLanguage.id,
      hideBalance: hideBalance,
      quietHours: quietHours,
      currency: currencyStr == 'usd' ? CurrencyCode.usd : CurrencyCode.idr,
      isLocked: locked,
    );

    _startRealtimeStreams();
  }

  Future<void> _reloadFromDb({
    bool? onboardingDone,
    bool? darkMode,
    bool? liteMode,
    AppLanguage? language,
    bool? hideBalance,
    bool? quietHours,
    CurrencyCode? currency,
    bool? isLocked,
  }) async {
    final portfolios = await _db.getPortfolios();
    final assets = await _db.getAssets();
    final rules = await _db.getAlertRules();
    final watchlist = await _db.getWatchlist();
    final notifications = await _db.getNotifications();

    state = state.copyWith(
      loading: false,
      onboardingDone: onboardingDone ?? state.onboardingDone,
      darkMode: darkMode ?? state.darkMode,
      liteMode: liteMode ?? state.liteMode,
      language: language ?? state.language,
      hideBalance: hideBalance ?? state.hideBalance,
      quietHoursEnabled: quietHours ?? state.quietHoursEnabled,
      currency: currency ?? state.currency,
      isLocked: isLocked ?? state.isLocked,
      portfolios: portfolios,
      assets: assets,
      alertRules: rules,
      watchlist: watchlist,
      notifications: notifications,
    );
  }

  void _startRealtimeStreams() {
    if (state.liteMode) {
      _market.disconnectCryptoStream();
      _wsSub?.cancel();
    } else {
      final cryptoTickers = <String>[
        ...state.assets
            .where((a) => a.category == AssetCategory.kripto)
            .map((a) => a.ticker),
        ...state.watchlist
            .where((w) => w.category == AssetCategory.kripto)
            .map((w) => w.ticker),
      ];
      _market.connectCryptoStream(cryptoTickers);

      _wsSub?.cancel();
      _wsSub = _market.quoteStream.listen(_handleIncomingQuote);
    }

    refreshMarketPrices();
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(
      Duration(seconds: state.liteMode ? 60 : 20),
      (_) => refreshMarketPrices(),
    );
  }

  Future<void> refreshMarketPrices() async {
    final fx = await _market.fetchUsdToIdrRate();
    if (fx != null) {
      state = state.copyWith(usdToIdrRate: fx);
    }

    final equities = state.assets
        .where((a) =>
            a.category == AssetCategory.sahamIdx ||
            a.category == AssetCategory.sahamUs)
        .toList();
    final quotes = await _market.fetchEquityQuotes(equities);
    for (final q in quotes) {
      await _handleIncomingQuote(q);
    }
  }

  Future<void> _handleIncomingQuote(PriceQuote quote) async {
    await _db.upsertPriceQuote(quote);

    var assetsChanged = false;
    final updatedAssets = state.assets.map((a) {
      if (a.ticker.toUpperCase() != quote.ticker.toUpperCase()) return a;
      assetsChanged = true;
      final dir = quote.currentPrice > a.currentPrice
          ? TickDirection.up
          : quote.currentPrice < a.currentPrice
              ? TickDirection.down
              : TickDirection.neutral;
      final updated = a.copyWith(
        currentPrice: quote.currentPrice,
        prevClosePrice: quote.prevClosePrice,
        tickDirection: dir,
        updatedAt: quote.lastUpdated,
      );
      _db.upsertAsset(updated);
      return updated;
    }).toList();

    final updatedWatchlist = state.watchlist.map((w) {
      if (w.ticker.toUpperCase() != quote.ticker.toUpperCase()) return w;
      final dir = quote.currentPrice > w.currentPrice
          ? TickDirection.up
          : quote.currentPrice < w.currentPrice
              ? TickDirection.down
              : TickDirection.neutral;
      return w.copyWith(
        currentPrice: quote.currentPrice,
        prevClosePrice: quote.prevClosePrice,
        tickDirection: dir,
      );
    }).toList();

    if (assetsChanged || updatedWatchlist != state.watchlist) {
      state = state.copyWith(
        assets: updatedAssets,
        watchlist: updatedWatchlist,
        dataStatus: quote.status,
      );
    }

    // Evaluate Trigger, Stop-Loss, Take-Profit, Trailing Stop rules
    await _evaluateAlertsForQuote(quote);
  }

  Future<void> _evaluateAlertsForQuote(PriceQuote quote) async {
    final updatedRules = <AlertRule>[];
    var anyRuleUpdated = false;

    for (final rule in state.alertRules) {
      if (rule.ticker.toUpperCase() != quote.ticker.toUpperCase()) {
        updatedRules.add(rule);
        continue;
      }
      final result = AlertEvaluator.evaluate(
        rule: rule,
        currentPrice: quote.currentPrice,
        prevClosePrice: quote.prevClosePrice,
        quietHoursEnabled: state.quietHoursEnabled,
      );
      updatedRules.add(result.updatedRule);
      if (result.updatedRule != rule) {
        anyRuleUpdated = true;
        await _db.upsertAlertRule(result.updatedRule);
      }
      if (result.shouldNotify && result.notificationTitle != null) {
        await NotificationService.instance.showAlertNotification(
          id: rule.id.hashCode,
          title: result.notificationTitle!,
          body: result.notificationBody ?? '',
        );
        final log = ActivityNotification(
          id: 'notif-${_uuid.v4()}',
          title: result.notificationTitle!,
          body: result.notificationBody ?? '',
          type: 'alert',
          isRead: false,
          createdAt: DateTime.now(),
        );
        await _db.insertNotification(log);
        state = state.copyWith(
          notifications: [log, ...state.notifications],
        );
      }
    }

    if (anyRuleUpdated) {
      state = state.copyWith(alertRules: updatedRules);
    }
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('folio_onboarding_done', true);
    state = state.copyWith(onboardingDone: true);
  }

  void unlockApp() => state = state.copyWith(isLocked: false);

  void setActivePortfolio(String id) =>
      state = state.copyWith(activePortfolioId: id);

  Future<void> toggleDarkMode() => setDarkMode(!state.darkMode);

  Future<void> setDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('folio_dark_mode', isDark);
    state = state.copyWith(darkMode: isDark);
  }

  Future<void> toggleLiteMode() async {
    final next = !state.liteMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('folio_lite_mode', next);
    state = state.copyWith(liteMode: next);
    _startRealtimeStreams();
  }

  Future<void> setLanguage(AppLanguage lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('folio_language', lang.name);
    state = state.copyWith(language: lang);
  }

  Future<void> toggleHideBalance() async {
    final next = !state.hideBalance;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('folio_hide_balance', next);
    state = state.copyWith(hideBalance: next);
  }

  Future<void> toggleCurrency() async {
    final next =
        state.currency == CurrencyCode.idr ? CurrencyCode.usd : CurrencyCode.idr;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('folio_currency', next.name);
    state = state.copyWith(currency: next);
  }

  Future<void> toggleQuietHours() async {
    final next = !state.quietHoursEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('folio_quiet_hours', next);
    state = state.copyWith(quietHoursEnabled: next);
  }

  Future<void> addAsset(Asset asset) async {
    await _db.upsertAsset(asset);
    await _db.insertTransaction(AssetTransaction(
      id: 'tx-${_uuid.v4()}',
      assetId: asset.id,
      type: TransactionType.buy,
      qty: asset.qty,
      price: asset.avgBuyPrice,
      txDate: DateTime.now(),
      platform: asset.platform,
      note: 'Pembelian awal',
    ));
    await _reloadFromDb();
    _startRealtimeStreams();
  }

  Future<void> recordTransaction(Asset asset, AssetTransaction tx) async {
    final updated = PnlCalculator.applyTransaction(asset, tx);
    await _db.insertTransaction(tx);
    await _db.upsertAsset(updated);
    await _reloadFromDb();
  }

  Future<void> createAlertRule(AlertRule rule) async {
    await _db.upsertAlertRule(rule);
    await _reloadFromDb();
  }

  Future<void> toggleAlertRule(String id) async {
    final idx = state.alertRules.indexWhere((r) => r.id == id);
    if (idx < 0) return;
    final current = state.alertRules[idx];
    final updated = current.copyWith(
      active: !current.active,
      triggered: false,
      clearCooldown: true,
    );
    await _db.upsertAlertRule(updated);
    await _reloadFromDb();
  }

  Future<void> deleteAlertRule(String id) async {
    await _db.deleteAlertRule(id);
    await _reloadFromDb();
  }

  Future<void> addToWatchlist(WatchlistItem item) async {
    final exists = state.watchlist.any(
      (w) => w.ticker.toUpperCase() == item.ticker.toUpperCase(),
    );
    if (exists) return;
    await _db.upsertWatchlistItem(item);
    await _reloadFromDb();
    _startRealtimeStreams();
  }

  Future<void> markAllNotificationsRead() async {
    await _db.markAllNotificationsRead();
    await _reloadFromDb();
  }

  Future<String> exportBackupJson() => BackupService.exportToJson(_db);

  Future<int> importBackupJson(String rawJson) async {
    final count = await BackupService.importFromJson(_db, rawJson);
    await _reloadFromDb();
    _startRealtimeStreams();
    return count;
  }

  Future<int> importCsvAssets(String csvText) async {
    final parsed = BackupService.parseAssetsCsv(csvText);
    for (final asset in parsed) {
      await _db.upsertAsset(asset);
    }
    await _reloadFromDb();
    _startRealtimeStreams();
    return parsed.length;
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    _pollTimer?.cancel();
    _market.dispose();
    super.dispose();
  }
}

final folioProvider =
    StateNotifierProvider<FolioNotifier, FolioAppState>((ref) {
  return FolioNotifier();
});
