import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/daily_task.dart';
import '../../../data/stores/exercise_store.dart';
import '../../../l10n/s.dart';

/// "Bugünün görevleri": ilaç saatleri ve egzersizler. Kullanıcı işaretler.
/// Egzersizler Egzersizler ekranıyla ortak tutulur.
class TodayTasksCard extends StatefulWidget {
  const TodayTasksCard({super.key, required this.tasks, required this.now});
  final List<DailyTask> tasks;

  /// Sıradaki ilaç saatini bulmak için şimdiki zaman.
  final DateTime now;

  @override
  State<TodayTasksCard> createState() => _TodayTasksCardState();
}

class _TodayTasksCardState extends State<TodayTasksCard> {
  final _store = ExerciseStore.instance;

  /// Egzersiz dışındaki görevlerin (ilaç) durumu.
  late final Map<String, bool> _otherDone = {
    for (final t in widget.tasks)
      if (t.exerciseId == null) t.id: false,
  };

  IconData _icon(TaskType t) => switch (t) {
        TaskType.exercise => Icons.directions_walk,
        TaskType.medication => Icons.medication_outlined,
      };

  bool _isDone(DailyTask t) =>
      t.exerciseId != null ? _store.isDone(t.exerciseId!) : (_otherDone[t.id] ?? false);

  void _toggle(DailyTask t) {
    if (t.exerciseId != null) {
      _store.toggle(t.exerciseId!);
    } else {
      setState(() => _otherDone[t.id] = !(_otherDone[t.id] ?? false));
    }
  }

  /// Bugün henüz saati gelmemiş ilk ilaç ("12:00"), yoksa null.
  String? get _nextDose {
    final n = widget.now;
    final hhmm =
        '${n.hour.toString().padLeft(2, '0')}:${n.minute.toString().padLeft(2, '0')}';
    for (final t in widget.tasks) {
      if (t.type == TaskType.medication && t.time!.compareTo(hhmm) > 0) return t.time;
    }
    return null;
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
                if (_nextDose != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, right: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.alarm, size: 18, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(s.t('home.nextDose', {'time': _nextDose}),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary)),
                          ),
                        ],
                      ),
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
                                  t.title(s),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: _isDone(t) ? muted : null,
                                    decoration: _isDone(t)
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                Text(t.detail(s),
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
