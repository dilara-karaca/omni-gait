import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/analysis/gait_reference.dart';
import '../../data/analysis/insights.dart';
import '../../data/models/gait_session.dart';
import '../../l10n/s.dart';
import '../../shared/charts/arm_swing_chart.dart';
import '../../shared/charts/foot_heatmap.dart';
import '../../shared/charts/freeze_timeline.dart';
import '../../shared/charts/gait_cycle_chart.dart';
import '../../shared/charts/initial_contact_bar.dart';
import '../../shared/charts/level_gauge.dart';
import '../../shared/charts/stride_time_chart.dart';
import '../../shared/widgets/change_badge.dart';
import '../../shared/widgets/chart_legend.dart';
import '../../shared/widgets/score_ring.dart';
import '../../shared/widgets/section_card.dart';
import '../../shared/widgets/stat_box.dart';
import 'section_info.dart';

/// Tek bir ölçümün tam raporu. Her bölüm bir sensör grubunun verisini gösterir.
/// Sıra, Parkinson'da önem sırasıdır: donma, yürüme, dönüş, adım düzeni, kollar...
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
    // İlaç durumu farklıysa (etkisinde / etkisi geçmiş) karşılaştırma yapılmaz.
    final p = (previous != null && previous!.medState == s.medState) ? previous : null;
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
          _FreezeSection(session: s, previous: p),
          gap,
          _WalkingSection(session: s, previous: p),
          gap,
          _TurningSection(session: s, previous: p),
          gap,
          _RhythmSection(session: s, previous: p),
          gap,
          _ArmsSection(session: s, previous: p),
          gap,
          _ClearanceSection(session: s, previous: p),
          gap,
          _PostureSection(session: s, previous: p),
          gap,
          _FootSection(session: s, previous: p),
          gap,
          _SymmetrySection(session: s),
          gap,
          _MuscleSection(session: s),
          gap,
          _VitalsSection(session: s),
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
                        '${Insights.medCondition(t, session)}\n'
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

