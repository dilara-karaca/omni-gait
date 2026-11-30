import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/analysis/gait_metrics.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/gait_session.dart';
import '../../shared/charts/score_trend_chart.dart';
import '../../shared/utils/date_format.dart';
import '../../shared/utils/number_format.dart';
import '../../shared/widgets/chart_legend.dart';
import '../../shared/widgets/section_card.dart';

/// Gelişim: skorun zaman içindeki seyri ve seçilen iki ölçümün karşılaştırması.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late GaitSession _older = MockData.sessions.first;
  late GaitSession _newer = MockData.sessions.last;

  static const _trendInfo =
      'Grafik, yürüyüş skorunun ölçümden ölçüme nasıl değiştiğini gösterir. '
      'Yeşil kesikli çizgi doktorunuzun hedefidir. Turuncu çizgiler botoks ya da '
      'yeni ortez gibi tedavileri gösterir; böylece hangi tedaviden sonra ne '
      'değiştiğini görebilirsiniz.\n\n'
      'Tek bir ölçümdeki küçük iniş çıkışlar normaldir. Önemli olan birkaç '
      'ölçüm boyunca genel yöndür.';

  @override
  Widget build(BuildContext context) {
    final sessions = MockData.sessions;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Gelişim')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SectionCard(
            title: 'Yürüyüş skoru',
            icon: Icons.show_chart,
            info: _trendInfo,
            summary: 'İlk ölçümden bu yana skor ${sessions.first.score} → '
                '${sessions.last.score}.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScoreTrendChart(
                  sessions: sessions,
                  target: MockData.scoreTarget,
                  treatments: MockData.treatments,
                  height: 220,
                ),
                const SizedBox(height: 8),
                ChartLegend(items: const [
                  LegendItem('Skor', AppColors.primary),
                  LegendItem('Doktorun hedefi', AppColors.success),
                  LegendItem('Tedavi', AppColors.warning),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'İki ölçümü karşılaştır',
            icon: Icons.compare,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SessionPicker(
                        label: 'Eski',
                        value: _older,
                        sessions: sessions,
                        onChanged: (s) => setState(() => _older = s),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SessionPicker(
                        label: 'Yeni',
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
                    'Ölçümlerden biri ortezli, diğeri ortezsiz yapılmış. '
                    'Sonuçlar doğrudan karşılaştırılmamalı.',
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
    return DropdownButtonFormField<GaitSession>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: [
        for (final s in sessions)
          DropdownMenuItem(value: s, child: Text(formatDayMonth(s.date))),
      ],
      onChanged: (s) {
        if (s != null) onChanged(s);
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
    final muted = theme.colorScheme.onSurfaceVariant;

    double kneeMid(GaitSession s) =>
        (GaitMetrics.midStance(s.knee.left) + GaitMetrics.midStance(s.knee.right)) / 2;

    // ad, eski, yeni, değer farkı, yüksek olması iyi mi, gösterim
    final rows = <_Row>[
      _Row('Yürüyüş skoru', older.score.toDouble(), newer.score.toDouble(), true,
          (v) => '${v.round()}'),
      _Row('Topuk basma (sol)', older.foot.left.heelContactPct,
          newer.foot.left.heelContactPct, true, (v) => '%${v.round()}'),
      _Row('Topuk basma (sağ)', older.foot.right.heelContactPct,
          newer.foot.right.heelContactPct, true, (v) => '%${v.round()}'),
      _Row('Sağ–sol denge', older.spatio.stepTimeSymmetryPct,
          newer.spatio.stepTimeSymmetryPct, true, (v) => '%${v.round()}'),
      _Row('Basarken diz', kneeMid(older), kneeMid(newer), false,
          (v) => '${v.round()}°'),
      _Row('Yürüme hızı', older.spatio.speedMps, newer.spatio.speedMps, true,
          (v) => '${fmtNum(v, 2)} m/sn'),
      _Row('Yorulma değeri', older.physiologicalCostIndex,
          newer.physiologicalCostIndex, false, (v) => fmtNum(v, 2)),
      _Row('Çaprazlanan adım', older.scissor.events.toDouble(),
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
          cell(formatDayMonthShort(older.date),
              style: theme.textTheme.labelMedium?.copyWith(color: muted)),
          cell(formatDayMonthShort(newer.date),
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
