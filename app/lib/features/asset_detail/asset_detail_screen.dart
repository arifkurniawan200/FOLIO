import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/folio_charts.dart';
import '../../core/widgets/folio_primitives.dart';
import '../../data/db/folio_database.dart';
import '../../data/models/folio_models.dart';
import '../../data/services/pnl_calculator.dart';
import '../../services/alerts/alert_evaluator.dart';
import '../../services/market/market_data_service.dart';
import '../../services/news/investment_news_service.dart';
import '../share/share_return_sheet.dart';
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
  List<AssetTransaction> _transactions = [];
  String _timeframe = '1M';
  List<double>? _liveSeries;
  List<InvestmentNewsItem> _news = [];

  @override
  void initState() {
    super.initState();
    _loadTransactions();
    _loadHistoricalSeries('1M');
    _loadTickerNews();
  }

  Future<void> _loadTickerNews() async {
    final assets = ref.read(folioProvider).assets;
    final asset = assets.cast<Asset?>().firstWhere(
          (a) => a!.id == widget.assetId,
          orElse: () => null,
        );
    if (asset == null) return;
    final items = await InvestmentNewsService().fetchNewsForTicker(
      asset.ticker,
      name: asset.name,
      isIdx: asset.category == AssetCategory.sahamIdx,
    );
    if (mounted) setState(() => _news = items);
  }

  Future<void> _loadTransactions() async {
    final txs =
        await FolioDatabase.instance.getTransactions(assetId: widget.assetId);
    if (mounted) setState(() => _transactions = txs);
  }

  Future<void> _loadHistoricalSeries(String tf) async {
    final assets = ref.read(folioProvider).assets;
    final asset = assets.cast<Asset?>().firstWhere(
          (a) => a!.id == widget.assetId,
          orElse: () => null,
        );
    if (asset == null || asset.isCustom) return;
    final sym = asset.category == AssetCategory.sahamIdx
        ? '${asset.ticker}.JK'
        : asset.ticker;
    final series = await MarketDataService().fetchHistoricalSeries(
      sym,
      timeframe: tf,
      isCrypto: asset.category == AssetCategory.kripto,
    );
    if (mounted && series.length >= 2) {
      setState(() => _liveSeries = series);
    }
  }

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

    final chartValues = _liveSeries ??
        (asset.history.length >= 2
            ? asset.history
            : [asset.prevClosePrice, asset.currentPrice]);

    return Scaffold(
      appBar: AppBar(
        title: Text('${asset.ticker} • ${asset.name}'),
        actions: [
          IconButton(
            tooltip: 'Bagikan Return',
            icon: const Icon(Icons.share_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ShareReturnSheet(
                  title: '${asset.ticker} • ${asset.name}',
                  returnPct: asset.unrealizedPlPct,
                  returnValueFormatted: FolioFormatters.formatMoney(
                    asset.unrealizedPl,
                    asset.currency,
                    compact: true,
                  ),
                  totalValueFormatted: FolioFormatters.formatMoney(
                    asset.marketValue,
                    asset.currency,
                    compact: true,
                  ),
                  timeframe: _timeframe,
                  chartValues: chartValues,
                ),
              ),
            ),
          ),
        ],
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
                    values: chartValues,
                    height: 150,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: ['1H', '1M', '3B', '1T', 'YTD', 'Semua'].map((tf) {
                      final active = _timeframe == tf;
                      return InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          setState(() => _timeframe = tf);
                          _loadHistoricalSeries(tf);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: active
                                ? FolioColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tf,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: active
                                  ? Colors.white
                                  : FolioColors.lightSubtext,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Posisi Anda',
                          style: Theme.of(context).textTheme.titleMedium),
                      FilledButton.tonalIcon(
                        onPressed: () =>
                            _showRecordTransactionDialog(context, asset),
                        icon: const Icon(Icons.swap_vert_rounded, size: 16),
                        label: const Text('Catat Transaksi'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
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
                  _statRow(
                    'Realized P&L',
                    FolioFormatters.formatMoney(
                        asset.realizedPl, asset.currency,
                        hidden: state.hideBalance),
                  ),
                  _statRow(
                    'Dividen Diterima',
                    FolioFormatters.formatMoney(
                        asset.dividendReceived, asset.currency,
                        hidden: state.hideBalance),
                  ),
                  _statRow('Platform', asset.platform),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Riwayat Transaksi
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Riwayat Transaksi (${_transactions.length})',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (_transactions.isEmpty)
                    Text('Belum ada transaksi tercatat.',
                        style: Theme.of(context).textTheme.bodySmall)
                  else
                    ..._transactions.map((tx) {
                      final (label, color) = switch (tx.type) {
                        TransactionType.buy => ('BELI', FolioColors.positive),
                        TransactionType.sell => ('JUAL', FolioColors.negative),
                        TransactionType.dividend =>
                          ('DIVIDEN', FolioColors.primary),
                      };
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w800,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                        title: Text(
                          '${FolioFormatters.formatQty(tx.qty)} @ ${FolioFormatters.formatMoney(tx.price, asset.currency)}',
                          style: FolioTheme.tabularBase.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: Text(
                          '${tx.platform} • ${tx.txDate.day}/${tx.txDate.month}/${tx.txDate.year}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    }),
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
          if (_news.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Berita Terkait ${asset.ticker}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ..._news.map((article) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    onTap: () async {
                      final uri = Uri.tryParse(article.url);
                      if (uri != null) {
                        await launchUrl(uri,
                            mode: LaunchMode.externalApplication);
                      }
                    },
                    title: Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    subtitle: Text(
                      '${article.source} • ${article.publishedAt}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 16),
                  ),
                ),
              );
            }),
          ],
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

  Future<void> _showRecordTransactionDialog(
      BuildContext context, Asset asset) async {
    TransactionType txType = TransactionType.buy;
    final qtyCtrl = TextEditingController();
    final priceCtrl =
        TextEditingController(text: asset.currentPrice.toStringAsFixed(0));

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
                'Catat Transaksi ${asset.ticker}',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(value: TransactionType.buy, label: Text('Beli')),
                  ButtonSegment(value: TransactionType.sell, label: Text('Jual')),
                  ButtonSegment(
                      value: TransactionType.dividend, label: Text('Dividen')),
                ],
                selected: {txType},
                onSelectionChanged: (sel) =>
                    setModalState(() => txType = sel.first),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Jumlah (${asset.unit})',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: txType == TransactionType.dividend
                            ? 'Dividen / unit'
                            : 'Harga (${asset.currency.name.toUpperCase()})',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: FolioColors.primary),
                  onPressed: () async {
                    final qty = double.tryParse(qtyCtrl.text) ?? 0;
                    final price = double.tryParse(priceCtrl.text) ?? 0;
                    if (qty <= 0 || price <= 0) return;
                    await ref.read(folioProvider.notifier).recordTransaction(
                          asset,
                          AssetTransaction(
                            id: 'tx-${const Uuid().v4()}',
                            assetId: asset.id,
                            type: txType,
                            qty: qty,
                            price: price,
                            txDate: DateTime.now(),
                            platform: asset.platform,
                          ),
                        );
                    await _loadTransactions();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Simpan Transaksi'),
                ),
              ),
            ],
          ),
        ),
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
