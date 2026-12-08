import 'dart:math';

import 'package:flutter/material.dart';

import '../core/theme.dart';

class UsageBarChart extends StatelessWidget {
  const UsageBarChart({super.key, required this.values, required this.labels, required this.highlight, this.unit = 'GB'});
  final String unit;
  final List<double> values;
  final List<String> labels;
  final int highlight;

  @override
  Widget build(BuildContext context) {
    final top = values.fold<double>(1, max);
    return SizedBox(
      height: 170,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (var i = 0; i < values.length; i++)
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              if (i == highlight)
                FittedBox(
                  child: Text('${values[i].round()} $unit',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOut,
                width: 8,
                height: 120 * values[i] / top,
                decoration: BoxDecoration(
                  color: i == highlight ? AppColors.ink : AppColors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Text(labels[i],
                  style: TextStyle(fontSize: 11, color: i == highlight ? AppColors.ink : AppColors.faint)),
            ]),
          ),
      ]),
    );
  }
}

class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.points});
  final List<double> points;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 34, width: double.infinity, child: CustomPaint(painter: _SparkPainter(points)));
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.points);
  final List<double> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final low = points.reduce(min);
    final span = max(points.reduce(max) - low, 1);
    final step = size.width / (points.length - 1);
    Offset at(int i) => Offset(i * step, size.height - 2 - (points[i] - low) / span * (size.height - 4));
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < points.length; i++) {
      final a = at(i - 1), b = at(i);
      path.cubicTo(a.dx + step / 2, a.dy, b.dx - step / 2, b.dy, b.dx, b.dy);
    }
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = AppColors.ink);
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.points != points;
}
