import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/config/brand_config.dart';
import '../../core/data/demo_data.dart';
import '../../core/data/party_content.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';
import '../documents/documents_screens.dart';

/// Organizational Structure:
/// 1. Constitutional Organizational Structure (5 Levels)
/// 2. Proposed Operational Organizational Structure (9 Tiers — Pending Confirmation)
class OrgStructureScreen extends StatefulWidget {
  const OrgStructureScreen({super.key});

  @override
  State<OrgStructureScreen> createState() => _OrgStructureScreenState();
}

class _OrgStructureScreenState extends State<OrgStructureScreen> {
  final Set<String> _expandedConstitutional = {'national', 'state'};
  bool _proposedExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(
          context,
          'संगठनात्मक संरचना',
          'Organizational Structure',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: Constitutional Structure (5 Levels)
          SectionHeader(
            title: AppStrings.t(
              context,
              '1. संवैधानिक संगठनात्मक संरचना (अनुच्छेद 11–15)',
              '1. Constitutional Organizational Structure (Art. 11–15)',
            ),
          ),
          const SizedBox(height: 10),
          ...DemoData.orgHierarchy.asMap().entries.map((entry) {
            final i = entry.key;
            final level = entry.value;
            final expanded = _expandedConstitutional.contains(level.id);
            return GsapEntrance(
              delay: Duration(milliseconds: i * 45),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InstitutionalCard(
                  borderColor: expanded
                      ? AppColors.primary.withValues(alpha: 0.45)
                      : AppColors.border,
                  onTap: () => setState(() {
                    if (expanded) {
                      _expandedConstitutional.remove(level.id);
                    } else {
                      _expandedConstitutional.add(level.id);
                    }
                  }),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Center(
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  level.levelName.resolve(context),
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  level.subtitle.resolve(context),
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          AnimatedRotation(
                            turns: expanded ? 0.5 : 0.0,
                            duration: const Duration(milliseconds: 200),
                            child: const Icon(Icons.keyboard_arrow_down_rounded),
                          ),
                        ],
                      ),
                      GsapExpandableSection(
                        expanded: expanded,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Column(
                            children: [
                              const Divider(),
                              const SizedBox(height: 8),
                              ...level.roles.map(
                                (role) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.circle,
                                        size: 7,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          role.resolve(context),
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 16),

          // Section 2: Proposed Operational Organizational Structure
          SectionHeader(
            title: AppStrings.t(
              context,
              '2. प्रस्तावित परिचालन संरचना',
              '2. Proposed Operational Structure',
            ),
          ),
          const SizedBox(height: 8),
          InstitutionalCard(
            borderColor: AppColors.accent.withValues(alpha: 0.4),
            onTap: () => setState(() => _proposedExpanded = !_proposedExpanded),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StatusBadge(
                            label: AppStrings.t(
                              context,
                              'औपचारिक पुष्टि लंबित',
                              'Pending formal confirmation',
                            ),
                            color: AppColors.accent,
                            backgroundColor: AppColors.accentSoft,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppStrings.t(
                              context,
                              'प्रस्तावित 9-स्तरीय कार्यप्रणाली पदानुक्रम',
                              'Proposed 9-Tier Operational Hierarchy',
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: _proposedExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Icons.keyboard_arrow_down_rounded),
                    ),
                  ],
                ),
                GsapExpandableSection(
                  expanded: _proposedExpanded,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      children: [
                        const Divider(),
                        const SizedBox(height: 8),
                        ...PartyContent.proposedOperationalHierarchy.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  item.confirmed
                                      ? Icons.verified_outlined
                                      : Icons.subdirectory_arrow_right_rounded,
                                  size: 18,
                                  color: item.confirmed
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.level.resolve(context),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      Text(
                                        item.note.resolve(context),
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
                      ],
                    ),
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

/// Morchas & Wings Screen (Articles 20–22)
class MorchasScreen extends StatelessWidget {
  const MorchasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'मोर्चे एवं प्रकोष्ठ', 'Morchas & Wings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: PartyContent.morchas.asMap().entries.map((entry) {
          final w = entry.value;
          return GsapEntrance(
            delay: Duration(milliseconds: entry.key * 65),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InstitutionalCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      color: const Color(0xFF0E3A18),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                StatusBadge(
                                  label: AppStrings.t(
                                    context,
                                    w.articleNoHi,
                                    w.articleNo,
                                  ),
                                  color: Colors.white,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.16),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  w.title.resolve(context),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const EmblemLogo(size: 48),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        w.description.resolve(context),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Preserved reusable Departments component (hidden from user-facing navigation
/// until unconfirmed demonstration departments are formally approved).
class DepartmentsScreen extends StatelessWidget {
  const DepartmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'विभाग (पुष्टि लंबित)', 'Departments'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: InstitutionalCard(
            child: Text(
              AppStrings.t(
                context,
                'विभागीय नियुक्तियाँ एवं विवरण मालिक की पुष्टि के बाद प्रदर्शित किए जाएंगे।',
                'Department details will be published once formally confirmed.',
              ),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }
}

class DepartmentDetailScreen extends StatelessWidget {
  const DepartmentDetailScreen({super.key, required this.department});
  final DepartmentDemo department;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(title: department.title.resolve(context)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: InstitutionalCard(
          child: Text(
            department.summary.resolve(context),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
}

/// Factual About Party Screen (Draft Constitution)
class AboutOrganizationScreen extends StatelessWidget {
  const AboutOrganizationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'पार्टी परिचय', 'About the Party'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InstitutionalCard(
            child: Column(
              children: [
                const EmblemLogo(size: 76),
                const SizedBox(height: 12),
                const Text(
                  BrandConfig.partyNameHi,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const Text(
                  BrandConfig.partyNameEn,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                const StatusBadge(label: BrandConfig.mottoHi),
                const SizedBox(height: 8),
                Text(
                  AppStrings.t(
                    context,
                    BrandConfig.pillarsHi,
                    BrandConfig.pillarsEn,
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          InstitutionalCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  title: Text(
                    AppStrings.t(
                      context,
                      'संस्थापक एवं राष्ट्रीय अध्यक्ष',
                      'Founder & National President',
                    ),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  subtitle: Text(
                    AppStrings.t(
                      context,
                      BrandConfig.founderHi,
                      BrandConfig.founderEn,
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  title: Text(
                    AppStrings.t(
                      context,
                      'राष्ट्रीय मुख्यालय',
                      'National Headquarters',
                    ),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  subtitle: Text(
                    AppStrings.t(
                      context,
                      BrandConfig.nationalHqHi,
                      BrandConfig.nationalHqEn,
                    ),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  title: Text(
                    AppStrings.t(context, 'केंद्रीय कार्यालय', 'Central Office'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  subtitle: Text(
                    AppStrings.t(
                      context,
                      BrandConfig.centralOfficeHi,
                      BrandConfig.centralOfficeEn,
                    ),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          InstitutionalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.t(
                    context,
                    'संवैधानिक प्रतिबद्धता एवं घोषित उद्देश्य',
                    'Constitutional Commitment & Declared Objectives',
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.t(
                    context,
                    'पंजीकरण हेतु प्रारूप संविधान (अनुच्छेद 5 और 6) के अनुसार, पार्टी भारत के संविधान एवं लोकतांत्रिक मूल्यों के प्रति निष्ठावान रहते हुए राष्ट्रीय एकता, भ्रष्टाचार-मुक्त शासन, रोजगार, किसान कल्याण, महिला सशक्तिकरण, शिक्षा, स्वास्थ्य, पर्यावरण एवं राष्ट्रीय सुरक्षा के घोषित उद्देश्यों के लिए कार्य करती है।',
                    'As stated in the Registration Draft Constitution (Articles 5 and 6), the party is committed to the Constitution of India and democratic values, working toward its declared objectives of national unity, corruption-free governance, employment, farmers’ welfare, women’s empowerment, education, healthcare, environment, and national security.',
                  ),
                  style: const TextStyle(fontSize: 13.5, height: 1.5),
                ),
                const SizedBox(height: 10),
                Text(
                  PartyContent.preambleStatusNote.resolve(context),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).push(
                          gsapPageRoute(const VisionMissionScreen()),
                        ),
                        child: Text(
                          AppStrings.t(context, '10 उद्देश्य', '10 Objectives'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).push(
                          gsapPageRoute(const PartyConstitutionScreen()),
                        ),
                        child: Text(
                          AppStrings.t(context, 'संविधान पढ़ें', 'Constitution'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Vision & Mission — Exact 10 Objectives of Article 5 (Draft Constitution)
class VisionMissionScreen extends StatelessWidget {
  const VisionMissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(
          context,
          'उद्देश्य (अनुच्छेद 5)',
          'Vision & Objectives (Art. 5)',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InstitutionalCard(
            backgroundColor: AppColors.primarySoft,
            borderColor: AppColors.primary.withValues(alpha: 0.35),
            child: Text(
              AppStrings.t(
                context,
                'प्रारूप संविधान के अनुच्छेद 5 में उल्लिखित 10 घोषित उद्देश्य (ये प्रस्तावित संवैधानिक लक्ष्य हैं, न कि स्वतंत्र रूप से सत्यापित उपलब्धियाँ):',
                'The 10 declared objectives stated in Article 5 of the draft constitution (presented as declared constitutional objectives, not independently verified achievements):',
              ),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 12),
          InstitutionalCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: List.generate(
                PartyContent.article5Objectives.length,
                (i) {
                  final obj = PartyContent.article5Objectives[i];
                  return Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.check_circle_outline,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        title: Text(
                          obj.resolve(context),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                      if (i != PartyContent.article5Objectives.length - 1)
                        const Divider(),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Leadership Directory:
/// Top: Shri Anendra Kumar Singh (Founder & National President)
/// Below: Men's Structure & Women's Structure (National Designations)
class LeadershipInfoScreen extends StatelessWidget {
  const LeadershipInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final toBeAppointed = AppStrings.t(
      context,
      'नियुक्ति शेष है',
      'To be appointed',
    );

    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'नेतृत्व जानकारी', 'Leadership Directory'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Confirmed Founder & National President
          InstitutionalCard(
            borderColor: AppColors.primary.withValues(alpha: 0.45),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Image.asset(
                    BrandConfig.presidentPortraitAsset,
                    width: 72,
                    height: 88,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(
                        label: AppStrings.t(
                          context,
                          'संस्थापक एवं राष्ट्रीय अध्यक्ष',
                          'Founder & National President',
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        BrandConfig.nationalPresidentEn,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        BrandConfig.nationalPresidentHi,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Men's Structure
          SectionHeader(
            title: AppStrings.t(
              context,
              'पुरुष संगठन संरचना (राष्ट्रीय स्तर)',
              "Men's Structure (National Level)",
            ),
          ),
          const SizedBox(height: 8),
          InstitutionalCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: List.generate(
                PartyContent.nationalDesignations.length,
                (i) {
                  final role = PartyContent.nationalDesignations[i];
                  final isPresident = i == 0;
                  return Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          isPresident
                              ? Icons.verified_user_outlined
                              : Icons.person_outline_rounded,
                          color: isPresident
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        title: Text(
                          role.resolve(context),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          isPresident
                              ? AppStrings.t(
                                  context,
                                  BrandConfig.nationalPresidentHi,
                                  BrandConfig.nationalPresidentEn,
                                )
                              : toBeAppointed,
                          style: TextStyle(
                            color: isPresident
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: isPresident
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        trailing: StatusBadge(
                          label: isPresident
                              ? AppStrings.t(context, 'पुष्ट', 'Confirmed')
                              : AppStrings.t(context, 'रिक्त', 'Vacant'),
                          color: isPresident
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          backgroundColor: isPresident
                              ? AppColors.primarySoft
                              : AppColors.secondaryBackground,
                        ),
                      ),
                      if (i != PartyContent.nationalDesignations.length - 1)
                        const Divider(),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Women's Structure
          SectionHeader(
            title: AppStrings.t(
              context,
              'महिला संगठन संरचना (राष्ट्रीय स्तर)',
              "Women's Structure (National Level)",
            ),
          ),
          const SizedBox(height: 8),
          InstitutionalCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: List.generate(
                PartyContent.nationalDesignations.length,
                (i) {
                  final role = PartyContent.nationalDesignations[i];
                  return Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.person_outline_rounded,
                          color: AppColors.textSecondary,
                        ),
                        title: Text(
                          role.resolve(context),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(toBeAppointed),
                        trailing: StatusBadge(
                          label: AppStrings.t(context, 'रिक्त', 'Vacant'),
                          color: AppColors.textSecondary,
                          backgroundColor: AppColors.secondaryBackground,
                        ),
                      ),
                      if (i != PartyContent.nationalDesignations.length - 1)
                        const Divider(),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MeetingsEventsScreen extends StatelessWidget {
  const MeetingsEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'बैठकें एवं कार्यक्रम', 'Events'),
      ),
      body: DemoData.events.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: InstitutionalCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.event_note_outlined,
                        size: 42,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppStrings.t(
                          context,
                          'अभी कोई निर्धारित कार्यक्रम उपलब्ध नहीं है।',
                          'No scheduled events available yet.',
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
              children: DemoData.events
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InstitutionalCard(
                        child: Text(e.title.resolve(context)),
                      ),
                    ),
                  )
                  .toList(),
            ),
    );
  }
}

/// Our Journey Screen (2009–2040) from owner-supplied 5-page poster series
class OurJourneyScreen extends StatelessWidget {
  const OurJourneyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'हमारी यात्रा (2009–2040)', 'Our Journey (2009–2040)'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InstitutionalCard(
            borderColor: AppColors.primary.withValues(alpha: 0.4),
            backgroundColor: AppColors.primarySoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(
                  label: AppStrings.t(
                    context,
                    'स्थापना यात्रा: 2009 से राष्ट्र निर्माण तक',
                    'Journey: 2009 Pledge to Nation Building',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.t(
                    context,
                    'स्पष्ट घोषणा: ईमानदार राजनीति और ईमानदार व्यवसाय को समानांतर रूप से आगे बढ़ाया जाएगा; राजनीतिक प्रभाव का उपयोग व्यक्तिगत व्यावसायिक लाभ के लिए नहीं किया जाएगा।',
                    'Ethical Pledge: Honest politics and honest enterprise will advance in parallel; political influence will never be used for business gain.',
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...PartyContent.journeyMilestones.asMap().entries.map((entry) {
            final m = entry.value;
            return GsapEntrance(
              delay: Duration(milliseconds: entry.key * 55),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InstitutionalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(
                        label: m.year,
                        color: AppColors.accent,
                        backgroundColor: AppColors.accentSoft,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        m.title.resolve(context),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        m.description.resolve(context),
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
