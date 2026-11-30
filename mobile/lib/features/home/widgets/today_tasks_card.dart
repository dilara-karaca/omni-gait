import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/daily_task.dart';

/// "Bugünün görevleri": egzersiz, ortez, ilaç. Ebeveyn işaretler.
class TodayTasksCard extends StatefulWidget {
  const TodayTasksCard({super.key, required this.tasks});
  final List<DailyTask> tasks;

  @override
  State<TodayTasksCard> createState() => _TodayTasksCardState();
}

class _TodayTasksCardState extends State<TodayTasksCard> {
  late final List<DailyTask> _tasks = List.of(widget.tasks);

  IconData _icon(TaskType t) => switch (t) {
        TaskType.exercise => Icons.directions_walk,
        TaskType.orthosis => Icons.accessibility_new,
        TaskType.medication => Icons.medication_outlined,
        TaskType.appointment => Icons.event_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final doneCount = _tasks.where((t) => t.done).length;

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
                    child: Text('Bugünün görevleri',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  Text('$doneCount/${_tasks.length}',
                      style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.primary, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < _tasks.length; i++)
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(
                    () => _tasks[i] = _tasks[i].copyWith(done: !_tasks[i].done)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(_icon(_tasks[i].type), size: 20, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _tasks[i].title,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: _tasks[i].done ? muted : null,
                                decoration: _tasks[i].done
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            Text(_tasks[i].detail,
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: muted)),
                          ],
                        ),
                      ),
                      Checkbox(
                        value: _tasks[i].done,
                        activeColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                        onChanged: (v) => setState(
                            () => _tasks[i] = _tasks[i].copyWith(done: v ?? false)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
