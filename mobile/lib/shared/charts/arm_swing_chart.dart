import 'package:flutter/material.dart';

import '../../data/analysis/gait_reference.dart';
import '../../data/models/gait_session.dart';
import '../../l10n/s.dart';
import 'gait_cycle_chart.dart';

/// Bir adım boyunca sol ve sağ kolun açısı. Gri bant sağlıklı kol sallamanın
/// genişliğidir: çizgi bandın kenarlarına ne kadar yaklaşırsa kol o kadar normal sallanır.
class ArmSwingChart extends StatelessWidget {
  const ArmSwingChart({super.key, required this.arms, this.height = 180});

  final Sides<ArmSwing> arms;
  final double height;

  @override
  Widget build(BuildContext context) {
    const half = GaitReference.armSwingDeg / 2;
    return GaitCycleChart(
      left: arms.left.curveDeg,
      right: arms.right.curveDeg,
      minY: -30,
      maxY: 30,
      yInterval: 15,
      bandLower: List<double>.filled(101, -half),
      bandUpper: List<double>.filled(101, half),
      bandLabel: S.of(context).t('chart.normalBand'),
      height: height,
    );
  }
}
