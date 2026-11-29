import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/utils/formatters.dart';
import '../../data/models/folio_models.dart';

class CatalogEntry {
  const CatalogEntry({
    required this.ticker,
    required this.name,
    required this.category,
    required this.sector,
    required this.currency,
    required this.defaultPrice,
    required this.prevClosePrice,
    required this.unit,
    required this.defaultPlatform,
    this.popular = false,
  });

  final String ticker;
  final String name;
  final AssetCategory category;
  final String sector;
  final CurrencyCode currency;
  final double defaultPrice;
  final double prevClosePrice;
  final String unit;
  final String defaultPlatform;
  final bool popular;

  double get dayChangePct => prevClosePrice > 0
      ? ((defaultPrice - prevClosePrice) / prevClosePrice) * 100
      : 0;
}

class TickerLookupResult {
  const TickerLookupResult({
    required this.verified,
    required this.ticker,
    required this.name,
    required this.category,
    required this.sector,
    required this.currency,
    required this.currentPrice,
    required this.unit,
    required this.source,
  });

  final bool verified;
  final String ticker;
  final String name;
  final AssetCategory category;
  final String sector;
  final CurrencyCode currency;
  final double currentPrice;
  final String unit;
  final String source;
}

class TickerLookupService {
  TickerLookupService({http.Client? client}) : _http = client ?? http.Client();
  final http.Client _http;

