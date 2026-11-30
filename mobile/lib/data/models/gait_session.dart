/// Bir ölçüm seansı: standart protokolle (10 m yol, 3–5 tur) yapılan yürüyüşün özeti.
///
/// Eğriler adım döngüsünün %0–100'ü için 101 nokta olarak tutulur
/// ve kullanılan tüm adımların ortalamasıdır.
class GaitSession {
  const GaitSession({
    required this.id,
    required this.date,
    required this.withOrthosis,
    required this.score,
    required this.usedSteps,
    required this.spatio,
    required this.foot,
    required this.knee,
    required this.hip,
    required this.pelvis,
    required this.calfMuscle,
    required this.scissor,
    required this.vitals,
  });

  final String id;
  final DateTime date;

  /// Ölçüm ayak bileği ortezi (AFO) ile mi yapıldı? Ortezli ve ortezsiz
  /// ölçümler birbiriyle doğrudan karşılaştırılmaz.
  final bool withOrthosis;

  /// OmniGait yürüyüş skoru (0–100, GDI mantığıyla; 100 = sağlıklı yürüyüş).
  final int score;

  /// Analizde kullanılan adım sayısı (gürültülü adımlar elendikten sonra).
  final int usedSteps;

  final SpatioTemporal spatio; // IMU + FSR
  final Sides<FootMetrics> foot; // FSR
  final Sides<List<double>> knee; // IMU, derece
  final Sides<List<double>> hip; // IMU, derece
  final PelvisMetrics pelvis; // IMU
  final Sides<MuscleActivity> calfMuscle; // EMG
  final ScissorMetrics scissor; // ToF
  final VitalMetrics vitals; // SpO2 / nabız

  /// Ortalama topuk basma oranı (iki ayak).
  double get heelContactAvgPct =>
      (foot.left.heelContactPct + foot.right.heelContactPct) / 2;

  /// Fizyolojik maliyet indeksi (atım/metre):
  /// (yürüyüş nabzı − dinlenme nabzı) ÷ yürüme hızı (m/dk).
  double get physiologicalCostIndex =>
      (vitals.hrWalkBpm - vitals.hrRestBpm) / (spatio.speedMps * 60);
}

/// Sol ve sağ bacak için aynı türde iki değer.
class Sides<T> {
  const Sides({required this.left, required this.right});
  final T left;
  final T right;
}

/// Zaman-mesafe ölçüleri.
class SpatioTemporal {
  const SpatioTemporal({
    required this.speedMps,
    required this.cadenceSpm,
    required this.stepLengthM,
    required this.stepTimeLeftS,
    required this.stepTimeRightS,
  });

  final double speedMps; // m/sn
  final double cadenceSpm; // adım/dk
  final double stepLengthM; // m
  final double stepTimeLeftS; // sn
  final double stepTimeRightS; // sn

  /// Sağ–sol adım süresi simetrisi (%100 = tam simetrik).
  double get stepTimeSymmetryPct {
    final mean = (stepTimeLeftS + stepTimeRightS) / 2;
    return 100 - ((stepTimeLeftS - stepTimeRightS).abs() / mean * 100);
  }
}

/// Ayağın yere ilk değdiği bölge.
enum InitialContact { heel, flat, toe }

/// Tabanlıktaki 5 FSR'den hesaplanan ölçüler (tek ayak).
class FootMetrics {
  const FootMetrics({
    required this.heelContactPct,
    required this.initialContactShare,
    required this.loadSharePct,
    required this.medialLoadPct,
    required this.sensorPressure,
  });

  /// Adımların yüzde kaçında topuk yere değdi.
  final double heelContactPct;

  /// İlk basış şekillerinin oranı (toplam 1).
  final Map<InitialContact, double> initialContactShare;

  /// Bu ayağın toplam vücut yükündeki payı (%).
  final double loadSharePct;

  /// Yükün ayağın iç kenarına düşen yüzdesi (düz taban / içe basma takibi).
  final double medialLoadPct;

  /// Isı haritası için normalize basınç (0–1), sırasıyla:
  /// topuk, dış kenar, başparmak kökü, serçe parmak kökü, başparmak.
  final List<double> sensorPressure;
}

/// Pelvis ölçüleri.
class PelvisMetrics {
  const PelvisMetrics({required this.anteriorTiltDeg, required this.obliquityRangeDeg});
  final double anteriorTiltDeg; // öne eğim, derece
  final double obliquityRangeDeg; // yana yatma aralığı, derece
}

/// Kas aktivitesi seviyesi (ebeveyne gösterilen hali).
enum ActivityLevel { low, medium, high }

/// Baldır kası EMG özeti.
class MuscleActivity {
  const MuscleActivity({
    required this.level,
    required this.envelopePct,
    required this.earlyActivation,
  });

  final ActivityLevel level;

  /// Adım döngüsü boyunca aktivite zarfı (seans içi normalize, %).
  final List<double> envelopePct;

  /// Ayak havadayken ya da ilk temasta aktivite var mı (spastisiteyle uyumlu).
  final bool earlyActivation;
}

/// Makas yürüyüşü (ToF) ölçüleri.
class ScissorMetrics {
  const ScissorMetrics({
    required this.events,
    required this.minAnkleDistanceCm,
    this.thresholdCm = 5,
  });

  /// Ayak bilekleri arası mesafenin eşiğin altına düştüğü adım sayısı.
  final int events;
  final double minAnkleDistanceCm;
  final double thresholdCm;
}

/// Nabız ve oksijen (yürüyüşten önce ve hemen sonra 1'er dk).
class VitalMetrics {
  const VitalMetrics({
    required this.hrRestBpm,
    required this.hrWalkBpm,
    required this.spo2RestPct,
    required this.spo2AfterPct,
  });

  final int hrRestBpm;
  final int hrWalkBpm;
  final int spo2RestPct;
  final int spo2AfterPct;
}
