import 'dart:math' as math;

import '../../shared/utils/number_format.dart';
import '../mock/mock_data.dart';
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
    required this.name,
    required this.sensor,
    required this.higherIsBetter,
    required this.extract,
    required this.format,
    required this.plain,
    required this.axisMin,
    required this.axisMax,
    required this.axisStep,
    this.graph = MetricGraph.none,
  });

  final String id;
  final String name;

  /// Verinin geldiği sensör.
  final String sensor;
  final bool higherIsBetter;
  final double Function(GaitSession s) extract;

  /// Değeri birimiyle yazar: "%58", "24°", "0,87 m/sn".
  final String Function(double v) format;

  /// Ebeveyn diliyle 1–2 cümlelik açıklama.
  final String plain;
  final double axisMin;
  final double axisMax;
  final double axisStep;
  final MetricGraph graph;

  /// Doktorun bu çocuk için girdiği hedef.
  double get target => MockData.targets[id]!;

  String get targetText => '${format(target)} ${higherIsBetter ? 've üstü' : 've altı'}';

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
  String get display => def.format(value);
}

abstract final class MetricCatalog {
  static String _pct(double v) => '%${v.round()}';
  static String _deg(double v) => '${v.round()}°';

  static const _levels = ['Düşük', 'Orta', 'Yüksek'];

  static double _kneeStance(GaitSession s) =>
      (GaitMetrics.midStance(s.knee.left) + GaitMetrics.midStance(s.knee.right)) / 2;

  static double _calf(GaitSession s) =>
      math.max(s.calfMuscle.left.level.index, s.calfMuscle.right.level.index).toDouble();

