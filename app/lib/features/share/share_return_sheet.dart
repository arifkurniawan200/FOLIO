import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';

class ShareGradientPreset {
  const ShareGradientPreset({
    required this.name,
    required this.colors,
  });
  final String name;
  final List<Color> colors;
}

class ShareReturnSheet extends StatefulWidget {
  const ShareReturnSheet({
    super.key,
    required this.title,
    required this.returnPct,
    required this.returnValueFormatted,
    required this.totalValueFormatted,
    required this.timeframe,
    required this.chartValues,
  });

  final String title;
  final double returnPct;
  final String returnValueFormatted;
  final String totalValueFormatted;
  final String timeframe;
  final List<double> chartValues;

  @override
  State<ShareReturnSheet> createState() => _ShareReturnSheetState();
}

class _ShareReturnSheetState extends State<ShareReturnSheet> {
  final GlobalKey _cardKey = GlobalKey();
  final _captionCtrl = TextEditingController();

  int _presetIndex = 0;
  bool _isStoryRatio = true; // true = 9:16, false = 4:5
  bool _hideNominal = true;
  bool _showChart = true;
  bool _exporting = false;

  static const _presets = [
    ShareGradientPreset(
      name: 'Electric Blue',
      colors: [Color(0xFF3B5BFF), Color(0xFF1E3A8A)],
    ),
    ShareGradientPreset(
      name: 'Emerald Profit',
      colors: [Color(0xFF12B76A), Color(0xFF065F46)],
    ),
    ShareGradientPreset(
      name: 'Midnight Dark',
      colors: [Color(0xFF1E293B), Color(0xFF0B0F19)],
    ),
    ShareGradientPreset(
      name: 'Royal Purple',
      colors: [Color(0xFF7A5AF8), Color(0xFF3B0764)],
    ),
  ];

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  Future<void> _shareCard() async {
    setState(() => _exporting = true);
    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/folio_return_card.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      final pctText = FolioFormatters.formatPercent(widget.returnPct);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: '${widget.title} ($pctText) • Tracked with FOLIO by QubaLabs',
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final preset = _presets[_presetIndex];
    final pctText = FolioFormatters.formatPercent(widget.returnPct);
    final aspectRatio = _isStoryRatio ? (9 / 16) : (4 / 5);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bagikan Return (WA / IG)'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Live Preview Card wrapped in RepaintBoundary
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: _isStoryRatio ? 270 : 320,
              ),
              child: AspectRatio(
                aspectRatio: aspectRatio,
                child: RepaintBoundary(
                  key: _cardKey,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: preset.colors,
                      ),
                    ),
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Top Brand Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(
                                    'assets/images/folio_logo.png',
                                    width: 28,
                                    height: 28,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'FOLIO',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                widget.timeframe,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Center Return Hero
                        Column(
                          children: [
                            Text(
                              widget.title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                pctText,
                                style: FolioTheme.tabularBase.copyWith(
                                  color: Colors.white,
                                  fontSize: 42,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1,
                                ),
                              ),
                            ),
                            if (!_hideNominal) ...[
                              const SizedBox(height: 4),
                              Text(
                                '${widget.returnValueFormatted} • Total ${widget.totalValueFormatted}',
                                textAlign: TextAlign.center,
                                style: FolioTheme.tabularBase.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                            if (_captionCtrl.text.trim().isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _captionCtrl.text.trim(),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),

                        // Sparkline Chart
                        if (_showChart && widget.chartValues.length >= 2)
                          SizedBox(
                            width: double.infinity,
                            height: _isStoryRatio ? 110 : 75,
                            child: CustomPaint(
                              painter: _WhiteShareChartPainter(
                                values: widget.chartValues,
                              ),
                            ),
                          )
                        else
                          const SizedBox(height: 16),

                        // Footer Watermark
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: Image.asset(
                                'assets/images/qubalabs_logo.png',
                                width: 16,
                                height: 16,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Crafted by QubaLabs',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Customization Controls
          Text('Kustomisasi Kartu',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),

          // Gradient Colors
          SizedBox(
            height: 38,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _presets.length,
              itemBuilder: (_, i) {
                final p = _presets[i];
                final active = _presetIndex == i;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: CircleAvatar(backgroundColor: p.colors.first),
                    label: Text(p.name),
                    selected: active,
                    onSelected: (_) => setState(() => _presetIndex = i),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // Aspect Ratio & Toggles
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Format Rasio Medsos'),
                  trailing: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: true, label: Text('Story 9:16')),
                      ButtonSegment(value: false, label: Text('Feed 4:5')),
                    ],
                    selected: {_isStoryRatio},
                    onSelectionChanged: (s) =>
                        setState(() => _isStoryRatio = s.first),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Sembunyikan Nominal (Rp/\$)'),
                  subtitle: const Text('Hanya tampilkan % return untuk privasi'),
                  value: _hideNominal,
                  onChanged: (v) => setState(() => _hideNominal = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Tampilkan Grafik Kurva'),
                  value: _showChart,
                  onChanged: (v) => setState(() => _showChart = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          TextField(
            controller: _captionCtrl,
            maxLength: 36,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Catatan Kustom (opsional)',
              hintText: 'Contoh: Konsisten DCA 🚀',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            height: 52,
            child: FilledButton.icon(
              style:
                  FilledButton.styleFrom(backgroundColor: FolioColors.primary),
              onPressed: _exporting ? null : _shareCard,
              icon: _exporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.share_rounded),
              label: const Text(
                'Bagikan ke WhatsApp / Instagram',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WhiteShareChartPainter extends CustomPainter {
  _WhiteShareChartPainter({required this.values});
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minVal = values.reduce(math.min);
    final maxVal = values.reduce(math.max);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final path = Path();
    final fill = Path();
    for (var i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final norm = (values[i] - minVal) / range;
      final y = size.height - 10 - (norm * (size.height - 20));
      if (i == 0) {
        path.moveTo(x, y);
        fill.moveTo(x, size.height);
        fill.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fill.lineTo(x, y);
      }
    }
    fill.lineTo(size.width, size.height);
    fill.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.28),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final strokePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(fill, fillPaint);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _WhiteShareChartPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}