  static const List<CatalogEntry> catalog = [
    // Saham IDX
    CatalogEntry(
      ticker: 'BBCA',
      name: 'Bank Central Asia Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Perbankan',
      currency: CurrencyCode.idr,
      defaultPrice: 10125,
      prevClosePrice: 9975,
      unit: 'lembar',
      defaultPlatform: 'Stockbit',
      popular: true,
    ),
    CatalogEntry(
      ticker: 'BBRI',
      name: 'Bank Rakyat Indonesia Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Perbankan',
      currency: CurrencyCode.idr,
      defaultPrice: 4480,
      prevClosePrice: 4410,
      unit: 'lembar',
      defaultPlatform: 'Stockbit',
      popular: true,
    ),
    CatalogEntry(
      ticker: 'BMRI',
      name: 'Bank Mandiri Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Perbankan',
      currency: CurrencyCode.idr,
      defaultPrice: 6425,
      prevClosePrice: 6350,
      unit: 'lembar',
      defaultPlatform: 'IPOT',
      popular: true,
    ),
    CatalogEntry(
      ticker: 'TLKM',
      name: 'Telkom Indonesia Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Telekomunikasi',
      currency: CurrencyCode.idr,
      defaultPrice: 2980,
      prevClosePrice: 3020,
      unit: 'lembar',
      defaultPlatform: 'IPOT',
    ),
    CatalogEntry(
      ticker: 'ASII',
      name: 'Astra International Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Otomotif & Konglomerasi',
      currency: CurrencyCode.idr,
      defaultPrice: 5125,
      prevClosePrice: 5050,
      unit: 'lembar',
      defaultPlatform: 'Stockbit',
    ),
    CatalogEntry(
      ticker: 'GOTO',
      name: 'GoTo Gojek Tokopedia Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Teknologi',
      currency: CurrencyCode.idr,
      defaultPrice: 74,
      prevClosePrice: 71,
      unit: 'lembar',
      defaultPlatform: 'Ajaib',
    ),
    CatalogEntry(
      ticker: 'ADRO',
      name: 'Alamtri Resources Indonesia Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Energi',
      currency: CurrencyCode.idr,
      defaultPrice: 2450,
      prevClosePrice: 2390,
      unit: 'lembar',
      defaultPlatform: 'Stockbit',
    ),
    CatalogEntry(
      ticker: 'ICBP',
      name: 'Indofood CBP Sukses Makmur Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Konsumer',
      currency: CurrencyCode.idr,
      defaultPrice: 11400,
      prevClosePrice: 11250,
      unit: 'lembar',
      defaultPlatform: 'Ajaib',
    ),
    CatalogEntry(
      ticker: 'BBNI',
      name: 'Bank Negara Indonesia Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Perbankan',
      currency: CurrencyCode.idr,
      defaultPrice: 4920,
      prevClosePrice: 4860,
      unit: 'lembar',
      defaultPlatform: 'Stockbit',
    ),
    CatalogEntry(
      ticker: 'BRIS',
      name: 'Bank Syariah Indonesia Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Perbankan',
      currency: CurrencyCode.idr,
      defaultPrice: 2890,
      prevClosePrice: 2820,
      unit: 'lembar',
      defaultPlatform: 'Ajaib',
    ),
    CatalogEntry(
      ticker: 'ANTM',
      name: 'Aneka Tambang Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Pertambangan',
      currency: CurrencyCode.idr,
      defaultPrice: 1510,
      prevClosePrice: 1485,
      unit: 'lembar',
      defaultPlatform: 'Stockbit',
    ),
    CatalogEntry(
      ticker: 'PTBA',
      name: 'Bukit Asam Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Energi',
      currency: CurrencyCode.idr,
      defaultPrice: 2740,
      prevClosePrice: 2710,
      unit: 'lembar',
      defaultPlatform: 'IPOT',
    ),
    CatalogEntry(
      ticker: 'AMMN',
      name: 'Amman Mineral Internasional Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Pertambangan',
      currency: CurrencyCode.idr,
      defaultPrice: 9125,
      prevClosePrice: 8950,
      unit: 'lembar',
      defaultPlatform: 'Stockbit',
    ),
    CatalogEntry(
      ticker: 'UNVR',
      name: 'Unilever Indonesia Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Konsumer',
      currency: CurrencyCode.idr,
      defaultPrice: 1850,
      prevClosePrice: 1875,
      unit: 'lembar',
      defaultPlatform: 'Ajaib',
    ),
    CatalogEntry(
      ticker: 'KLBF',
      name: 'Kalbe Farma Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Kesehatan',
      currency: CurrencyCode.idr,
      defaultPrice: 1490,
      prevClosePrice: 1475,
      unit: 'lembar',
      defaultPlatform: 'IPOT',
    ),
    CatalogEntry(
      ticker: 'BSDE',
      name: 'Bumi Serpong Damai Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Properti',
      currency: CurrencyCode.idr,
      defaultPrice: 1020,
      prevClosePrice: 1005,
      unit: 'lembar',
      defaultPlatform: 'Stockbit',
    ),
    CatalogEntry(
      ticker: 'JSMR',
      name: 'Jasa Marga Tbk',
      category: AssetCategory.sahamIdx,
      sector: 'Infrastruktur',
      currency: CurrencyCode.idr,
      defaultPrice: 4650,
      prevClosePrice: 4600,
      unit: 'lembar',
      defaultPlatform: 'IPOT',
    ),

    // Saham US
    CatalogEntry(
      ticker: 'NVDA',
      name: 'NVIDIA Corporation',
      category: AssetCategory.sahamUs,
      sector: 'Semikonduktor',
      currency: CurrencyCode.usd,
      defaultPrice: 141.8,
      prevClosePrice: 139.2,
      unit: 'shares',
      defaultPlatform: 'Pluang',
      popular: true,
    ),
    CatalogEntry(
      ticker: 'AAPL',
      name: 'Apple Inc.',
      category: AssetCategory.sahamUs,
      sector: 'Teknologi',
      currency: CurrencyCode.usd,
      defaultPrice: 234.5,
      prevClosePrice: 232.1,
      unit: 'shares',
      defaultPlatform: 'Pluang',
      popular: true,
    ),
    CatalogEntry(
      ticker: 'MSFT',
      name: 'Microsoft Corporation',
      category: AssetCategory.sahamUs,
      sector: 'Teknologi',
      currency: CurrencyCode.usd,
      defaultPrice: 428.0,
      prevClosePrice: 425.4,
      unit: 'shares',
      defaultPlatform: 'Gotrade',
    ),
    CatalogEntry(
      ticker: 'TSLA',
      name: 'Tesla Inc.',
      category: AssetCategory.sahamUs,
      sector: 'Otomotif & AI',
      currency: CurrencyCode.usd,
      defaultPrice: 342.6,
      prevClosePrice: 335.0,
      unit: 'shares',
      defaultPlatform: 'Gotrade',
    ),

    // Kripto
    CatalogEntry(
      ticker: 'BTC',
      name: 'Bitcoin',
      category: AssetCategory.kripto,
      sector: 'Layer-1',
      currency: CurrencyCode.usd,
      defaultPrice: 94250,
      prevClosePrice: 92800,
      unit: 'BTC',
      defaultPlatform: 'Binance',
      popular: true,
    ),
    CatalogEntry(
      ticker: 'ETH',
      name: 'Ethereum',
      category: AssetCategory.kripto,
      sector: 'Layer-1',
      currency: CurrencyCode.usd,
      defaultPrice: 3420,
      prevClosePrice: 3350,
      unit: 'ETH',
      defaultPlatform: 'Binance',
      popular: true,
    ),
    CatalogEntry(
      ticker: 'SOL',
      name: 'Solana',
      category: AssetCategory.kripto,
      sector: 'Layer-1',
      currency: CurrencyCode.usd,
      defaultPrice: 238.5,
      prevClosePrice: 229.0,
      unit: 'SOL',
      defaultPlatform: 'Binance',
      popular: true,
    ),

    // Emas & Pendapatan Tetap
    CatalogEntry(
      ticker: 'ANTM-AU',
      name: 'Emas Antam Logam Mulia',
      category: AssetCategory.emas,
      sector: 'Logam Mulia',
      currency: CurrencyCode.idr,
      defaultPrice: 1565000,
      prevClosePrice: 1558000,
      unit: 'gram',
      defaultPlatform: 'Brankas LM',
      popular: true,
    ),
    CatalogEntry(
      ticker: 'SBN-SR021',
      name: 'Sukuk Ritel SR021',
      category: AssetCategory.obligasiSbn,
      sector: 'Obligasi Negara',
      currency: CurrencyCode.idr,
      defaultPrice: 1000000,
      prevClosePrice: 1000000,
      unit: 'unit',
      defaultPlatform: 'Bibit',
    ),
  ];

