import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/folio_charts.dart';
import '../../core/widgets/folio_primitives.dart';
import '../../data/models/folio_models.dart';
import '../../data/services/pnl_calculator.dart';
import '../asset_detail/asset_detail_screen.dart';
import '../state/folio_state.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    required this.onOpenNotifications,
    required this.onOpenAnalytics,
  });

  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenAnalytics;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(folioProvider);
    final notifier = ref.read(folioProvider.notifier);
    final assets = state.filteredAssets;
    final summary = PnlCalculator.summarize(
      assets,
      displayCurrency: state.currency,
      usdToIdrRate: state.usdToIdrRate,
    );

    final chartSeries = _buildPortfolioSeries(assets, summary.totalValue);
    final activeAlertCount = state.alertRules.where((r) => r.active).length;

    return RefreshIndicator(
      onRefresh: () => notifier.refreshMarketPrices(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: FolioColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'F',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FOLIO',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                      DataStatusBadge(status: state.dataStatus),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    tooltip: 'Tukar Mata Uang (${state.currency.name.toUpperCase()})',
                    onPressed: notifier.toggleCurrency,
                    icon: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: Theme.of(context).dividerColor),
                      ),
                      child: Text(
                        state.currency.name.toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Analitik Portofolio',
                    onPressed: onOpenAnalytics,
                    icon: const Icon(Icons.pie_chart_outline_rounded),
                  ),
                  Stack(
                    children: [
                      IconButton(
                        tooltip: 'Notifikasi',
                        onPressed: onOpenNotifications,
                        icon: const Icon(Icons.notifications_none_rounded),
                      ),
                      if (state.unreadNotificationCount > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: FolioColors.negative,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Main Net Worth Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Nilai Portofolio',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      InkWell(
                        onTap: notifier.toggleHideBalance,
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            state.hideBalance
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                            color: FolioColors.lightSubtext,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    FolioFormatters.formatMoney(
                      summary.totalValue,
                      state.currency,
                      hidden: state.hideBalance,
                    ),
                    style: Theme.of(context).textTheme.headlineMedium?.merge(
                          FolioTheme.tabularBase,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      PriceTickerChip(pct: summary.dayChangePct),
                      Text(
                        'Hari ini ${FolioFormatters.formatMoney(summary.dayChangeValue, state.currency, compact: true, hidden: state.hideBalance)}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.merge(FolioTheme.tabularBase),
                      ),
                      Text(
                        '• P&L ${FolioFormatters.formatPercent(summary.unrealizedPlPct)}',
                        style: FolioTheme.tabularBase.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: summary.unrealizedPl >= 0
                              ? FolioColors.positive
                              : FolioColors.negative,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  InteractivePerformanceChart(
                    values: chartSeries,
                    height: 130,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Alert Aktif: $activeAlertCount rule SL/TP/Trigger',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        '1 USD = Rp ${state.usdToIdrRate.round()}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.merge(FolioTheme.tabularBase),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Portfolio Filter Chips
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _portfolioChip(
                  context,
                  id: 'all',
                  label: 'Semua Portofolio',
                  active: state.activePortfolioId == 'all',
                  onTap: () => notifier.setActivePortfolio('all'),
                ),
                ...state.portfolios.map(
                  (p) => _portfolioChip(
                    context,
                    id: p.id,
                    label: p.name,
                    active: state.activePortfolioId == p.id,
                    onTap: () => notifier.setActivePortfolio(p.id),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Assets List Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aset Anda (${assets.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                'Tarik ke bawah untuk refresh',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (assets.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.account_balance_wallet_outlined,
                        size: 36, color: FolioColors.lightSubtext),
                    const SizedBox(height: 8),
                    Text(
                      'Belum ada aset di portofolio ini',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tekan tombol + di bawah untuk menambah aset.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            )
          else
            ...assets.map((asset) {
              final displayValue = FolioFormatters.convertCurrency(
                asset.marketValue,
                from: asset.currency,
                to: state.currency,
                usdToIdrRate: state.usdToIdrRate,
              );
              final up = asset.dayChangePct >= 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AssetDetailScreen(assetId: asset.id),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          AssetAvatar(
                            ticker: asset.ticker,
                            category: asset.category,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  asset.ticker,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${FolioFormatters.formatQty(asset.qty)} ${asset.unit} • ${asset.platform}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (asset.history.length >= 2) ...[
                            SparklineChart(
                              data: asset.history,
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
                                  displayValue,
                                  state.currency,
                                  compact: true,
                                  hidden: state.hideBalance,
                                ),
                                style: FolioTheme.tabularBase.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 3),
                              PriceTickerChip(
                                pct: asset.dayChangePct,
                                direction: asset.tickDirection,
                                compact: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _portfolioChip(
    BuildContext context, {
    required String id,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => onTap(),
        selectedColor: FolioColors.primary,
        labelStyle: TextStyle(
          color: active ? Colors.white : null,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  List<double> _buildPortfolioSeries(List<Asset> assets, double currentTotal) {
    if (assets.isEmpty || currentTotal <= 0) {
      return [0, 0, 0, 0, 0, 0];
    }
    return [
      currentTotal * 0.91,
      currentTotal * 0.93,
      currentTotal * 0.925,
      currentTotal * 0.955,
      currentTotal * 0.97,
      currentTotal * 0.985,
      currentTotal,
    ];
  }
}
