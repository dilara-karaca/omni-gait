import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:omnigait/app.dart';
import 'package:omnigait/l10n/locale_controller.dart';

void main() {
  testWidgets('Uygulama Ana Sayfa ile açılır ve sekmeler arasında geçilir',
      (WidgetTester tester) async {
    appLocale.value = const Locale('tr');
    await tester.pumpWidget(const OmniGaitApp());
    await tester.pumpAndSettle();

    expect(find.text('Ana Sayfa'), findsOneWidget);
    expect(find.text('Yürüyüş özeti'), findsOneWidget);
    expect(find.text('Son ölçüm sonuçları'), findsOneWidget);

    await tester.tap(find.text('Ölçümlerim'));
    await tester.pumpAndSettle();
    expect(find.text('Ölçümlerim'), findsNWidgets(2));

    await tester.tap(find.text('Egzersizler'));
    await tester.pumpAndSettle();
    expect(find.text('Egzersizler'), findsNWidgets(2));

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Hasta bilgileri'), findsOneWidget);
  });

  testWidgets('Dil İngilizce ve Arapça olarak değiştirilebilir',
      (WidgetTester tester) async {
    appLocale.value = const Locale('en');
    await tester.pumpWidget(const OmniGaitApp());
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Latest results'), findsOneWidget);

    appLocale.value = const Locale('ar');
    await tester.pumpAndSettle();
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('الرئيسية'))), TextDirection.rtl);

    appLocale.value = const Locale('tr');
  });
}
