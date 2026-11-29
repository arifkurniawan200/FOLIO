import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

class InvestmentNewsItem {
  const InvestmentNewsItem({
    required this.title,
    required this.source,
    required this.url,
    required this.publishedAt,
    required this.tag,
  });

  final String title;
  final String source;
  final String url;
  final String publishedAt;
  final String tag;
}

class InvestmentNewsService {
  InvestmentNewsService({http.Client? client}) : _http = client ?? http.Client();
  final http.Client _http;

  static const List<InvestmentNewsItem> fallbackNews = [
    InvestmentNewsItem(
      title: 'Strategi Akumulasi Saham Perbankan Big Caps Saat Koreksi Pasar',
      source: 'CNBC Indonesia',
      url: 'https://www.cnbcindonesia.com/market',
      publishedAt: 'Hari ini',
      tag: 'Saham IDX',
    ),
    InvestmentNewsItem(
      title: 'Perkembangan Bitcoin & Aset Kripto: Mengatur Trailing Stop dengan Disiplin',
      source: 'CoinDesk',
      url: 'https://www.coindesk.com/markets',
      publishedAt: 'Hari ini',
      tag: 'Kripto',
    ),
    InvestmentNewsItem(
      title: 'Prospek Sektor Semikonduktor & Saham Teknologi AS Kuartal Ini',
      source: 'Yahoo Finance',
      url: 'https://finance.yahoo.com/topic/stock-market-news',
      publishedAt: 'Hari ini',
      tag: 'Saham US',
    ),
    InvestmentNewsItem(
      title: 'Harga Emas Antam & Lindung Nilai Portofolio Terhadap Fluktuasi Kurs',
      source: 'Kontan',
      url: 'https://investasi.kontan.co.id',
      publishedAt: 'Hari ini',
      tag: 'Emas',
    ),
  ];

  /// Mengambil berita investasi ringan dari RSS publik dengan fallback aman.
  Future<List<InvestmentNewsItem>> fetchLatestNews() async {
    const rssUrls = [
      ('https://www.cnbcindonesia.com/market/rss', 'CNBC Indonesia', 'Saham IDX'),
      ('https://finance.yahoo.com/news/rssindex', 'Yahoo Finance', 'Global'),
    ];

    final collected = <InvestmentNewsItem>[];
    for (final feed in rssUrls) {
      try {
        final res = await _http
            .get(Uri.parse(feed.$1))
            .timeout(const Duration(seconds: 5));
        if (res.statusCode == 200) {
          collected.addAll(parseRssXml(res.body, source: feed.$2, tag: feed.$3));
        }
      } catch (_) {}
    }

    if (collected.isEmpty) {
      return fallbackNews;
    }
    return collected.take(12).toList();
  }

  /// Mengambil berita khusus untuk emiten / ticker tertentu via Google News RSS.
  Future<List<InvestmentNewsItem>> fetchNewsForTicker(
    String ticker, {
    String? name,
    bool isIdx = true,
  }) async {
    final cleanTicker = ticker.trim().toUpperCase();
    final query = isIdx
        ? '$cleanTicker saham ${name ?? ''}'
        : '$cleanTicker ${name ?? ''} stock';
    final url = isIdx
        ? 'https://news.google.com/rss/search?q=${Uri.encodeQueryComponent(query)}&hl=id&gl=ID&ceid=ID:id'
        : 'https://news.google.com/rss/search?q=${Uri.encodeQueryComponent(query)}&hl=en-US&gl=US&ceid=US:en';

    try {
      final res = await _http.get(Uri.parse(url)).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final items = parseRssXml(res.body, source: 'Google News', tag: cleanTicker);
        if (items.isNotEmpty) return items;
      }
    } catch (_) {}

    return [
      InvestmentNewsItem(
        title: 'Berita & Kinerja Terkini $cleanTicker (${name ?? cleanTicker})',
        source: 'Yahoo Finance',
        url: isIdx
            ? 'https://finance.yahoo.com/quote/$cleanTicker.JK/news'
            : 'https://finance.yahoo.com/quote/$cleanTicker/news',
        publishedAt: 'Terkini',
        tag: cleanTicker,
      ),
      ...fallbackNews.take(2),
    ];
  }

  /// Parser RSS XML deterministik (dapat diuji unit test).
  static List<InvestmentNewsItem> parseRssXml(
    String xmlBody, {
    required String source,
    required String tag,
  }) {
    final items = <InvestmentNewsItem>[];
    final doc = XmlDocument.parse(xmlBody);
    for (final node in doc.findAllElements('item').take(6)) {
      final title = node.getElement('title')?.innerText.trim() ?? '';
      final link = node.getElement('link')?.innerText.trim() ?? '';
      final pub = node.getElement('pubDate')?.innerText.trim() ?? 'Terkini';
      if (title.isNotEmpty && link.startsWith('http')) {
        items.add(InvestmentNewsItem(
          title: title,
          source: source,
          url: link,
          publishedAt: pub.length > 16 ? pub.substring(0, 16) : pub,
          tag: tag,
        ));
      }
    }
    return items;
  }
}
