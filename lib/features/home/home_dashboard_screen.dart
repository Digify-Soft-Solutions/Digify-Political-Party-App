import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/config/brand_config.dart';
import '../../core/data/demo_data.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';
import '../documents/documents_screens.dart';
import '../information/information_screens.dart';
import '../membership/membership_screens.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({
    super.key,
    required this.onSwitchTab,
    required this.onOpenDrawer,
  });

  final ValueChanged<int> onSwitchTab;
  final VoidCallback onOpenDrawer;

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final PageController _heroCtrl = PageController();
  final PageController _spotlightCtrl = PageController(viewportFraction: 0.9);
  int _heroIndex = 0;
  int _spotlightIndex = 0;
  bool _loadingDemo = false;

  @override
  void dispose() {
    _heroCtrl.dispose();
    _spotlightCtrl.dispose();
    super.dispose();
  }

  void _triggerSkeletonDemo() {
    setState(() => _loadingDemo = true);
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _loadingDemo = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Menu',
          icon: const Icon(Icons.menu_rounded),
          onPressed: widget.onOpenDrawer,
        ),
        titleSpacing: 0,
        title: Text(
          AppStrings.t(
            context,
            BrandConfig.partyShortHi,
            BrandConfig.partyShortEn,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              showDemoSuccessModal(
                context: context,
                title: AppStrings.t(context, 'खोज पूर्वावलोकन', 'Search Preview'),
                message: AppStrings.t(
                  context,
                  'घोषणाएँ, वीडियो, विभाग और दस्तावेज़ खोजने के लिए चरण 3 में लाइव खोज सक्रिय होगी।',
                  'Live search across announcements, videos, departments, and documents will be wired in Phase 3.',
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageTogglePill(onDark: true)),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, color: AppColors.accent),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          _triggerSkeletonDemo();
          await Future.delayed(const Duration(milliseconds: 800));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: _loadingDemo
              ? const _HomeSkeleton()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Hero Banner Carousel
                    GsapEntrance(
                      child: Container(
                        color: AppColors.primary,
                        child: Column(
                          children: [
                            SizedBox(
                              height: 236,
                              child: PageView.builder(
                                controller: _heroCtrl,
                                itemCount: DemoData.heroBanners.length,
                                onPageChanged: (i) =>
                                    setState(() => _heroIndex = i),
                                itemBuilder: (context, i) {
                                  final slide = DemoData.heroBanners[i];
                                  return Container(
                                    margin: const EdgeInsets.fromLTRB(
                                      14,
                                      12,
                                      14,
                                      8,
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0B2912),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.lg,
                                      ),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.16,
                                        ),
                                      ),
                                    ),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        if (slide.imageAsset != null)
                                          Image.asset(
                                            slide.imageAsset!,
                                            fit: BoxFit.cover,
                                          ),
                                        Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Colors.black.withValues(
                                                  alpha: slide.imageAsset !=
                                                          null
                                                      ? 0.25
                                                      : 0.0,
                                                ),
                                                Colors.black.withValues(
                                                  alpha: slide.imageAsset !=
                                                          null
                                                      ? 0.82
                                                      : 0.25,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 8,
                                                        vertical: 3,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: AppColors.accent,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                      ),
                                                      child: Text(
                                                        slide.tag
                                                            .resolve(context),
                                                        style: const TextStyle(
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: Colors.white,
                                                          letterSpacing: 0.4,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                      slide.title
                                                          .resolve(context),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontSize: 17.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: Colors.white,
                                                        height: 1.25,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      slide.subtitle
                                                          .resolve(context),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.white70,
                                                        height: 1.3,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (slide.imageAsset == null) ...[
                                                const SizedBox(width: 12),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.all(4),
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: Colors.white,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const EmblemLogo(
                                                    size: 68,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  DemoData.heroBanners.length,
                                  (i) => AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    width: i == _heroIndex ? 20 : 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: i == _heroIndex
                                          ? Colors.white
                                          : Colors.white54,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 2. Three Overlapping Icon-Badge Quick-Action Cards
                    GsapEntrance(
                      delay: const Duration(milliseconds: 70),
                      child: Container(
                        color: AppColors.background,
                        padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
                        child: Row(
                          children: [
                            _OverlappingActionCard(
                              accentColor: AppColors.primary,
                              icon: Icons.badge_outlined,
                              label: AppStrings.t(
                                context,
                                'पार्टी से जुड़ें',
                                'Join Party',
                              ),
                              onTap: () => widget.onSwitchTab(2),
                            ),
                            const SizedBox(width: 10),
                            _OverlappingActionCard(
                              accentColor: BrandConfig.infoBlue,
                              icon: Icons.workspace_premium_outlined,
                              label: AppStrings.t(
                                context,
                                'सदस्यता श्रेणियाँ',
                                'Membership Tiers',
                              ),
                              onTap: () => Navigator.of(context).push(
                                gsapPageRoute(const MembershipHubScreen()),
                              ),
                            ),
                            const SizedBox(width: 10),
                            _OverlappingActionCard(
                              accentColor: BrandConfig.volunteerDark,
                              icon: Icons.volunteer_activism_outlined,
                              label: AppStrings.t(
                                context,
                                'स्वयंसेवक बनें',
                                'Join as Volunteer',
                              ),
                              onTap: () => Navigator.of(context).push(
                                gsapPageRoute(const OrgStructureScreen()),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 3. Vision / Constitution Spotlight Carousel
                    GsapEntrance(
                      delay: const Duration(milliseconds: 130),
                      child: Container(
                        color: AppColors.background,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 168,
                              child: PageView.builder(
                                controller: _spotlightCtrl,
                                itemCount: DemoData.spotlights.length,
                                onPageChanged: (i) =>
                                    setState(() => _spotlightIndex = i),
                                itemBuilder: (context, i) {
                                  final item = DemoData.spotlights[i];
                                  return Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: i == 0
                                          ? const Color(0xFF0E3A18)
                                          : const Color(0xFF3E1010),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.lg,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                item.badge.resolve(context),
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white70,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                item.title.resolve(context),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.w800,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              GsapScaleTap(
                                                onTap: () =>
                                                    Navigator.of(context).push(
                                                  gsapPageRoute(
                                                    i == 0
                                                        ? const VisionMissionScreen()
                                                        : const PartyConstitutionScreen(),
                                                  ),
                                                ),
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 12,
                                                    vertical: 5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      AppRadius.pill,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    item.cta.resolve(context),
                                                    style: const TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: AppColors
                                                          .textPrimary,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        if (item.imageAsset != null)
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.md,
                                            ),
                                            child: Image.asset(
                                              item.imageAsset!,
                                              width: 82,
                                              height: 104,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        else
                                          const EmblemLogo(size: 56),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                DemoData.spotlights.length,
                                (i) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  width: i == _spotlightIndex ? 18 : 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: i == _spotlightIndex
                                        ? AppColors.textPrimary
                                        : AppColors.border,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 4. Press Releases / Official Announcements
                    GsapEntrance(
                      delay: const Duration(milliseconds: 190),
                      child: Container(
                        color: AppColors.background,
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionHeader(
                              title: AppStrings.t(
                                context,
                                'प्रेस विज्ञप्ति एवं घोषणाएँ',
                                'PRESS RELEASE & CIRCULARS',
                              ),
                              actionLabel: AppStrings.t(
                                context,
                                'सभी देखें',
                                'View All',
                              ),
                              onAction: () => Navigator.of(context).push(
                                gsapPageRoute(const AnnouncementsScreen()),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 164,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: DemoData.announcements.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (context, i) {
                                  final a = DemoData.announcements[i];
                                  return SizedBox(
                                    width: 285,
                                    child: InstitutionalCard(
                                      onTap: () => Navigator.of(context).push(
                                        gsapPageRoute(
                                          const AnnouncementsScreen(),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: StatusBadge(
                                                  label: a.tag.resolve(context),
                                                  color: AppColors.accent,
                                                  backgroundColor:
                                                      AppColors.accentSoft,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                a.date,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            a.title.resolve(context),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            a.summary.resolve(context),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 14),
                            const DemoModeBanner(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
        ),
      ),
    );
  }
}

class _OverlappingActionCard extends StatelessWidget {
  const _OverlappingActionCard({
    required this.accentColor,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Color accentColor;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GsapScaleTap(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 22),
              width: double.infinity,
              height: 102,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Column(
                children: [
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(AppRadius.md),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
                border: Border.all(color: accentColor, width: 1.5),
              ),
              child: Icon(icon, color: accentColor, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          GsapSkeletonBox(height: 200, borderRadius: 10),
          SizedBox(height: 14),
          GsapSkeletonBox(height: 110, borderRadius: 8),
          SizedBox(height: 14),
          GsapSkeletonBox(height: 140, borderRadius: 8),
        ],
      ),
    );
  }
}

