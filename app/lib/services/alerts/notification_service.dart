import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';
import '../../data/db/folio_database.dart';
import '../../data/models/folio_models.dart';
import '../market/market_data_service.dart';
import 'alert_evaluator.dart';

const String folioBackgroundTaskName = 'folio_periodic_price_alert_check';

@pragma('vm:entry-point')
void folioBackgroundCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == folioBackgroundTaskName) {
      try {
        final db = FolioDatabase.instance;
        final assets = await db.getAssets();
        final rules = await db.getAlertRules();
        final activeRules = rules.where((r) => r.active).toList();
        if (activeRules.isEmpty) return true;

        final market = MarketDataService();
        final equities = assets
            .where((a) =>
                a.category == AssetCategory.sahamIdx ||
                a.category == AssetCategory.sahamUs)
            .toList();
        final quotes = await market.fetchEquityQuotes(equities);
        final quoteMap = {for (final q in quotes) q.ticker: q};

        await NotificationService.instance.init();
        for (final rule in activeRules) {
          final q = quoteMap[rule.ticker.toUpperCase()];
          if (q == null) continue;
          final eval = AlertEvaluator.evaluate(
            rule: rule,
            currentPrice: q.currentPrice,
            prevClosePrice: q.prevClosePrice,
          );
          await db.upsertAlertRule(eval.updatedRule);
          if (eval.shouldNotify && eval.notificationTitle != null) {
            await NotificationService.instance.showAlertNotification(
              id: rule.id.hashCode,
              title: eval.notificationTitle!,
              body: eval.notificationBody ?? '',
            );
            await db.insertNotification(ActivityNotification(
              id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
              title: eval.notificationTitle!,
              body: eval.notificationBody ?? '',
              type: 'alert',
              isRead: false,
              createdAt: DateTime.now(),
            ));
          }
        }
        market.dispose();
      } catch (_) {
        // Prevent background isolate crash on startup contention
      }
    }
    return true;
  });
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );
    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<void> registerBackgroundWorker() async {
    try {
      await Workmanager().initialize(folioBackgroundCallbackDispatcher);
      await Workmanager().registerPeriodicTask(
        folioBackgroundTaskName,
        folioBackgroundTaskName,
        frequency: const Duration(minutes: 15),
        initialDelay: const Duration(minutes: 15),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        constraints: Constraints(networkType: NetworkType.connected),
      );
    } catch (_) {
      // Ignore on unsupported platforms (e.g. unit test / web)
    }
  }

  Future<void> showAlertNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    await init();
    const androidDetails = AndroidNotificationDetails(
      'folio_price_alerts',
      'FOLIO Price & SL/TP Alerts',
      channelDescription:
          'Notifikasi Trigger Harga, Stop-Loss, dan Take-Profit',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(id, title, body, details);
  }
}
