import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/folio_charts.dart';
import '../../core/widgets/folio_primitives.dart';
import '../../data/models/folio_models.dart';
import '../../data/services/pnl_calculator.dart';
import '../../services/alerts/alert_evaluator.dart';
import '../state/folio_state.dart';

class AssetDetailScreen extends ConsumerStatefulWidget {
  const AssetDetailScreen({super.key, required this.assetId});
  final String assetId;

  @override
  ConsumerState<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends ConsumerState<AssetDetailScreen> {
  final _simQtyController = TextEditingController();
  final _simPriceController = TextEditingController();

  @override
  void dispose() {
    _simQtyController.dispose();
    _simPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(folioProvider);
    final asset = state.assets.firstWhere(
      (a) => a.id == widget.assetId,
      orElse: () => state.assets.first,
    );

    final assetRules = state.alertRules
        .where((r) => r.ticker.toUpperCase() == asset.ticker.toUpperCase())
        .toList();

    final simQty = double.tryParse(_simQtyController.text) ?? 0;
    final simPrice =
        double.tryParse(_simPriceController.text) ?? asset.currentPrice;
    final simResult = simQty > 0
        ? PnlCalculator.simulateAverageDown(
            currentQty: asset.qty,
            currentAvgPrice: asset.avgBuyPrice,
            currentMarketPrice: asset.currentPrice,
            additionalQty: simQty,
            buyPrice: simPrice,
          )
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text('${asset.ticker} • ${asset.name}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Price & Chart Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        FolioFormatters.formatMoney(
                          asset.currentPrice,
                          asset.currency,
                        ),
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.merge(FolioTheme.tabularBase),
                      ),
                      PriceTickerChip(pct: asset.dayChangePct),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InteractivePerformanceChart(
                    values: asset.history.length >= 2
                        ? asset.history
                        : [asset.prevClosePrice, asset.currentPrice],
                    height: 150,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Position Summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Posisi Anda',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _statRow('Kepemilikan',
                      '${FolioFormatters.formatQty(asset.qty)} ${asset.unit}'),
                  _statRow('Avg Buy Price',
                      FolioFormatters.formatMoney(asset.avgBuyPrice, asset.currency)),
                  _statRow(
                      'Nilai Pasar',
                      FolioFormatters.formatMoney(
                          asset.marketValue, asset.currency,
                          hidden: state.hideBalance)),
                  _statRow(
                    'Unrealized P&L',
                    '${FolioFormatters.formatMoney(asset.unrealizedPl, asset.currency, hidden: state.hideBalance)} (${FolioFormatters.formatPercent(asset.unrealizedPlPct)})',
                    valueColor: asset.unrealizedPl >= 0
                        ? FolioColors.positive
                        : FolioColors.negative,
                  ),
                  _statRow('Platform', asset.platform),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Quick Set Stop-Loss & Take-Profit
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Trigger, Stop-Loss & Take-Profit',
                          style: Theme.of(context).textTheme.titleMedium),
                      FilledButton.tonalIcon(
                        onPressed: () => _showQuickSlTpDialog(context, asset),
                        icon: const Icon(Icons.add_alert_rounded, size: 16),
                        label: const Text('Atur SL/TP'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (assetRules.isEmpty)
                    Text(
                      'Belum ada rule alert untuk ${asset.ticker}. Ketuk "Atur SL/TP" untuk membuat notifikasi otomatis.',
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  else
                    ...assetRules.map(
                      (r) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${r.type.label}: ${r.targetValue} ${r.unitLabel}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        trailing: Switch(
                          value: r.active,
                          onChanged: (_) => ref
                              .read(folioProvider.notifier)
                              .toggleAlertRule(r.id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Average Down / What-If Calculator
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kalkulator Average Down (What-If)',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Simulasikan harga rata-rata baru jika Anda menambah posisi.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _simQtyController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Tambah (${asset.unit})',
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _simPriceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Harga Beli',
                            hintText: asset.currentPrice.toStringAsFixed(0),
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  if (simResult != null) ...[
                    const SizedBox(height: 12),
                    _statRow(
                      'Total Unit Baru',
                      '${FolioFormatters.formatQty(simResult.newQty)} ${asset.unit}',
                    ),
                    _statRow(
                      'Avg Buy Price Baru',
                      FolioFormatters.formatMoney(
                          simResult.newAvgPrice, asset.currency),
                      valueColor: FolioColors.primary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(
            value,
            style: FolioTheme.tabularBase.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showQuickSlTpDialog(BuildContext context, Asset asset) async {
    AlertType selectedType = AlertType.takeProfit;
    bool usePercent = true;
    final valueCtrl = TextEditingController(text: '15');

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
              Text(
                'Atur Notifikasi ${asset.ticker}',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  AlertType.takeProfit,
                  AlertType.stopLoss,
                  AlertType.trailingStop,
                  AlertType.priceAbove,
                  AlertType.priceBelow,
                ].map((t) {
                  return ChoiceChip(
                    label: Text(t.label),
                    selected: selectedType == t,
                    onSelected: (_) => setModalState(() => selectedType = t),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              if (selectedType == AlertType.takeProfit ||
                  selectedType == AlertType.stopLoss)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Hitung dari % Avg Buy Price'),
                  value: usePercent,
                  onChanged: (v) => setModalState(() => usePercent = v),
                ),
              TextField(
                controller: valueCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: (selectedType == AlertType.trailingStop ||
                          ((selectedType == AlertType.takeProfit ||
                                  selectedType == AlertType.stopLoss) &&
                              usePercent))
                      ? 'Persentase (%)'
                      : 'Target Harga (${asset.currency.name.toUpperCase()})',
                  border: const OutlineInputBorder(),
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
                    final raw = double.tryParse(valueCtrl.text) ?? 0;
                    double target = raw;
                    String unitLabel =
                        asset.currency == CurrencyCode.idr ? 'Rp' : 'USD';

                    if (selectedType == AlertType.trailingStop) {
                      unitLabel = '%';
                    } else if ((selectedType == AlertType.takeProfit ||
                            selectedType == AlertType.stopLoss) &&
                        usePercent) {
                      target = AlertEvaluator.targetPriceFromPercent(
                        avgBuyPrice: asset.avgBuyPrice,
                        percent: raw,
                        isTakeProfit: selectedType == AlertType.takeProfit,
                      );
                    }

                    await ref.read(folioProvider.notifier).createAlertRule(
                          AlertRule(
                            id: 'rule-${const Uuid().v4()}',
                            assetId: asset.id,
                            ticker: asset.ticker,
                            assetName: asset.name,
                            type: selectedType,
                            targetValue: target,
                            referencePeak:
                                selectedType == AlertType.trailingStop
                                    ? asset.currentPrice
                                    : null,
                            unitLabel: unitLabel,
                          ),
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Simpan Alert'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
