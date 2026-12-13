import 'dart:math' as math;

import '../../l10n/s.dart';
import '../app_data.dart';
import '../models/gait_session.dart';

/// Bir sonucun durumu: e-Nabız'daki "Normal / Referans Dışı" karşılığı.
enum MetricStatus { onTarget, watch }

/// Sonucun detay sayfasında gösterilecek ayrıntılı grafik.
enum MetricGraph { none, freeze, strides, arms, foot, muscle }

/// Ölçümler ekranındaki gruplar (hedefte olan ölçümler bu başlıklar altında toplanır).
enum MetricGroup { walking, freezing, armsPosture, foot, body }

/// Kullanıcıya gösterilen tek bir ölçüm satırının tanımı.
class MetricDef {
  const MetricDef({
    required this.id,
    required this.sensorKey,
    required this.higherIsBetter,
    required this.extract,
    required this.format,
    required this.axisMin,
    required this.axisMax,
    required this.axisStep,
    this.graph = MetricGraph.none,
  });

  final String id;

  /// Verinin geldiği sensörün metin anahtarı (ör. 'insole').
  final String sensorKey;
  final bool higherIsBetter;
  final double Function(GaitSession s) extract;

  /// Değeri birimiyle yazar: "%58", "24°", "1,02 m/sn".
  final String Function(S s, double v) format;
  final double axisMin;
  final double axisMax;
  final double axisStep;
  final MetricGraph graph;

  /// Doktorun bu hasta için girdiği hedef.
  /// Web panelinden gelir; doktor girmemişse sınır değer kullanılır (her zaman hedefte sayılır).
  double get target =>
      AppData.plan.targets[id] ?? (higherIsBetter ? axisMin : axisMax);

  String name(S s) => s.t('metric.$id.name');

  /// Sade dille 1–2 cümlelik açıklama.
  String plain(S s) => s.t('metric.$id.plain');

  String sensor(S s) => s.t('sensor.$sensorKey');

  String targetText(S s) =>
      s.t(higherIsBetter ? 'target.orAbove' : 'target.orBelow', {'v': format(s, target)});

  MetricStatus statusOf(double v) =>
      (higherIsBetter ? v >= target : v <= target)
          ? MetricStatus.onTarget
          : MetricStatus.watch;
}

class MetricResult {
  const MetricResult(this.def, this.value);
  final MetricDef def;
  final double value;
  MetricStatus get status => def.statusOf(value);
  String display(S s) => def.format(s, value);
}

abstract final class MetricCatalog {
  static String _pct(S s, double v) => s.pct(v);
  static String _deg(S s, double v) => '${v.round()}°';

  static const _levels = ['level.low', 'level.medium', 'level.high'];

  static double _calf(GaitSession s) =>
      math.max(s.calfMuscle.left.level.index, s.calfMuscle.right.level.index).toDouble();

