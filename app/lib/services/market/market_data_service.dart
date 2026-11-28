import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/folio_models.dart';

class MarketHoursHelper {
  /// Cek apakah Bursa Efek Indonesia (IDX) sedang buka (WIB = UTC+7).
  static bool isIdxOpen([DateTime? nowUtc]) {
    final wib = (nowUtc ?? DateTime.now().toUtc()).add(const Duration(hours: 7));
    if (wib.weekday == DateTime.saturday || wib.weekday == DateTime.sunday) {
      return false;
    }
    final minutes = wib.hour * 60 + wib.minute;
    return minutes >= 9 * 60 && minutes <= 16 * 60;
  }

  /// Cek apakah bursa US (NYSE/NASDAQ) sedang buka (EST/EDT ~ UTC-5/-4).
  static bool isUsMarketOpen([DateTime? nowUtc]) {
    final est = (nowUtc ?? DateTime.now().toUtc()).subtract(const Duration(hours: 5));
    if (est.weekday == DateTime.saturday || est.weekday == DateTime.sunday) {
      return false;
    }
    final minutes = est.hour * 60 + est.minute;
    return minutes >= 9 * 60 + 30 && minutes <= 16 * 60;
  }

  static MarketDataStatus statusForCategory(AssetCategory cat) {
    switch (cat) {
      case AssetCategory.kripto:
        return MarketDataStatus.live;
      case AssetCategory.sahamIdx:
        return isIdxOpen() ? MarketDataStatus.live : MarketDataStatus.closed;
      case AssetCategory.sahamUs:
        return isUsMarketOpen() ? MarketDataStatus.live : MarketDataStatus.closed;
      case AssetCategory.reksaDana:
      case AssetCategory.emas:
      case AssetCategory.obligasiSbn:
        return MarketDataStatus.delayed;
      case AssetCategory.deposito:
      case AssetCategory.properti:
      case AssetCategory.asetKustom:
        return MarketDataStatus.live;
    }
  }
}

class MarketDataService {
  MarketDataService({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final http.Client _http;
  WebSocketChannel? _cryptoChannel;
  StreamSubscription<dynamic>? _wsSub;
  final _quoteController = StreamController<PriceQuote>.broadcast();

  Stream<PriceQuote> get quoteStream => _quoteController.stream;

  /// Membuka 1 koneksi WebSocket gabungan untuk semua ticker kripto (foreground only).
  void connectCryptoStream(List<String> cryptoTickers) {
    disconnectCryptoStream();
    final normalized = cryptoTickers
        .map((t) => t.trim().toLowerCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .toList();
    if (normalized.isEmpty) return;

    final streams = normalized.map((t) => '${t}usdt@miniTicker').join('/');
    final uri = Uri.parse('wss://stream.binance.com:9443/stream?streams=$streams');

    try {
      _cryptoChannel = WebSocketChannel.connect(uri);
      _wsSub = _cryptoChannel!.stream.listen(
        (raw) {
          try {
            final msg = jsonDecode(raw as String) as Map<String, dynamic>;
            final data = msg['data'] as Map<String, dynamic>?;
            if (data == null) return;
            final symbol = (data['s'] as String? ?? '').toUpperCase();
            final ticker = symbol.endsWith('USDT')
                ? symbol.substring(0, symbol.length - 4)
                : symbol;
            final closePrice = double.tryParse(data['c']?.toString() ?? '');
            final openPrice = double.tryParse(data['o']?.toString() ?? '');
            if (closePrice == null || ticker.isEmpty) return;

            _quoteController.add(PriceQuote(
              ticker: ticker,
              currentPrice: closePrice,
              prevClosePrice: openPrice ?? closePrice,
              currency: CurrencyCode.usd,
              status: MarketDataStatus.live,
              lastUpdated: DateTime.now(),
            ));
          } catch (_) {
            // Ignore malformed tick frame
          }
        },
        onError: (_) {},
        cancelOnError: false,
      );
    } catch (_) {
      // Offline / blocked network fallback handled gracefully
    }
  }

  void disconnectCryptoStream() {
    _wsSub?.cancel();
    _wsSub = null;
    _cryptoChannel?.sink.close();
    _cryptoChannel = null;
  }

  /// Fetch kurs USD -> IDR dari endpoint publik ringan.
  Future<double?> fetchUsdToIdrRate() async {
    try {
      final res = await _http
          .get(Uri.parse('https://open.er-api.com/v6/latest/USD'))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return null;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final rates = json['rates'] as Map<String, dynamic>?;
      final idr = rates?['IDR'];
      if (idr is num) return idr.toDouble();
    } catch (_) {}
    return null;
  }

  /// Fetch harga saham IDX/US secara batched via Yahoo Finance chart/quote endpoint.
  Future<List<PriceQuote>> fetchEquityQuotes(List<Asset> equityAssets) async {
    if (equityAssets.isEmpty) return [];
    final results = <PriceQuote>[];

    for (final asset in equityAssets) {
      final yahooSymbol = asset.category == AssetCategory.sahamIdx
          ? '${asset.ticker.toUpperCase()}.JK'
          : asset.ticker.toUpperCase();
      try {
        final uri = Uri.parse(
          'https://query1.finance.yahoo.com/v8/finance/chart/$yahooSymbol?interval=1d&range=2d',
        );
        final res = await _http.get(uri).timeout(const Duration(seconds: 6));
        if (res.statusCode != 200) continue;
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        final chart = body['chart'] as Map<String, dynamic>?;
        final resultList = chart?['result'] as List<dynamic>?;
        if (resultList == null || resultList.isEmpty) continue;
        final meta = (resultList.first as Map<String, dynamic>)['meta']
            as Map<String, dynamic>?;
        if (meta == null) continue;

        final price = (meta['regularMarketPrice'] as num?)?.toDouble();
        final prevClose = (meta['chartPreviousClose'] as num?)?.toDouble() ??
            (meta['previousClose'] as num?)?.toDouble() ??
            price;
        if (price == null) continue;

        results.add(PriceQuote(
          ticker: asset.ticker.toUpperCase(),
          currentPrice: price,
          prevClosePrice: prevClose ?? price,
          currency: asset.category == AssetCategory.sahamIdx
              ? CurrencyCode.idr
              : CurrencyCode.usd,
          status: MarketHoursHelper.statusForCategory(asset.category),
          lastUpdated: DateTime.now(),
        ));
      } catch (_) {
        // Fallback to cached price
      }
    }
    return results;
  }

  void dispose() {
    disconnectCryptoStream();
    _quoteController.close();
  }
}
