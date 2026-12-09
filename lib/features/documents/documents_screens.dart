import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/data/demo_data.dart';
import '../../core/data/party_content.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';

class DocumentsCentreScreen extends StatelessWidget {
  const DocumentsCentreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'दस्तावेज़ केंद्र', 'Documents Centre'),
      ),
      body: ListView(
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
          if (DemoData.documents.isEmpty)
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
                        'अतिरिक्त आधिकारिक PDF दस्तावेज़ मालिक द्वारा पुष्टि के बाद उपलब्ध होंगे।',
                        'Additional official PDF documents will appear here once confirmed by the organization.',
                      ),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(
          context,
          'आधिकारिक घोषणाएँ',
          'Official Announcements',
        ),
      ),
      body: DemoData.announcements.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: InstitutionalCard(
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
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: DemoData.announcements
                  .map(
                    (a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InstitutionalCard(
                        child: Text(a.title.resolve(context)),
                      ),
                    ),
                  )
                  .toList(),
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
