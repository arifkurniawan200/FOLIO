import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/folio_charts.dart';
import '../../core/widgets/folio_primitives.dart';
import '../../data/models/folio_models.dart';
import '../state/folio_state.dart';

class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(folioProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Text('Watchlist', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Pantau aset incaran secara live sebelum membeli',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 14),
        ...state.watchlist.map((item) {
          final displayPrice = FolioFormatters.convertCurrency(
            item.currentPrice,
            from: item.currency,
            to: state.currency,
            usdToIdrRate: state.usdToIdrRate,
          );
          final up = item.dayChangePct >= 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    AssetAvatar(ticker: item.ticker, category: item.category),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.ticker,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 14),
                          ),
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (item.sparkline.length >= 2) ...[
                      SparklineChart(
                        data: item.sparkline,
                        positive: up,
                        width: 52,
                        height: 24,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          FolioFormatters.formatMoney(
                              displayPrice, state.currency,
                              compact: true),
                          style: FolioTheme.tabularBase.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 3),
                        PriceTickerChip(
                          pct: item.dayChangePct,
                          direction: item.tickDirection,
                          compact: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(folioProvider);
    final notifier = ref.read(folioProvider.notifier);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Alert, SL & TP',
                    style: Theme.of(context).textTheme.titleLarge),
                Text(
                  'Notifikasi otomatis saat target tersentuh',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            FilledButton.icon(
              style:
                  FilledButton.styleFrom(backgroundColor: FolioColors.primary),
              onPressed: () => _showCreateRuleDialog(context, ref),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Rule Baru'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            title: const Text(
              'Quiet Hours (22:00 – 06:00)',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
            subtitle: const Text(
              'Tunda alert biasa di malam hari (Stop-Loss tetap masuk)',
              style: TextStyle(fontSize: 11.5),
            ),
            value: state.quietHoursEnabled,
            onChanged: (_) => notifier.toggleQuietHours(),
          ),
        ),
        const SizedBox(height: 12),
        ...state.alertRules.map((rule) {
          final isSl = rule.type == AlertType.stopLoss ||
              rule.type == AlertType.trailingStop;
          final badgeColor = isSl ? FolioColors.negative : FolioColors.primary;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isSl
                            ? Icons.shield_outlined
                            : Icons.notifications_active_outlined,
                        color: badgeColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                rule.ticker,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 14),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: badgeColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  rule.type.label,
                                  style: TextStyle(
                                    color: badgeColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Target: ${rule.targetValue} ${rule.unitLabel}${rule.triggered ? ' • Terpicu' : ''}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: rule.active,
                      onChanged: (_) => notifier.toggleAlertRule(rule.id),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                      onPressed: () => notifier.deleteAlertRule(rule.id),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _showCreateRuleDialog(BuildContext context, WidgetRef ref) async {
    final tickerCtrl = TextEditingController(text: 'BBCA');
    final targetCtrl = TextEditingController(text: '10500');
    AlertType type = AlertType.priceAbove;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Buat Alert Baru',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: tickerCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Ticker (mis. BBCA, BTC, NVDA)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<AlertType>(
                initialValue: type,
                decoration: const InputDecoration(
                  labelText: 'Jenis Alert',
                  border: OutlineInputBorder(),
                ),
                items: [
                  AlertType.priceAbove,
                  AlertType.priceBelow,
                  AlertType.takeProfit,
                  AlertType.stopLoss,
                  AlertType.trailingStop,
                  AlertType.pctChange,
                ]
                    .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => type = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nilai Target (Harga atau %)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: FolioColors.primary),
                  onPressed: () async {
                    final ticker = tickerCtrl.text.trim().toUpperCase();
                    final target = double.tryParse(targetCtrl.text) ?? 0;
                    if (ticker.isEmpty || target <= 0) return;
                    final isPct = type == AlertType.pctChange ||
                        type == AlertType.trailingStop;
                    await ref.read(folioProvider.notifier).createAlertRule(
                          AlertRule(
                            id: 'rule-${const Uuid().v4()}',
                            ticker: ticker,
                            assetName: ticker,
                            type: type,
                            targetValue: target,
                            unitLabel: isPct ? '%' : 'Rp',
                          ),
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Aktifkan Alert'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
