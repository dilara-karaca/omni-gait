import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/analysis/gait_reference.dart';
import '../../data/analysis/insights.dart';
import '../../data/analysis/metric_catalog.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/gait_session.dart';
import '../../shared/charts/arm_swing_chart.dart';
import '../../shared/charts/foot_heatmap.dart';
import '../../shared/charts/freeze_timeline.dart';
import '../../shared/charts/gait_cycle_chart.dart';
import '../../shared/charts/initial_contact_bar.dart';
import '../../shared/charts/level_gauge.dart';
import '../../shared/charts/metric_trend_chart.dart';
import '../../shared/charts/stride_time_chart.dart';
import '../../l10n/s.dart';
import '../../shared/widgets/chart_legend.dart';
import '../../shared/widgets/section_card.dart';
import '../../shared/widgets/status_icon.dart';
import 'section_info.dart';

/// Tek bir sonucun sayfası: büyük sonuç, sade yorum, zaman içindeki grafik
/// ve (varsa) bu ölçümün ayrıntılı grafiği.
class MetricDetailScreen extends StatelessWidget {
  const MetricDetailScreen({super.key, required this.def, required this.session});

  final MetricDef def;
  final GaitSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final value = def.extract(session);
    final status = def.statusOf(value);
    final prev = MockData.previousOf(session);
    final upTo = MockData.sessions
        .where((x) => !x.date.isAfter(session.date))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(def.name(s))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Sonuç
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${s.fullDate(session.date)} · ${Insights.medCondition(s, session)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(def.format(s, value),
                            style: theme.textTheme.displaySmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 12),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _StatusChip(status: status),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(s.t('detail.doctorTarget', {'t': def.targetText(s)}),
                      style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(MetricCatalog.sentence(s, def, session, prev),
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Bu ne anlama geliyor?
          SectionCard(
            title: s.t('detail.whatMeans'),
            icon: Icons.help_outline,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(def.plain(s), style: theme.textTheme.bodyMedium?.copyWith(height: 1.45)),
                const SizedBox(height: 8),
                Text(s.t('detail.measuredBy', {'s': def.sensor(s)}),
                    style: theme.textTheme.bodySmall?.copyWith(color: muted)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Zaman içinde
          SectionCard(
            title: s.t('detail.overTime'),
            icon: Icons.show_chart,
            summary: upTo.length > 1
                ? s.t('detail.overTimeSummary', {'n': upTo.length})
                : s.t('detail.single'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (upTo.length > 1) MetricTrendChart(def: def, sessions: upTo),
                const SizedBox(height: 8),
                ChartLegend(items: [
                  LegendItem(s.t('common.onTarget'), AppColors.success, isArea: true),
                  LegendItem(s.t('common.watch'), AppColors.warning, isArea: true),
                ]),
              ],
            ),
          ),

          // Bu ölçümün ayrıntılı grafiği
          if (def.graph != MetricGraph.none) ...[
            const SizedBox(height: 12),
            _DetailGraph(def: def, session: session),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final MetricStatus status;

  @override
  Widget build(BuildContext context) {
    final c = StatusIcon.colorOf(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StatusIcon(status: status, size: 16),
          const SizedBox(width: 4),
          Text(StatusIcon.labelOf(S.of(context), status),
              style: TextStyle(color: c, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Sonucun ait olduğu ayrıntılı grafik. Sade bir cümleyle birlikte gösterilir;
/// uzun açıklama (i) butonunda.
class _DetailGraph extends StatelessWidget {
  const _DetailGraph({required this.def, required this.session});
  final MetricDef def;
  final GaitSession session;

  @override
  Widget build(BuildContext context) {
    final s = session;
    final t = S.of(context);
    switch (def.graph) {
      case MetricGraph.freeze:
        return SectionCard(
          title: t.t('detail.freezeTitle'),
          icon: Icons.pan_tool_outlined,
          info: t.t(SectionInfo.freezing),
          summary: t.t('detail.freezeSummary'),
          child: FreezeTimeline(timeline: s.freezing.timeline),
        );
      case MetricGraph.strides:
        return SectionCard(
          title: t.t('detail.stridesTitle'),
          icon: Icons.graphic_eq,
          info: t.t(SectionInfo.rhythm),
          summary: t.t('detail.stridesSummary'),
          child: StrideTimeChart(
            strideTimesS: s.strideTimesS,
            healthyCvPct: GaitReference.strideCvPct,
          ),
        );
      case MetricGraph.arms:
        return SectionCard(
          title: t.t('detail.armsTitle'),
          icon: Icons.back_hand_outlined,
          info: t.t(SectionInfo.arms),
          summary: t.t('detail.armsSummary'),
          child: ArmSwingChart(arms: s.arms),
        );
      case MetricGraph.foot:
        return SectionCard(
          title: t.t('detail.footTitle'),
          icon: Icons.do_not_step,
          info: t.t(SectionInfo.foot),
          summary: t.t('detail.footSummary'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FootHeatmap(
                leftPressure: s.foot.left.sensorPressure,
                rightPressure: s.foot.right.sensorPressure,
                leftLabel: t.t('heat.heel', {'p': t.pct(s.foot.left.heelContactPct)}),
                rightLabel: t.t('heat.heel', {'p': t.pct(s.foot.right.heelContactPct)}),
              ),
              const SizedBox(height: 16),
              Text(t.t('detail.firstContact'),
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              InitialContactBar(label: t.t('common.left'), share: s.foot.left.initialContactShare),
              const SizedBox(height: 6),
              InitialContactBar(label: t.t('common.right'), share: s.foot.right.initialContactShare),
              const SizedBox(height: 8),
              ChartLegend(items: [
                for (final e in InitialContactBar.legend(t).entries)
                  LegendItem(e.key, e.value, isArea: true),
              ]),
            ],
          ),
        );
      case MetricGraph.muscle:
        return SectionCard(
          title: t.t('detail.muscleTitle'),
          icon: Icons.monitor_heart_outlined,
          info: t.t(SectionInfo.muscle),
          summary: t.t('detail.muscleSummary'),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                      child: LevelGauge(
                          label: t.t('common.left'), level: s.calfMuscle.left.level)),
                  const SizedBox(width: 16),
                  Expanded(
                      child: LevelGauge(
                          label: t.t('common.right'), level: s.calfMuscle.right.level)),
                ],
              ),
              const SizedBox(height: 16),
              GaitCycleChart(
                left: s.calfMuscle.left.envelopePct,
                right: s.calfMuscle.right.envelopePct,
                minY: 0,
                maxY: 120,
                yInterval: 40,
                yUnit: '',
                shadeFrom: 25,
                shadeTo: 55,
                shadeLabel: t.t('chart.muscleShade'),
                height: 160,
              ),
            ],
          ),
        );
      case MetricGraph.none:
        return const SizedBox.shrink();
    }
  }
}
