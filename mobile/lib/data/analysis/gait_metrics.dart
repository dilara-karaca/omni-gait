import 'dart:math' as math;

/// Adım döngüsü eğrilerinden (101 nokta) türetilen özet sayılar.
abstract final class GaitMetrics {
  /// Basma evresinin ortasındaki değer (adımın ~%30'u).
  static double midStance(List<double> curve) => curve[30];

  /// Salınım evresindeki en yüksek değer (adımın %60–100'ü).
  static double peakSwing(List<double> curve) =>
      curve.sublist(60).reduce(math.max);
}
