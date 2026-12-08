import 'dart:math';

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Analog 0-60 Mbps speedometer with an animated needle.
class SpeedGauge extends StatelessWidget {
  const SpeedGauge({super.key, required this.value, this.max = 60});
  final double value, max;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Speed ${value.round()} megabits per second',
      child: AspectRatio(
        aspectRatio: 1.3,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => CustomPaint(painter: _GaugePainter(v, max)),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.value, this.max);
  final double value, max;

  // Angles are in canvas radians: 0 = right, positive = clockwise.
  static const _start = 150 * pi / 180;
  static const _sweep = 240 * pi / 180;

  void _text(Canvas canvas, String s, Offset at, double size, Color color, [FontWeight w = FontWeight.w500]) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: size, color: color, fontWeight: w)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final radius = min(size.width / 2, size.height / 1.6) - 6;
    final c = Offset(size.width / 2, radius + 8);
    Offset polar(double a, double r) => c + Offset(cos(a), sin(a)) * r;
    final fraction = (value / max).clamp(0.0, 1.0);

    for (var i = 0; i <= 60; i++) {
      final major = i % 10 == 0;
      final a = _start + _sweep * i / 60;
      final paint = Paint()
        ..color = i / 60 <= fraction ? AppColors.ink : AppColors.faint
        ..strokeWidth = major ? 1.4 : 0.8;
      canvas.drawLine(polar(a, radius), polar(a, radius - (major ? 12 : 6)), paint);
      if (major) {
        _text(canvas, '${(max * i / 60).round()}', polar(a, radius - 27), 13,
            i / 60 <= fraction ? AppColors.ink : AppColors.faint);
      }
    }

    final dial = radius * 0.56;
    canvas.drawCircle(c + const Offset(0, 6), dial,
        Paint()
          ..color = const Color(0x14101828)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
    canvas.drawCircle(c, dial, Paint()..color = AppColors.soft);

    final a = _start + _sweep * fraction;
    final hub = radius * 0.37;
    final needle = Path()
      ..moveTo(polar(a, radius * 0.68).dx, polar(a, radius * 0.68).dy)
      ..lineTo(polar(a - 0.22, hub - 2).dx, polar(a - 0.22, hub - 2).dy)
      ..lineTo(polar(a + 0.22, hub - 2).dx, polar(a + 0.22, hub - 2).dy)
      ..close();
    canvas.drawPath(needle, Paint()..color = AppColors.ink);
    canvas.drawCircle(c, hub, Paint()..color = AppColors.ink);
    _text(canvas, '${value.round()}', c - const Offset(0, 8), hub * 0.55, AppColors.white, FontWeight.w700);
    _text(canvas, 'Mbps', c + Offset(0, hub * 0.4), 12, AppColors.faint);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value || old.max != max;
}
