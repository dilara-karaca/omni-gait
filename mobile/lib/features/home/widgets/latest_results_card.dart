import 'package:flutter/material.dart';

import '../../../data/analysis/metric_catalog.dart';
import '../../../data/models/gait_session.dart';
import '../../../l10n/s.dart';
import '../../../shared/widgets/date_block.dart';
import '../../../shared/widgets/status_icon.dart';
import '../../measurements/metric_detail_screen.dart';

/// Son ölçümün e-Nabız tarzı özeti: tarih kutusu, "7 Hedefte · 4 Takipte"
/// ve takipteki sonuçların listesi.
class LatestResultsCard extends StatelessWidget {
  const LatestResultsCard({super.key, required this.session});
  final GaitSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final results = MetricCatalog.evaluate(session);
    final watch = results.where((r) => r.status == MetricStatus.watch).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DateBlock(date: session.date),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.t('home.latestResults'),
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      StatusSummary(results: results),
                    ],
                  ),
                ),
              ],
            ),
            if (watch.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(s.t('home.watchItems'),
                  style: theme.textTheme.labelLarge?.copyWith(color: muted)),
              const SizedBox(height: 4),
              for (final r in watch)
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => MetricDetailScreen(def: r.def, session: session),
                  )),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                    child: Row(
                      children: [
                        StatusIcon(status: r.status, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(r.def.name(s), style: theme.textTheme.bodyMedium)),
                        Text(r.display(s),
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        Icon(Icons.chevron_right, size: 18, color: muted),
                      ],
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 4),
            Text(s.t('home.allResultsHint'),
                style: theme.textTheme.bodySmall?.copyWith(color: muted)),
          ],
        ),
      ),
    );
  }
}
