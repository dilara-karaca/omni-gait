import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/analysis/metric_catalog.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/gait_session.dart';
import '../../shared/charts/foot_heatmap.dart';
import '../../shared/charts/gait_cycle_chart.dart';
import '../../shared/charts/initial_contact_bar.dart';
import '../../shared/charts/level_gauge.dart';
import '../../shared/charts/metric_trend_chart.dart';
import '../../shared/utils/date_format.dart';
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
    final muted = theme.colorScheme.onSurfaceVariant;
    final value = def.extract(session);
    final status = def.statusOf(value);
    final prev = MockData.previousOf(session);
    final upTo = MockData.sessions
        .where((s) => !s.date.isAfter(session.date))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(def.name)),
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
                  Text('${formatFullDate(session.date)} · '
                      '${session.withOrthosis ? 'Ortezli' : 'Ortezsiz'} ölçüm',
                      style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(def.format(value),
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
                  Text('Doktorunuzun hedefi: ${def.targetText}',
                      style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(MetricCatalog.sentence(def, session, prev),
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
            title: 'Bu ne anlama geliyor?',
            icon: Icons.help_outline,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(def.plain, style: theme.textTheme.bodyMedium?.copyWith(height: 1.45)),
                const SizedBox(height: 8),
                Text('Ölçen: ${def.sensor}',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Zaman içinde
          SectionCard(
            title: 'Zaman içinde',
            icon: Icons.show_chart,
            summary: upTo.length > 1
                ? 'Son ${upTo.length} ölçümdeki değerler. Kesikli yeşil çizgi doktorunuzun hedefi.'
                : 'Henüz tek ölçüm var. Sonraki ölçümlerle burada değişimi göreceksiniz.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (upTo.length > 1) MetricTrendChart(def: def, sessions: upTo),
                const SizedBox(height: 8),
                const ChartLegend(items: [
                  LegendItem('Hedefte', AppColors.success, isArea: true),
                  LegendItem('Takipte', AppColors.warning, isArea: true),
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
          Text(StatusIcon.labelOf(status),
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
    switch (def.graph) {
      case MetricGraph.foot:
        return SectionCard(
          title: 'Ayak nasıl basıyor?',
          icon: Icons.do_not_step,
          info: SectionInfo.foot,
          summary: 'Turuncu yerler ayağın en çok bastığı bölgelerdir. '
              'Topuğun turuncu olması iyidir.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FootHeatmap(
                leftPressure: s.foot.left.sensorPressure,
                rightPressure: s.foot.right.sensorPressure,
                leftLabel: 'Topuk %${s.foot.left.heelContactPct.round()}',
                rightLabel: 'Topuk %${s.foot.right.heelContactPct.round()}',
              ),
              const SizedBox(height: 16),
              Text('Ayak yere ilk nereyle değdi?',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              InitialContactBar(label: 'Sol', share: s.foot.left.initialContactShare),
              const SizedBox(height: 6),
              InitialContactBar(label: 'Sağ', share: s.foot.right.initialContactShare),
              const SizedBox(height: 8),
              ChartLegend(items: [
                for (final e in InitialContactBar.legend.entries)
                  LegendItem(e.key, e.value, isArea: true),
              ]),
            ],
          ),
        );
      case MetricGraph.knee:
        final normal =
            List<double>.generate(101, (i) => MockData.normalKnee(i.toDouble()));
        return SectionCard(
          title: 'Bir adımda diz',
          icon: Icons.accessibility_new,
          info: SectionInfo.knee,
          summary: 'Çizgiler gri alana ne kadar yakınsa diz o kadar normal hareket '
              'ediyor. Grafiğin ilk yarısında ayak yerde, ikinci yarısında havada.',
          child: GaitCycleChart(
            left: s.knee.left,
            right: s.knee.right,
            minY: -10,
            maxY: 80,
            bandLower: [for (final v in normal) v - 6],
            bandUpper: [for (final v in normal) v + 6],
          ),
        );
      case MetricGraph.hip:
        final normal =
            List<double>.generate(101, (i) => MockData.normalHip(i.toDouble()));
        return SectionCard(
          title: 'Bir adımda kalça',
          icon: Icons.airline_seat_legroom_normal,
          info: SectionInfo.hip,
          summary: 'Çizgiler gri alana ne kadar yakınsa kalça o kadar normal '
              'hareket ediyor.',
          child: GaitCycleChart(
            left: s.hip.left,
            right: s.hip.right,
            minY: -20,
            maxY: 60,
            bandLower: [for (final v in normal) v - 6],
            bandUpper: [for (final v in normal) v + 6],
          ),
        );
      case MetricGraph.muscle:
        return SectionCard(
          title: 'Baldır kası bir adımda',
          icon: Icons.monitor_heart_outlined,
          info: SectionInfo.muscle,
          summary: 'Yeşil alan kasın normalde çalıştığı bölümdür. Çizginin bu '
              'alanın dışında yükselmesi kasın erken kasıldığını gösterir.',
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: LevelGauge(label: 'Sol', level: s.calfMuscle.left.level)),
                  const SizedBox(width: 16),
                  Expanded(
                      child: LevelGauge(label: 'Sağ', level: s.calfMuscle.right.level)),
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
                shadeFrom: 15,
                shadeTo: 55,
                shadeLabel: 'Kasın normalde çalıştığı bölüm',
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
