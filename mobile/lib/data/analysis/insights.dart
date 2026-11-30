import '../../l10n/s.dart';
import '../models/gait_session.dart';

/// Ekranların üstündeki tek cümlelik, ebeveyn diline uygun yorumlar.
abstract final class Insights {
  /// Ana sayfadaki özet cümle. Son ölçümü bir öncekiyle karşılaştırır.
  static String homeHeadline(S s, GaitSession now, GaitSession? prev) {
    if (prev == null) return s.t('insight.first');
    if (now.withOrthosis != prev.withOrthosis) {
      return s.t(now.withOrthosis ? 'insight.orthosisDiffOn' : 'insight.orthosisDiffOff');
    }
    final heelDelta = now.heelContactAvgPct - prev.heelContactAvgPct;
    final scoreDelta = now.score - prev.score;
    if (heelDelta >= 2) return s.t('insight.heelUp');
    if (scoreDelta >= 2) return s.t('insight.scoreUp');
    if (scoreDelta <= -2 || heelDelta <= -2) return s.t('insight.down');
    return s.t('insight.same');
  }
}
