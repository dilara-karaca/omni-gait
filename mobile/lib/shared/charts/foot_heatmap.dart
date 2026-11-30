import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/s.dart';

/// Tabanlıktaki 5 FSR'nin basınç ısı haritası (iki ayak, üstten görünüm).
/// Renkler basıncın yoğunluğudur, uyarı anlamına gelmez.
class FootHeatmap extends StatelessWidget {
  const FootHeatmap({
    super.key,
    required this.leftPressure,
    required this.rightPressure,
    required this.leftLabel,
    required this.rightLabel,
  });

  /// 0–1 arası basınç: topuk, dış kenar, başparmak kökü, serçe parmak kökü, başparmak.
  final List<double> leftPressure;
  final List<double> rightPressure;
  final String leftLabel;
  final String rightLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final outline = theme.colorScheme.outlineVariant;
    final fill = theme.colorScheme.surfaceContainerHighest;

    Widget foot(List<double> p, bool mirror, String side, String label) => Column(
          children: [
            SizedBox(
              width: 84,
              height: 150,
              child: CustomPaint(
                painter: _FootPainter(
                  pressure: p,
                  mirror: mirror,
                  outline: outline,
                  fill: fill,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(side, style: theme.textTheme.labelMedium?.copyWith(color: muted)),
            Text(label,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ],
        );

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            foot(leftPressure, true, s.t('heat.leftFoot'), leftLabel),
            foot(rightPressure, false, s.t('heat.rightFoot'), rightLabel),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(s.t('heat.low'),
                style: theme.textTheme.bodySmall?.copyWith(color: muted)),
            const SizedBox(width: 6),
            Container(
              width: 90,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: const LinearGradient(colors: [
                  _FootPainter.low,
                  _FootPainter.high,
                ]),
              ),
            ),
            const SizedBox(width: 6),
            Text(s.t('heat.high'),
                style: theme.textTheme.bodySmall?.copyWith(color: muted)),
          ],
        ),
      ],
    );
  }
}

class _FootPainter extends CustomPainter {
  _FootPainter({
    required this.pressure,
    required this.mirror,
    required this.outline,
    required this.fill,
  });

  static const low = AppColors.primary;
  static const high = AppColors.warning;

  final List<double> pressure;
  final bool mirror;
  final Color outline;
  final Color fill;

  // Sağ ayak (üstten görünüm, başparmak solda). Sol ayak aynalanır.
  static const _points = [
    Offset(0.50, 0.86), // topuk
    Offset(0.74, 0.58), // dış kenar
    Offset(0.36, 0.32), // başparmak kökü
    Offset(0.70, 0.34), // serçe parmak kökü
    Offset(0.34, 0.10), // başparmak
  ];

  Path _outline(Size s) {
    double x(double v) => v * s.width;
    double y(double v) => v * s.height;
    return Path()
      ..moveTo(x(0.42), y(0.02))
      ..cubicTo(x(0.62), y(0.00), x(0.84), y(0.12), x(0.86), y(0.32))
      ..cubicTo(x(0.88), y(0.50), x(0.80), y(0.60), x(0.78), y(0.72))
      ..cubicTo(x(0.76), y(0.88), x(0.68), y(0.99), x(0.50), y(0.99))
      ..cubicTo(x(0.32), y(0.99), x(0.26), y(0.86), x(0.28), y(0.72))
      ..cubicTo(x(0.30), y(0.60), x(0.38), y(0.52), x(0.30), y(0.42))
      ..cubicTo(x(0.20), y(0.32), x(0.14), y(0.10), x(0.42), y(0.02))
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (mirror) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final path = _outline(size);
    canvas.drawPath(path, Paint()..color = fill);

    canvas.save();
    canvas.clipPath(path);
    for (var i = 0; i < _points.length && i < pressure.length; i++) {
      final v = pressure[i].clamp(0.0, 1.0).toDouble();
      final c = Color.lerp(low, high, v)!;
      final center = Offset(_points[i].dx * size.width, _points[i].dy * size.height);
      final r = size.width * 0.34;
      final paint = Paint()
        ..shader = RadialGradient(colors: [
          c.withValues(alpha: 0.30 + 0.60 * v),
          c.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: center, radius: r));
      canvas.drawCircle(center, r, paint);
    }
    canvas.restore();

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = outline,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FootPainter old) =>
      old.pressure != pressure || old.mirror != mirror || old.outline != outline;
}
