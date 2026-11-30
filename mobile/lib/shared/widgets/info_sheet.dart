import 'package:flutter/material.dart';

/// (i) butonuna basınca açılan, ebeveyn diliyle kısa açıklama.
Future<void> showInfoSheet(BuildContext context, String title, String text) {
  final theme = Theme.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Text(text, style: theme.textTheme.bodyMedium?.copyWith(height: 1.45)),
          ],
        ),
      ),
    ),
  );
}
