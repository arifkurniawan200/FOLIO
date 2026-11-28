import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/folio_theme.dart';

class SparklineChart extends StatelessWidget {
  const SparklineChart({
    super.key,
    required this.data,
    required this.positive,
    this.width = 64,
    this.height = 28,
  });

  final List<double> data;
  final bool positive;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SparklinePainter(
          data: data,
          color: positive ? FolioColors.positive : FolioColors.negative,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.data, required this.color});

  final List<double> data;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final minVal = data.reduce(math.min);
    final maxVal = data.reduce(math.max);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final linePath = Path();
    final fillPath = Path();

    for (var i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final norm = (data[i] - minVal) / range;
      final y = size.height - (norm * (size.height - 4)) - 2;
      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final strokePaint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(linePath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.color != color;
  }
}

class InteractivePerformanceChart extends StatefulWidget {
  const InteractivePerformanceChart({
    super.key,
    required this.values,
    this.benchmarkValues,
    this.height = 170,
  });

  final List<double> values;
  final List<double>? benchmarkValues;
  final double height;

  @override
  State<InteractivePerformanceChart> createState() =>
      _InteractivePerformanceChartState();
}

class _InteractivePerformanceChartState
    extends State<InteractivePerformanceChart> {
  int? _hoverIndex;

  void _updateHover(Offset localPos, double width) {
    if (widget.values.length < 2) return;
    final ratio = (localPos.dx / width).clamp(0.0, 1.0);
    final idx = (ratio * (widget.values.length - 1)).round();
    if (idx != _hoverIndex) {
      setState(() => _hoverIndex = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTapDown: (d) => _updateHover(d.localPosition, constraints.maxWidth),
          onHorizontalDragUpdate: (d) =>
              _updateHover(d.localPosition, constraints.maxWidth),
          onHorizontalDragEnd: (_) => setState(() => _hoverIndex = null),
          child: SizedBox(
            width: constraints.maxWidth,
            height: widget.height,
            child: CustomPaint(
              painter: _PerformanceChartPainter(
                values: widget.values,
                benchmarkValues: widget.benchmarkValues,
                hoverIndex: _hoverIndex,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PerformanceChartPainter extends CustomPainter {
  _PerformanceChartPainter({
    required this.values,
    this.benchmarkValues,
    this.hoverIndex,
  });

  final List<double> values;
  final List<double>? benchmarkValues;
  final int? hoverIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final all = [...values, ...?benchmarkValues];
    final minVal = all.reduce(math.min);
    final maxVal = all.reduce(math.max);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    Offset pointAt(int i, List<double> list) {
      final x = (i / (list.length - 1)) * size.width;
      final norm = (list[i] - minVal) / range;
      final y = size.height - 16 - (norm * (size.height - 32));
      return Offset(x, y);
    }

    // Benchmark dashed line
    if (benchmarkValues != null && benchmarkValues!.length >= 2) {
      final benchPaint = Paint()
        ..color = FolioColors.lightSubtext.withValues(alpha: 0.45)
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke;
      final bPath = Path();
      for (var i = 0; i < benchmarkValues!.length; i++) {
        final pt = pointAt(i, benchmarkValues!);
        if (i == 0) {
          bPath.moveTo(pt.dx, pt.dy);
        } else {
          bPath.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(bPath, benchPaint);
    }

    // Main portfolio line + fill
    final path = Path();
    final fill = Path();
    for (var i = 0; i < values.length; i++) {
      final pt = pointAt(i, values);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
        fill.moveTo(pt.dx, size.height);
        fill.lineTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
        fill.lineTo(pt.dx, pt.dy);
      }
    }
    fill.lineTo(size.width, size.height);
    fill.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          FolioColors.primary.withValues(alpha: 0.25),
          FolioColors.primary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final linePaint = Paint()
      ..color = FolioColors.primary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(fill, fillPaint);
    canvas.drawPath(path, linePaint);

    // Hover crosshair
    if (hoverIndex != null && hoverIndex! < values.length) {
      final pt = pointAt(hoverIndex!, values);
      final guidePaint = Paint()
        ..color = FolioColors.primary.withValues(alpha: 0.4)
        ..strokeWidth = 1;
      canvas.drawLine(
          Offset(pt.dx, 0), Offset(pt.dx, size.height), guidePaint);
      canvas.drawCircle(pt, 5, Paint()..color = FolioColors.primary);
      canvas.drawCircle(pt, 2.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _PerformanceChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.hoverIndex != hoverIndex ||
        oldDelegate.benchmarkValues != benchmarkValues;
  }
}

class AllocationSlice {
  const AllocationSlice({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

class AllocationDonutChart extends StatelessWidget {
  const AllocationDonutChart({
    super.key,
    required this.slices,
    this.size = 136,
  });

  final List<AllocationSlice> slices;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AllocationDonutPainter(slices: slices),
      ),
    );
  }
}

class _AllocationDonutPainter extends CustomPainter {
  _AllocationDonutPainter({required this.slices});
  final List<AllocationSlice> slices;

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<double>(0, (sum, s) => sum + s.value);
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 12;
    final rect = Rect.fromCircle(center: center, radius: radius);

    var startAngle = -math.pi / 2;
    for (final slice in slices) {
      final sweep = (slice.value / total) * math.pi * 2;
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep - 0.04, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _AllocationDonutPainter oldDelegate) {
    return oldDelegate.slices != slices;
  }
}
