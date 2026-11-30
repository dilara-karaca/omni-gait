import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/analysis/metric_catalog.dart';
import '../../l10n/s.dart';

/// Hedefte: yeşil tik. Takipte: turuncu ünlem (kırmızı kullanılmaz).
class StatusIcon extends StatelessWidget {
  const StatusIcon({super.key, required this.status, this.size = 20});
  final MetricStatus status;
  final double size;

  static Color colorOf(MetricStatus s) =>
      s == MetricStatus.onTarget ? AppColors.success : AppColors.warning;

  static String labelOf(S t, MetricStatus s) =>
      t.t(s == MetricStatus.onTarget ? 'common.onTarget' : 'common.watch');

  @override
  Widget build(BuildContext context) {
    return Icon(
      status == MetricStatus.onTarget ? Icons.check_circle : Icons.error_outline,
      size: size,
      color: colorOf(status),
      semanticLabel: labelOf(S.of(context), status),
    );
  }
}

/// "7 Hedefte · 4 Takipte" özet satırı.
class StatusSummary extends StatelessWidget {
  const StatusSummary({super.key, required this.results});
  final List<MetricResult> results;

  @override
  Widget build(BuildContext context) {
    final on = results.where((r) => r.status == MetricStatus.onTarget).length;
    final watch = results.length - on;
    final style = Theme.of(context).textTheme.bodyMedium;
    final t = S.of(context);
    Widget part(MetricStatus s, int n) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatusIcon(status: s, size: 18),
            const SizedBox(width: 4),
            Text('$n ${StatusIcon.labelOf(t, s)}',
                style: style?.copyWith(
                    color: StatusIcon.colorOf(s), fontWeight: FontWeight.w600)),
          ],
        );
    return Wrap(
      spacing: 14,
      runSpacing: 4,
      children: [
        part(MetricStatus.onTarget, on),
        if (watch > 0) part(MetricStatus.watch, watch),
      ],
    );
  }
}
