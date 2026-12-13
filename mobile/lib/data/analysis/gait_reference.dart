/// Sağlıklı yürüyüş için yaklaşık referans değerler (grafiklerdeki gri bantlar).
/// Hedefler bunlar değildir; hedefleri doktor her hasta için web panelinden girer.
abstract final class GaitReference {
  /// Sağlıklı yürüyüşte kolun öne-arkaya toplam sallanma açısı (derece).
  static const armSwingDeg = 35.0;

  /// Sağlıklı yürüyüşte adım süresi değişkenliği genellikle bunun altındadır (%).
  static const strideCvPct = 2.5;
}
