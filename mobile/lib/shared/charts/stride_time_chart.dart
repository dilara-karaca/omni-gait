import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/s.dart';
import '../widgets/chart_legend.dart';

/// Her adımın süresi bir nokta olarak. Düzenli yürüyüşte noktalar ortalama
/// çizgisinin hemen etrafında toplanır; gri bant sağlıklı yürüyüşteki dağılımdır.
class StrideTimeChart extends StatelessWidget {
  const StrideTimeChart({
    super.key,
    required this.strideTimesS,
    required this.healthyCvPct,
    this.height = 180,
  });

  final List<double> strideTimesS;

  /// Sağlıklı yürüyüşteki değişkenlik (%); bant ortalama ± bu kadar çizilir.
  final double healthyCvPct;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final small = theme.textTheme.labelSmall?.copyWith(color: muted);
    final bandColor = theme.colorScheme.onSurface.withValues(alpha: 0.10);

    if (strideTimesS.isEmpty) return SizedBox(height: height);
    final mean = strideTimesS.reduce((a, b) => a + b) / strideTimesS.length;
    final band = mean * healthyCvPct / 100;
    final lo = strideTimesS.reduce(math.min);
    final hi = strideTimesS.reduce(math.max);
    final pad = math.max(band * 2, (hi - lo) * 0.3);
    final minY = math.min(lo, mean - band) - pad;
    final maxY = math.max(hi, mean + band) + pad;
    final n = strideTimesS.length;

    List<FlSpot> flat(double y) => [FlSpot(1, y), FlSpot(n.toDouble(), y)];
    LineChartBarData edge(double y) => LineChartBarData(
          spots: flat(y),
          color: Colors.transparent,
          barWidth: 0,
          dotData: const FlDotData(show: false),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: height,
          child: LineChart(
            LineChartData(
              minX: 1,
              maxX: n.toDouble(),
              minY: minY,
              maxY: maxY,
              lineTouchData: const LineTouchData(enabled: false),
              borderData: FlBorderData(show: false),
              gridData: const FlGridData(show: false),
              lineBarsData: [
                edge(mean - band),
                edge(mean + band),
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < n; i++) FlSpot((i + 1).toDouble(), strideTimesS[i]),
                  ],
                  color: AppColors.primary.withValues(alpha: 0.35),
                  barWidth: 1,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                      radius: 3.5,
                      color: AppColors.primary,
                      strokeWidth: 0,
                    ),
                  ),
                ),
              ],
              betweenBarsData: [BetweenBarsData(fromIndex: 0, toIndex: 1, color: bandColor)],
              extraLinesData: ExtraLinesData(horizontalLines: [
                HorizontalLine(
                  y: mean,
                  color: AppColors.primary,
                  strokeWidth: 1.2,
                  dashArray: [5, 4],
                ),
              ]),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 44,
                    interval: (maxY - minY) / 2,
                    getTitlesWidget: (v, _) => Text(
                      '${s.dec(v, 2)} ${s.t('common.seconds')}',
                      style: small,
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    interval: 1,
                    getTitlesWidget: (v, _) {
                      final i = v.round();
                      if ((v - i).abs() > 0.01 || (i != 1 && i != n)) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('$i. ${s.t('chart.stepNo')}', style: small),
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
          LegendItem(s.t('chart.stepNo'), AppColors.primary),
          LegendItem(s.t('chart.average'), AppColors.primary.withValues(alpha: 0.6)),
          LegendItem(s.t('chart.normalBand'), bandColor, isArea: true),
        ]),
      ],
    );
  }
}
