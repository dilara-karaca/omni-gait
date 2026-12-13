import 'dart:math' as math;

import '../models/gait_session.dart';

/// CİHAZDAN (Raspberry Pi → sunucu) gelecek ölçümlerin ÖRNEK hali.
/// Doktorla ilgili veriler (hedefler, egzersizler, ilaçlar, notlar...) burada DEĞİL;
/// onlar web panelinden gelen tedavi planında (AppData.plan).
///
/// Örnek hasta: Parkinson, sol tarafı daha çok etkilenmiş. Ölçümler ilacın etkisi
/// altındayken yapılmış; tedaviyle yürüyüş yavaş yavaş düzeliyor.
abstract final class MockData {
  /// Eskiden yeniye sıralı ölçümler.
  static final List<GaitSession> sessions = [
    _session('s1', DateTime(2026, 11, 4, 10, 30), p: 0.0, score: 61, freezes: const [2.5, 3.5, 2.0]),
    _session('s2', DateTime(2026, 11, 11, 10, 15), p: 0.2, score: 63, freezes: const [2.0, 3.0, 1.5]),
    _session('s3', DateTime(2026, 11, 18, 10, 40), p: 0.3, score: 62, freezes: const [0, 3.0, 1.5]),
    _session('s4', DateTime(2026, 11, 25, 10, 20), p: 0.55, score: 66, freezes: const [0, 2.0, 1.0]),
    _session('s5', DateTime(2026, 12, 2, 10, 35), p: 0.75, score: 69, freezes: const [0, 1.5, 0]),
    _session('s6', DateTime(2026, 12, 9, 10, 25), p: 1.0, score: 72, freezes: const [0, 1.2, 0]),
  ];

  static GaitSession get latest => sessions.last;
  static GaitSession? get previous =>
      sessions.length > 1 ? sessions[sessions.length - 2] : null;

  /// Verilen ölçümden bir önceki ölçüm (yoksa null).
  static GaitSession? previousOf(GaitSession s) {
    final i = sessions.indexOf(s);
    return i > 0 ? sessions[i - 1] : null;
  }

  /// Bu hafta egzersiz yapılan günler (1 = Pazartesi … 7 = Pazar).
  /// Kullanıcının işaretlerinden oluşur; sunucuya gönderilip doktor panelinde görünecek.
  static const exerciseDoneWeekdays = {1, 2, 3};

  /// Cihaz durumu (örnek).
  static const deviceConnected = true;
  static const deviceBatteryPct = 82;

  // ---------------------------------------------------------------------------
  // Örnek veri üretimi

  static double _g(double x, double mu, double s) =>
      math.exp(-((x - mu) * (x - mu)) / (2 * s * s));

