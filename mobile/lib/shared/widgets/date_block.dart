import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

const _months = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

/// e-Nabız'daki gibi koyu renkli tarih kutusu: gün / ay / yıl.
class DateBlock extends StatelessWidget {
  const DateBlock({super.key, required this.date, this.width = 72});
  final DateTime date;
  final double width;

  @override
  Widget build(BuildContext context) {
    const white = TextStyle(color: Colors.white);
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${date.day}',
              style: white.copyWith(fontSize: 22, fontWeight: FontWeight.w700, height: 1.1)),
          Text(_months[date.month - 1],
              style: white.copyWith(fontSize: 12, fontWeight: FontWeight.w500)),
          Text('${date.year}',
              style: white.copyWith(fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
