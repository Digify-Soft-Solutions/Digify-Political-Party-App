import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rpp_akhand_bharat/main.dart';

void main() {
  testWidgets('RPP App navigates all 5 tabs cleanly on compact 360x740 screen', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const RppApp());
    expect(find.text('राष्ट्रीय परिवर्तन पार्टी (अखंड भारत)'), findsOneWidget);

    // Advance past splash timer -> MainShell
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pumpAndSettle();

    expect(find.text('Join Party'), findsOneWidget);

    for (final tabLabel in ['Video', 'My RPP', 'Live', 'More', 'Home']) {
      await tester.tap(find.text(tabLabel).last);
      await tester.pumpAndSettle();
    }
  });
}
