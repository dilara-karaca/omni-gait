import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/s.dart';
import '../widgets/chart_legend.dart';

/// Bir adım döngüsü (%0–100) boyunca sol ve sağ bacak eğrisi.
/// İsteğe bağlı: gri normal bant ([bandLower]–[bandUpper]) ve
/// yeşil gölgeli aralık ([shadeFrom]–[shadeTo], ör. kasın normalde çalıştığı bölüm).
class GaitCycleChart extends StatelessWidget {
  const GaitCycleChart({
    super.key,
    required this.left,
    required this.right,
    required this.minY,
    required this.maxY,
    this.yInterval = 20,
    this.yUnit = '°',
    this.bandLower,
    this.bandUpper,
    this.bandLabel,
    this.shadeFrom,
    this.shadeTo,
    this.shadeLabel,
    this.height = 190,
  });

  final List<double> left;
  final List<double> right;
  final double minY;
  final double maxY;
  final double yInterval;
  final String yUnit;
  final List<double>? bandLower;
  final List<double>? bandUpper;
  /// Gri bant açıklaması; verilmezse "Normal aralık".
  final String? bandLabel;
  final double? shadeFrom;
  final double? shadeTo;
  final String? shadeLabel;
  final double height;

  static List<FlSpot> _spots(List<double> c) => [
        for (var i = 0; i < c.length; i += 2) FlSpot(i.toDouble(), c[i]),
      ];

  LineChartBarData _line(List<double> c, Color color, double width) =>
      LineChartBarData(
        spots: _spots(c),
        isCurved: true,
        curveSmoothness: 0.2,
        color: color,
        barWidth: width,
        isStrokeCapRound: true,
        dotData: const FlDotData(show: false),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final small = theme.textTheme.labelSmall?.copyWith(color: muted);
    final hasBand = bandLower != null && bandUpper != null;
    final hasShade = shadeFrom != null && shadeTo != null;
    final bandColor = theme.colorScheme.onSurface.withValues(alpha: 0.10);

    final bars = <LineChartBarData>[
      if (hasBand) _line(bandLower!, Colors.transparent, 0),
      if (hasBand) _line(bandUpper!, Colors.transparent, 0),
      _line(left, AppColors.leftLeg, 2.4),
      _line(right, AppColors.rightLeg, 2.4),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: height,
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: 100,
              minY: minY,
              maxY: maxY,
              lineBarsData: bars,
              betweenBarsData: hasBand
                  ? [BetweenBarsData(fromIndex: 0, toIndex: 1, color: bandColor)]
                  : const [],
              rangeAnnotations: hasShade
                  ? RangeAnnotations(verticalRangeAnnotations: [
                      VerticalRangeAnnotation(
                        x1: shadeFrom!,
                        x2: shadeTo!,
                        color: AppColors.success.withValues(alpha: 0.14),
                      ),
                    ])
                  : const RangeAnnotations(),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: yInterval,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: theme.colorScheme.outlineVariant,
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              lineTouchData: const LineTouchData(enabled: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 38,
                    interval: yInterval,
                    getTitlesWidget: (v, _) =>
                        Text('${v.round()}$yUnit', style: small),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    interval: 50,
                    getTitlesWidget: (v, _) {
                      final t = v == 0
                          ? s.t('chart.stepStart')
                          : v == 50
                              ? s.t('chart.footInAir')
                              : v == 100
                                  ? s.t('chart.stepEnd')
                                  : '';
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(t, style: small),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        ChartLegend(items: [
          LegendItem(s.t('common.left'), AppColors.leftLeg),
          LegendItem(s.t('common.right'), AppColors.rightLeg),
          if (hasBand)
            LegendItem(bandLabel ?? s.t('common.normalRange'), bandColor, isArea: true),
          if (hasShade && shadeLabel != null)
            LegendItem(shadeLabel!, AppColors.success.withValues(alpha: 0.3),
                isArea: true),
        ]),
      ],
    );
  }
}