  static List<double> _curve(double Function(double p) f) =>
      List<double>.generate(101, (i) => f(i.toDouble()));

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  /// [p]: tedavideki ilerleme (0 = ilk ölçüm, 1 = son ölçüm).
  /// [freezes]: sırasıyla başlangıçta, 1. dönüşten sonra, 2. dönüşten sonra
  /// yaşanan donmanın süresi (0 = donma yok).
  static GaitSession _session(
    String id,
    DateTime date, {
    required double p,
    required int score,
    required List<double> freezes,
  }) {
    final speed = _lerp(0.86, 1.02, p);
    final stride = _lerp(0.92, 1.08, p);
    final cadence = speed / stride * 120; // adım/dk
    final strideTime = 120 / cadence; // sn
    final cv = _lerp(4.8, 3.4, p);
    final turnS = _lerp(3.4, 2.7, p);

    // Adım süreleri: sabit tohumlu sözde rastgele sapmalarla.
    var seed = id.codeUnits.fold<int>(7, (a, c) => a * 31 + c) & 0x7fffffff;
    double rnd() {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return seed / 0x7fffffff * 2 - 1; // −1 … 1
    }

    final strideTimes = [
      for (var i = 0; i < 30; i++) strideTime * (1 + rnd() * cv / 100 * 1.7),
    ];

    // Test akışı: başlangıç → (yürü, dön) × 3 tur.
    final walkS = 10 / speed;
    final timeline = <TimelineSegment>[];
    var tNow = 0.0;
    void add(TimelineKind k, double d) {
      if (d <= 0) return;
      timeline.add(TimelineSegment(k, tNow, tNow + d));
      tNow += d;
    }

    add(TimelineKind.freeze, freezes[0]);
    for (var lap = 0; lap < 3; lap++) {
      add(TimelineKind.walk, walkS);
      if (lap < 2) {
        add(TimelineKind.turn, turnS);
        add(TimelineKind.freeze, freezes[lap + 1]);
      }
    }

    final armL = _lerp(14, 22, p); // daha çok etkilenen taraf
    final armR = _lerp(30, 34, p);
    final heelL = _lerp(52, 68, p);
    final heelR = _lerp(74, 82, p);

    Map<InitialContact, double> contact(double heel) {
      final heelShare = heel / 100;
      const toe = 0.05;
      final flat = math.max(0.0, 1 - heelShare - toe);
      return {
        InitialContact.heel: heelShare,
        InitialContact.flat: flat,
        InitialContact.toe: toe,
      };
    }

    // Baldır kası: sağlıklıda adımın ortasında çalışır; sertlikte arada da gevşemez.
    double emg(double p0, double base) => base + 65 * _g(p0, 40, 9);

    return GaitSession(
      id: id,
      date: date,
      medState: MedState.on,
      hoursSinceDose: 1.5,
      score: score,
      usedSteps: 52,
      durationS: tNow,
      spatio: SpatioTemporal(
        speedMps: speed,
        cadenceSpm: cadence,
        strideLengthM: stride,
        stepTimeLeftS: strideTime / 2 * _lerp(1.08, 1.04, p),
        stepTimeRightS: strideTime / 2 * _lerp(0.92, 0.96, p),
        strideTimeCvPct: cv,
        doubleSupportPct: _lerp(31, 27, p),
      ),
      strideTimesS: strideTimes,
      foot: Sides(
        left: FootMetrics(
          heelContactPct: heelL,
          initialContactShare: contact(heelL),
          loadSharePct: 47,
          sensorPressure: [heelL / 100, 0.45, 0.80, 0.40, 0.65],
        ),
        right: FootMetrics(
          heelContactPct: heelR,
          initialContactShare: contact(heelR),
          loadSharePct: 53,
          sensorPressure: [heelR / 100, 0.40, 0.70, 0.45, 0.55],
        ),
      ),
      clearance: Sides(left: _lerp(6.5, 8.8, p), right: _lerp(9.5, 11.0, p)),
      arms: Sides(
        left: ArmSwing(
          amplitudeDeg: armL,
          curveDeg: _curve((x) => armL / 2 * math.sin(2 * math.pi * x / 100)),
        ),
        right: ArmSwing(
          amplitudeDeg: armR,
          // Sağ kol sola göre yarım adım geriden gelir.
          curveDeg: _curve((x) => -armR / 2 * math.sin(2 * math.pi * x / 100)),
        ),
      ),
      trunk: TrunkMetrics(forwardLeanDeg: _lerp(14, 10, p), sideLeanDeg: 3),
      freezing: FreezingMetrics(timeline: timeline),
      turning: TurningMetrics(durationS: turnS, steps: _lerp(7, 5, p)),
      calfMuscle: Sides(
        left: MuscleActivity(
          level: p < 0.5 ? ActivityLevel.high : ActivityLevel.medium,
          envelopePct: _curve((x) => emg(x, _lerp(35, 25, p))),
        ),
        right: MuscleActivity(
          level: ActivityLevel.medium,
          envelopePct: _curve((x) => emg(x, 18)),
        ),
      ),
      vitals: VitalMetrics(
        hrRestBpm: 74,
        hrWalkBpm: (_lerp(104, 96, p)).round(),
        spo2RestPct: 97,
        spo2AfterPct: 96,
      ),
    );
  }
}
