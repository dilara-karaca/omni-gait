import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/analysis/metric_catalog.dart';
import '../../../l10n/s.dart';
import '../../../shared/widgets/status_icon.dart';
import '../../../shared/widgets/tappable.dart';

/// e-Nabız'daki tahlil tablosu gibi: durum · ölçüm · sonuç · hedef.
/// Takipteki satırlar turuncu arka planla öne çıkar. Satıra dokununca detay açılır.
class ResultTable extends StatelessWidget {
  const ResultTable({super.key, required this.results, required this.onTap});

  final List<MetricResult> results;
  final ValueChanged<MetricResult> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final head = theme.textTheme.labelMedium?.copyWith(color: muted);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
          child: Row(
            children: [
              const SizedBox(width: 28),
              Expanded(flex: 5, child: Text(s.t('table.measure'), style: head)),
              Expanded(flex: 3, child: Text(s.t('table.result'), style: head, textAlign: TextAlign.end)),
              Expanded(flex: 4, child: Text(s.t('table.target'), style: head, textAlign: TextAlign.end)),
              const SizedBox(width: 18),
            ],
          ),
        ),
        for (final r in results)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Material(
              color: r.status == MetricStatus.watch
                  ? AppColors.warning.withValues(alpha: 0.12)
                  : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
              shape: Tappable.shape(radius: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => onTap(r),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  child: Row(
                    children: [
                      StatusIcon(status: r.status),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 5,
                        child: Text(r.def.name(s),
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w500)),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          r.display(s),
                          textAlign: TextAlign.end,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          r.def.targetText(s),
                          textAlign: TextAlign.end,
                          style: theme.textTheme.bodySmall?.copyWith(color: muted),
                        ),
                      ),
                      const TapArrow(size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
