import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/gait_session.dart';
import '../../l10n/s.dart';
import '../widgets/chart_legend.dart';

/// Testin baştan sona akışı tek bir şerit olarak: yürüme, dönüş ve donma anları.
/// Donmalar turuncu gösterilir (kırmızı değil; acil durum değildir).
class FreezeTimeline extends StatelessWidget {
  const FreezeTimeline({super.key, required this.timeline, this.height = 34});

  final List<TimelineSegment> timeline;
  final double height;

  static Color colorOf(TimelineKind k) => switch (k) {
        TimelineKind.walk => AppColors.primary.withValues(alpha: 0.35),
        TimelineKind.turn => AppColors.leftLeg.withValues(alpha: 0.45),
        TimelineKind.freeze => AppColors.warning,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final small = theme.textTheme.labelSmall?.copyWith(color: muted);
    final total = timeline.isEmpty ? 1.0 : timeline.last.toS;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: height,
            child: Row(
              children: [
                for (final seg in timeline)
                  Expanded(
                    // Çok kısa bölümler de görünsün diye en az 1 birim.
                    flex: math.max(1, (seg.durationS / total * 1000).round()),
                    child: Container(
                      margin: const EdgeInsetsDirectional.only(end: 1),
                      color: colorOf(seg.kind),
                      alignment: Alignment.center,
                      child: seg.kind == TimelineKind.freeze
                          ? Text(
                              s.num1(seg.durationS),
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white, fontWeight: FontWeight.w700),
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(s.t('timeline.start'), style: small),
            const Spacer(),
            Text(s.t('timeline.end', {'s': total.round()}), style: small),
          ],
        ),
        const SizedBox(height: 8),
        ChartLegend(items: [
          LegendItem(s.t('timeline.walk'), colorOf(TimelineKind.walk), isArea: true),
          LegendItem(s.t('timeline.turn'), colorOf(TimelineKind.turn), isArea: true),
          LegendItem(s.t('timeline.freeze'), colorOf(TimelineKind.freeze), isArea: true),
        ]),
      ],
    );
  }
}
