import 'dart:math' as math;

import '../../l10n/s.dart';
import '../app_data.dart';
import '../models/gait_session.dart';
import 'gait_metrics.dart';

/// Bir sonucun durumu: e-Nabız'daki "Normal / Referans Dışı" karşılığı.
enum MetricStatus { onTarget, watch }

/// Sonucun detay sayfasında gösterilecek grafik.
enum MetricGraph { none, foot, knee, hip, muscle }

/// Ebeveyne gösterilen tek bir ölçüm satırının tanımı.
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

  /// Değeri birimiyle yazar: "%58", "24°", "0,87 m/sn".
  final String Function(S s, double v) format;
  final double axisMin;
  final double axisMax;
  final double axisStep;
  final MetricGraph graph;

  /// Doktorun bu çocuk için girdiği hedef.
  /// Web panelinden gelir; doktor girmemişse sınır değer kullanılır (her zaman hedefte sayılır).
  double get target =>
      AppData.plan.targets[id] ?? (higherIsBetter ? axisMin : axisMax);

  String name(S s) => s.t('metric.$id.name');

  /// Ebeveyn diliyle 1–2 cümlelik açıklama.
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

  static double _kneeStance(GaitSession s) =>
      (GaitMetrics.midStance(s.knee.left) + GaitMetrics.midStance(s.knee.right)) / 2;

  static double _calf(GaitSession s) =>
      math.max(s.calfMuscle.left.level.index, s.calfMuscle.right.level.index).toDouble();

  /// Ölçüm tablosundaki satırlar (sırası ekrandaki sıradır).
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
      id: 'heel_left',
      sensorKey: 'insole',
      higherIsBetter: true,
      extract: (s) => s.foot.left.heelContactPct,
      format: _pct,
      axisMin: 0,
      axisMax: 100,
      axisStep: 20,
      graph: MetricGraph.foot,
    ),
    MetricDef(
      id: 'heel_right',
      sensorKey: 'insole',
      higherIsBetter: true,
      extract: (s) => s.foot.right.heelContactPct,
      format: _pct,
      axisMin: 0,
      axisMax: 100,
      axisStep: 20,
      graph: MetricGraph.foot,
    ),
    MetricDef(
      id: 'knee_stance',
      sensorKey: 'motion',
      higherIsBetter: false,
      extract: _kneeStance,
      format: _deg,
      axisMin: 0,
      axisMax: 40,
      axisStep: 10,
      graph: MetricGraph.knee,
    ),
    MetricDef(
      id: 'pelvis_tilt',
      sensorKey: 'motion',
      higherIsBetter: false,
      extract: (s) => s.pelvis.anteriorTiltDeg,
      format: _deg,
      axisMin: 0,
      axisMax: 30,
      axisStep: 10,
      graph: MetricGraph.hip,
    ),
    MetricDef(
      id: 'symmetry',
      sensorKey: 'insoleMotion',
      higherIsBetter: true,
      extract: (s) => s.spatio.stepTimeSymmetryPct,
      format: _pct,
      axisMin: 60,
      axisMax: 100,
      axisStep: 10,
    ),
    MetricDef(
      id: 'speed',
      sensorKey: 'motion',
      higherIsBetter: true,
      extract: (s) => s.spatio.speedMps,
      format: (s, v) => '${s.dec(v, 2)} ${s.t('unit.mps')}',
      axisMin: 0.4,
      axisMax: 1.4,
      axisStep: 0.2,
    ),
    MetricDef(
      id: 'scissor',
      sensorKey: 'distance',
      higherIsBetter: false,
      extract: (s) => s.scissor.events.toDouble(),
      format: (s, v) => s.t('common.steps', {'n': v.round()}),
      axisMin: 0,
      axisMax: 10,
      axisStep: 2,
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
      id: 'pci',
      sensorKey: 'pulse',
      higherIsBetter: false,
      extract: (s) => s.physiologicalCostIndex,
      format: (s, v) => s.dec(v, 2),
      axisMin: 0,
      axisMax: 1.2,
      axisStep: 0.3,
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

  static List<MetricResult> evaluate(GaitSession s) =>
      [for (final d in all) MetricResult(d, d.extract(s))];

  /// Bir sonuç için tek cümlelik, sade yorum.
  static String sentence(S t, MetricDef d, GaitSession s, GaitSession? prev) {
    final v = d.extract(s);
    var trend = '';
    if (prev != null && prev.withOrthosis == s.withOrthosis) {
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
