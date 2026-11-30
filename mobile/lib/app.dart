import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'navigation/main_shell.dart';

class OmniGaitApp extends StatelessWidget {
  const OmniGaitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OmniGait',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const MainShell(),
    );
  }
}
