import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/mock/mock_exercises.dart';
import '../../../data/models/daily_task.dart';
import '../../../data/stores/exercise_store.dart';
import '../../../l10n/s.dart';

/// "Bugünün görevleri": egzersiz, ortez, ilaç. Ebeveyn işaretler.
/// Egzersizler Egzersizler ekranıyla ortak tutulur.
class TodayTasksCard extends StatefulWidget {
  const TodayTasksCard({super.key, required this.tasks});
  final List<DailyTask> tasks;

  @override
  State<TodayTasksCard> createState() => _TodayTasksCardState();
}

class _TodayTasksCardState extends State<TodayTasksCard> {
  final _store = ExerciseStore.instance;

  /// Egzersiz dışındaki görevlerin durumu (ortez, ilaç).
  late final Map<String, bool> _otherDone = {
    for (final t in widget.tasks)
      if (t.exerciseId == null) t.id: t.done,
  };

  IconData _icon(TaskType t) => switch (t) {
        TaskType.exercise => Icons.directions_walk,
        TaskType.orthosis => Icons.accessibility_new,
        TaskType.medication => Icons.medication_outlined,
        TaskType.appointment => Icons.event_outlined,
      };

  String _title(S s, DailyTask t) => t.exerciseId != null
      ? MockExercises.byId(t.exerciseId!).name(s)
      : s.t(t.titleKey ?? '');

  String _detail(S s, DailyTask t) => t.exerciseId != null
      ? MockExercises.byId(t.exerciseId!).dose(s)
      : s.t(t.detailKey ?? '');

  bool _isDone(DailyTask t) =>
      t.exerciseId != null ? _store.isDone(t.exerciseId!) : (_otherDone[t.id] ?? false);

  void _toggle(DailyTask t) {
    if (t.exerciseId != null) {
      _store.toggle(t.exerciseId!);
    } else {
      setState(() => _otherDone[t.id] = !(_otherDone[t.id] ?? false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return ValueListenableBuilder<Set<String>>(
      valueListenable: _store.doneToday,
      builder: (context, done, child) {
        final tasks = widget.tasks;
        final doneCount = tasks.where(_isDone).length;
        return Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(s.t('home.todayTasks'),
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      Text('$doneCount/${tasks.length}',
                          style: theme.textTheme.labelLarge?.copyWith(
                              color: AppColors.primary, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                for (final t in tasks)
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _toggle(t),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(_icon(t.type), size: 20, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _title(s, t),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: _isDone(t) ? muted : null,
                                    decoration: _isDone(t)
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                Text(_detail(s, t),
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(color: muted)),
                              ],
                            ),
                          ),
                          Checkbox(
                            value: _isDone(t),
                            activeColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4)),
                            onChanged: (_) => _toggle(t),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
