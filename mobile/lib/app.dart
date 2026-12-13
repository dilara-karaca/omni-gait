import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'data/stores/display_prefs.dart';
import 'l10n/locale_controller.dart';
import 'navigation/main_shell.dart';

class OmniGaitApp extends StatelessWidget {
  const OmniGaitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([appLocale, DisplayPrefs.instance.textSize]),
      builder: (context, child) => MaterialApp(
        title: 'OmniGait',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        // Dil: kullanıcı seçtiyse o, seçmediyse telefonun dili (desteklenmiyorsa Türkçe).
        // Arapça seçilince ekran düzeni otomatik olarak sağdan sola döner.
        locale: appLocale.value,
        supportedLocales: supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        localeResolutionCallback: (device, supported) {
          for (final l in supported) {
            if (l.languageCode == device?.languageCode) return l;
          }
          return supported.first;
        },
        // Yazı boyutu: telefonun ayarı × uygulamadaki seçim.
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          final factor = DisplayPrefs.instance.textSize.value.scale;
          return MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear(mq.textScaler.scale(1) * factor),
            ),
            child: child!,
          );
        },
        home: const MainShell(),
      ),
    );
  }
}
