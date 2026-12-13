/// Bir ölçüm seansı: standart protokolle (10 m git, dön, gel; 3 tur) yapılan
/// yürüyüşün özeti. Parkinson yürüyüş bozukluğu için gereken ölçümleri içerir.
///
/// Eğriler adım döngüsünün %0–100'ü için 101 nokta olarak tutulur
/// ve kullanılan tüm adımların ortalamasıdır.
class GaitSession {
  const GaitSession({
    required this.id,
    required this.date,
    required this.medState,
    required this.hoursSinceDose,
    required this.score,
    required this.usedSteps,
    required this.durationS,
    required this.spatio,
    required this.strideTimesS,
    required this.foot,
    required this.clearance,
    required this.arms,
    required this.trunk,
    required this.freezing,
    required this.turning,
    required this.calfMuscle,
    required this.vitals,
  });

  final String id;
  final DateTime date;

  /// Ölçüm sırasında ilacın etkisi var mıydı? İlaç etkisindeki ve etkisi geçmişken
  /// yapılan ölçümler birbiriyle doğrudan karşılaştırılmaz.
  final MedState medState;

  /// Son ilaç dozundan kaç saat sonra ölçüldü (bilinmiyorsa null).
  final double? hoursSinceDose;

  /// OmniGait yürüyüş skoru (0–100; 100 = sağlıklı yürüyüş).
  final int score;

  /// Analizde kullanılan adım sayısı (gürültülü adımlar elendikten sonra).
  final int usedSteps;

  /// Testin toplam süresi (sn).
  final double durationS;

  final SpatioTemporal spatio; // ayak IMU + FSR

  /// Her bir tam adımın (aynı ayağın iki basışı arası) süresi, sırasıyla (sn).
  /// Adım düzeni grafiği bunu gösterir.
  final List<double> strideTimesS;

  final Sides<FootMetrics> foot; // FSR
  final Sides<double> clearance; // ToF: ayağın yerden en çok kalktığı yükseklik (cm)
  final Sides<ArmSwing> arms; // bileklikler (IMU)
  final TrunkMetrics trunk; // bel IMU
  final FreezingMetrics freezing; // IMU + FSR
  final TurningMetrics turning; // bel IMU
  final Sides<MuscleActivity> calfMuscle; // EMG
  final VitalMetrics vitals; // SpO2 / nabız

  /// Ortalama topuk basma oranı (iki ayak).
  double get heelContactAvgPct =>
      (foot.left.heelContactPct + foot.right.heelContactPct) / 2;

  /// İki ayağın ortalama yerden kalkma yüksekliği (cm).
  double get clearanceAvgCm => (clearance.left + clearance.right) / 2;

  /// Kol sallama farkı: az sallanan kolun çok sallanana göre ne kadar geride kaldığı (%).
  double get armAsymmetryPct {
    final a = arms.left.amplitudeDeg;
    final b = arms.right.amplitudeDeg;
    final hi = a > b ? a : b;
    return hi == 0 ? 0 : (a - b).abs() / hi * 100;
  }
}

/// Ölçüm anında ilacın etkisi.
enum MedState { on, off }

/// Sol ve sağ için aynı türde iki değer.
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
    required this.strideLengthM,
    required this.stepTimeLeftS,
    required this.stepTimeRightS,
    required this.strideTimeCvPct,
    required this.doubleSupportPct,
  });

  final double speedMps; // m/sn
  final double cadenceSpm; // adım/dk
  final double strideLengthM; // m (aynı ayağın iki basışı arası)
  final double stepTimeLeftS; // sn
  final double stepTimeRightS; // sn

  /// Adım süresi değişkenliği (%): adımların birbirinden ne kadar farklı sürdüğü.
  final double strideTimeCvPct;

  /// İki ayağın aynı anda yerde olduğu sürenin adıma oranı (%).
  final double doubleSupportPct;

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
    required this.sensorPressure,
  });

  /// Adımların yüzde kaçında ayak yere topukla değdi.
  final double heelContactPct;

  /// İlk basış şekillerinin oranı (toplam 1).
  final Map<InitialContact, double> initialContactShare;

  /// Bu ayağın toplam vücut yükündeki payı (%).
  final double loadSharePct;

  /// Isı haritası için normalize basınç (0–1), sırasıyla:
  /// topuk, dış kenar, başparmak kökü, serçe parmak kökü, başparmak.
  final List<double> sensorPressure;
}

/// Bileklikteki IMU'dan kol sallama.
class ArmSwing {
  const ArmSwing({required this.amplitudeDeg, required this.curveDeg});

  /// Kolun bir adımda öne-arkaya toplam sallanma açısı (derece).
  final double amplitudeDeg;

  /// Adım döngüsü boyunca kol açısı (101 nokta; + öne, − arkaya).
  final List<double> curveDeg;
}

/// Gövde duruşu (bel IMU).
class TrunkMetrics {
  const TrunkMetrics({required this.forwardLeanDeg, required this.sideLeanDeg});

  /// Yürürken gövdenin öne eğilme açısı (derece; 0 = dik).
  final double forwardLeanDeg;

  /// Gövdenin yana yatma açısı (derece).
  final double sideLeanDeg;
}

/// Testin bir bölümü: yürüme, dönüş ya da donma.
enum TimelineKind { walk, turn, freeze }

class TimelineSegment {
  const TimelineSegment(this.kind, this.fromS, this.toS);
  final TimelineKind kind;
  final double fromS;
  final double toS;
  double get durationS => toS - fromS;
}

/// Donma: yürürken ayakların yere yapışmış gibi durması.
class FreezingMetrics {
  const FreezingMetrics({required this.timeline});

  /// Testin baştan sona akışı. Donmalar burada işaretlidir.
  final List<TimelineSegment> timeline;

  List<TimelineSegment> get episodes =>
      timeline.where((e) => e.kind == TimelineKind.freeze).toList();

  int get count => episodes.length;

  double get totalSeconds => episodes.fold(0.0, (a, e) => a + e.durationS);

  /// Dönüşün hemen ardından başlayan donma sayısı.
  int get duringTurn {
    var n = 0;
    for (var i = 1; i < timeline.length; i++) {
      if (timeline[i].kind == TimelineKind.freeze &&
          timeline[i - 1].kind == TimelineKind.turn) {
        n++;
      }
    }
    return n;
  }
}

/// 180° dönüş ölçüleri (bel IMU): testteki dönüşlerin ortalaması.
class TurningMetrics {
  const TurningMetrics({required this.durationS, required this.steps});
  final double durationS;
  final double steps;
}

/// Kas aktivitesi seviyesi (kullanıcıya gösterilen hali).
enum ActivityLevel { low, medium, high }

/// Baldır kası EMG özeti.
class MuscleActivity {
  const MuscleActivity({required this.level, required this.envelopePct});

  /// Kasın gevşemesi gereken anlarda da kasılı kalma düzeyi (sertlik göstergesi).
  final ActivityLevel level;

  /// Adım döngüsü boyunca aktivite zarfı (seans içi normalize, %).
  final List<double> envelopePct;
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
