import 'package:flutter/material.dart';

import 'app.dart';
import 'data/app_data.dart';
import 'data/repository/care_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Tedavi planı (doktor / fizyoterapistin girdikleri). Web hazır olunca
  // MockCareRepository yerine sunucudan okuyan sınıf verilecek.
  await AppData.load(const MockCareRepository());
  runApp(const OmniGaitApp());
}