  /// Ölçüm tablosundaki satırlar. Sırası ekrandaki sıradır:
  /// Parkinson'da en önemli olanlar (donma, hız, adım boyu, dönüş) üstte.
  static final List<MetricDef> all = [
    MetricDef(
      id: 'score',
      sensorKey: 'all',
      higherIsBetter: true,
      extract: (s) => s.score.toDouble(),
      format: (s, v) => '${v.round()} / 100',
      axisMin: 40,
      axisMax: 100,
      axisStep: 20,
    ),
    MetricDef(
      id: 'freezing',
      sensorKey: 'footMotion',
      higherIsBetter: false,
      extract: (s) => s.freezing.count.toDouble(),
      format: (s, v) => s.t('common.times', {'n': v.round()}),
      axisMin: 0,
      axisMax: 6,
      axisStep: 2,
      graph: MetricGraph.freeze,
    ),
    MetricDef(
      id: 'speed',
      sensorKey: 'insoleMotion',
      higherIsBetter: true,
      extract: (s) => s.spatio.speedMps,
      format: (s, v) => '${s.dec(v, 2)} ${s.t('unit.mps')}',
      axisMin: 0.6,
      axisMax: 1.4,
      axisStep: 0.2,
    ),
    MetricDef(
      id: 'stride_length',
      sensorKey: 'insoleMotion',
      higherIsBetter: true,
      extract: (s) => s.spatio.strideLengthM,
      format: (s, v) => '${(v * 100).round()} ${s.t('unit.cm')}',
      axisMin: 0.6,
      axisMax: 1.4,
      axisStep: 0.2,
    ),
    MetricDef(
      id: 'turn_time',
      sensorKey: 'waist',
      higherIsBetter: false,
      extract: (s) => s.turning.durationS,
      format: (s, v) => '${s.num1(v)} ${s.t('common.seconds')}',
      axisMin: 1,
      axisMax: 5,
      axisStep: 1,
    ),
    MetricDef(
      id: 'variability',
      sensorKey: 'insoleMotion',
      higherIsBetter: false,
      extract: (s) => s.spatio.strideTimeCvPct,
      format: (s, v) => s.pct1(v),
      axisMin: 0,
      axisMax: 8,
      axisStep: 2,
      graph: MetricGraph.strides,
    ),
    MetricDef(
      id: 'arm_left',
      sensorKey: 'wrist',
      higherIsBetter: true,
      extract: (s) => s.arms.left.amplitudeDeg,
      format: _deg,
      axisMin: 0,
      axisMax: 50,
      axisStep: 10,
      graph: MetricGraph.arms,
    ),
    MetricDef(
      id: 'arm_right',
      sensorKey: 'wrist',
      higherIsBetter: true,
      extract: (s) => s.arms.right.amplitudeDeg,
      format: _deg,
      axisMin: 0,
      axisMax: 50,
      axisStep: 10,
      graph: MetricGraph.arms,
    ),
    MetricDef(
      id: 'clearance',
      sensorKey: 'distance',
      higherIsBetter: true,
      extract: (s) => math.min(s.clearance.left, s.clearance.right),
      format: (s, v) => '${s.num1(v)} ${s.t('unit.cm')}',
      axisMin: 0,
      axisMax: 16,
      axisStep: 4,
    ),
    MetricDef(
      id: 'trunk_lean',
      sensorKey: 'waist',
      higherIsBetter: false,
      extract: (s) => s.trunk.forwardLeanDeg,
      format: _deg,
      axisMin: 0,
      axisMax: 25,
      axisStep: 5,
    ),
    MetricDef(
      id: 'double_support',
      sensorKey: 'insole',
      higherIsBetter: false,
      extract: (s) => s.spatio.doubleSupportPct,
      format: _pct,
      axisMin: 15,
      axisMax: 40,
      axisStep: 5,
    ),
    MetricDef(
      id: 'symmetry',
      sensorKey: 'insoleMotion',
      higherIsBetter: true,
      extract: (s) => s.spatio.stepTimeSymmetryPct,
      format: _pct,
      axisMin: 70,
      axisMax: 100,
      axisStep: 10,
    ),
    MetricDef(
      id: 'heel_contact',
      sensorKey: 'insole',
      higherIsBetter: true,
      extract: (s) => s.heelContactAvgPct,
      format: _pct,
      axisMin: 0,
      axisMax: 100,
      axisStep: 20,
      graph: MetricGraph.foot,
    ),
    MetricDef(
      id: 'calf',
      sensorKey: 'muscle',
      higherIsBetter: false,
      extract: _calf,
      format: (s, v) => s.t(_levels[math.min(2, math.max(0, v.round()))]),
      axisMin: 0,
      axisMax: 2,
      axisStep: 1,
      graph: MetricGraph.muscle,
    ),
    MetricDef(
      id: 'spo2_after',
      sensorKey: 'pulse',
      higherIsBetter: true,
      extract: (s) => s.vitals.spo2AfterPct.toDouble(),
      format: _pct,
      axisMin: 85,
      axisMax: 100,
      axisStep: 5,
    ),
  ];

  static MetricDef byId(String id) => all.firstWhere((d) => d.id == id);

  /// Her ölçümün grubu. Yeni ölçüm eklenirse buraya da eklenmeli.
  static const _groupOf = {
    'score': MetricGroup.walking,
    'speed': MetricGroup.walking,
    'stride_length': MetricGroup.walking,
    'variability': MetricGroup.walking,
    'double_support': MetricGroup.walking,
    'symmetry': MetricGroup.walking,
    'freezing': MetricGroup.freezing,
    'turn_time': MetricGroup.freezing,
    'arm_left': MetricGroup.armsPosture,
    'arm_right': MetricGroup.armsPosture,
    'trunk_lean': MetricGroup.armsPosture,
    'clearance': MetricGroup.foot,
    'heel_contact': MetricGroup.foot,
    'calf': MetricGroup.body,
    'spo2_after': MetricGroup.body,
  };

  static MetricGroup groupOf(MetricDef d) => _groupOf[d.id] ?? MetricGroup.body;

  static List<MetricResult> evaluate(GaitSession s) =>
      [for (final d in all) MetricResult(d, d.extract(s))];

  /// Bir sonuç için tek cümlelik, sade yorum.
  static String sentence(S t, MetricDef d, GaitSession s, GaitSession? prev) {
    final v = d.extract(s);
    var trend = '';
    if (prev != null && prev.medState == s.medState) {
      final pv = d.extract(prev);
      if (d.format(t, pv) == d.format(t, v)) {
        trend = t.t('trend.same');
      } else {
        final better = d.higherIsBetter ? v > pv : v < pv;
        trend = t.t(better ? 'trend.better' : 'trend.worse');
      }
    }
    final tail = t.t(d.statusOf(v) == MetricStatus.onTarget ? 'tail.on' : 'tail.watch');
    return '$trend$tail';
  }
}
