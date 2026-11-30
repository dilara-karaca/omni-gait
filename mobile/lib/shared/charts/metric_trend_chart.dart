import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/analysis/metric_catalog.dart';
import '../../data/models/gait_session.dart';
import '../../l10n/s.dart';

/// Tek bir sonucun ölçümden ölçüme seyri + doktorun hedef çizgisi.
class MetricTrendChart extends StatelessWidget {
  const MetricTrendChart({
    super.key,
    required this.def,
    required this.sessions,
    this.height = 200,
  });

  final MetricDef def;
  final List<GaitSession> sessions; // eskiden yeniye
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final small = theme.textTheme.labelSmall?.copyWith(color: muted);

    final spots = [
      for (var i = 0; i < sessions.length; i++)
        FlSpot(i.toDouble(), def.extract(sessions[i]).clamp(def.axisMin, def.axisMax).toDouble()),
    ];

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (sessions.length - 1).toDouble(),
          minY: def.axisMin,
          maxY: def.axisMax,
          lineTouchData: const LineTouchData(enabled: false),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: def.axisStep,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: theme.colorScheme.outlineVariant, strokeWidth: 1),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: false,
              color: AppColors.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                  radius: 4.5,
                  color: def.statusOf(def.extract(sessions[index])) ==
                          MetricStatus.onTarget
                      ? AppColors.success
                      : AppColors.warning,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                ),
              ),
            ),
          ],
          extraLinesData: ExtraLinesData(horizontalLines: [
            HorizontalLine(
              y: def.target,
              color: AppColors.success,
              strokeWidth: 1.5,
              dashArray: [6, 4],
              label: HorizontalLineLabel(
                show: true,
                alignment: def.higherIsBetter ? Alignment.topLeft : Alignment.bottomLeft,
                style: small?.copyWith(
                    color: AppColors.success, fontWeight: FontWeight.w700),
                labelResolver: (_) => s.t('chart.target'),
              ),
            ),
          ]),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 52,
                interval: def.axisStep,
                getTitlesWidget: (v, _) => Text(
                  def.format(s, v),
                  style: small,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: 1,
                getTitlesWidget: (v, _) {
                  final i = v.round();
                  if (i < 0 || i >= sessions.length || (v - i).abs() > 0.01) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(s.dayMonthShort(sessions[i].date), style: small),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
