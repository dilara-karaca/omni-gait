import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/mock/mock_exercises.dart';
import '../../data/models/exercise.dart';
import '../../data/stores/exercise_store.dart';
import '../../l10n/s.dart';
import 'exercise_detail_screen.dart';
import 'widgets/week_streak.dart';
import '../../shared/widgets/tappable.dart';

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  ExerciseCategory? _category; // null = bugünün programı
  final _store = ExerciseStore.instance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final todays = MockExercises.all.where((e) => e.assignedToday).toList();
    final today = DateTime.now().weekday;

    Widget chip(String label, ExerciseCategory? c) => ChoiceChip(
          label: Text(label),
          selected: _category == c,
          showCheckmark: false,
          selectedColor: AppColors.primary,
          labelStyle: TextStyle(
            color: _category == c ? Colors.white : null,
            fontWeight: FontWeight.w600,
          ),
          onSelected: (_) => setState(() => _category = c),
        );

    return Scaffold(
      appBar: AppBar(title: Text(s.t('nav.exercises'))),
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: _store.doneToday,
        builder: (context, done, _) {
          final doneToday = todays.where((e) => done.contains(e.id)).length;
          final list = _category == null
              ? todays
              : MockExercises.all.where((e) => e.category == _category).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              // Bugünün durumu
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.t('ex.todayProgress', {'total': todays.length, 'done': doneToday}),
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: todays.isEmpty ? 0 : doneToday / todays.length,
                          minHeight: 10,
                          color: AppColors.primary,
                          backgroundColor: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(s.t('ex.program', {'name': MockExercises.physioName}),
                          style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Haftalık seri
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.t('ex.thisWeek'),
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      WeekStreak(
                        doneWeekdays: MockExercises.doneWeekdays,
                        today: today,
                        todayDone: todays.isNotEmpty && doneToday == todays.length,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  chip(s.t('ex.today'), null),
                  for (final c in ExerciseCategory.values) chip(c.label(s), c),
                ],
              ),
              const SizedBox(height: 10),

              for (final e in list) ...[
                _ExerciseTile(
                  exercise: e,
                  done: done.contains(e.id),
                  onToggle: () => _store.toggle(e.id),
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({
    required this.exercise,
    required this.done,
    required this.onToggle,
  });

  final Exercise exercise;
  final bool done;
  final VoidCallback onToggle;

  static IconData iconOf(ExerciseCategory c) => switch (c) {
        ExerciseCategory.stretch => Icons.self_improvement,
        ExerciseCategory.strength => Icons.fitness_center,
        ExerciseCategory.balance => Icons.accessibility_new,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      shape: Tappable.shape(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ExerciseDetailScreen(exercise: exercise),
        )),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(iconOf(exercise.category), color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exercise.name(s),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          decoration: done ? TextDecoration.lineThrough : null,
                          color: done ? muted : null,
                        )),
                    const SizedBox(height: 2),
                    Text('${exercise.category.label(s)} · ${exercise.dose(s)}',
                        style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                  ],
                ),
              ),
              const TapArrow(),
              IconButton(
                tooltip: s.t(done ? 'ex.markUndone' : 'ex.markDone'),
                onPressed: onToggle,
                icon: Icon(
                  done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: done ? AppColors.success : muted,
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