  static List<CatalogEntry> popularSuggestions() =>
      catalog.where((e) => e.popular).toList();

  /// Verifikasi ticker dan auto-fill nama, sektor, kategori, mata uang, dan harga live.
  Future<TickerLookupResult?> verifyAndAutoFill(
    String rawTicker, {
    AssetCategory? categoryHint,
  }) async {
    final ticker = rawTicker.trim().toUpperCase();
    if (ticker.isEmpty) return null;

    // 1. Cek katalog lokal terlebih dahulu untuk metadata sektor & nama Indonesia
    final localMatch = catalog.cast<CatalogEntry?>().firstWhere(
          (e) => e!.ticker.toUpperCase() == ticker,
          orElse: () => null,
        );

    final effectiveCategory =
        localMatch?.category ?? categoryHint ?? AssetCategory.sahamIdx;

    // 2. Jika Kripto, coba verifikasi harga live via Binance REST
    if (effectiveCategory == AssetCategory.kripto ||
        ticker == 'BTC' ||
        ticker == 'ETH' ||
        ticker == 'SOL') {
      try {
        final uri = Uri.parse(
            'https://api.binance.com/api/v3/ticker/price?symbol=${ticker}USDT');
        final res = await _http.get(uri).timeout(const Duration(seconds: 5));
        if (res.statusCode == 200) {
          final json = jsonDecode(res.body) as Map<String, dynamic>;
          final price = double.tryParse(json['price']?.toString() ?? '');
          if (price != null && price > 0) {
            return TickerLookupResult(
              verified: true,
              ticker: ticker,
              name: localMatch?.name ?? '$ticker Token',
              category: AssetCategory.kripto,
              sector: localMatch?.sector ?? 'Kripto',
              currency: CurrencyCode.usd,
              currentPrice: price,
              unit: ticker,
              source: 'Binance Live',
            );
          }
        }
      } catch (_) {}
    }

    // 3. Coba verifikasi via Yahoo Finance (IDX pakai .JK, US tanpa suffix)
    final candidates = effectiveCategory == AssetCategory.sahamIdx
        ? ['$ticker.JK', ticker]
        : [ticker, '$ticker.JK'];

    for (final sym in candidates) {
      try {
        final uri = Uri.parse(
          'https://query1.finance.yahoo.com/v8/finance/chart/$sym?interval=1d&range=1d',
        );
        final res = await _http.get(uri).timeout(const Duration(seconds: 5));
        if (res.statusCode != 200) continue;
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        final resultList =
            (body['chart'] as Map<String, dynamic>?)?['result'] as List<dynamic>?;
        if (resultList == null || resultList.isEmpty) continue;
        final meta = (resultList.first as Map<String, dynamic>)['meta']
            as Map<String, dynamic>?;
        if (meta == null) continue;

        final price = (meta['regularMarketPrice'] as num?)?.toDouble();
        if (price == null || price <= 0) continue;

        final isIdx = sym.endsWith('.JK');
        final longName = (meta['longName'] as String?) ??
            (meta['shortName'] as String?) ??
            localMatch?.name ??
            ticker;

        return TickerLookupResult(
          verified: true,
          ticker: ticker,
          name: localMatch?.name ?? longName,
          category: isIdx ? AssetCategory.sahamIdx : AssetCategory.sahamUs,
          sector: localMatch?.sector ?? (isIdx ? 'Saham IDX' : 'US Equity'),
          currency: isIdx ? CurrencyCode.idr : CurrencyCode.usd,
          currentPrice: price,
          unit: isIdx ? 'lembar' : 'shares',
          source: 'Yahoo Finance Live',
        );
      } catch (_) {}
    }

    // 4. Fallback ke katalog lokal bila offline
    if (localMatch != null) {
      return TickerLookupResult(
        verified: true,
        ticker: localMatch.ticker,
        name: localMatch.name,
        category: localMatch.category,
        sector: localMatch.sector,
        currency: localMatch.currency,
        currentPrice: localMatch.defaultPrice,
        unit: localMatch.unit,
        source: 'Katalog FOLIO',
      );
    }

    return null;
  }

