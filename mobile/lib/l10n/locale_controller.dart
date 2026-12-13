import 'package:flutter/widgets.dart';

/// Seçili uygulama dili. Uygulama her zaman Türkçe açılır; kullanıcı Profil'den
/// başka bir dil ya da "telefonun dili" (null) seçebilir.
/// Şimdilik uygulama açıkken tutulur; kalıcı kayıt sunucu/ayarlar ile eklenecek.
final ValueNotifier<Locale?> appLocale = ValueNotifier<Locale?>(const Locale('tr'));

const supportedLocales = [Locale('tr'), Locale('en'), Locale('ar')];
