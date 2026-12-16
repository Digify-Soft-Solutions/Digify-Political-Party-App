import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/config/brand_config.dart';
import '../../core/data/demo_data.dart';
import '../../core/data/phase1_demo_models.dart';
import '../../core/data/supabase_repository.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/placement_banner_section.dart';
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
  Timer? _heroTimer;
  int _heroIndex = 0;
  int _spotlightIndex = 0;
  final bool _loadingDemo = false;

  @override
  void initState() {
    super.initState();
    _heroTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_heroCtrl.hasClients || shouldReduceMotion(context)) {
        return;
      }
      final count = _topCarouselBanners().length;
      if (count <= 1) return;
      final next = (_heroIndex + 1) % count;
      _heroCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: kGsapEaseOut,
      );
    });
  }

  List<LiveBanner> _topCarouselBanners() {
    return RppSupabaseRepository.instance.banners
        .where((b) => b.placement == 'home_top_carousel' || b.placement.isEmpty)
        .toList();
  }

  @override
  void dispose() {
    _heroTimer?.cancel();
    _heroCtrl.dispose();
    _spotlightCtrl.dispose();
    super.dispose();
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
        onRefresh: () =>
            RppSupabaseRepository.instance.ensureHomeLoaded(force: true),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: _loadingDemo
              ? const _HomeSkeleton()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Hero Banner Carousel (Live Supabase hero_banners)
                    GsapEntrance(
                      child: ListenableBuilder(
                        listenable: RppSupabaseRepository.instance,
                        builder: (context, _) {
                          final liveSlides = _topCarouselBanners();
                          final isHindi = AppStrings.t(context, 'hi', 'en') == 'hi';
                          if (liveSlides.isEmpty) {
                            return Container(
                              color: AppColors.primary,
                              padding: const EdgeInsets.fromLTRB(16, 18, 16, 26),
                              child: Column(
                                children: [
                                  const EmblemLogo(size: 72),
                                  const SizedBox(height: 10),
                                  Text(
                                    AppStrings.t(
                                      context,
                                      'राष्ट्रीय परिवर्तन पार्टी (अखंड भारत)',
                                      'Rashtriya Parivartan Party (Akhand Bharat)',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppStrings.t(
                                      context,
                                      'आधिकारिक बैनर प्रकाशित होने पर यहाँ दिखाई देंगे।',
                                      'Published official banners will appear here.',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          return Container(
                            color: AppColors.primary,
                            padding: const EdgeInsets.only(bottom: 22),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 294,
                                  child: PageView.builder(
                                    controller: _heroCtrl,
                                    itemCount: liveSlides.length,
                                    onPageChanged: (i) =>
                                        setState(() => _heroIndex = i),
                                    itemBuilder: (context, i) {
                                      final slide = liveSlides[i];
                                      return Container(
                                        margin: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF09240F),
                                          borderRadius: BorderRadius.circular(AppRadius.lg),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.18),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.stretch,
                                          children: [
                                            SizedBox(
                                              height: 176,
                                              child: slide.imageUrl.isNotEmpty
                                                  ? Image.network(
                                                      slide.imageUrl,
                                                      fit: BoxFit.cover,
                                                      width: double.infinity,
                                                      errorBuilder: (_, _, _) => const Center(
                                                        child: EmblemLogo(size: 72),
                                                      ),
                                                    )
                                                  : const Center(
                                                      child: EmblemLogo(size: 72),
                                                    ),
                                            ),
                                            Expanded(
                                              child: Padding(
                                                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2.5,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: AppColors.accent,
                                                        borderRadius: BorderRadius.circular(4),
                                                      ),
                                                      child: Text(
                                                        isHindi ? slide.tagHi : slide.tagEn,
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 9.5,
                                                          fontWeight: FontWeight.w700,
                                                          color: Colors.white,
                                                          letterSpacing: 0.4,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 6),
                                                    Text(
                                                      (isHindi ? slide.titleHi : slide.titleEn)
                                                          .replaceAll('\n', ' '),
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontSize: 15,
                                                        fontWeight: FontWeight.w800,
                                                        color: Colors.white,
                                                        height: 1.2,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 3),
                                                    Text(
                                                      isHindi ? slide.subtitleHi : slide.subtitleEn,
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontSize: 11.5,
                                                        color: Colors.white70,
                                                        height: 1.25,
                                                      ),
                                                    ),
                                                  ],
                                                ),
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
                                      liveSlides.length,
                                      (i) => AnimatedContainer(
                                        duration: const Duration(milliseconds: 220),
                                        margin: const EdgeInsets.symmetric(horizontal: 3),
                                        width: i == _heroIndex ? 20 : 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          color: i == _heroIndex ? Colors.white : Colors.white54,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    // 2. Three Floating Quick-Action Cards
                    GsapEntrance(
                      delay: const Duration(milliseconds: 70),
                      child: Transform.translate(
                        offset: const Offset(0, -24),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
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
                                onTap: () => widget.onSwitchTab(3),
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
                                icon: Icons.gavel_outlined,
                                label: AppStrings.t(
                                  context,
                                  'पार्टी संविधान',
                                  'Constitution',
                                ),
                                onTap: () => Navigator.of(context).push(
                                  gsapPageRoute(const PartyConstitutionScreen()),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // 2b. National President & Guiding Pillars
                    GsapEntrance(
                      delay: const Duration(milliseconds: 105),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                        child: GsapScaleTap(
                          onTap: () => Navigator.of(context).push(
                            gsapPageRoute(const LeadershipInfoScreen()),
                          ),
                          child: InstitutionalCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.primary
                                              .withValues(alpha: 0.35),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: ClipOval(
                                        child: Image.asset(
                                          BrandConfig.presidentPortraitAsset,
                                          width: 52,
                                          height: 52,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          StatusBadge(
                                            label: AppStrings.t(
                                              context,
                                              'संस्थापक एवं राष्ट्रीय अध्यक्ष',
                                              'Founder & National President',
                                            ),
                                            color: AppColors.primary,
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            AppStrings.t(
                                              context,
                                              BrandConfig.nationalPresidentHi,
                                              BrandConfig.nationalPresidentEn,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                                const Divider(height: 20),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: AppStrings.t(
                                    context,
                                    BrandConfig.pillarsHi,
                                    BrandConfig.pillarsEn,
                                  )
                                      .split('|')
                                      .map(
                                        (p) => Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primarySoft,
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.pill,
                                            ),
                                          ),
                                          child: Text(
                                            p.trim(),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 2c. 2x2 Explore Organization Quick Grid
                    GsapEntrance(
                      delay: const Duration(milliseconds: 120),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                _QuickModuleTile(
                                  icon: Icons.timeline_rounded,
                                  color: AppColors.primary,
                                  title: AppStrings.t(
                                    context,
                                    'हमारी यात्रा',
                                    'Our Journey',
                                  ),
                                  subtitle: '2009 – 2040',
                                  onTap: () => Navigator.of(context).push(
                                    gsapPageRoute(const OurJourneyScreen()),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                _QuickModuleTile(
                                  icon: Icons.track_changes_rounded,
                                  color: AppColors.accent,
                                  title: AppStrings.t(
                                    context,
                                    'दृष्टि एवं उद्देश्य',
                                    'Vision (Art. 5)',
                                  ),
                                  subtitle: AppStrings.t(
                                    context,
                                    '10 मुख्य लक्ष्य',
                                    '10 Core Goals',
                                  ),
                                  onTap: () => Navigator.of(context).push(
                                    gsapPageRoute(const VisionMissionScreen()),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                _QuickModuleTile(
                                  icon: Icons.account_tree_outlined,
                                  color: BrandConfig.infoBlue,
                                  title: AppStrings.t(
                                    context,
                                    'संगठन संरचना',
                                    'Org Structure',
                                  ),
                                  subtitle: AppStrings.t(
                                    context,
                                    'संवैधानिक एवं प्रस्तावित',
                                    'Levels & Tiers',
                                  ),
                                  onTap: () => Navigator.of(context).push(
                                    gsapPageRoute(const OrgStructureScreen()),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                _QuickModuleTile(
                                  icon: Icons.groups_2_outlined,
                                  color: BrandConfig.volunteerDark,
                                  title: AppStrings.t(
                                    context,
                                    'मोर्चा प्रकोष्ठ',
                                    'Morchas',
                                  ),
                                  subtitle: AppStrings.t(
                                    context,
                                    'महिला • युवा • किसान',
                                    'Art. 20–22 Wings',
                                  ),
                                  onTap: () => Navigator.of(context).push(
                                    gsapPageRoute(const MorchasScreen()),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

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
                                                        ? const LeadershipInfoScreen()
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

                    // Placement Banner: Home Middle Section
                    const PlacementBannerSection(
                      placement: BannerPlacementKey.homeMiddleSection,
                    ),
                    const SizedBox(height: 10),

                    // 4. Official Announcements & Institutional Information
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
                                'आधिकारिक घोषणाएँ',
                                'Official Announcements',
                              ),
                              actionLabel: AppStrings.t(
                                context,
                                'विवरण',
                                'Details',
                              ),
                              onAction: () => Navigator.of(context).push(
                                gsapPageRoute(const AnnouncementsScreen()),
                              ),
                            ),
                            const SizedBox(height: 12),
                            ListenableBuilder(
                              listenable: RppSupabaseRepository.instance,
                              builder: (context, _) {
                                final repo = RppSupabaseRepository.instance;
                                final isHindi =
                                    AppStrings.t(context, 'hi', 'en') == 'hi';
                                if (repo.announcementsLoading &&
                                    repo.announcements.isEmpty) {
                                  return const InstitutionalCard(
                                    backgroundColor:
                                        AppColors.secondaryBackground,
                                    child: Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(12),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  );
                                }
                                if (repo.announcementsError != null &&
                                    repo.announcements.isEmpty) {
                                  return InstitutionalCard(
                                    backgroundColor:
                                        AppColors.secondaryBackground,
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.cloud_off_rounded,
                                          color: Colors.red.shade700,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            AppStrings.t(
                                              context,
                                              'घोषणाएँ लोड नहीं हो सकीं। पुनः प्रयास करें।',
                                              'Could not load announcements. Please retry.',
                                            ),
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.red.shade700,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              repo.refreshAnnouncements(),
                                          child: Text(
                                            AppStrings.t(
                                              context,
                                              'पुनः प्रयास',
                                              'Retry',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                                if (repo.announcements.isEmpty) {
                                  return InstitutionalCard(
                                    backgroundColor:
                                        AppColors.secondaryBackground,
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.campaign_outlined,
                                          color: AppColors.textSecondary,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            AppStrings.t(
                                              context,
                                              'अभी कोई आधिकारिक घोषणा उपलब्ध नहीं है।',
                                              'No official announcements available.',
                                            ),
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                                final preview =
                                    repo.announcements.take(3).toList();
                                return Column(
                                  children: preview
                                      .map(
                                        (a) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 10),
                                          child: InstitutionalCard(
                                            backgroundColor:
                                                AppColors.secondaryBackground,
                                            onTap: () =>
                                                Navigator.of(context).push(
                                              gsapPageRoute(
                                                  const AnnouncementsScreen()),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    StatusBadge(
                                                      label: isHindi
                                                          ? a.tagHi
                                                          : a.tagEn,
                                                    ),
                                                    if (a.publishedAt
                                                        .isNotEmpty)
                                                      Text(
                                                        a.publishedAt,
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          color: AppColors
                                                              .textSecondary,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  isHindi
                                                      ? a.titleHi
                                                      : a.titleEn,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                if ((isHindi
                                                        ? a.summaryHi
                                                        : a.summaryEn)
                                                    .isNotEmpty) ...[
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    isHindi
                                                        ? a.summaryHi
                                                        : a.summaryEn,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            SectionHeader(
                              title: AppStrings.t(
                                context,
                                'संगठन एवं कार्यालय जानकारी',
                                'Organization & Office Info',
                              ),
                              actionLabel: AppStrings.t(
                                context,
                                'परिचय',
                                'About',
                              ),
                              onAction: () => Navigator.of(context).push(
                                gsapPageRoute(const AboutOrganizationScreen()),
                              ),
                            ),
                            const SizedBox(height: 10),
                            InstitutionalCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  ListTile(
                                    leading: const Icon(
                                      Icons.location_city_outlined,
                                      color: AppColors.primary,
                                    ),
                                    title: Text(
                                      AppStrings.t(
                                        context,
                                        'राष्ट्रीय मुख्यालय',
                                        'National Headquarters',
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    subtitle: Text(
                                      AppStrings.t(
                                        context,
                                        BrandConfig.nationalHqHi,
                                        BrandConfig.nationalHqEn,
                                      ),
                                    ),
                                  ),
                                  const Divider(),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.apartment_outlined,
                                      color: AppColors.primary,
                                    ),
                                    title: Text(
                                      AppStrings.t(
                                        context,
                                        'केंद्रीय कार्यालय',
                                        'Central Office',
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    subtitle: Text(
                                      AppStrings.t(
                                        context,
                                        BrandConfig.centralOfficeHi,
                                        BrandConfig.centralOfficeEn,
                                      ),
                                    ),
                                  ),
                                  const Divider(),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.flag_outlined,
                                      color: AppColors.primary,
                                    ),
                                    title: Text(
                                      AppStrings.t(
                                        context,
                                        'संवैधानिक उद्देश्य (अनुच्छेद 5)',
                                        'Constitutional Objectives (Article 5)',
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    trailing: const Icon(
                                      Icons.chevron_right_rounded,
                                    ),
                                    onTap: () => Navigator.of(context).push(
                                      gsapPageRoute(const VisionMissionScreen()),
                                    ),
                                  ),
                                  const Divider(),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.timeline_outlined,
                                      color: AppColors.primary,
                                    ),
                                    title: Text(
                                      AppStrings.t(
                                        context,
                                        'हमारी यात्रा (2009–2040)',
                                        'Our Journey (2009–2040)',
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    trailing: const Icon(
                                      Icons.chevron_right_rounded,
                                    ),
                                    onTap: () => Navigator.of(context).push(
                                      gsapPageRoute(const OurJourneyScreen()),
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.borderLight, width: 0.9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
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
                    height: 4,
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(AppRadius.lg),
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
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.35),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.14),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(icon, color: accentColor, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickModuleTile extends StatelessWidget {
  const _QuickModuleTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GsapScaleTap(
        onTap: onTap,
        child: InstitutionalCard(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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

