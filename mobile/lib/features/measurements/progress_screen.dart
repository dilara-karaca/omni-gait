import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/analysis/gait_metrics.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/gait_session.dart';
import '../../l10n/s.dart';
import '../../shared/charts/score_trend_chart.dart';
import '../../shared/widgets/chart_legend.dart';
import '../../shared/widgets/section_card.dart';
import 'section_info.dart';
import '../../data/app_data.dart';

/// Gelişim: skorun zaman içindeki seyri ve seçilen iki ölçümün karşılaştırması.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late GaitSession _older = MockData.sessions.first;
  late GaitSession _newer = MockData.sessions.last;

  @override
  Widget build(BuildContext context) {
    final sessions = MockData.sessions;
    final theme = Theme.of(context);
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('meas.progress'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SectionCard(
            title: s.t('home.score'),
            icon: Icons.show_chart,
            info: s.t(SectionInfo.trend),
            summary: s.t('progress.summary',
                {'a': sessions.first.score, 'b': sessions.last.score}),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScoreTrendChart(
                  sessions: sessions,
                  target: AppData.plan.targets['score']?.round(),
                  treatments: AppData.plan.treatments,
                  height: 220,
                ),
                const SizedBox(height: 8),
                ChartLegend(items: [
                  LegendItem(s.t('progress.score'), AppColors.primary),
                  LegendItem(s.t('progress.target'), AppColors.success),
                  LegendItem(s.t('progress.treatment'), AppColors.warning),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: s.t('progress.compare'),
            icon: Icons.compare,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SessionPicker(
                        label: s.t('progress.older'),
                        value: _older,
                        sessions: sessions,
                        onChanged: (s) => setState(() => _older = s),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SessionPicker(
                        label: s.t('progress.newer'),
                        value: _newer,
                        sessions: sessions,
                        onChanged: (s) => setState(() => _newer = s),
                      ),
                    ),
                  ],
                ),
                if (_older.withOrthosis != _newer.withOrthosis) ...[
                  const SizedBox(height: 10),
                  Text(
                    s.t('progress.orthosisWarn'),
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.warning, fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: 12),
                _CompareTable(older: _older, newer: _newer),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionPicker extends StatelessWidget {
  const _SessionPicker({
    required this.label,
    required this.value,
    required this.sessions,
    required this.onChanged,
  });

  final String label;
  final GaitSession value;
  final List<GaitSession> sessions;
  final ValueChanged<GaitSession> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    return DropdownButtonFormField<GaitSession>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: [
        for (final x in sessions)
          DropdownMenuItem(value: x, child: Text(t.dayMonth(x.date))),
      ],
      onChanged: (x) {
        if (x != null) onChanged(x);
      },
    );
  }
}

class _CompareTable extends StatelessWidget {
  const _CompareTable({required this.older, required this.newer});
  final GaitSession older;
  final GaitSession newer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    double kneeMid(GaitSession x) =>
        (GaitMetrics.midStance(x.knee.left) + GaitMetrics.midStance(x.knee.right)) / 2;

    // ad, eski, yeni, değer farkı, yüksek olması iyi mi, gösterim
    final rows = <_Row>[
      _Row(s.t('metric.score.name'), older.score.toDouble(), newer.score.toDouble(), true,
          (v) => '${v.round()}'),
      _Row(s.t('metric.heel_left.name'), older.foot.left.heelContactPct,
          newer.foot.left.heelContactPct, true, (v) => s.pct(v)),
      _Row(s.t('metric.heel_right.name'), older.foot.right.heelContactPct,
          newer.foot.right.heelContactPct, true, (v) => s.pct(v)),
      _Row(s.t('metric.symmetry.name'), older.spatio.stepTimeSymmetryPct,
          newer.spatio.stepTimeSymmetryPct, true, (v) => s.pct(v)),
      _Row(s.t('metric.knee_stance.name'), kneeMid(older), kneeMid(newer), false,
          (v) => '${v.round()}°'),
      _Row(s.t('metric.speed.name'), older.spatio.speedMps, newer.spatio.speedMps, true,
          (v) => '${s.dec(v, 2)} ${s.t('unit.mps')}'),
      _Row(s.t('metric.pci.name'), older.physiologicalCostIndex,
          newer.physiologicalCostIndex, false, (v) => s.dec(v, 2)),
      _Row(s.t('metric.scissor.name'), older.scissor.events.toDouble(),
          newer.scissor.events.toDouble(), false, (v) => '${v.round()}'),
    ];

    Widget cell(String t, {TextAlign align = TextAlign.end, TextStyle? style}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Text(t, textAlign: align, style: style ?? theme.textTheme.bodyMedium),
        );

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.7),
        1: FlexColumnWidth(1.1),
        2: FlexColumnWidth(1.1),
        3: FixedColumnWidth(28),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(children: [
          cell('', align: TextAlign.start),
          cell(s.dayMonthShort(older.date),
              style: theme.textTheme.labelMedium?.copyWith(color: muted)),
          cell(s.dayMonthShort(newer.date),
              style: theme.textTheme.labelMedium?.copyWith(color: muted)),
          const SizedBox.shrink(),
        ]),
        for (final r in rows)
          TableRow(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
            ),
            children: [
              cell(r.name, align: TextAlign.start),
              cell(r.fmt(r.oldV)),
              cell(r.fmt(r.newV),
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
              Align(alignment: Alignment.centerRight, child: r.icon()),
            ],
          ),
      ],
    );
  }
}

class _Row {
  _Row(this.name, this.oldV, this.newV, this.higherIsBetter, this.fmt);
  final String name;
  final double oldV;
  final double newV;
  final bool higherIsBetter;
  final String Function(double) fmt;

  Widget icon() {
    final d = newV - oldV;
    if (fmt(newV) == fmt(oldV)) {
      return const Icon(Icons.remove, size: 16, color: AppColors.neutral);
    }
    final improved = higherIsBetter ? d > 0 : d < 0;
    return Icon(
      d > 0 ? Icons.arrow_upward : Icons.arrow_downward,
      size: 16,
      color: improved ? AppColors.success : AppColors.warning,
    );
  }
}