  /// Ölçüm tablosundaki satırlar (sırası ekrandaki sıradır).
  static final List<MetricDef> all = [
    MetricDef(
      id: 'score',
      name: 'Yürüyüş skoru',
      sensor: 'Tüm sensörler',
      higherIsBetter: true,
      extract: (s) => s.score.toDouble(),
      format: (v) => '${v.round()} / 100',
      plain: 'Yürüyüşün genel durumunu tek sayıyla özetler. 100, sağlıklı bir '
          'çocuğun yürüyüşüdür. Yükselmesi yürüyüşün düzeldiğini gösterir.',
      axisMin: 40,
      axisMax: 100,
      axisStep: 20,
    ),
    MetricDef(
      id: 'heel_left',
      name: 'Topuk basma (sol)',
      sensor: 'Tabanlık',
      higherIsBetter: true,
      extract: (s) => s.foot.left.heelContactPct,
      format: _pct,
      plain: 'Sol ayakla atılan adımların yüzde kaçında topuğun yere değdiğini '
          'gösterir. Artması, parmak ucuna basmanın azaldığı anlamına gelir.',
      axisMin: 0,
      axisMax: 100,
      axisStep: 20,
      graph: MetricGraph.foot,
    ),
    MetricDef(
      id: 'heel_right',
      name: 'Topuk basma (sağ)',
      sensor: 'Tabanlık',
      higherIsBetter: true,
      extract: (s) => s.foot.right.heelContactPct,
      format: _pct,
      plain: 'Sağ ayakla atılan adımların yüzde kaçında topuğun yere değdiğini '
          'gösterir. Artması, parmak ucuna basmanın azaldığı anlamına gelir.',
      axisMin: 0,
      axisMax: 100,
      axisStep: 20,
      graph: MetricGraph.foot,
    ),
    MetricDef(
      id: 'knee_stance',
      name: 'Basarken diz bükülmesi',
      sensor: 'Hareket sensörü',
      higherIsBetter: false,
      extract: _kneeStance,
      format: _deg,
      plain: 'Ayak yerdeyken dizin ne kadar bükük durduğunu gösterir. Fazla '
          'olması çömelerek yürüme demektir. Azalması iyiye işarettir.',
      axisMin: 0,
      axisMax: 40,
      axisStep: 10,
      graph: MetricGraph.knee,
    ),
    MetricDef(
      id: 'pelvis_tilt',
      name: 'Kalçanın öne eğimi',
      sensor: 'Hareket sensörü',
      higherIsBetter: false,
      extract: (s) => s.pelvis.anteriorTiltDeg,
      format: _deg,
      plain: 'Yürürken kalçanın öne ne kadar eğildiğini gösterir. Fazla olması '
          'kalça kaslarının gergin olduğunu gösterebilir.',
      axisMin: 0,
      axisMax: 30,
      axisStep: 10,
      graph: MetricGraph.hip,
    ),
    MetricDef(
      id: 'symmetry',
      name: 'Sağ–sol denge',
      sensor: 'Tabanlık + hareket sensörü',
      higherIsBetter: true,
      extract: (s) => s.spatio.stepTimeSymmetryPct,
      format: _pct,
      plain: 'İki bacağın adımlarının ne kadar eşit olduğunu gösterir. %100 tam '
          'eşit demektir.',
      axisMin: 60,
      axisMax: 100,
      axisStep: 10,
    ),
    MetricDef(
      id: 'speed',
      name: 'Yürüme hızı',
      sensor: 'Hareket sensörü',
      higherIsBetter: true,
      extract: (s) => s.spatio.speedMps,
      format: (v) => '${fmtNum(v, 2)} m/sn',
      plain: '10 metrelik yolda ölçülen yürüme hızıdır. Çocuğun günlük hayatta ne '
          'kadar rahat hareket ettiğinin en önemli göstergelerinden biridir.',
      axisMin: 0.4,
      axisMax: 1.4,
      axisStep: 0.2,
    ),
    MetricDef(
      id: 'scissor',
      name: 'Bacakların çaprazlanması',
      sensor: 'Mesafe sensörü',
      higherIsBetter: false,
      extract: (s) => s.scissor.events.toDouble(),
      format: (v) => '${v.round()} adım',
      plain: 'Yürürken iki bacağın birbirine çok yaklaştığı ya da çaprazlandığı '
          'adım sayısıdır. Sık olması takılma ve düşme riskini artırır.',
      axisMin: 0,
      axisMax: 10,
      axisStep: 2,
    ),
    MetricDef(
      id: 'calf',
      name: 'Baldır kası sertliği',
      sensor: 'Kas sensörü',
      higherIsBetter: false,
      extract: _calf,
      format: (v) => _levels[math.min(2, math.max(0, v.round()))],
      plain: 'Baldır kasının yürürken ne kadar ve ne zaman kasıldığına göre '
          'hesaplanır. Yüksek olması parmak ucuna basmayla ilişkili olabilir. '
          'Tanı koymaz, doktorunuz muayeneyle birlikte değerlendirir.',
      axisMin: 0,
      axisMax: 2,
      axisStep: 1,
      graph: MetricGraph.muscle,
    ),
    MetricDef(
      id: 'pci',
      name: 'Yorulma değeri',
      sensor: 'Nabız sensörü',
      higherIsBetter: false,
      extract: (s) => s.physiologicalCostIndex,
      format: (v) => fmtNum(v, 2),
      plain: 'Yürümenin çocuğu ne kadar yorduğunu gösterir. Nabızdaki artışın '
          'yürüme hızına bölünmesiyle bulunur. Düşük olması iyidir.',
      axisMin: 0,
      axisMax: 1.2,
      axisStep: 0.3,
    ),
    MetricDef(
      id: 'spo2_after',
      name: 'Oksijen (yürüyüş sonrası)',
      sensor: 'Nabız sensörü',
      higherIsBetter: true,
      extract: (s) => s.vitals.spo2AfterPct.toDouble(),
      format: _pct,
      plain: 'Kandaki oksijen düzeyidir. Yürüyüşten sonra düşmesi beklenen bir '
          'durum değildir.',
      axisMin: 85,
      axisMax: 100,
      axisStep: 5,
    ),
  ];

  static MetricDef byId(String id) => all.firstWhere((d) => d.id == id);

  static List<MetricResult> evaluate(GaitSession s) =>
      [for (final d in all) MetricResult(d, d.extract(s))];

  /// Bir sonuç için tek cümlelik, sade yorum.
  static String sentence(MetricDef d, GaitSession s, GaitSession? prev) {
    final v = d.extract(s);
    var trend = '';
    if (prev != null && prev.withOrthosis == s.withOrthosis) {
      final pv = d.extract(prev);
      if (d.format(pv) == d.format(v)) {
        trend = 'Geçen ölçümle aynı. ';
      } else {
        final better = d.higherIsBetter ? v > pv : v < pv;
        trend = better
            ? 'Geçen ölçüme göre iyileşti. '
            : 'Geçen ölçüme göre biraz geriledi. ';
      }
    }
    final tail = d.statusOf(v) == MetricStatus.onTarget
        ? 'Doktorunuzun hedefinde.'
        : 'Henüz hedefe ulaşmadı, doktorunuz takip ediyor.';
    return '$trend$tail';
  }
}
