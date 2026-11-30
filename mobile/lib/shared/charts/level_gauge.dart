import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/gait_session.dart';
import '../../l10n/s.dart';

/// Kas aktivitesi seviyesi: Düşük / Orta / Yüksek (3 parça).
class LevelGauge extends StatelessWidget {
  const LevelGauge({super.key, required this.label, required this.level});

  final String label;
  final ActivityLevel level;

  static String text(S s, ActivityLevel l) => s.t(switch (l) {
        ActivityLevel.low => 'level.low',
        ActivityLevel.medium => 'level.medium',
        ActivityLevel.high => 'level.high',
      });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final filled = level.index + 1;
    const colors = [AppColors.success, AppColors.warning, AppColors.warning];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium?.copyWith(color: muted)),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              Expanded(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: i < filled ? colors[i] : theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              if (i < 2) const SizedBox(width: 4),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Text(text(S.of(context), level),
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
