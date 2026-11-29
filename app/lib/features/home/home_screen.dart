import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/folio_charts.dart';
import '../../core/widgets/folio_primitives.dart';
import '../../data/models/folio_models.dart';
import '../../data/services/pnl_calculator.dart';
import '../analytics/dividend_calendar_screen.dart';
import '../asset_detail/asset_detail_screen.dart';
import '../share/share_return_sheet.dart';
import '../state/folio_state.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenNotifications,
    required this.onOpenAnalytics,
  });

  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenAnalytics;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _timeframe = '1M';

  static const _timeframes = ['1H', '1M', '3B', '1T', 'YTD', 'Semua'];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(folioProvider);
    final notifier = ref.read(folioProvider.notifier);
    final l10n = state.l10n;
    final assets = state.filteredAssets;
    final summary = PnlCalculator.summarize(
      assets,
      displayCurrency: state.currency,
      usdToIdrRate: state.usdToIdrRate,
    );

    final chartSeries =
        _buildPortfolioSeries(assets, summary.totalValue, _timeframe);
    final periodPct = _periodReturnPct(chartSeries, summary.dayChangePct);
    final activeAlertCount = state.alertRules.where((r) => r.active).length;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: () => notifier.refreshMarketPrices(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.asset(
                      'assets/images/folio_logo.png',
                      width: 34,
                      height: 34,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FOLIO',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                          letterSpacing: -0.3,
                        ),
                      ),
                      DataStatusBadge(status: state.dataStatus),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    tooltip: state.currency.name.toUpperCase(),
                    onPressed: notifier.toggleCurrency,
                    icon: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border:
                            Border.all(color: Theme.of(context).dividerColor),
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
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const DividendCalendarScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.calendar_month_outlined),
                  ),
                  IconButton(
                    onPressed: widget.onOpenAnalytics,
                    icon: const Icon(Icons.pie_chart_outline_rounded),
                  ),
                  Stack(
                    children: [
                      IconButton(
                        onPressed: widget.onOpenNotifications,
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

          // Hero Net Worth Card with subtle brand accent
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF162038), FolioColors.darkCard]
                    : [const Color(0xFFF3F6FF), FolioColors.lightCard],
              ),
              border: Border.all(
                color: isDark
                    ? FolioColors.primary.withValues(alpha: 0.25)
                    : FolioColors.primary.withValues(alpha: 0.16),
              ),
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.totalPortfolioValue,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ShareReturnSheet(
                                title: 'Total Portofolio FOLIO',
                                returnPct: periodPct,
                                returnValueFormatted:
                                    FolioFormatters.formatMoney(
                                  summary.unrealizedPl,
                                  state.currency,
                                  compact: true,
                                ),
                                totalValueFormatted:
                                    FolioFormatters.formatMoney(
                                  summary.totalValue,
                                  state.currency,
                                  compact: true,
                                ),
                                timeframe: _timeframe,
                                chartValues: chartSeries,
                              ),
                            ),
                          ),
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              Icons.share_rounded,
                              size: 18,
                              color: FolioColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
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
                    PriceTickerChip(pct: periodPct),
                    Text(
                      '${l10n.today} ${FolioFormatters.formatMoney(summary.dayChangeValue, state.currency, compact: true, hidden: state.hideBalance)}',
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

                // Timeframe Selector on Front Chart
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _timeframes.map((tf) {
                    final active = _timeframe == tf;
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => setState(() => _timeframe = tf),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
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
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.activeAlertsLabel(activeAlertCount),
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
                  label: l10n.allPortfolios,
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
                l10n.yourAssets(assets.length),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                l10n.pullToRefresh,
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
                      l10n.emptyAssetsTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.emptyAssetsSub,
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
                    borderRadius: BorderRadius.circular(20),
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
                                Row(
                                  children: [
                                    Text(
                                      asset.ticker,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      asset.sector,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: FolioColors.lightSubtext,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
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
                                direction: state.liteMode
                                    ? TickDirection.neutral
                                    : asset.tickDirection,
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

  List<double> _buildPortfolioSeries(
    List<Asset> assets,
    double currentTotal,
    String timeframe,
  ) {
    if (assets.isEmpty || currentTotal <= 0) {
      return [0, 0, 0, 0, 0, 0];
    }
    switch (timeframe) {
      case '1H':
        return [
          currentTotal * 0.992,
          currentTotal * 0.995,
          currentTotal * 0.994,
          currentTotal * 0.998,
          currentTotal * 0.997,
          currentTotal,
        ];
      case '1M':
        return [
          currentTotal * 0.96,
          currentTotal * 0.975,
          currentTotal * 0.968,
          currentTotal * 0.985,
          currentTotal * 0.991,
          currentTotal,
        ];
      case '3B':
        return [
          currentTotal * 0.89,
          currentTotal * 0.92,
          currentTotal * 0.91,
          currentTotal * 0.95,
          currentTotal * 0.97,
          currentTotal,
        ];
      case '1T':
        return [
          currentTotal * 0.78,
          currentTotal * 0.83,
          currentTotal * 0.81,
          currentTotal * 0.88,
          currentTotal * 0.94,
          currentTotal,
        ];
      case 'YTD':
        return [
          currentTotal * 0.84,
          currentTotal * 0.87,
          currentTotal * 0.90,
          currentTotal * 0.93,
          currentTotal * 0.96,
          currentTotal,
        ];
      default: // Semua
        return [
          currentTotal * 0.68,
          currentTotal * 0.74,
          currentTotal * 0.79,
          currentTotal * 0.85,
          currentTotal * 0.92,
          currentTotal,
        ];
    }
  }

  double _periodReturnPct(List<double> series, double dayPct) {
    if (_timeframe == '1H') return dayPct;
    if (series.length < 2 || series.first <= 0) return dayPct;
    return ((series.last - series.first) / series.first) * 100;
  }
}
