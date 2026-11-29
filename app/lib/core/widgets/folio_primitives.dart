import 'package:flutter/material.dart';
import '../../data/models/folio_models.dart';
import '../theme/folio_theme.dart';
import '../utils/formatters.dart';

class AssetLogoResolver {
  static const Map<String, String> _companyDomains = {
    'BBCA': 'bca.co.id',
    'BBRI': 'bri.co.id',
    'BMRI': 'bankmandiri.co.id',
    'BBNI': 'bni.co.id',
    'BRIS': 'bankbsi.co.id',
    'TLKM': 'telkom.co.id',
    'ASII': 'astra.co.id',
    'GOTO': 'gotocompany.com',
    'ADRO': 'adaro.com',
    'ICBP': 'indofoodcbp.com',
    'ANTM': 'antam.com',
    'ANTM-AU': 'logammulia.com',
    'PTBA': 'ptba.co.id',
    'AMMN': 'amman.co.id',
    'UNVR': 'unilever.co.id',
    'KLBF': 'kalbe.co.id',
    'BSDE': 'sinarmasland.com',
    'JSMR': 'jasamarga.com',
    'NVDA': 'nvidia.com',
    'AAPL': 'apple.com',
    'MSFT': 'microsoft.com',
    'TSLA': 'tesla.com',
    'META': 'meta.com',
    'GOOGL': 'google.com',
    'AMZN': 'amazon.com',
  };

  static String? logoUrlFor(String ticker, AssetCategory category) {
    final clean = ticker.trim().toUpperCase();
    if (category == AssetCategory.kripto) {
      return 'https://assets.coincap.io/assets/icons/${clean.toLowerCase()}@2x.png';
    }
    final domain = _companyDomains[clean];
    if (domain != null) {
      return 'https://www.google.com/s2/favicons?domain=$domain&sz=128';
    }
    if (category == AssetCategory.sahamUs) {
      return 'https://financialmodelingprep.com/image-stock/$clean.png';
    }
    return null;
  }
}

class AssetAvatar extends StatelessWidget {
  const AssetAvatar({
    super.key,
    required this.ticker,
    required this.category,
    this.size = 40,
  });

  final String ticker;
  final AssetCategory category;
  final double size;

  Color _bgColor() {
    switch (category) {
      case AssetCategory.sahamIdx:
        return FolioColors.primary;
      case AssetCategory.sahamUs:
        return FolioColors.purple;
      case AssetCategory.kripto:
        return FolioColors.warning;
      case AssetCategory.emas:
        return const Color(0xFFD97706);
      case AssetCategory.reksaDana:
        return FolioColors.positive;
      default:
        return const Color(0xFF475569);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = ticker.length > 5 ? ticker.substring(0, 5) : ticker;
    final color = _bgColor();
    final logoUrl = AssetLogoResolver.logoUrlFor(ticker, category);

    Widget fallback() => Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: size * 0.27,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
        );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: logoUrl == null
          ? fallback()
          : Image.network(
              logoUrl,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => fallback(),
            ),
    );
  }
}

class PriceTickerChip extends StatelessWidget {
  const PriceTickerChip({
    super.key,
    required this.pct,
    this.direction = TickDirection.neutral,
    this.compact = false,
  });

  final double pct;
  final TickDirection direction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isUp = pct >= 0;
    final fg = isUp ? FolioColors.positive : FolioColors.negative;
    final flashColor = direction == TickDirection.up
        ? FolioColors.positive.withValues(alpha: 0.22)
        : direction == TickDirection.down
            ? FolioColors.negative.withValues(alpha: 0.22)
            : fg.withValues(alpha: 0.12);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: flashColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        FolioFormatters.formatPercent(pct),
        style: FolioTheme.tabularBase.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: compact ? 10.5 : 11.5,
        ),
      ),
    );
  }
}

class DataStatusBadge extends StatelessWidget {
  const DataStatusBadge({super.key, required this.status});

  final MarketDataStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      MarketDataStatus.live => ('LIVE', FolioColors.positive),
      MarketDataStatus.delayed => ('DELAYED', FolioColors.warning),
      MarketDataStatus.closed => ('PASAR TUTUP', FolioColors.lightSubtext),
      MarketDataStatus.offline => ('OFFLINE', FolioColors.negative),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
