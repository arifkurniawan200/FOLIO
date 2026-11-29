import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/folio_charts.dart';
import '../../core/widgets/folio_primitives.dart';
import '../../data/models/folio_models.dart';
import '../../services/market/market_data_service.dart';
import '../../services/market/ticker_lookup_service.dart';
import '../../services/news/investment_news_service.dart';
import '../add_asset/add_asset_screen.dart';
import '../state/folio_state.dart';

class TickerDetailScreen extends ConsumerStatefulWidget {
  const TickerDetailScreen({
    super.key,
    required this.ticker,
    required this.name,
    required this.category,
    required this.sector,
    required this.currency,
    required this.currentPrice,
    required this.prevClosePrice,
    this.unit = 'lembar',
    this.defaultPlatform = 'Stockbit',
  });

  final String ticker;
  final String name;
  final AssetCategory category;
  final String sector;
  final CurrencyCode currency;
  final double currentPrice;
  final double prevClosePrice;
  final String unit;
  final String defaultPlatform;

  @override
  ConsumerState<TickerDetailScreen> createState() => _TickerDetailScreenState();
}

class _TickerDetailScreenState extends ConsumerState<TickerDetailScreen> {
  String _timeframe = '1M';
  List<double>? _series;
  double? _livePrice;
  List<InvestmentNewsItem> _news = [];
  bool _loadingNews = true;

  @override
  void initState() {
    super.initState();
    _livePrice = widget.currentPrice > 0 ? widget.currentPrice : null;
    _loadData('1M');
  }

  Future<void> _loadData(String tf) async {
    final sym = widget.category == AssetCategory.sahamIdx
        ? '${widget.ticker}.JK'
        : widget.ticker;

    final seriesFuture = MarketDataService().fetchHistoricalSeries(
      sym,
      timeframe: tf,
      isCrypto: widget.category == AssetCategory.kripto,
    );

    final newsFuture = _loadingNews
        ? InvestmentNewsService().fetchNewsForTicker(
            widget.ticker,
            name: widget.name,
            isIdx: widget.category == AssetCategory.sahamIdx,
          )
        : Future.value(_news);

    final lookupFuture = _livePrice == null
        ? TickerLookupService().verifyAndAutoFill(
            widget.ticker,
            categoryHint: widget.category,
          )
        : Future.value(null);

    final results = await Future.wait([seriesFuture, newsFuture, lookupFuture]);
    if (!mounted) return;
    final series = results[0] as List<double>;
    final news = results[1] as List<InvestmentNewsItem>;
    final lookup = results[2] as TickerLookupResult?;

    setState(() {
      if (series.length >= 2) _series = series;
      _news = news;
      _loadingNews = false;
      if (lookup != null) _livePrice = lookup.currentPrice;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(folioProvider);
    final isId = state.l10n.isId;
    final price = _livePrice ??
        (_series != null && _series!.isNotEmpty ? _series!.last : 0.0);
    final prev = widget.prevClosePrice > 0 ? widget.prevClosePrice : price;
    final pct = prev > 0 ? ((price - prev) / prev) * 100 : 0.0;
    final inWatchlist = state.watchlist
        .any((w) => w.ticker.toUpperCase() == widget.ticker.toUpperCase());

    final chartValues = (_series != null && _series!.length >= 2)
        ? _series!
        : [prev * 0.98, prev, price > 0 ? price : 1.0];

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.ticker} • ${widget.sector}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Card with Logo + Price + Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AssetAvatar(
                        ticker: widget.ticker,
                        category: widget.category,
                        size: 46,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.ticker,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 17),
                            ),
                            Text(
                              widget.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      PriceTickerChip(pct: pct),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    price > 0
                        ? FolioFormatters.formatMoney(price, widget.currency)
                        : (isId ? 'Memuat harga...' : 'Loading price...'),
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.merge(FolioTheme.tabularBase),
                  ),
                  const SizedBox(height: 12),
                  InteractivePerformanceChart(values: chartValues, height: 155),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: ['1H', '1M', '3B', '1T', 'YTD', 'Semua'].map((tf) {
                      final active = _timeframe == tf;
                      return InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          setState(() => _timeframe = tf);
                          _loadData(tf);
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

          // Quick Actions
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: inWatchlist
                      ? null
                      : () async {
                          await ref
                              .read(folioProvider.notifier)
                              .addToWatchlist(WatchlistItem(
                                id: 'wl-${const Uuid().v4()}',
                                ticker: widget.ticker,
                                name: widget.name,
                                category: widget.category,
                                currentPrice: price,
                                prevClosePrice: prev,
                                currency: widget.currency,
                                sparkline: chartValues.take(10).toList(),
                              ));
                        },
                  icon: Icon(
                    inWatchlist
                        ? Icons.bookmark_added_rounded
                        : Icons.bookmark_add_outlined,
                    size: 18,
                  ),
                  label: Text(inWatchlist ? 'Di Watchlist' : 'Watchlist'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: FolioColors.primary),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) => Scaffold(
                          appBar: AppBar(
                              title: Text(state.l10n.addAssetTitle)),
                          body: AddAssetScreen(
                            prefillEntry: CatalogEntry(
                              ticker: widget.ticker,
                              name: widget.name,
                              category: widget.category,
                              sector: widget.sector,
                              currency: widget.currency,
                              defaultPrice: price,
                              prevClosePrice: prev,
                              unit: widget.unit,
                              defaultPlatform: widget.defaultPlatform,
                            ),
                            onSaved: () => Navigator.of(ctx).pop(),
                          ),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(isId ? 'Tambah Aset' : 'Add Asset'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Ticker-specific News
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isId
                    ? 'Berita Terkait ${widget.ticker}'
                    : 'News for ${widget.ticker}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (_loadingNews)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ..._news.map((article) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () async {
                    final uri = Uri.tryParse(article.url);
                    if (uri != null) {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${article.source} • ${article.publishedAt}',
                              style: const TextStyle(
                                color: FolioColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Icon(Icons.open_in_new_rounded,
                                size: 15, color: FolioColors.lightSubtext),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          article.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            height: 1.35,
                          ),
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
}
