import 'package:flutter/widgets.dart';

/// Seçili uygulama dili. null = telefonun dili.
/// Şimdilik uygulama açıkken tutulur; kalıcı kayıt sunucu/ayarlar ile eklenecek.
final ValueNotifier<Locale?> appLocale = ValueNotifier<Locale?>(null);

const supportedLocales = [Locale('tr'), Locale('en'), Locale('ar')];
