import 'dart:math' as math;

import '../models/gait_session.dart';

/// CİHAZDAN (Raspberry Pi → sunucu) gelecek ölçümlerin ÖRNEK hali.
/// Doktorla ilgili veriler (hedefler, egzersizler, ilaçlar, notlar...) burada DEĞİL;
/// onlar web panelinden gelen tedavi planında (AppData.plan).
abstract final class MockData {
  /// Eskiden yeniye sıralı ölçümler.
  static final List<GaitSession> sessions = [
    _session('s1', DateTime(2026, 10, 22), score: 63, heelL: 41, heelR: 72, crouch: 8),
    _session('s2', DateTime(2026, 10, 29), score: 65, heelL: 44, heelR: 74, crouch: 7),
    _session('s3', DateTime(2026, 11, 5), score: 64, heelL: 46, heelR: 75, crouch: 7),
    _session('s4', DateTime(2026, 11, 12), score: 67, heelL: 50, heelR: 77, crouch: 6),
    _session('s5', DateTime(2026, 11, 19), score: 68, heelL: 52, heelR: 78, crouch: 5),
    _session('s6', DateTime(2026, 11, 26), score: 72, heelL: 58, heelR: 81, crouch: 4),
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
  /// Ebeveynin işaretlerinden oluşur; sunucuya gönderilip doktor panelinde görünecek.
  static const exerciseDoneWeekdays = {1, 2, 3};

  /// Cihaz durumu (örnek).
  static const deviceConnected = true;
  static const deviceBatteryPct = 82;

  // ---------------------------------------------------------------------------
  // Örnek eğri üretimi (adım döngüsünün %0–100'ü, 101 nokta)

  static double _g(double x, double mu, double s) =>
      math.exp(-((x - mu) * (x - mu)) / (2 * s * s));

  static List<double> _curve(double Function(double p) f) =>
      List<double>.generate(101, (i) => f(i.toDouble()));

  /// Sağlıklı diz eğrisi: temasta ~5°, yük alırken ~18°, salınımda ~60°.
  static double normalKnee(double p) => 4 + 14 * _g(p, 14, 7) + 56 * _g(p, 72, 11);

  /// Sağlıklı kalça eğrisi (fleksiyon +, ekstansiyon −).
  static double normalHip(double p) => 10 + 22 * math.cos(2 * math.pi * (p - 88) / 100);

  static GaitSession _session(
    String id,
    DateTime date, {
    required int score,
    required double heelL,
    required double heelR,
    required double crouch, // basma evresindeki fazladan diz bükülmesi (°)
  }) {
    // SP örneği: basarken diz bükük kalıyor (çömelerek yürüme eğilimi),
    // salınımdaki diz bükülmesi azalmış. Sol taraf biraz daha etkilenmiş.
    double kneeCp(double p, double extra) =>
        normalKnee(p) + (crouch + extra) * (1 - _g(p, 72, 14)) - 6 * _g(p, 72, 11);
    double hipCp(double p, double extra) => normalHip(p) + crouch + extra;
    // Baldır kası: sağlıklıda basma ortası-sonu; SP'de ilk temasta da aktif.
    double emg(double p, double early) =>
        15 + 70 * _g(p, 40, 9) + early * (_g(p, 2, 5) + _g(p, 98, 5));

    double toeShare(double heel) => math.min(1.0, math.max(0.0, (100 - heel) / 100 * 0.7));

    Map<InitialContact, double> contact(double heel) {
      final toe = toeShare(heel);
      final heelShare = heel / 100 * 0.9;
      final flat = math.max(0.0, 1 - toe - heelShare);
      final sum = toe + heelShare + flat;
      return {
        InitialContact.heel: heelShare / sum,
        InitialContact.flat: flat / sum,
        InitialContact.toe: toe / sum,
      };
    }

    return GaitSession(
      id: id,
      date: date,
      withOrthosis: true,
      score: score,
      usedSteps: 142,
      spatio: SpatioTemporal(
        speedMps: 0.78 + (score - 63) * 0.01,
        cadenceSpm: 112,
        stepLengthM: 0.42,
        stepTimeLeftS: 0.62 - (score - 63) * 0.004,
        stepTimeRightS: 0.55,
      ),
      foot: Sides(
        left: FootMetrics(
          heelContactPct: heelL,
          initialContactShare: contact(heelL),
          loadSharePct: 46,
          medialLoadPct: 58,
          sensorPressure: [heelL / 100, 0.35, 0.85, 0.40, 0.70],
        ),
        right: FootMetrics(
          heelContactPct: heelR,
          initialContactShare: contact(heelR),
          loadSharePct: 54,
          medialLoadPct: 55,
          sensorPressure: [heelR / 100, 0.40, 0.65, 0.45, 0.55],
        ),
      ),
      knee: Sides(
        left: _curve((p) => kneeCp(p, 4)),
        right: _curve((p) => kneeCp(p, 0)),
      ),
      hip: Sides(
        left: _curve((p) => hipCp(p, 3)),
        right: _curve((p) => hipCp(p, 0)),
      ),
      pelvis: PelvisMetrics(anteriorTiltDeg: 14 + crouch * 0.5, obliquityRangeDeg: 7),
      calfMuscle: Sides(
        left: MuscleActivity(
          level: crouch > 6 ? ActivityLevel.high : ActivityLevel.medium,
          envelopePct: _curve((p) => emg(p, 45)),
          earlyActivation: true,
        ),
        right: MuscleActivity(
          level: ActivityLevel.medium,
          envelopePct: _curve((p) => emg(p, 25)),
          earlyActivation: true,
        ),
      ),
      scissor: ScissorMetrics(events: (crouch * 0.6).round(), minAnkleDistanceCm: 4.2),
      vitals: VitalMetrics(
        hrRestBpm: 92,
        hrWalkBpm: 132 - (score - 63),
        spo2RestPct: 98,
        spo2AfterPct: 97,
      ),
    );
  }
}
