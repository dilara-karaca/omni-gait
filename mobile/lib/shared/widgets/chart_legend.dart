import 'package:flutter/material.dart';

class LegendItem {
  const LegendItem(this.label, this.color, {this.isArea = false});
  final String label;
  final Color color;
  final bool isArea;
}

/// Grafiğin altındaki renk açıklaması (sol / sağ / normal aralık).
class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, required this.items});
  final List<LegendItem> items;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return Wrap(
      spacing: 14,
      runSpacing: 4,
      children: [
        for (final it in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: it.isArea ? 14 : 16,
                height: it.isArea ? 10 : 3,
                decoration: BoxDecoration(
                  color: it.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 5),
              Text(it.label, style: style),
            ],
          ),
      ],
    );
  }
}
