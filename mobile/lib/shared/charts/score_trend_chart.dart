import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/gait_session.dart';
import '../../data/models/treatment_event.dart';
import '../../l10n/s.dart';

/// Yürüyüş skorunun zaman içindeki seyri.
/// [compact] modda eksen ve etiketler gizlenir (liste kartı için).
class ScoreTrendChart extends StatelessWidget {
  const ScoreTrendChart({
    super.key,
    required this.sessions,
    this.target,
    this.treatments = const [],
    this.compact = false,
    this.height = 200,
  });

  final List<GaitSession> sessions; // eskiden yeniye
  final int? target;
  final List<TreatmentEvent> treatments;
  final bool compact;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) return SizedBox(height: height);
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final small = theme.textTheme.labelSmall?.copyWith(color: muted);

    final start = sessions.first.date;
    double dx(DateTime d) => d.difference(start).inHours / 24;
    final lastX = dx(sessions.last.date);

    final scores = sessions.map((s) => s.score).toList();
    final lo = scores.reduce((a, b) => a < b ? a : b);
    final minY = ((lo - 10) / 10).floor() * 10.0;
    const maxY = 100.0;

    final spots = [for (final s in sessions) FlSpot(dx(s.date), s.score.toDouble())];
    final sessionXs = spots.map((e) => e.x.round()).toSet();

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: lastX == 0 ? 1 : lastX,
          minY: minY,
          maxY: maxY,
          lineTouchData: const LineTouchData(enabled: false),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: !compact,
            drawVerticalLine: false,
            horizontalInterval: 10,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: theme.colorScheme.outlineVariant, strokeWidth: 1),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.25,
              color: AppColors.primary,
              barWidth: compact ? 2.5 : 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: !compact),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary.withValues(alpha: 0.08),
              ),
            ),
          ],
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (target != null)
                HorizontalLine(
                  y: target!.toDouble(),
                  color: AppColors.success,
                  strokeWidth: 1.5,
                  dashArray: [6, 4],
                  label: HorizontalLineLabel(
                    show: !compact,
                    alignment: Alignment.topLeft,
                    style: small?.copyWith(
                        color: AppColors.success, fontWeight: FontWeight.w700),
                    labelResolver: (_) => s.t('chart.doctorTarget', {'t': target}),
                  ),
                ),
            ],
            verticalLines: [
              for (final t in treatments)
                if (dx(t.date) >= 0 && dx(t.date) <= lastX)
                  VerticalLine(
                    x: dx(t.date),
                    color: AppColors.warning,
                    strokeWidth: 1.2,
                    dashArray: [3, 3],
                    label: VerticalLineLabel(
                      show: !compact,
                      alignment: Alignment.topRight,
                      style: small?.copyWith(
                          color: AppColors.warning, fontWeight: FontWeight.w700),
                      labelResolver: (_) => s.t(t.titleKey),
                    ),
                  ),
            ],
          ),
          titlesData: FlTitlesData(
            show: !compact,
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 10,
                getTitlesWidget: (v, _) => Text('${v.round()}', style: small),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: 7,
                getTitlesWidget: (v, _) {
                  if (!sessionXs.contains(v.round())) return const SizedBox.shrink();
                  final d = start.add(Duration(days: v.round()));
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(s.dayMonthShort(d), style: small),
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
