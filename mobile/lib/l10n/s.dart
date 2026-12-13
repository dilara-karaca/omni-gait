import 'package:flutter/widgets.dart';

import 'strings_data.dart';

/// Uygulama metinleri (Türkçe, İngilizce, Arapça).
/// Kullanım: `final s = S.of(context); s.t('nav.home')`.
class S {
  const S._(this.lang);

  /// 'tr', 'en' ya da 'ar'.
  final String lang;

  static const supportedLanguages = ['tr', 'en', 'ar'];

  static S of(BuildContext context) => forLocale(Localizations.localeOf(context));

  static S forLocale(Locale l) =>
      S._(supportedLanguages.contains(l.languageCode) ? l.languageCode : 'tr');

  /// Anahtara karşılık gelen metin. {ad} biçimindeki yerler [args] ile doldurulur.
  /// Çeviri yoksa Türkçesi, o da yoksa anahtarın kendisi döner.
  String t(String key, [Map<String, Object?> args = const {}]) {
    var s = strings[lang]?[key] ?? strings['tr']![key] ?? key;
    args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
    return s;
  }

  bool get isRtl => lang == 'ar';

  /// Yüzde: Türkçede "%58", diğerlerinde "58%".
  String pct(num v) => lang == 'tr' ? '%${v.round()}' : '${v.round()}%';

  /// Tek ondalıklı yüzde: Türkçede "%3,4", diğerlerinde "3.4%".
  String pct1(num v) {
    final d = dec(v.toDouble(), 1);
    return lang == 'tr' ? '%$d' : '$d%';
  }

  /// Tam sayıysa ondalıksız ("10"), değilse tek ondalıklı ("8,8").
  String num1(double v) =>
      (v - v.roundToDouble()).abs() < 0.05 ? '${v.round()}' : dec(v, 1);

  /// Ondalık sayı: Türkçede virgül ("0,87"), diğerlerinde nokta.
  String dec(double v, [int digits = 1]) {
    final s = v.toStringAsFixed(digits);
    return lang == 'tr' ? s.replaceAll('.', ',') : s;
  }

  String month(int m) => monthNames[lang]![m - 1];

  /// Haftanın günü kısaltması (1 = Pazartesi … 7 = Pazar).
  String weekday(int d) => dayNames[lang]![d - 1];

  /// "26 Kasım" / "November 26".
  String dayMonth(DateTime d) =>
      lang == 'en' ? '${month(d.month)} ${d.day}' : '${d.day} ${month(d.month)}';

  /// "26 Kas" / "Nov 26" (grafik eksenleri için).
  String dayMonthShort(DateTime d) {
    final m = month(d.month);
    return switch (lang) {
      'en' => '${m.substring(0, 3)} ${d.day}',
      'tr' => '${d.day} ${m.substring(0, 3)}',
      _ => '${d.day} $m',
    };
  }

  /// "26 Kasım 2026" / "November 26, 2026".
  String fullDate(DateTime d) =>
      lang == 'en' ? '${dayMonth(d)}, ${d.year}' : '${dayMonth(d)} ${d.year}';
}
