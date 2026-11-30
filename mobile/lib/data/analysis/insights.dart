import '../models/gait_session.dart';

/// Ekranların üstündeki tek cümlelik, ebeveyn diline uygun yorumlar.
abstract final class Insights {
  /// Ana sayfadaki özet cümle. Son ölçümü bir öncekiyle karşılaştırır.
  static String homeHeadline(GaitSession now, GaitSession? prev) {
    if (prev == null) {
      return 'İlk ölçüm tamamlandı. Sonraki ölçümlerle gelişimi birlikte izleyeceğiz.';
    }
    if (now.withOrthosis != prev.withOrthosis) {
      return 'Bu ölçüm ${now.withOrthosis ? 'ortezli' : 'ortezsiz'} yapıldı, '
          'bir öncekiyle doğrudan karşılaştırılmamalı.';
    }
    final heelDelta = now.heelContactAvgPct - prev.heelContactAvgPct;
    final scoreDelta = now.score - prev.score;
    if (heelDelta >= 2) return 'Topuk basma oranı geçen ölçüme göre arttı.';
    if (scoreDelta >= 2) return 'Yürüyüş skoru geçen ölçüme göre yükseldi.';
    if (scoreDelta <= -2 || heelDelta <= -2) {
      return 'Bu ölçümde küçük bir düşüş var. Doktorunuz değerlendirecek.';
    }
    return 'Değerler geçen ölçümle benzer.';
  }
}
