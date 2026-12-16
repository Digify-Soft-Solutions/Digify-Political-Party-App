import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/data/party_content.dart';
import '../../core/data/phase1_demo_models.dart';
import '../../core/data/supabase_repository.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/placement_banner_section.dart';

class DocumentsCentreScreen extends StatelessWidget {
  const DocumentsCentreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RppSupabaseRepository.instance;
    final isHindi = AppStrings.t(context, 'hi', 'en') == 'hi';
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'दस्तावेज़ केंद्र', 'Documents Centre'),
      ),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: () => Future.wait([
              repo.refreshDocuments(),
              repo.refreshAnnouncements(),
            ]),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                InstitutionalCard(
                  borderColor: AppColors.primary.withValues(alpha: 0.45),
                  onTap: () => Navigator.of(context).push(
                    gsapPageRoute(const PartyConstitutionScreen()),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.gavel_outlined,
                        color: AppColors.primary,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StatusBadge(
                              label: PartyContent.constitutionStatus.resolve(context),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppStrings.t(
                                context,
                                'पार्टी संविधान (14 अध्याय • 31 अनुच्छेद)',
                                'Party Constitution (14 Chapters • 31 Articles)',
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppStrings.t(
                                context,
                                'अध्यायवार एवं अनुच्छेदवार पठन व खोज',
                                'Chapter-wise & article-wise reading and search',
                              ),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                InstitutionalCard(
                  onTap: () => Navigator.of(context).push(
                    gsapPageRoute(const AnnouncementsScreen()),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.campaign_outlined, color: AppColors.accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          AppStrings.t(
                            context,
                            'आधिकारिक घोषणाएँ एवं परिपत्र',
                            'Official Announcements & Circulars',
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (repo.publicLoading && repo.documents.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  )
                else if (repo.documents.isEmpty)
                  InstitutionalCard(
                    backgroundColor: AppColors.background,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.folder_open_outlined,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            AppStrings.t(
                              context,
                              'अतिरिक्त आधिकारिक PDF दस्तावेज़ संगठन द्वारा प्रकाशित होने के बाद उपलब्ध होंगे।',
                              'Additional official PDF documents will appear here once published by the organization.',
                            ),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...repo.documents.map(
                    (doc) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InstitutionalCard(
                        onTap: doc.publicUrl.isEmpty
                            ? null
                            : () => launchUrl(
                                  Uri.parse(doc.publicUrl),
                                  mode: LaunchMode.externalApplication,
                                ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.picture_as_pdf_outlined,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isHindi ? doc.titleHi : doc.titleEn,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${doc.category.toUpperCase()} • ${doc.updatedAt}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (doc.publicUrl.isNotEmpty)
                              const Icon(Icons.open_in_new_rounded, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RppSupabaseRepository.instance;
    final isHindi = AppStrings.t(context, 'hi', 'en') == 'hi';
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(
          context,
          'आधिकारिक घोषणाएँ',
          'Official Announcements',
        ),
      ),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: () => repo.refreshAnnouncements(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const PlacementBannerSection(
                  placement: BannerPlacementKey.announcementsPage,
                  padding: EdgeInsets.only(bottom: 12),
                ),
                if (repo.announcementsError != null)
                  InstitutionalCard(
                    child: Column(
                      children: [
                        Text(
                          repo.announcementsError!,
                          style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => repo.refreshAnnouncements(),
                          child: Text(AppStrings.t(context, 'पुनः प्रयास करें', 'Retry')),
                        ),
                      ],
                    ),
                  )
                else if (repo.announcementsLoading && repo.announcements.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  )
                else if (repo.announcements.isEmpty)
                  InstitutionalCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.campaign_outlined,
                          size: 42,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppStrings.t(
                            context,
                            'अभी कोई आधिकारिक घोषणा उपलब्ध नहीं है।',
                            'No official announcements available.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...repo.announcements.map(
                    (a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InstitutionalCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                StatusBadge(label: isHindi ? a.tagHi : a.tagEn),
                                Text(
                                  a.publishedAt,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isHindi ? a.titleHi : a.titleEn,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isHindi ? a.summaryHi : a.summaryEn,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class PartyConstitutionScreen extends StatefulWidget {
  const PartyConstitutionScreen({super.key});

  @override
  State<PartyConstitutionScreen> createState() =>
      _PartyConstitutionScreenState();
}

class _PartyConstitutionScreenState extends State<PartyConstitutionScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<int> _expandedChapters = {1, 2};
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final chapters = PartyContent.constitutionChapters.where((ch) {
      if (q.isEmpty) return true;
      if (ch.title.hi.toLowerCase().contains(q) ||
          ch.title.en.toLowerCase().contains(q)) {
        return true;
      }
      return ch.articles.any(
        (a) =>
            'article ${a.number}'.contains(q) ||
            'अनुच्छेद ${a.number}'.contains(q) ||
            a.title.hi.toLowerCase().contains(q) ||
            a.title.en.toLowerCase().contains(q) ||
            a.body.hi.toLowerCase().contains(q) ||
            a.body.en.toLowerCase().contains(q),
      );
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'पार्टी संविधान', 'Party Constitution'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Prominent Document Status Banner
          InstitutionalCard(
            borderColor: AppColors.accent.withValues(alpha: 0.45),
            backgroundColor: AppColors.accentSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(
                  label: PartyContent.constitutionStatus.resolve(context),
                  color: AppColors.accent,
                  backgroundColor: AppColors.background,
                ),
                const SizedBox(height: 8),
                Text(
                  PartyContent.preambleStatusNote.resolve(context),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Chapter & Article Local Search
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              hintText: AppStrings.t(
                context,
                'अध्याय या अनुच्छेद खोजें (जैसे: अनुच्छेद 5, सदस्यता)...',
                'Search chapters or articles (e.g. Article 5, Membership)...',
              ),
            ),
          ),
          const SizedBox(height: 14),

          if (chapters.isEmpty)
            InstitutionalCard(
              child: Text(
                AppStrings.t(
                  context,
                  'खोज से मेल खाने वाला कोई अध्याय या अनुच्छेद नहीं मिला।',
                  'No matching chapter or article found.',
                ),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            ...chapters.map((ch) {
              final expanded =
                  q.isNotEmpty || _expandedChapters.contains(ch.number);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InstitutionalCard(
                  borderColor: expanded
                      ? AppColors.primary.withValues(alpha: 0.45)
                      : AppColors.border,
                  onTap: () => setState(() {
                    if (_expandedChapters.contains(ch.number)) {
                      _expandedChapters.remove(ch.number);
                    } else {
                      _expandedChapters.add(ch.number);
                    }
                  }),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              ch.title.resolve(context),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                          AnimatedRotation(
                            turns: expanded ? 0.5 : 0.0,
                            duration: const Duration(milliseconds: 200),
                            child: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                            ),
                          ),
                        ],
                      ),
                      GsapExpandableSection(
                        expanded: expanded,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: ch.articles.map((art) {
                              final label = art.number == 0
                                  ? art.title.resolve(context)
                                  : AppStrings.t(
                                      context,
                                      'अनुच्छेद ${art.number}: ${art.title.hi}',
                                      'Article ${art.number}: ${art.title.en}',
                                    );
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Divider(),
                                    const SizedBox(height: 8),
                                    Text(
                                      label,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      art.body.resolve(context),
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        height: 1.55,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
