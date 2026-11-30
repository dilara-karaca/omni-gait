import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/s.dart';

/// Pzt–Paz arası haftalık seri. Yapılan günler tikli, bugün çerçeveli.
class WeekStreak extends StatelessWidget {
  const WeekStreak({
    super.key,
    required this.doneWeekdays,
    required this.today,
    required this.todayDone,
  });

  /// 1 = Pazartesi … 7 = Pazar.
  final Set<int> doneWeekdays;
  final int today;
  final bool todayDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var d = 1; d <= 7; d++)
          Builder(builder: (context) {
            final isToday = d == today;
            final done = isToday ? todayDone : doneWeekdays.contains(d);
            final missed = !done && d < today;
            return Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? AppColors.success
                        : theme.colorScheme.surfaceContainerHighest,
                    border: isToday
                        ? Border.all(color: AppColors.primary, width: 2.5)
                        : null,
                  ),
                  child: done
                      ? const Icon(Icons.check, color: Colors.white, size: 18)
                      : (missed
                          ? Icon(Icons.remove, color: muted, size: 16)
                          : null),
                ),
                const SizedBox(height: 4),
                Text(
                  s.weekday(d),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isToday ? AppColors.primary : muted,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            );
          }),
      ],
    );
  }
}
