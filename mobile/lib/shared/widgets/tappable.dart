import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Basılabilen öğelerin ortak görünümü: turkuaz, belirgin çerçeve.
/// Basılamayan kartlar çerçevesiz kalır; böylece fark tek bakışta anlaşılır.
abstract final class Tappable {
  static const borderColor = AppColors.primary;
  static const borderWidth = 1.5;

  static RoundedRectangleBorder shape({double radius = 16}) => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(
          color: borderColor.withValues(alpha: 0.55),
          width: borderWidth,
        ),
      );
}

/// Basılabilen kart: çerçeveli, dokununca dalga efekti.
class TappableCard extends StatelessWidget {
  const TappableCard({super.key, required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: Tappable.shape(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: child),
    );
  }
}

/// Satırların sonundaki "buraya basabilirsin" oku.
class TapArrow extends StatelessWidget {
  const TapArrow({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) =>
      Icon(Icons.chevron_right, size: size, color: AppColors.primary);
}
