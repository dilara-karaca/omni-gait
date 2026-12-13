import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/analysis/insights.dart';
import '../../data/mock/mock_data.dart';
import '../../l10n/s.dart';
import 'widgets/doctor_note_card.dart';
import 'widgets/latest_results_card.dart';
import 'widgets/score_summary_card.dart';
import 'widgets/today_tasks_card.dart';
import '../../data/app_data.dart';
import '../../data/models/daily_task.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    // Şimdilik örnek veri. Gerçek veri gelince sadece bu kaynak değişecek.
    final plan = AppData.plan;
    final patient = plan.patient;
    final now = MockData.latest;
    final prev = MockData.previous;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // Üst kısım
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${s.t('home.greeting')}, ${patient.name}',
                          style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
                      const SizedBox(height: 2),
                      Text(s.t('home.title'),
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: s.t('home.notifications'),
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_none),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Skor
            ScoreSummaryCard(session: now, previous: prev),
            const SizedBox(height: 10),

            // Tek cümlelik yorum
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      Insights.homeHeadline(s, now, prev),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Son ölçümün e-Nabız tarzı özeti
            LatestResultsCard(session: now),
            const SizedBox(height: 10),

            TodayTasksCard(
              tasks: DailyTask.forDay(plan, DateTime.now().weekday),
              now: DateTime.now(),
            ),
            const SizedBox(height: 10),

            if (plan.latestNote != null) DoctorNoteCard(note: plan.latestNote!),
          ],
        ),
      ),
    );
  }
}
