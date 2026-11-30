import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/analysis/metric_catalog.dart';
import '../../../data/models/gait_session.dart';
import '../../../l10n/s.dart';
import '../../../shared/widgets/date_block.dart';
import '../../../shared/widgets/status_icon.dart';
import '../metric_detail_screen.dart';
import '../session_detail_screen.dart';
import 'result_table.dart';
import '../../../shared/widgets/tappable.dart';

/// Ölçüm filtresi: Tümü / Hedefte / Takipte.
enum ResultFilter { all, onTarget, watch }

/// e-Nabız'daki ziyaret kartı gibi: tarih kutusu, özet, açılınca sonuç tablosu.
class SessionResultCard extends StatefulWidget {
  const SessionResultCard({
    super.key,
    required this.session,
    required this.previous,
    required this.filter,
    this.initiallyOpen = false,
  });

  final GaitSession session;
  final GaitSession? previous;
  final ResultFilter filter;
  final bool initiallyOpen;

  @override
  State<SessionResultCard> createState() => _SessionResultCardState();
}

class _SessionResultCardState extends State<SessionResultCard> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final s = widget.session;
    final all = MetricCatalog.evaluate(s);
    final shown = switch (widget.filter) {
      ResultFilter.all => all,
      ResultFilter.onTarget =>
        all.where((r) => r.status == MetricStatus.onTarget).toList(),
      ResultFilter.watch => all.where((r) => r.status == MetricStatus.watch).toList(),
    };

    return Card(
      shape: Tappable.shape(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  DateBlock(date: s.date),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.t('meas.walkTest'),
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(
                          '${t.t(s.withOrthosis ? 'common.withOrthosis' : 'common.withoutOrthosis')} · '
                          '${t.t('common.steps', {'n': s.usedSteps})}',
                          style: theme.textTheme.bodySmall?.copyWith(color: muted),
                        ),
                        const SizedBox(height: 8),
                        StatusSummary(results: all),
                      ],
                    ),
                  ),
                  Icon(_open ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.primary, size: 28),
                ],
              ),
            ),
          ),
          if (_open) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
              child: shown.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(t.t('common.noResults'),
                          style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
                    )
                  : ResultTable(
                      results: shown,
                      onTap: (r) => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => MetricDetailScreen(def: r.def, session: s),
                      )),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) =>
                      SessionDetailScreen(session: s, previous: widget.previous),
                )),
                icon: const Icon(Icons.insert_chart_outlined),
                label: Text(t.t('meas.allCharts')),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
