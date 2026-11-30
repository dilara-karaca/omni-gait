import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/mock/mock_data.dart';
import '../../l10n/s.dart';
import '../../shared/charts/score_trend_chart.dart';
import 'progress_screen.dart';
import 'widgets/session_result_card.dart';

/// Ölçümlerim: e-Nabız "Tahlillerim" düzeninde ölçüm listesi.
class MeasurementsScreen extends StatefulWidget {
  const MeasurementsScreen({super.key});

  @override
  State<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends State<MeasurementsScreen> {
  ResultFilter _filter = ResultFilter.all;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final sessions = MockData.sessions;
    final newestFirst = sessions.reversed.toList();

    Widget chip(String label, ResultFilter f) => ChoiceChip(
          label: Text(label),
          selected: _filter == f,
          showCheckmark: false,
          selectedColor: AppColors.primary,
          labelStyle: TextStyle(
            color: _filter == f ? Colors.white : null,
            fontWeight: FontWeight.w600,
          ),
          onSelected: (_) => setState(() => _filter = f),
        );

    return Scaffold(
      appBar: AppBar(title: Text(s.t('nav.measurements'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Gelişim kartı
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProgressScreen()),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.show_chart, color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(s.t('meas.progress'),
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                        Text(s.t('meas.seeAll'),
                            style: theme.textTheme.labelLarge?.copyWith(
                                color: AppColors.primary, fontWeight: FontWeight.w700)),
                        const Icon(Icons.chevron_right, color: AppColors.primary),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.t('meas.scoreRange',
                          {'a': sessions.first.score, 'b': sessions.last.score}),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    ScoreTrendChart(
                      sessions: sessions,
                      target: MockData.scoreTarget,
                      compact: true,
                      height: 70,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              chip(s.t('meas.filterAll'), ResultFilter.all),
              chip(s.t('common.onTarget'), ResultFilter.onTarget),
              chip(s.t('common.watch'), ResultFilter.watch),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < newestFirst.length; i++) ...[
            SessionResultCard(
              session: newestFirst[i],
              previous: MockData.previousOf(newestFirst[i]),
              filter: _filter,
              initiallyOpen: i == 0,
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
