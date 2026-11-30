import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/s.dart';
import 'info_sheet.dart';

/// Başlıklı kart. [info] verilirse sağ üstte (i) butonu çıkar.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.sensor,
    this.info,
    this.summary,
  });

  final String title;
  final IconData? icon;

  /// Verinin geldiği sensör (ör. "FSR"). Küçük etiket olarak gösterilir.
  final String? sensor;
  final String? info;

  /// Grafiğin üstündeki tek cümlelik yorum.
  final String? summary;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: AppColors.primary),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(title,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
                if (sensor != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(sensor!,
                        style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.primary, fontWeight: FontWeight.w700)),
                  ),
                if (info != null)
                  IconButton(
                    tooltip: S.of(context).t('common.whatIsThis'),
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.info_outline,
                        size: 20, color: theme.colorScheme.onSurfaceVariant),
                    onPressed: () => showInfoSheet(context, title, info!),
                  )
                else
                  const SizedBox(height: 40),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (summary != null) ...[
                    Text(summary!,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 10),
                  ],
                  child,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
