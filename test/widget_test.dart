import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rpp_akhand_bharat/core/config/brand_config.dart';
import 'package:rpp_akhand_bharat/core/data/demo_data.dart';
import 'package:rpp_akhand_bharat/core/data/party_content.dart';
import 'package:rpp_akhand_bharat/main.dart';

void main() {
  test('Phase 3A data integrity: 14 chapters, 31 articles, 10 objectives, offices', () {
    expect(PartyContent.constitutionChapters.length, 14);
    final numberedArticles = PartyContent.constitutionChapters
        .expand((c) => c.articles)
        .where((a) => a.number > 0)
        .map((a) => a.number)
        .toList();
    expect(numberedArticles.length, 31);
    expect(numberedArticles.toSet().length, 31);
    expect(PartyContent.article5Objectives.length, 10);
    expect(PartyContent.proposedOperationalHierarchy.length, 9);
    expect(PartyContent.morchas.length, 3);
    expect(BrandConfig.nationalHqEn, 'Lucknow, Uttar Pradesh, India');
    expect(BrandConfig.centralOfficeEn, 'Noida, Gautam Buddha Nagar, Uttar Pradesh, India');
    expect(DemoData.announcements, isEmpty);
    expect(DemoData.videos, isEmpty);
    expect(DemoData.events, isEmpty);
  });

  testWidgets('RPP App navigates all 4 tabs & verifies factual content on 360x740', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const RppApp());
    expect(find.text(BrandConfig.partyNameHi), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pumpAndSettle();

    expect(find.text('Join Party'), findsOneWidget);
    expect(find.text('No official announcements available.'), findsOneWidget);

    for (final tabLabel in ['Videos', 'Menu', 'Join', 'Home']) {
      await tester.tap(find.text(tabLabel).last);
      await tester.pumpAndSettle();
    }
  });
}
