import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/folio_primitives.dart';
import '../../data/models/folio_models.dart';
import '../state/folio_state.dart';

class DividendScheduleItem {
  const DividendScheduleItem({
    required this.ticker,
    required this.assetName,
    required this.category,
    required this.monthLabel,
    required this.yieldPct,
    required this.estimatedAmount,
    required this.currency,
    required this.frequency,
  });

  final String ticker;
  final String assetName;
  final AssetCategory category;
  final String monthLabel;
  final double yieldPct;
  final double estimatedAmount;
  final CurrencyCode currency;
  final String frequency;
}

class DividendCalendarScreen extends ConsumerWidget {
  const DividendCalendarScreen({super.key});

  static const Map<String, ({double yieldPct, String months, String freq})>
      _dividendProfiles = {
    'BBCA': (yieldPct: 2.8, months: 'Apr & Nov', freq: '2x / tahun'),
    'BBRI': (yieldPct: 6.4, months: 'Jan & Mar', freq: '2x / tahun'),
    'BMRI': (yieldPct: 5.5, months: 'Mar', freq: 'Tahunan'),
    'BBNI': (yieldPct: 5.2, months: 'Mar', freq: 'Tahunan'),
    'TLKM': (yieldPct: 5.8, months: 'Mei', freq: 'Tahunan'),
    'ASII': (yieldPct: 7.2, months: 'Mei & Okt', freq: '2x / tahun'),
    'ADRO': (yieldPct: 9.5, months: 'Jan & Mei', freq: '2x / tahun'),
    'PTBA': (yieldPct: 11.0, months: 'Jun', freq: 'Tahunan'),
    'ICBP': (yieldPct: 2.1, months: 'Jun', freq: 'Tahunan'),
    'UNVR': (yieldPct: 5.4, months: 'Jul & Des', freq: '2x / tahun'),
    'KLBF': (yieldPct: 2.4, months: 'Jun', freq: 'Tahunan'),
    'NVDA': (yieldPct: 0.03, months: 'Mar, Jun, Sep, Des', freq: 'Kuartalan'),
    'AAPL': (yieldPct: 0.45, months: 'Feb, Mei, Agu, Nov', freq: 'Kuartalan'),
    'MSFT': (yieldPct: 0.72, months: 'Mar, Jun, Sep, Des', freq: 'Kuartalan'),
    'SBN-SR021': (yieldPct: 6.35, months: 'Tanggal 10 tiap bulan', freq: 'Bulanan'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(folioProvider);
    final isId = state.l10n.isId;

    double totalReceived = 0;
    double totalEstimatedAnnual = 0;
    final schedules = <DividendScheduleItem>[];

    for (final asset in state.assets) {
      totalReceived += FolioFormatters.convertCurrency(
        asset.dividendReceived,
        from: asset.currency,
        to: state.currency,
        usdToIdrRate: state.usdToIdrRate,
      );

      final profile = _dividendProfiles[asset.ticker.toUpperCase()];
      if (profile != null || asset.category == AssetCategory.obligasiSbn) {
        final yieldPct = profile?.yieldPct ?? 6.0;
        final estNative = asset.marketValue * (yieldPct / 100);
        totalEstimatedAnnual += FolioFormatters.convertCurrency(
          estNative,
          from: asset.currency,
          to: state.currency,
          usdToIdrRate: state.usdToIdrRate,
        );
        schedules.add(DividendScheduleItem(
          ticker: asset.ticker,
          assetName: asset.name,
          category: asset.category,
          monthLabel: profile?.months ?? 'Jadwal Kupon',
          yieldPct: yieldPct,
          estimatedAmount: estNative,
          currency: asset.currency,
          frequency: profile?.freq ?? 'Rutin',
        ));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
            isId ? 'Kalender Dividen & Kupon' : 'Dividend & Coupon Calendar'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isId
                        ? 'Estimasi Passive Income / Tahun'
                        : 'Estimated Annual Passive Income',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    FolioFormatters.formatMoney(
                      totalEstimatedAnnual,
                      state.currency,
                      hidden: state.hideBalance,
                    ),
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.merge(FolioTheme.tabularBase)
                        .copyWith(color: FolioColors.positive),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isId
                            ? 'Sudah Diterima: ${FolioFormatters.formatMoney(totalReceived, state.currency, compact: true, hidden: state.hideBalance)}'
                            : 'Received: ${FolioFormatters.formatMoney(totalReceived, state.currency, compact: true, hidden: state.hideBalance)}',
                        style: FolioTheme.tabularBase.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                      Text(
                        '${schedules.length} ${isId ? 'aset rutin' : 'paying assets'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isId
                ? 'Jadwal Pembagian Dividen Portofolio'
                : 'Portfolio Dividend Schedule',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          if (schedules.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  isId
                      ? 'Belum ada aset pembagi dividen/kupon di portofolio Anda.'
                      : 'No dividend or coupon paying assets in your portfolio yet.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            )
          else
            ...schedules.map((s) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: AssetAvatar(ticker: s.ticker, category: s.category),
                    title: Text(
                      '${s.ticker} • ${s.monthLabel}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 13.5),
                    ),
                    subtitle: Text(
                      'Yield ~${s.yieldPct.toStringAsFixed(1)}% • ${s.frequency}',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          FolioFormatters.formatMoney(
                            s.estimatedAmount,
                            s.currency,
                            compact: true,
                            hidden: state.hideBalance,
                          ),
                          style: FolioTheme.tabularBase.copyWith(
                            fontWeight: FontWeight.w800,
                            color: FolioColors.positive,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          isId ? 'Est./tahun' : 'Est./year',
                          style: const TextStyle(
                              fontSize: 10, color: FolioColors.lightSubtext),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
