import '../../l10n/s.dart';
import '../models/gait_session.dart';

/// Ekranların üstündeki tek cümlelik, sade yorumlar.
abstract final class Insights {
  /// Ana sayfadaki özet cümle. Son ölçümü bir öncekiyle karşılaştırır.
  static String homeHeadline(S s, GaitSession now, GaitSession? prev) {
    if (prev == null) return s.t('insight.first');
    if (now.medState != prev.medState) {
      return s.t(now.medState == MedState.on ? 'insight.medDiffOn' : 'insight.medDiffOff');
    }
    final freezeDelta = now.freezing.count - prev.freezing.count;
    final strideDelta = now.spatio.strideLengthM - prev.spatio.strideLengthM;
    final scoreDelta = now.score - prev.score;
    if (freezeDelta < 0) return s.t('insight.freezeDown');
    if (freezeDelta > 0) return s.t('insight.freezeUp');
    if (strideDelta >= 0.02) return s.t('insight.strideUp');
    if (scoreDelta >= 2) return s.t('insight.scoreUp');
    if (scoreDelta <= -2) return s.t('insight.down');
    return s.t('insight.same');
  }

  /// "İlaç etkisindeyken · son dozdan 1,5 saat sonra" gibi ölçüm koşulu.
  static String medCondition(S s, GaitSession x) {
    final state = s.t(x.medState == MedState.on ? 'med.on' : 'med.off');
    final h = x.hoursSinceDose;
    return h == null ? state : '$state · ${s.t('med.hoursAfter', {'h': s.num1(h)})}';
  }
}
