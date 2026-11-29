import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/folio_primitives.dart';
import '../../data/models/folio_models.dart';
import '../../services/market/ticker_lookup_service.dart';
import '../../services/news/investment_news_service.dart';
import '../state/folio_state.dart';
import 'ticker_detail_screen.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key, required this.onQuickAddAsset});
  final void Function(CatalogEntry entry) onQuickAddAsset;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchCtrl = TextEditingController();
  AssetCategory? _selectedCategory;
  String _selectedSector = 'Semua';
  List<InvestmentNewsItem> _news = InvestmentNewsService.fallbackNews;
  bool _loadingNews = true;
  bool _searching = false;
  List<CatalogEntry> _liveSearchResults = [];

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _runLiveSearch(String query) async {
    final q = query.trim();
    if (q.length < 2) {
      setState(() => _liveSearchResults = []);
      return;
    }
    setState(() => _searching = true);
    final res = await TickerLookupService().searchLiveTickers(q);
    if (mounted) {
      setState(() {
        _liveSearchResults = res;
        _searching = false;
      });
    }
  }

  Future<void> _loadNews() async {
    final items = await InvestmentNewsService().fetchLatestNews();
    if (mounted) {
      setState(() {
        _news = items;
        _loadingNews = false;
      });
    }
  }

  Future<void> _openNewsUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(folioProvider);
    final isId = state.l10n.isId;

    final query = _searchCtrl.text.trim().toLowerCase();
    final localFiltered = TickerLookupService.catalog.where((item) {
      if (_selectedCategory != null && item.category != _selectedCategory) {
        return false;
      }
      if (_selectedSector != 'Semua' && item.sector != _selectedSector) {
        return false;
      }
      if (query.isNotEmpty &&
          !item.ticker.toLowerCase().contains(query) &&
          !item.name.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();

    final seenTickers = localFiltered.map((e) => e.ticker).toSet();
    final filteredCatalog = [
      ...localFiltered,
      ..._liveSearchResults.where((e) => !seenTickers.contains(e.ticker)),
    ];

    final sectors = <String>{
      'Semua',
      ...TickerLookupService.catalog
          .where((e) =>
              _selectedCategory == null || e.category == _selectedCategory)
          .map((e) => e.sector),
    }.toList();

    return RefreshIndicator(
      onRefresh: _loadNews,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Text(
            isId ? 'Eksplor Pasar & Berita' : 'Explore Market & News',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            isId
                ? 'Cari saham IDX/US/Kripto secara live atau jelajahi per sektor'
                : 'Search IDX/US/Crypto live or browse by sector',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),

          // Live Search Bar
          TextField(
            controller: _searchCtrl,
            onSubmitted: _runLiveSearch,
            onChanged: (v) {
              setState(() {});
              if (v.trim().length >= 2) _runLiveSearch(v);
            },
            decoration: InputDecoration(
              hintText: isId
                  ? 'Cari ticker/nama (mis. BREN, PANI, META, SOL)...'
                  : 'Search ticker/name (e.g. BREN, META, SOL)...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searching
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _liveSearchResults = []);
                          },
                        )
                      : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              isDense: true,
            ),
          ),
          const SizedBox(height: 12),

          // Category Filter
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(isId ? 'Semua' : 'All'),
                    selected: _selectedCategory == null,
                    selectedColor: FolioColors.primary,
                    labelStyle: TextStyle(
                      color: _selectedCategory == null ? Colors.white : null,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                    onSelected: (_) => setState(() {
                      _selectedCategory = null;
                      _selectedSector = 'Semua';
                    }),
                  ),
                ),
                ...[
                  AssetCategory.sahamIdx,
                  AssetCategory.sahamUs,
                  AssetCategory.kripto,
                  AssetCategory.emas,
                  AssetCategory.obligasiSbn,
                ].map((cat) {
                  final active = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat.label),
                      selected: active,
                      selectedColor: FolioColors.primary,
                      labelStyle: TextStyle(
                        color: active ? Colors.white : null,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                      onSelected: (_) => setState(() {
                        _selectedCategory = cat;
                        _selectedSector = 'Semua';
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Sector Filter
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: sectors.map((sec) {
                final active = _selectedSector == sec;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(sec, style: const TextStyle(fontSize: 11)),
                    selected: active,
                    onSelected: (_) => setState(() => _selectedSector = sec),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Filtered Assets List
          ...filteredCatalog.map((item) {
            final inWatchlist = state.watchlist
                .any((w) => w.ticker.toUpperCase() == item.ticker.toUpperCase());
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TickerDetailScreen(
                        ticker: item.ticker,
                        name: item.name,
                        category: item.category,
                        sector: item.sector,
                        currency: item.currency,
                        currentPrice: item.defaultPrice,
                        prevClosePrice: item.prevClosePrice,
                        unit: item.unit,
                        defaultPlatform: item.defaultPlatform,
                      ),
                    ),
                  ),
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
                            Row(
                              children: [
                                Text(
                                  item.ticker,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800, fontSize: 14),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: FolioColors.primary
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item.sector,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: FolioColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            FolioFormatters.formatMoney(
                                item.defaultPrice, item.currency,
                                compact: true),
                            style: FolioTheme.tabularBase.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 3),
                          PriceTickerChip(pct: item.dayChangePct, compact: true),
                        ],
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        tooltip: isId ? 'Tambah ke Watchlist' : 'Add to Watchlist',
                        onPressed: inWatchlist
                            ? null
                            : () async {
                                await ref
                                    .read(folioProvider.notifier)
                                    .addToWatchlist(WatchlistItem(
                                      id: 'wl-${const Uuid().v4()}',
                                      ticker: item.ticker,
                                      name: item.name,
                                      category: item.category,
                                      currentPrice: item.defaultPrice,
                                      prevClosePrice: item.prevClosePrice,
                                      currency: item.currency,
                                      sparkline: [
                                        item.prevClosePrice * 0.98,
                                        item.prevClosePrice,
                                        item.defaultPrice,
                                      ],
                                    ));
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          '${item.ticker} ditambahkan ke Watchlist'),
                                    ),
                                  );
                                }
                              },
                        icon: Icon(
                          inWatchlist
                              ? Icons.bookmark_added_rounded
                              : Icons.bookmark_add_outlined,
                          color: inWatchlist
                              ? FolioColors.positive
                              : FolioColors.primary,
                          size: 20,
                        ),
                      ),
                      IconButton(
                        tooltip: isId ? 'Beli / Catat Aset' : 'Add Asset',
                        onPressed: () => widget.onQuickAddAsset(item),
                        icon: const Icon(
                          Icons.add_circle_outline_rounded,
                          color: FolioColors.primary,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            );
          }),

          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isId ? 'Berita Investasi Terkini' : 'Latest Investment News',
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
                  onTap: () => _openNewsUrl(article.url),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color:
                                    FolioColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${article.source} • ${article.tag}',
                                style: const TextStyle(
                                  color: FolioColors.primary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Icon(Icons.open_in_new_rounded,
                                size: 15, color: FolioColors.lightSubtext),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          article.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          article.publishedAt,
                          style: Theme.of(context).textTheme.bodySmall,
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