  /// Pencarian ticker live ke seluruh pasar (IDX .JK, US, Kripto) via Yahoo Finance Search API.
  Future<List<CatalogEntry>> searchLiveTickers(String query) async {
    final q = query.trim();
    if (q.isEmpty) return [];
    try {
      final uri = Uri.parse(
        'https://query1.finance.yahoo.com/v1/finance/search?q=${Uri.encodeQueryComponent(q)}&quotesCount=15&newsCount=0',
      );
      final res = await _http.get(uri).timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) return [];
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final quotes = json['quotes'] as List<dynamic>? ?? [];
      final results = <CatalogEntry>[];

      for (final item in quotes) {
        final m = item as Map<String, dynamic>;
        final rawSym = (m['symbol'] as String? ?? '').toUpperCase();
        if (rawSym.isEmpty) continue;
        final quoteType = (m['quoteType'] as String? ?? '').toUpperCase();
        if (quoteType != 'EQUITY' &&
            quoteType != 'CRYPTOCURRENCY' &&
            quoteType != 'ETF') {
          continue;
        }

        final isIdx = rawSym.endsWith('.JK');
        final isCrypto = quoteType == 'CRYPTOCURRENCY';
        final cleanTicker = isIdx
            ? rawSym.replaceAll('.JK', '')
            : (isCrypto ? rawSym.split('-').first : rawSym);
        final name = (m['shortname'] as String?) ??
            (m['longname'] as String?) ??
            cleanTicker;
        final sector = (m['sector'] as String?) ??
            (isIdx
                ? 'Saham IDX'
                : isCrypto
                    ? 'Kripto'
                    : 'US Equity');

        results.add(CatalogEntry(
          ticker: cleanTicker,
          name: name,
          category: isIdx
              ? AssetCategory.sahamIdx
              : isCrypto
                  ? AssetCategory.kripto
                  : AssetCategory.sahamUs,
          sector: sector,
          currency: isIdx ? CurrencyCode.idr : CurrencyCode.usd,
          defaultPrice: 0,
          prevClosePrice: 0,
          unit: isIdx
              ? 'lembar'
              : isCrypto
                  ? cleanTicker
                  : 'shares',
          defaultPlatform: isIdx
              ? 'Stockbit'
              : isCrypto
                  ? 'Binance'
                  : 'Pluang',
        ));
      }
      return results;
    } catch (_) {
      return [];
    }
  }
}
