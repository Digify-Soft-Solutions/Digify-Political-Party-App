import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rpp_akhand_bharat/core/config/supabase_config.dart';
import 'package:rpp_akhand_bharat/core/data/phase1_demo_models.dart';
import 'package:rpp_akhand_bharat/core/data/supabase_repository.dart';
import 'package:rpp_akhand_bharat/core/localization/app_strings.dart';
import 'package:rpp_akhand_bharat/features/documents/documents_screens.dart';
import 'package:rpp_akhand_bharat/shared/widgets/placement_banner_section.dart';

void main() {
  test('SupabaseConfig reports unconfigured when dart-defines omitted', () {
    expect(SupabaseConfig.isConfigured, isFalse);
    expect(SupabaseConfig.clientOrNull, isNull);
  });

  testWidgets('AnnouncementsScreen renders genuine empty state without demo data', (tester) async {
    final locale = LocaleController();
    locale.setLanguage(AppLanguage.en);
    await tester.pumpWidget(
      AppLocaleScope(
        controller: locale,
        child: const MaterialApp(home: AnnouncementsScreen()),
      ),
    );
    await tester.pump();
    expect(find.textContaining('No official announcements available'), findsOneWidget);
    locale.dispose();
  });

  testWidgets('PlacementBannerSection collapses cleanly when no banners exist', (tester) async {
    final locale = LocaleController();
    await tester.pumpWidget(
      AppLocaleScope(
        controller: locale,
        child: const MaterialApp(
          home: Scaffold(
            body: PlacementBannerSection(placement: BannerPlacementKey.homeMiddleSection),
          ),
        ),
      ),
    );
    expect(find.byType(SizedBox), findsWidgets);
    expect(RppSupabaseRepository.instance.banners, isEmpty);
    locale.dispose();
  });
}

