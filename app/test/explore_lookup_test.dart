import 'package:flutter_test/flutter_test.dart';
import 'package:folio_app/core/utils/formatters.dart';
import 'package:folio_app/data/models/folio_models.dart';
import 'package:folio_app/services/market/ticker_lookup_service.dart';
import 'package:folio_app/services/news/investment_news_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('TickerLookupService', () {
    test('verifies and auto-fills IDX stock from Yahoo Finance mock response',
        () async {
      final client = MockClient((req) async {
        return http.Response(
          '{"chart":{"result":[{"meta":{"regularMarketPrice":4510,"shortName":"BANK RAKYAT"}}]}}',
          200,
        );
      });

      final service = TickerLookupService(client: client);
      final res = await service.verifyAndAutoFill('bbri');
      expect(res, isNotNull);
      expect(res!.verified, isTrue);
      expect(res.ticker, 'BBRI');
      expect(res.category, AssetCategory.sahamIdx);
      expect(res.sector, 'Perbankan');
      expect(res.currency, CurrencyCode.idr);
      expect(res.currentPrice, 4510);
    });

    test('falls back to catalog when offline', () async {
      final client = MockClient((_) async => http.Response('err', 500));
      final service = TickerLookupService(client: client);
      final res = await service.verifyAndAutoFill('NVDA');
      expect(res, isNotNull);
      expect(res!.verified, isTrue);
      expect(res.sector, 'Semikonduktor');
    });
  });

  group('InvestmentNewsService', () {
    test('parses RSS XML items accurately', () {
      const sampleXml = '''
      <rss><channel>
        <item>
          <title>IHSG Menguat Didorong Saham Perbankan</title>
          <link>https://example.com/ihsg-menguat</link>
          <pubDate>Sat, 28 Nov 2026</pubDate>
        </item>
      </channel></rss>
      ''';
      final items = InvestmentNewsService.parseRssXml(
        sampleXml,
        source: 'CNBC',
        tag: 'Saham IDX',
      );
      expect(items.length, 1);
      expect(items.first.title, 'IHSG Menguat Didorong Saham Perbankan');
      expect(items.first.url, 'https://example.com/ihsg-menguat');
    });
  });
}
