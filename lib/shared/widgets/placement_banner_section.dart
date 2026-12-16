import 'package:material_ui/material_ui.dart';
import '../../core/data/phase1_demo_models.dart';
import '../../core/data/supabase_repository.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';

/// Reusable placement-aware banner section backed by Supabase [hero_banners].
/// Returns [SizedBox.shrink] when no active banner is assigned to [placement]
/// so zero blank space is rendered.
class PlacementBannerSection extends StatelessWidget {
  const PlacementBannerSection({
    super.key,
    required this.placement,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 4),
    this.height = 148,
  });

  final BannerPlacementKey placement;
  final EdgeInsetsGeometry padding;
  final double height;

  String get _placementKey {
    switch (placement) {
      case BannerPlacementKey.homeTopCarousel:
        return 'home_top_carousel';
      case BannerPlacementKey.homeMiddleSection:
        return 'home_middle_section';
      case BannerPlacementKey.membershipPage:
        return 'membership_page';
      case BannerPlacementKey.announcementsPage:
        return 'announcements_page';
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = RppSupabaseRepository.instance;
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final matching = repo.banners
            .where((b) => b.placement == _placementKey)
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

        if (matching.isEmpty) {
          return const SizedBox.shrink();
        }

        final banner = matching.first;
        final isHindi = AppStrings.t(context, 'hi', 'en') == 'hi';

        return Padding(
          padding: padding,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.borderLight),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (banner.imageUrl.isNotEmpty)
                  SizedBox(
                    height: height,
                    width: double.infinity,
                    child: Image.network(
                      banner.imageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: AppColors.primarySoft,
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stack) => Container(
                        color: AppColors.primarySoft,
                        padding: const EdgeInsets.all(16),
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isHindi ? banner.tagHi : banner.tagEn,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isHindi ? banner.titleHi : banner.titleEn,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
