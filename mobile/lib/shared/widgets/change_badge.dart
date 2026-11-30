import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/s.dart';

/// Önceki ölçüme göre değişimi gösteren küçük etiket: ▲ +4 / ▼ −2 / = aynı.
/// [higherIsBetter] false ise azalma iyi kabul edilir (ör. diz bükülmesi).
/// Kural: kötüleşme turuncu gösterilir, asla kırmızı değil.
class ChangeBadge extends StatelessWidget {
  const ChangeBadge({
    super.key,
    required this.delta,
    this.suffix = '',
    this.label,
    this.higherIsBetter = true,
    this.threshold = 0.5,
    this.fractionDigits = 0,
  });

  final double delta;
  final String suffix;
  final String? label;
  final bool higherIsBetter;
  final double threshold;
  final int fractionDigits;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final same = delta.abs() < threshold;
    final improved = higherIsBetter ? delta > 0 : delta < 0;
    final color = same
        ? AppColors.neutral
        : (improved ? AppColors.success : AppColors.warning);
    final icon = same
        ? Icons.remove
        : (delta > 0 ? Icons.arrow_upward : Icons.arrow_downward);
    final value = same
        ? s.t('common.same')
        : '${delta > 0 ? '+' : '−'}${s.dec(delta.abs(), fractionDigits)}$suffix';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label == null ? value : '$value $label',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
