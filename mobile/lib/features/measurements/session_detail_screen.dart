import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/analysis/gait_metrics.dart';
import '../../data/analysis/insights.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/gait_session.dart';
import '../../l10n/s.dart';
import '../../shared/charts/foot_heatmap.dart';
import '../../shared/charts/gait_cycle_chart.dart';
import '../../shared/charts/initial_contact_bar.dart';
import '../../shared/charts/level_gauge.dart';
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
    final t = S.of(context);
    final s = session;
    // Ortezli/ortezsiz farklıysa karşılaştırma yapılmaz.
    final p = (previous != null && previous!.withOrthosis == s.withOrthosis)
        ? previous
        : null;
    const gap = SizedBox(height: 12);

    return Scaffold(
      appBar: AppBar(title: Text(t.t('session.title', {'date': t.dayMonth(s.date)}))),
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
    final t = S.of(context);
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
              t.t('session.o2Alert', {'p': t.pct(spo2)}),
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
    final t = S.of(context);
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
                      Text(t.t('home.score'),
                          style: theme.textTheme.labelLarge?.copyWith(color: muted)),
                      const SizedBox(height: 4),
                      Text(
                        '${t.t(session.withOrthosis ? 'common.measuredWithOrthosis' : 'common.measuredWithoutOrthosis')} · '
                        '${t.t('common.steps', {'n': session.usedSteps})}',
                        style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      ),
                      const SizedBox(height: 8),
                      if (c != null)
                        ChangeBadge(
                          delta: (session.score - c.score).toDouble(),
                          label: t.t('session.vsPrevious'),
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
                Insights.homeHeadline(t, session, previous),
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
    final t = S.of(context);
    final theme = Theme.of(context);
    final f = session.foot;
    final p = previous;

    return SectionCard(
      title: t.t('session.foot'),
      icon: Icons.do_not_step,
      sensor: 'FSR',
      info: t.t(SectionInfo.foot),
      summary: t.t('session.footSummary',
          {'l': t.pct(f.left.heelContactPct), 'r': t.pct(f.right.heelContactPct)}),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FootHeatmap(
            leftPressure: f.left.sensorPressure,
            rightPressure: f.right.sensorPressure,
            leftLabel: t.t('heat.heel', {'p': t.pct(f.left.heelContactPct)}),
            rightLabel: t.t('heat.heel', {'p': t.pct(f.right.heelContactPct)}),
          ),
          if (p != null) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ChangeBadge(
                  delta: f.left.heelContactPct - p.foot.left.heelContactPct,
                  suffix: t.t('common.points'),
                  label: t.t('common.left'),
                ),
                ChangeBadge(
                  delta: f.right.heelContactPct - p.foot.right.heelContactPct,
                  suffix: t.t('common.points'),
                  label: t.t('common.right'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(t.t('detail.firstContact'),
              style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          InitialContactBar(label: t.t('common.left'), share: f.left.initialContactShare),
          const SizedBox(height: 6),
          InitialContactBar(label: t.t('common.right'), share: f.right.initialContactShare),
          const SizedBox(height: 8),
          ChartLegend(items: [
            for (final e in InitialContactBar.legend(t).entries)
              LegendItem(e.key, e.value, isArea: true),
          ]),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatBox(
                  label: t.t('session.medialLeft'),
                  value: t.pct(f.left.medialLoadPct),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(
                  label: t.t('session.medialRight'),
                  value: t.pct(f.right.medialLoadPct),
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
    final t = S.of(context);
    final k = session.knee;
    final p = previous;
    final normal = List<double>.generate(101, (i) => MockData.normalKnee(i.toDouble()));
    final midL = GaitMetrics.midStance(k.left);
    final midR = GaitMetrics.midStance(k.right);
    final normalMid = GaitMetrics.midStance(normal);
    final bent = (midL + midR) / 2 - normalMid > 8;

    return SectionCard(
      title: t.t('session.knee'),
      icon: Icons.accessibility_new,
      sensor: 'IMU',
      info: t.t(SectionInfo.knee),
      summary: bent
          ? t.t('session.kneeBent')
          : t.t('session.kneeOk'),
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
                  label: t.t('session.kneeStance'),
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
                  label: t.t('session.kneeSwing'),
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
              t.t('session.kneeNormal', {
                'a': '${normalMid.round()}°',
                'b': '${GaitMetrics.peakSwing(normal).round()}°',
              }),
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
    final t = S.of(context);
    final h = session.hip;
    final p = previous;
    final normal = List<double>.generate(101, (i) => MockData.normalHip(i.toDouble()));

    return SectionCard(
      title: t.t('session.hip'),
      icon: Icons.airline_seat_legroom_normal,
      sensor: 'IMU',
      info: t.t(SectionInfo.hip),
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
                  label: t.t('session.pelvisTilt'),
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
                  label: t.t('session.pelvisObl'),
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
    final t = S.of(context);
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

    String pct(double v) => t.pct(v);
    final stepDiff = (s.spatio.stepTimeLeftS - s.spatio.stepTimeRightS).abs() /
        ((s.spatio.stepTimeLeftS + s.spatio.stepTimeRightS) / 2) *
        100;

    return SectionCard(
      title: t.t('session.symmetry'),
      icon: Icons.compare_arrows,
      sensor: 'FSR · IMU',
      info: t.t(SectionInfo.symmetry),
      summary: t.t('session.symmetrySummary', {'p': t.pct(s.spatio.stepTimeSymmetryPct)}),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(1.6),
          1: FlexColumnWidth(1),
          2: FlexColumnWidth(1),
          3: FlexColumnWidth(1),
        },
        children: [
          row('', t.t('common.left'), t.t('common.right'), t.t('session.diff'), header: true),
          row(t.t('session.stepTime'),
              '${t.dec(s.spatio.stepTimeLeftS, 2)} ${t.t('common.seconds')}',
              '${t.dec(s.spatio.stepTimeRightS, 2)} ${t.t('common.seconds')}', pct(stepDiff)),
          row(t.t('session.heelContact'), pct(s.foot.left.heelContactPct),
              pct(s.foot.right.heelContactPct),
              pct((s.foot.left.heelContactPct - s.foot.right.heelContactPct).abs())),
          row(t.t('session.loadShare'), pct(s.foot.left.loadSharePct), pct(s.foot.right.loadSharePct),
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
    final t = S.of(context);
    final m = session.calfMuscle;
    final early = m.left.earlyActivation || m.right.earlyActivation;

    return SectionCard(
      title: t.t('session.muscle'),
      icon: Icons.monitor_heart_outlined,
      sensor: 'EMG',
      info: t.t(SectionInfo.muscle),
      summary: early
          ? t.t('session.muscleEarly')
          : t.t('session.muscleOk'),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: LevelGauge(label: t.t('common.left'), level: m.left.level)),
              const SizedBox(width: 16),
              Expanded(child: LevelGauge(label: t.t('common.right'), level: m.right.level)),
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
            shadeLabel: t.t('chart.muscleShade'),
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
    final t = S.of(context);
    final sp = session.spatio;
    final p = previous;
    return SectionCard(
      title: t.t('session.walking'),
      icon: Icons.directions_walk,
      sensor: 'IMU · FSR',
      info: t.t(SectionInfo.walking),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: StatBox(
              label: t.t('session.speed'),
              value: t.dec(sp.speedMps, 2),
              unit: t.t('unit.mps'),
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
              label: t.t('session.cadence'),
              value: '${sp.cadenceSpm.round()}',
              unit: t.t('unit.perMin'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatBox(
              label: t.t('session.stepLength'),
              value: '${(sp.stepLengthM * 100).round()}',
              unit: t.t('unit.cm'),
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
    final t = S.of(context);
    final sc = session.scissor;
    final p = previous;
    return SectionCard(
      title: t.t('session.scissor'),
      icon: Icons.swap_horiz,
      sensor: 'ToF',
      info: t.t(SectionInfo.scissor),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: StatBox(
              label: t.t('session.scissorSteps'),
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
              label: t.t('session.minDistance'),
              value: t.dec(sc.minAnkleDistanceCm),
              unit: t.t('unit.cm'),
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
    final t = S.of(context);
    final v = session.vitals;
    final p = previous;
    final lowO2 = v.spo2AfterPct < SessionDetailScreen.spo2AlertPct;

    return SectionCard(
      title: t.t('session.vitals'),
      icon: Icons.favorite_border,
      sensor: 'SpO2',
      info: t.t(SectionInfo.vitals),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: StatBox(
                  label: t.t('session.hr'),
                  value: '${v.hrRestBpm} → ${v.hrWalkBpm}',
                  unit: t.t('unit.bpm'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(
                  label: t.t('session.o2'),
                  value: '${t.pct(v.spo2RestPct)} → ${t.pct(v.spo2AfterPct)}',
                  valueColor: lowO2 ? AppColors.danger : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          StatBox(
            label: t.t('session.pci'),
            value: t.dec(session.physiologicalCostIndex, 2),
            unit: t.t('unit.beatsPerMeter'),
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
