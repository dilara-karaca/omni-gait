import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:omnigait/app.dart';

void main() {
  testWidgets('Uygulama Ana Sayfa ile açılır ve sekmeler arasında geçilir',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OmniGaitApp());
    await tester.pumpAndSettle();

    // Ana sayfa: alt bar etiketi ve çocuğun yürüyüş başlığı görünür.
    expect(find.text('Ana Sayfa'), findsOneWidget);
    expect(find.text("Elif'in yürüyüşü"), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    // Ölçümler sekmesine geçince başlık da Ölçümler olur.
    await tester.tap(find.text('Ölçümler'));
    await tester.pumpAndSettle();
    expect(find.text('Ölçümler'), findsNWidgets(2));
  });
}
