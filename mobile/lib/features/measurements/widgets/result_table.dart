import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/analysis/metric_catalog.dart';
import '../../../l10n/s.dart';
import '../../../shared/widgets/status_icon.dart';
import '../../../shared/widgets/tappable.dart';

/// Bir ölçümün sonuçları, göz yormadan:
/// 1. Takip edilmesi gerekenler en üstte, açık durur.
/// 2. Hedefte olanlar kapalı gruplar halinde (Yürüyüş, Donma ve dönüş...). Gruba basınca açılır.
/// Hedef değeri listede yazmaz; ölçüme basınca açılan detay sayfasında görünür.
class ResultTable extends StatefulWidget {
  const ResultTable({super.key, required this.results, required this.onTap});

  final List<MetricResult> results;
  final ValueChanged<MetricResult> onTap;

  @override
  State<ResultTable> createState() => _ResultTableState();
}

class _ResultTableState extends State<ResultTable> {
  final _openGroups = <MetricGroup>{};

  static IconData _iconOf(MetricGroup g) => switch (g) {
        MetricGroup.walking => Icons.directions_walk,
        MetricGroup.freezing => Icons.pan_tool_outlined,
        MetricGroup.armsPosture => Icons.accessibility_new,
        MetricGroup.foot => Icons.do_not_step,
        MetricGroup.body => Icons.monitor_heart_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final title = theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700);

    final watch = widget.results.where((r) => r.status == MetricStatus.watch).toList();
    final ok = widget.results.where((r) => r.status == MetricStatus.onTarget).toList();
    final groups = <MetricGroup, List<MetricResult>>{
      for (final g in MetricGroup.values)
        g: [for (final r in ok) if (MetricCatalog.groupOf(r.def) == g) r],
    }..removeWhere((_, list) => list.isEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (watch.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              children: [
                const Icon(Icons.error_outline, size: 18, color: AppColors.warning),
                const SizedBox(width: 6),
                Text(s.t('meas.needsAttention'), style: title),
              ],
            ),
          ),
          for (final r in watch) _ResultRow(result: r, onTap: () => widget.onTap(r)),
          const SizedBox(height: 10),
        ],
        if (groups.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              children: [
                const Icon(Icons.check_circle, size: 18, color: AppColors.success),
                const SizedBox(width: 6),
                Text(s.t('meas.onTargetGroups', {'n': ok.length}), style: title),
              ],
            ),
          ),
          for (final e in groups.entries) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Material(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                shape: Tappable.shape(radius: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => setState(() {
                    _openGroups.contains(e.key)
                        ? _openGroups.remove(e.key)
                        : _openGroups.add(e.key);
                  }),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    child: Row(
                      children: [
                        Icon(_iconOf(e.key), size: 20, color: AppColors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(s.t('group.${e.key.name}'),
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                        ),
                        Text(s.t('meas.groupCount', {'n': e.value.length}),
                            style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                        const SizedBox(width: 4),
                        Icon(
                          _openGroups.contains(e.key)
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_openGroups.contains(e.key))
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 16, bottom: 6),
                child: Column(
                  children: [
                    for (final r in e.value)
                      _ResultRow(result: r, onTap: () => widget.onTap(r)),
                  ],
                ),
              ),
          ],
        ],
      ],
    );
  }
}

/// Tek ölçüm satırı: durum simgesi · ad · sonuç · ok.
class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.result, required this.onTap});
  final MetricResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final r = result;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: r.status == MetricStatus.watch
            ? AppColors.warning.withValues(alpha: 0.12)
            : theme.colorScheme.surface,
        shape: Tappable.shape(radius: 10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              children: [
                StatusIcon(status: r.status),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(r.def.name(s),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500)),
                ),
                const SizedBox(width: 8),
                Text(r.display(s),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(width: 4),
                const TapArrow(size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
