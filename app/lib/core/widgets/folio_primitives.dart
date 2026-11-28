import 'package:flutter/material.dart';
import '../../data/models/folio_models.dart';
import '../theme/folio_theme.dart';
import '../utils/formatters.dart';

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
    final label = ticker.length > 4 ? ticker.substring(0, 4) : ticker;
    final color = _bgColor();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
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
