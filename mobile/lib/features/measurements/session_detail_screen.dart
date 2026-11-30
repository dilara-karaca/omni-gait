import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/analysis/gait_metrics.dart';
import '../../data/analysis/insights.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/gait_session.dart';
import '../../shared/charts/foot_heatmap.dart';
import '../../shared/charts/gait_cycle_chart.dart';
import '../../shared/charts/initial_contact_bar.dart';
import '../../shared/charts/level_gauge.dart';
import '../../shared/utils/date_format.dart';
import '../../shared/utils/number_format.dart';
import '../../shared/widgets/change_badge.dart';
import '../../shared/widgets/chart_legend.dart';
import '../../shared/widgets/score_ring.dart';
import '../../shared/widgets/section_card.dart';
import '../../shared/widgets/stat_box.dart';
import 'section_info.dart';

/// Tek bir ölçümün detayı. Her bölüm bir sensör grubunun verisini gösterir.
class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({super.key, required this.session, this.previous});

  final GaitSession session;
  final GaitSession? previous;

  /// SpO2 bu değerin altına düşerse acil uyarı gösterilir.
  static const spo2AlertPct = 92;

  @override
  Widget build(BuildContext context) {
    final s = session;
    // Ortezli/ortezsiz farklıysa karşılaştırma yapılmaz.
    final p = (previous != null && previous!.withOrthosis == s.withOrthosis)
        ? previous
        : null;
    const gap = SizedBox(height: 12);

    return Scaffold(
      appBar: AppBar(title: Text('${formatDayMonth(s.date)} · Ölçüm')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (s.vitals.spo2AfterPct < spo2AlertPct) ...[
            _AlertBanner(spo2: s.vitals.spo2AfterPct),
            gap,
          ],
          _SummaryCard(session: s, previous: previous, comparable: p),
          gap,
          _FootSection(session: s, previous: p),
          gap,
          _KneeSection(session: s, previous: p),
          gap,
          _HipSection(session: s, previous: p),
          gap,
          _SymmetrySection(session: s),
          gap,
          _MuscleSection(session: s),
          gap,
          _WalkingSection(session: s, previous: p),
          gap,
          _ScissorSection(session: s, previous: p),
          gap,
          _VitalsSection(session: s, previous: p),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _AlertBanner extends StatelessWidget {
  const _AlertBanner({required this.spo2});
  final int spo2;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.danger),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Yürüyüşten sonra oksijen değeri %$spo2 ölçüldü. '
              'Doktorunuza danışın.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.session,
    required this.previous,
    required this.comparable,
  });

  final GaitSession session;
  final GaitSession? previous;
  final GaitSession? comparable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final c = comparable;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ScoreRing(score: session.score, size: 92),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Yürüyüş skoru',
                          style: theme.textTheme.labelLarge?.copyWith(color: muted)),
                      const SizedBox(height: 4),
                      Text(
                        '${session.withOrthosis ? 'Ortezli' : 'Ortezsiz'} ölçüm · '
                        '${session.usedSteps} adım',
                        style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      ),
                      const SizedBox(height: 8),
                      if (c != null)
                        ChangeBadge(
                          delta: (session.score - c.score).toDouble(),
                          label: 'önceki ölçüme göre',
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                Insights.homeHeadline(session, previous),
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FootSection extends StatelessWidget {
  const _FootSection({required this.session, required this.previous});
  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final f = session.foot;
    final p = previous;
    final weaker = f.left.heelContactPct <= f.right.heelContactPct ? 'sol' : 'sağ';

    return SectionCard(
      title: 'Ayak basışı',
      icon: Icons.do_not_step,
      sensor: 'FSR',
      info: SectionInfo.foot,
      summary: 'Adımların sol ayakta %${f.left.heelContactPct.round()}, sağ ayakta '
          '%${f.right.heelContactPct.round()} kadarında topuk yere değdi. '
          'Parmak ucuna basma daha çok $weaker ayakta.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FootHeatmap(
            leftPressure: f.left.sensorPressure,
            rightPressure: f.right.sensorPressure,
            leftLabel: 'Topuk %${f.left.heelContactPct.round()}',
            rightLabel: 'Topuk %${f.right.heelContactPct.round()}',
          ),
          if (p != null) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ChangeBadge(
                  delta: f.left.heelContactPct - p.foot.left.heelContactPct,
                  suffix: ' puan',
                  label: 'sol',
                ),
                ChangeBadge(
                  delta: f.right.heelContactPct - p.foot.right.heelContactPct,
                  suffix: ' puan',
                  label: 'sağ',
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text('Ayak yere ilk nasıl değdi?',
              style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          InitialContactBar(label: 'Sol', share: f.left.initialContactShare),
          const SizedBox(height: 6),
          InitialContactBar(label: 'Sağ', share: f.right.initialContactShare),
          const SizedBox(height: 8),
          ChartLegend(items: [
            for (final e in InitialContactBar.legend.entries)
              LegendItem(e.key, e.value, isArea: true),
          ]),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatBox(
                  label: 'İç kenar yükü (sol)',
                  value: '%${f.left.medialLoadPct.round()}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(
                  label: 'İç kenar yükü (sağ)',
                  value: '%${f.right.medialLoadPct.round()}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KneeSection extends StatelessWidget {
  const _KneeSection({required this.session, required this.previous});
  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final k = session.knee;
    final p = previous;
    final normal = List<double>.generate(101, (i) => MockData.normalKnee(i.toDouble()));
    final midL = GaitMetrics.midStance(k.left);
    final midR = GaitMetrics.midStance(k.right);
    final normalMid = GaitMetrics.midStance(normal);
    final bent = (midL + midR) / 2 - normalMid > 8;

    return SectionCard(
      title: 'Diz bükülmesi',
      icon: Icons.accessibility_new,
      sensor: 'IMU',
      info: SectionInfo.knee,
      summary: bent
          ? 'Ayak yerdeyken diz normalden daha bükük duruyor.'
          : 'Ayak yerdeyken diz bükülmesi normale yakın.',
      child: Column(
        children: [
          GaitCycleChart(
            left: k.left,
            right: k.right,
            minY: -10,
            maxY: 80,
            bandLower: [for (final v in normal) v - 6],
            bandUpper: [for (final v in normal) v + 6],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatBox(
                  label: 'Basarken (sol / sağ)',
                  value: '${midL.round()}° / ${midR.round()}°',
                  badge: p == null
                      ? null
                      : ChangeBadge(
                          delta: (midL + midR) / 2 -
                              (GaitMetrics.midStance(p.knee.left) +
                                      GaitMetrics.midStance(p.knee.right)) /
                                  2,
                          suffix: '°',
                          higherIsBetter: false,
                        ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(
                  label: 'Ayak havadayken en çok',
                  value: '${GaitMetrics.peakSwing(k.left).round()}° / '
                      '${GaitMetrics.peakSwing(k.right).round()}°',
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Sağlıklı çocuklarda yaklaşık: basarken ${normalMid.round()}°, '
              'havadayken ${GaitMetrics.peakSwing(normal).round()}°',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _HipSection extends StatelessWidget {
  const _HipSection({required this.session, required this.previous});
  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final h = session.hip;
    final p = previous;
    final normal = List<double>.generate(101, (i) => MockData.normalHip(i.toDouble()));

    return SectionCard(
      title: 'Kalça ve pelvis',
      icon: Icons.airline_seat_legroom_normal,
      sensor: 'IMU',
      info: SectionInfo.hip,
      child: Column(
        children: [
          GaitCycleChart(
            left: h.left,
            right: h.right,
            minY: -20,
            maxY: 60,
            bandLower: [for (final v in normal) v - 6],
            bandUpper: [for (final v in normal) v + 6],
            height: 170,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatBox(
                  label: 'Pelvisin öne eğimi',
                  value: '${session.pelvis.anteriorTiltDeg.round()}°',
                  badge: p == null
                      ? null
                      : ChangeBadge(
                          delta: session.pelvis.anteriorTiltDeg -
                              p.pelvis.anteriorTiltDeg,
                          suffix: '°',
                          higherIsBetter: false,
                        ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(
                  label: 'Pelvisin yana yatması',
                  value: '${session.pelvis.obliquityRangeDeg.round()}°',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SymmetrySection extends StatelessWidget {
  const _SymmetrySection({required this.session});
  final GaitSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final s = session;

    TableRow row(String name, String l, String r, String diff, {bool header = false}) {
      final style = header
          ? theme.textTheme.labelMedium?.copyWith(color: muted)
          : theme.textTheme.bodyMedium;
      Widget cell(String t, {TextAlign align = TextAlign.end, bool bold = false}) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Text(t,
                textAlign: align,
                style: bold ? style?.copyWith(fontWeight: FontWeight.w700) : style),
          );
      return TableRow(
        decoration: header
            ? null
            : BoxDecoration(
                border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
              ),
        children: [
          cell(name, align: TextAlign.start),
          cell(l),
          cell(r),
          cell(diff, bold: !header),
        ],
      );
    }

    String pct(double v) => '%${v.round()}';
    final stepDiff = (s.spatio.stepTimeLeftS - s.spatio.stepTimeRightS).abs() /
        ((s.spatio.stepTimeLeftS + s.spatio.stepTimeRightS) / 2) *
        100;

    return SectionCard(
      title: 'Sağ ve sol',
      icon: Icons.compare_arrows,
      sensor: 'FSR · IMU',
      info: SectionInfo.symmetry,
      summary: 'Adım süresi dengesi %${s.spatio.stepTimeSymmetryPct.round()}.',
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(1.6),
          1: FlexColumnWidth(1),
          2: FlexColumnWidth(1),
          3: FlexColumnWidth(1),
        },
        children: [
          row('', 'Sol', 'Sağ', 'Fark', header: true),
          row('Adım süresi', '${fmtNum(s.spatio.stepTimeLeftS, 2)} sn',
              '${fmtNum(s.spatio.stepTimeRightS, 2)} sn', pct(stepDiff)),
          row('Topuk teması', pct(s.foot.left.heelContactPct),
              pct(s.foot.right.heelContactPct),
              pct((s.foot.left.heelContactPct - s.foot.right.heelContactPct).abs())),
          row('Yük payı', pct(s.foot.left.loadSharePct), pct(s.foot.right.loadSharePct),
              pct((s.foot.left.loadSharePct - s.foot.right.loadSharePct).abs())),
        ],
      ),
    );
  }
}

class _MuscleSection extends StatelessWidget {
  const _MuscleSection({required this.session});
  final GaitSession session;

  @override
  Widget build(BuildContext context) {
    final m = session.calfMuscle;
    final early = m.left.earlyActivation || m.right.earlyActivation;

    return SectionCard(
      title: 'Baldır kası',
      icon: Icons.monitor_heart_outlined,
      sensor: 'EMG',
      info: SectionInfo.muscle,
      summary: early
          ? 'Baldır kası, ayak yere ilk değerken de çalışıyor. Bu, parmak ucuna '
              'basmayla ilişkili olabilir.'
          : 'Baldır kası, adımın beklenen bölümünde çalışıyor.',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: LevelGauge(label: 'Sol', level: m.left.level)),
              const SizedBox(width: 16),
              Expanded(child: LevelGauge(label: 'Sağ', level: m.right.level)),
            ],
          ),
          const SizedBox(height: 16),
          GaitCycleChart(
            left: m.left.envelopePct,
            right: m.right.envelopePct,
            minY: 0,
            maxY: 120,
            yInterval: 40,
            yUnit: '',
            shadeFrom: 15,
            shadeTo: 55,
            shadeLabel: 'Kasın normalde çalıştığı bölüm',
            height: 150,
          ),
        ],
      ),
    );
  }
}

class _WalkingSection extends StatelessWidget {
  const _WalkingSection({required this.session, required this.previous});
  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final sp = session.spatio;
    final p = previous;
    return SectionCard(
      title: 'Yürüme',
      icon: Icons.directions_walk,
      sensor: 'IMU · FSR',
      info: SectionInfo.walking,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: StatBox(
              label: 'Hız',
              value: fmtNum(sp.speedMps, 2),
              unit: 'm/sn',
              badge: p == null
                  ? null
                  : ChangeBadge(
                      delta: sp.speedMps - p.spatio.speedMps,
                      fractionDigits: 2,
                      threshold: 0.01,
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatBox(
              label: 'Adım sıklığı',
              value: '${sp.cadenceSpm.round()}',
              unit: 'adım/dk',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatBox(
              label: 'Adım uzunluğu',
              value: '${(sp.stepLengthM * 100).round()}',
              unit: 'cm',
            ),
          ),
        ],
      ),
    );
  }
}

class _ScissorSection extends StatelessWidget {
  const _ScissorSection({required this.session, required this.previous});
  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final sc = session.scissor;
    final p = previous;
    return SectionCard(
      title: 'Bacakların çaprazlanması',
      icon: Icons.swap_horiz,
      sensor: 'ToF',
      info: SectionInfo.scissor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: StatBox(
              label: 'Çaprazlanan adım',
              value: '${sc.events}',
              unit: '/ ${session.usedSteps}',
              badge: p == null
                  ? null
                  : ChangeBadge(
                      delta: (sc.events - p.scissor.events).toDouble(),
                      higherIsBetter: false,
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatBox(
              label: 'En yakın mesafe',
              value: fmtNum(sc.minAnkleDistanceCm),
              unit: 'cm',
            ),
          ),
        ],
      ),
    );
  }
}

class _VitalsSection extends StatelessWidget {
  const _VitalsSection({required this.session, required this.previous});
  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final v = session.vitals;
    final p = previous;
    final lowO2 = v.spo2AfterPct < SessionDetailScreen.spo2AlertPct;

    return SectionCard(
      title: 'Nabız ve oksijen',
      icon: Icons.favorite_border,
      sensor: 'SpO2',
      info: SectionInfo.vitals,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: StatBox(
                  label: 'Nabız (önce → sonra)',
                  value: '${v.hrRestBpm} → ${v.hrWalkBpm}',
                  unit: 'atım/dk',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(
                  label: 'Oksijen (önce → sonra)',
                  value: '%${v.spo2RestPct} → %${v.spo2AfterPct}',
                  valueColor: lowO2 ? AppColors.danger : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          StatBox(
            label: 'Yorulma değeri (düşük olması iyi)',
            value: fmtNum(session.physiologicalCostIndex, 2),
            unit: 'atım/metre',
            badge: p == null
                ? null
                : ChangeBadge(
                    delta: session.physiologicalCostIndex - p.physiologicalCostIndex,
                    fractionDigits: 2,
                    threshold: 0.01,
                    higherIsBetter: false,
                  ),
          ),
        ],
      ),
    );
  }
}
