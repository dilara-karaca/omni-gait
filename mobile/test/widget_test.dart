import 'package:flutter_test/flutter_test.dart';

import 'package:omnigait/app.dart';

void main() {
  testWidgets('Uygulama Ana Sayfa ile açılır ve sekmeler arasında geçilir',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OmniGaitApp());
    await tester.pumpAndSettle();

    // Ana sayfa: alt bar etiketi, başlık ve son ölçüm özeti görünür.
    expect(find.text('Ana Sayfa'), findsOneWidget);
    expect(find.text("Elif'in yürüyüşü"), findsOneWidget);
    expect(find.text('Son ölçüm sonuçları'), findsOneWidget);

    // Ölçümlerim sekmesine geçince başlık da Ölçümlerim olur.
    await tester.tap(find.text('Ölçümlerim'));
    await tester.pumpAndSettle();
    expect(find.text('Ölçümlerim'), findsNWidgets(2));
  });
}
