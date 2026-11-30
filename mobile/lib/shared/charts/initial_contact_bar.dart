import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/gait_session.dart';
import '../../l10n/s.dart';

/// Adımların ilk basış şekline göre dağılımı: topuk / tüm taban / parmak ucu.
class InitialContactBar extends StatelessWidget {
  const InitialContactBar({super.key, required this.label, required this.share});

  final String label;
  final Map<InitialContact, double> share;

  static const _colors = {
    InitialContact.heel: AppColors.success,
    InitialContact.flat: AppColors.primary,
    InitialContact.toe: AppColors.warning,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final order = [InitialContact.heel, InitialContact.flat, InitialContact.toe];

    return Row(
      children: [
        SizedBox(
          width: 30,
          child: Text(label, style: theme.textTheme.labelMedium?.copyWith(color: muted)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 22,
              child: Row(
                children: [
                  for (final k in order)
                    if ((share[k] ?? 0) > 0.001)
                      Expanded(
                        flex: ((share[k] ?? 0) * 1000).round(),
                        child: Container(
                          color: _colors[k],
                          alignment: Alignment.center,
                          child: (share[k] ?? 0) >= 0.12
                              ? Text(
                                  S.of(context).pct((share[k] ?? 0) * 100),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                )
                              : null,
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Renk açıklaması için ayrı kullanılır.
  static Map<String, Color> legend(S s) => {
        s.t('contact.heel'): AppColors.success,
        s.t('contact.flat'): AppColors.primary,
        s.t('contact.toe'): AppColors.warning,
      };
}
