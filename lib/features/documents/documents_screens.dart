import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/data/demo_data.dart';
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
          Row(
            children: [
              Expanded(
                child: InstitutionalCard(
                  onTap: () => Navigator.of(context).push(
                    gsapPageRoute(const PartyConstitutionScreen()),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.gavel_outlined, color: AppColors.primary),
                      const SizedBox(height: 8),
                      Text(
                        AppStrings.t(context, 'पार्टी संविधान', 'Constitution'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InstitutionalCard(
                  onTap: () => Navigator.of(context).push(
                    gsapPageRoute(const AnnouncementsScreen()),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.campaign_outlined,
                        color: AppColors.accent,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppStrings.t(context, 'प्रेस विज्ञप्ति', 'Press Releases'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...DemoData.documents.map(
            (doc) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InstitutionalCard(
                onTap: () {
                  showDemoSuccessModal(
                    context: context,
                    title: doc.title.resolve(context),
                    message: '${doc.size} • ${doc.updated}',
                  );
                },
                child: Row(
                  children: [
                    const Icon(
                      Icons.picture_as_pdf_outlined,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc.title.resolve(context),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${doc.category.resolve(context)} • ${doc.size}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.visibility_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const DemoModeBanner(),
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
        title: AppStrings.t(context, 'प्रेस विज्ञप्ति एवं घोषणाएँ', 'Announcements'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: DemoData.announcements
            .map(
              (a) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InstitutionalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusBadge(
                            label: a.tag.resolve(context),
                            color: AppColors.accent,
                            backgroundColor: AppColors.accentSoft,
                          ),
                          const Spacer(),
                          Text(
                            a.date,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        a.title.resolve(context),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        a.summary.resolve(context),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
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
  int _expandedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final chapters = [
      (
        const BiText('अनुच्छेद 1: नाम, प्रतीक एवं ध्येय वाक्य', 'Article 1: Name, Emblem & Motto'),
        const BiText(
          'पार्टी का नाम "राष्ट्रीय परिवर्तन पार्टी (अखंड भारत)" है। ध्येय वाक्य: "राष्ट्र प्रथम, जनहित सर्वोपरि"।',
          'The party is named "Rashtriya Parivartan Party (Akhand Bharat)". Official Motto: "Nation First, Public Welfare Supreme".',
        ),
      ),
      (
        const BiText('अनुच्छेद 2: सदस्यता श्रेणियाँ', 'Article 2: Membership Categories'),
        const BiText(
          'प्राथमिक सदस्य (₹100 वार्षिक), सक्रिय सदस्य (₹500 वार्षिक), तथा आजीवन सदस्य (₹11,000)।',
          'Primary Member (₹100 annually), Active Member (₹500 annually), and Lifetime Member (₹11,000).',
        ),
      ),
      (
        const BiText('अनुच्छेद 3: 5-स्तरीय संगठनात्मक ढाँचा', 'Article 3: 5-Tier Organization'),
        const BiText(
          'राष्ट्रीय स्तर, प्रदेश स्तर, जिला स्तर, विधानसभा स्तर और बूथ स्तर।',
          'National Level, State Level, District Level, Legislative Assembly Level, and Booth Level.',
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'पार्टी संविधान', 'Party Constitution'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: chapters.asMap().entries.map((entry) {
          final i = entry.key;
          final ch = entry.value;
          final expanded = _expandedIndex == i;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InstitutionalCard(
              onTap: () => setState(() => _expandedIndex = expanded ? -1 : i),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          ch.$1.resolve(context),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      Icon(
                        expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                      ),
                    ],
                  ),
                  GsapExpandableSection(
                    expanded: expanded,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        ch.$2.resolve(context),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