class _FreezeSection extends StatelessWidget {
  const _FreezeSection({required this.session, required this.previous});
  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final f = session.freezing;
    final p = previous;
    return SectionCard(
      title: t.t('session.freezing'),
      icon: Icons.pan_tool_outlined,
      sensor: 'IMU · FSR',
      info: t.t(SectionInfo.freezing),
      summary: f.count == 0
          ? t.t('session.freezeNone')
          : t.t('session.freezeSummary', {'n': f.count, 's': t.num1(f.totalSeconds)}),
      child: Column(
        children: [
          FreezeTimeline(timeline: f.timeline),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: StatBox(
                  label: t.t('session.freezeCount'),
                  value: '${f.count}',
                  badge: p == null
                      ? null
                      : ChangeBadge(
                          delta: (f.count - p.freezing.count).toDouble(),
                          higherIsBetter: false,
                        ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(
                  label: t.t('session.freezeTotal'),
                  value: t.num1(f.totalSeconds),
                  unit: t.t('common.seconds'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(
                  label: t.t('session.freezeTurn'),
                  value: '${f.duringTurn}',
                ),
              ),
            ],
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
              label: t.t('session.strideLength'),
              value: '${(sp.strideLengthM * 100).round()}',
              unit: t.t('unit.cm'),
              badge: p == null
                  ? null
                  : ChangeBadge(
                      delta: (sp.strideLengthM - p.spatio.strideLengthM) * 100,
                      suffix: ' ${t.t('unit.cm')}',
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
        ],
      ),
    );
  }
}

class _TurningSection extends StatelessWidget {
  const _TurningSection({required this.session, required this.previous});
  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final tr = session.turning;
    final p = previous;
    return SectionCard(
      title: t.t('session.turning'),
      icon: Icons.u_turn_left,
      sensor: 'IMU',
      info: t.t(SectionInfo.turning),
      summary: t.t('session.turnSummary',
          {'s': t.num1(tr.durationS), 'n': tr.steps.round()}),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: StatBox(
              label: t.t('session.turnTime'),
              value: t.num1(tr.durationS),
              unit: t.t('common.seconds'),
              badge: p == null
                  ? null
                  : ChangeBadge(
                      delta: tr.durationS - p.turning.durationS,
                      fractionDigits: 1,
                      threshold: 0.1,
                      higherIsBetter: false,
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatBox(
              label: t.t('session.turnSteps'),
              value: '${tr.steps.round()}',
              badge: p == null
                  ? null
                  : ChangeBadge(
                      delta: (tr.steps.round() - p.turning.steps.round()).toDouble(),
                      higherIsBetter: false,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RhythmSection extends StatelessWidget {
  const _RhythmSection({required this.session, required this.previous});
  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final sp = session.spatio;
    final p = previous;
    return SectionCard(
      title: t.t('session.rhythm'),
      icon: Icons.graphic_eq,
      sensor: 'IMU · FSR',
      info: t.t(SectionInfo.rhythm),
      summary: t.t('session.rhythmSummary', {
        'p': t.pct1(sp.strideTimeCvPct),
        'n': t.pct1(GaitReference.strideCvPct),
      }),
      child: Column(
        children: [
          StrideTimeChart(
            strideTimesS: session.strideTimesS,
            healthyCvPct: GaitReference.strideCvPct,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: StatBox(
                  label: t.t('session.variability'),
                  value: t.pct1(sp.strideTimeCvPct),
                  badge: p == null
                      ? null
                      : ChangeBadge(
                          delta: sp.strideTimeCvPct - p.spatio.strideTimeCvPct,
                          fractionDigits: 1,
                          threshold: 0.1,
                          suffix: t.t('common.points'),
                          higherIsBetter: false,
                        ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(
                  label: t.t('session.doubleSupport'),
                  value: t.pct(sp.doubleSupportPct),
                  badge: p == null
                      ? null
                      : ChangeBadge(
                          delta: sp.doubleSupportPct - p.spatio.doubleSupportPct,
                          suffix: t.t('common.points'),
                          higherIsBetter: false,
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArmsSection extends StatelessWidget {
  const _ArmsSection({required this.session, required this.previous});
  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final a = session.arms;
    final p = previous;
    String deg(double v) => '${v.round()}°';
    return SectionCard(
      title: t.t('session.arms'),
      icon: Icons.back_hand_outlined,
      sensor: 'IMU',
      info: t.t(SectionInfo.arms),
      summary: t.t('session.armsSummary', {
        'l': deg(a.left.amplitudeDeg),
        'r': deg(a.right.amplitudeDeg),
        'd': t.pct(session.armAsymmetryPct),
      }),
      child: Column(
        children: [
          ArmSwingChart(arms: a),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: StatBox(
                  label: t.t('common.left'),
                  value: deg(a.left.amplitudeDeg),
                  badge: p == null
                      ? null
                      : ChangeBadge(
                          delta: a.left.amplitudeDeg - p.arms.left.amplitudeDeg,
                          suffix: '°',
                        ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(
                  label: t.t('common.right'),
                  value: deg(a.right.amplitudeDeg),
                  badge: p == null
                      ? null
                      : ChangeBadge(
                          delta: a.right.amplitudeDeg - p.arms.right.amplitudeDeg,
                          suffix: '°',
                        ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatBox(
                  label: t.t('session.armDiff'),
                  value: t.pct(session.armAsymmetryPct),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClearanceSection extends StatelessWidget {
  const _ClearanceSection({required this.session, required this.previous});
  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final c = session.clearance;
    final p = previous;
    String cm(double v) => '${t.num1(v)} ${t.t('unit.cm')}';
    return SectionCard(
      title: t.t('session.clearance'),
      icon: Icons.height,
      sensor: 'ToF',
      info: t.t(SectionInfo.clearance),
      summary: t.t('session.clearanceSummary', {'l': cm(c.left), 'r': cm(c.right)}),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: StatBox(
              label: t.t('common.left'),
              value: t.num1(c.left),
              unit: t.t('unit.cm'),
              badge: p == null
                  ? null
                  : ChangeBadge(
                      delta: c.left - p.clearance.left,
                      fractionDigits: 1,
                      threshold: 0.1,
                      suffix: ' ${t.t('unit.cm')}',
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatBox(
              label: t.t('common.right'),
              value: t.num1(c.right),
              unit: t.t('unit.cm'),
              badge: p == null
                  ? null
                  : ChangeBadge(
                      delta: c.right - p.clearance.right,
                      fractionDigits: 1,
                      threshold: 0.1,
                      suffix: ' ${t.t('unit.cm')}',
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PostureSection extends StatelessWidget {
  const _PostureSection({required this.session, required this.previous});
  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final tr = session.trunk;
    final p = previous;
    return SectionCard(
      title: t.t('session.posture'),
      icon: Icons.accessibility_new,
      sensor: 'IMU',
      info: t.t(SectionInfo.posture),
      summary: t.t('session.postureSummary', {'d': '${tr.forwardLeanDeg.round()}°'}),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: StatBox(
              label: t.t('session.forwardLean'),
              value: '${tr.forwardLeanDeg.round()}°',
              badge: p == null
                  ? null
                  : ChangeBadge(
                      delta: tr.forwardLeanDeg - p.trunk.forwardLeanDeg,
                      suffix: '°',
                      higherIsBetter: false,
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatBox(
              label: t.t('session.sideLean'),
              value: '${tr.sideLeanDeg.round()}°',
            ),
          ),
        ],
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
      Widget cell(String text, {TextAlign align = TextAlign.end, bool bold = false}) =>
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Text(text,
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

    /// İki değer arasındaki farkın büyük olana oranı (%).
    String rel(double a, double b) {
      final hi = a > b ? a : b;
      return pct(hi == 0 ? 0 : (a - b).abs() / hi * 100);
    }

    final sp = s.spatio;
    return SectionCard(
      title: t.t('session.symmetry'),
      icon: Icons.compare_arrows,
      sensor: 'FSR · IMU · ToF',
      info: t.t(SectionInfo.symmetry),
      summary: t.t('session.symmetrySummary', {'p': t.pct(sp.stepTimeSymmetryPct)}),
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
              '${t.dec(sp.stepTimeLeftS, 2)} ${t.t('common.seconds')}',
              '${t.dec(sp.stepTimeRightS, 2)} ${t.t('common.seconds')}',
              rel(sp.stepTimeLeftS, sp.stepTimeRightS)),
          row(t.t('session.armSwing'), '${s.arms.left.amplitudeDeg.round()}°',
              '${s.arms.right.amplitudeDeg.round()}°', pct(s.armAsymmetryPct)),
          row(t.t('session.footLift'), '${t.num1(s.clearance.left)} ${t.t('unit.cm')}',
              '${t.num1(s.clearance.right)} ${t.t('unit.cm')}',
              rel(s.clearance.left, s.clearance.right)),
          row(t.t('session.heelContact'), pct(s.foot.left.heelContactPct),
              pct(s.foot.right.heelContactPct),
              pct((s.foot.left.heelContactPct - s.foot.right.heelContactPct).abs())),
          row(t.t('session.loadShare'), pct(s.foot.left.loadSharePct),
              pct(s.foot.right.loadSharePct),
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
    final stiff =
        m.left.level == ActivityLevel.high || m.right.level == ActivityLevel.high;

    return SectionCard(
      title: t.t('session.muscle'),
      icon: Icons.monitor_heart_outlined,
      sensor: 'EMG',
      info: t.t(SectionInfo.muscle),
      summary: stiff ? t.t('session.muscleStiff') : t.t('session.muscleOk'),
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
            shadeFrom: 25,
            shadeTo: 55,
            shadeLabel: t.t('chart.muscleShade'),
            height: 150,
          ),
        ],
      ),
    );
  }
}

class _VitalsSection extends StatelessWidget {
  const _VitalsSection({required this.session});
  final GaitSession session;

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final v = session.vitals;
    final lowO2 = v.spo2AfterPct < SessionDetailScreen.spo2AlertPct;

    return SectionCard(
      title: t.t('session.vitals'),
      icon: Icons.favorite_border,
      sensor: 'SpO2',
      info: t.t(SectionInfo.vitals),
      child: Row(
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
    );
  }
}
