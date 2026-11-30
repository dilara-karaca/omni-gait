import 'package:flutter/material.dart';

import '../../../data/models/gait_session.dart';
import '../../../l10n/s.dart';
import '../../../shared/widgets/change_badge.dart';
import '../../../shared/widgets/score_ring.dart';

/// Yürüyüş skoru, değişim, son ölçüm tarihi ve ortez bilgisi.
class ScoreSummaryCard extends StatelessWidget {
  const ScoreSummaryCard({
    super.key,
    required this.session,
    required this.previous,
  });

  final GaitSession session;
  final GaitSession? previous;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final comparable =
        previous != null && previous!.withOrthosis == session.withOrthosis;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ScoreRing(score: session.score),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.t('home.score'),
                      style: theme.textTheme.labelLarge?.copyWith(color: muted)),
                  const SizedBox(height: 4),
                  Text(
                    s.t('home.lastMeasurement', {'date': s.dayMonth(session.date)}),
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  _OrthosisChip(withOrthosis: session.withOrthosis),
                  const SizedBox(height: 8),
                  if (comparable)
                    ChangeBadge(
                      delta: (session.score - previous!.score).toDouble(),
                      label: s.t('home.vsLast'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrthosisChip extends StatelessWidget {
  const _OrthosisChip({required this.withOrthosis});
  final bool withOrthosis;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.accessibility_new,
            size: 14, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          S.of(context).t(withOrthosis
              ? 'common.measuredWithOrthosis'
              : 'common.measuredWithoutOrthosis'),
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
