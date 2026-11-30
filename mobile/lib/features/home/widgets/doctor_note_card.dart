import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/doctor_note.dart';
import '../../../l10n/s.dart';

/// Doktorun bıraktığı son not.
class DoctorNoteCard extends StatelessWidget {
  const DoctorNoteCard({super.key, required this.note});
  final DoctorNote note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: AppColors.primary),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.t('home.doctorNote',
                          {'author': note.author, 'date': s.dayMonth(note.date)}),
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    Text(s.t(note.textKey), style: theme.textTheme.bodyMedium),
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
