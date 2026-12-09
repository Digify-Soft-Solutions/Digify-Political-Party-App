import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/data/demo_data.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';
import '../documents/documents_screens.dart';
import '../information/information_screens.dart';

/// Tab 2: Video Gallery with Horizontal Category Tabs
class VideoGalleryScreen extends StatefulWidget {
  const VideoGalleryScreen({super.key, required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  @override
  State<VideoGalleryScreen> createState() => _VideoGalleryScreenState();
}

class _VideoGalleryScreenState extends State<VideoGalleryScreen> {
  String _selectedCategory = 'All';
  final Set<String> _bookmarkedIds = {};

  static const _categories = [
    ('All', 'सभी'),
    ('Events', 'कार्यक्रम'),
    ('Press Meets', 'प्रेस वार्ता'),
    ('Leaders', 'नेतृत्व'),
    ('Outreach', 'जनसंपर्क'),
  ];

  @override
  Widget build(BuildContext context) {
    final items = DemoData.videos.where((v) {
      if (_selectedCategory == 'All') return true;
      return v.category == _selectedCategory;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: widget.onOpenDrawer,
        ),
        titleSpacing: 0,
        title: Text(AppStrings.t(context, 'वीडियो गैलरी', 'Video Gallery')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageTogglePill(onDark: true)),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(46),
          child: Container(
            color: AppColors.primaryDark,
            height: 46,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: _categories.length,
              itemBuilder: (context, i) {
                final cat = _categories[i];
                final selected = _selectedCategory == cat.$1;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat.$1),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: selected ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                    child: Text(
                      AppStrings.t(context, cat.$2, cat.$1),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? Colors.white : Colors.white70,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () {
          showDemoSuccessModal(
            context: context,
            title: AppStrings.t(context, 'वीडियो खोज (डेमो)', 'Video Search (Demo)'),
            message: AppStrings.t(
              context,
              'चरण 3 में श्रेणी और कीवर्ड आधारित लाइव वीडियो खोज जोड़ी जाएगी।',
              'Keyword-based live video search will be connected in Phase 3.',
            ),
          );
        },
        child: const Icon(Icons.search_rounded),
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: InstitutionalCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          color: AppColors.primarySoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.ondemand_video_rounded,
                          size: 36,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.t(
                          context,
                          'अभी कोई सत्यापित वीडियो उपलब्ध नहीं है',
                          'No verified videos available yet',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppStrings.t(
                          context,
                          'आधिकारिक वीडियो सामग्री मालिक द्वारा पुष्टि के बाद यहाँ प्रकाशित की जाएगी।',
                          'Official video resources will appear here once confirmed by the organization.',
                        ),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              gsapPageRoute(const OurJourneyScreen()),
                            ),
                            icon: const Icon(Icons.timeline_rounded, size: 18),
                            label: Text(
                              AppStrings.t(
                                context,
                                'हमारी यात्रा',
                                'Our Journey',
                              ),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              gsapPageRoute(const PartyConstitutionScreen()),
                            ),
                            icon: const Icon(Icons.gavel_rounded, size: 18),
                            label: Text(
                              AppStrings.t(
                                context,
                                'संविधान पढ़ें',
                                'Read Constitution',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            )
          : ListView(
        padding: const EdgeInsets.all(14),
        children: [
          ...items.asMap().entries.map((entry) {
            final v = entry.value;
            final bookmarked = _bookmarkedIds.contains(v.id);
            return GsapEntrance(
              delay: Duration(milliseconds: entry.key * 60),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: InstitutionalCard(
                  padding: EdgeInsets.zero,
                  onTap: () {
                    showDemoSuccessModal(
                      context: context,
                      title: v.title.resolve(context),
                      message: AppStrings.t(
                        context,
                        'अवधि: ${v.duration} • तिथि: ${v.date}\n\nयह वीडियो प्लेयर का UI/UX पूर्वावलोकन है।',
                        'Duration: ${v.duration} • Date: ${v.date}\n\nVideo player UI/UX demonstration preview.',
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Branded Video Thumbnail Header
                      Container(
                        height: 175,
                        width: double.infinity,
                        color: const Color(0xFF0B2912),
                        child: Stack(
                          children: [
                            Center(
                              child: Container(
                                width: 54,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                            ),
                            const Positioned(
                              left: 12,
                              top: 12,
                              child: EmblemLogo(size: 32),
                            ),
                            Positioned(
                              right: 12,
                              top: 12,
                              child: StatusBadge(
                                label: AppStrings.t(
                                  context,
                                  v.categoryHi,
                                  v.category,
                                ),
                                color: Colors.white,
                                backgroundColor:
                                    Colors.black.withValues(alpha: 0.45),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  v.duration,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const Spacer(),
                                InkWell(
                                  onTap: () => setState(() {
                                    if (bookmarked) {
                                      _bookmarkedIds.remove(v.id);
                                    } else {
                                      _bookmarkedIds.add(v.id);
                                    }
                                  }),
                                  child: Icon(
                                    bookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    color: bookmarked
                                        ? AppColors.primary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              v.title.resolve(context),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              v.date,
                              style: const TextStyle(
                                fontSize: 12,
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
          }),
          const DemoModeBanner(),
        ],
      ),
    );
  }
}

/// Tab 4: Live & Events Screen (Collapsing Player + Past Events / Programs)
class LiveEventsScreen extends StatefulWidget {
  const LiveEventsScreen({super.key, required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  @override
  State<LiveEventsScreen> createState() => _LiveEventsScreenState();
}

class _LiveEventsScreenState extends State<LiveEventsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: widget.onOpenDrawer,
        ),
        titleSpacing: 0,
        title: Text(AppStrings.t(context, 'लाइव एवं कार्यक्रम', 'RPP Live & Events')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageTogglePill(onDark: true)),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, color: AppColors.accent),
        ),
      ),
      body: ListView(
        children: [
          // Featured Live Player Preview
          Container(
            color: AppColors.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
                  color: const Color(0xFF0A2410),
                  child: Stack(
                    children: [
                      Center(
                        child: GsapScaleTap(
                          onTap: () {
                            showDemoSuccessModal(
                              context: context,
                              title: AppStrings.t(
                                context,
                                'लाइव प्रसारण पूर्वावलोकन',
                                'Live Stream Preview',
                              ),
                              message: AppStrings.t(
                                context,
                                'लाइव वीडियो स्ट्रीमिंग चरण 3 में जोड़ी जाएगी।',
                                'Live video streaming will be connected in Phase 3.',
                              ),
                            );
                          },
                          child: Container(
                            width: 60,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 14,
                        top: 14,
                        child: StatusBadge(
                          label: AppStrings.t(context, '● लाइव डेमो', '● LIVE DEMO'),
                          color: Colors.white,
                          backgroundColor: AppColors.accent,
                        ),
                      ),
                      const Positioned(
                        right: 14,
                        top: 12,
                        child: EmblemLogo(size: 36),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.t(
                          context,
                          'विशेष जन-संवाद एवं संगठन समीक्षा बैठक (डेमो प्रसारण)',
                          'Special Public Dialogue & Organization Review Meet (Demo Stream)',
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '07-12-2026',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Sub-tabs: Past Events | Upcoming Schedule
          Container(
            color: AppColors.primary,
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _tab = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _tab == 0
                            ? AppColors.primaryDark
                            : AppColors.primary,
                        border: Border(
                          bottom: BorderSide(
                            color:
                                _tab == 0 ? Colors.white : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Text(
                        AppStrings.t(context, 'आगामी कार्यक्रम', 'Upcoming Events'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _tab == 0 ? Colors.white : Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _tab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _tab == 1
                            ? AppColors.primaryDark
                            : AppColors.primary,
                        border: Border(
                          bottom: BorderSide(
                            color:
                                _tab == 1 ? Colors.white : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Text(
                        AppStrings.t(context, 'प्रमुख वीडियो', 'Featured Videos'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _tab == 1 ? Colors.white : Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                if (_tab == 0)
                  ...DemoData.events.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InstitutionalCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: StatusBadge(
                                    label: e.status.resolve(context),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  e.date,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              e.title.resolve(context),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              e.location.resolve(context),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  ...DemoData.videos.take(2).map(
                        (v) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InstitutionalCard(
                            child: Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySoft,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: const Icon(
                                    Icons.play_circle_outline_rounded,
                                    color: AppColors.primary,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        v.title.resolve(context),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${v.duration} • ${v.date}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                const SizedBox(height: 6),
                const DemoModeBanner(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

