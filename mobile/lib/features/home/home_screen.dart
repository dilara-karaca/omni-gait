import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/analysis/insights.dart';
import '../../data/mock/mock_data.dart';
import '../../shared/widgets/change_badge.dart';
import 'widgets/doctor_note_card.dart';
import 'widgets/metric_tile.dart';
import 'widgets/score_summary_card.dart';
import 'widgets/today_tasks_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    // Şimdilik örnek veri. Gerçek veri gelince sadece bu kaynak değişecek.
    const child = MockData.child;
    final now = MockData.latest;
    final prev = MockData.previous;
    // Ortezli ve ortezsiz ölçümler karşılaştırılmaz: önceki ölçüm farklıysa değişim gösterilmez.
    final cmp = (prev != null && prev.withOrthosis == now.withOrthosis) ? prev : null;

    final symmetryNow = now.spatio.stepTimeSymmetryPct;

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
                      Text('Merhaba, ${child.parentName} Hanım',
                          style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
                      const SizedBox(height: 2),
                      Text("${child.name}'in yürüyüşü",
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Bildirimler',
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
                      Insights.homeHeadline(now, prev),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 3 küçük kart
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: MetricTile(
                      title: 'Topuk basma',
                      value:
                          '%${now.foot.left.heelContactPct.round()} / %${now.foot.right.heelContactPct.round()}',
                      subtitle: 'sol / sağ',
                      badge: cmp != null
                          ? ChangeBadge(
                              delta: now.heelContactAvgPct - cmp.heelContactAvgPct,
                              suffix: ' puan',
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: MetricTile(
                      title: 'Denge',
                      value: '%${symmetryNow.round()}',
                      subtitle: 'sağ–sol',
                      badge: cmp != null
                          ? ChangeBadge(
                              delta: symmetryNow - cmp.spatio.stepTimeSymmetryPct,
                              suffix: ' puan',
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: MetricTile(
                      title: 'Egzersiz',
                      value:
                          '${MockData.weeklyExerciseDone}/${MockData.weeklyExerciseTarget}',
                      subtitle: 'gün, bu hafta',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            TodayTasksCard(tasks: MockData.todayTasks),
            const SizedBox(height: 10),

            DoctorNoteCard(note: MockData.doctorNote),
          ],
        ),
      ),
    );
  }
}
