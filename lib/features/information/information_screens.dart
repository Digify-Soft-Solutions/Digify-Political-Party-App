import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/config/brand_config.dart';
import '../../core/data/demo_data.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';

class OrgStructureScreen extends StatefulWidget {
  const OrgStructureScreen({super.key});

  @override
  State<OrgStructureScreen> createState() => _OrgStructureScreenState();
}

class _OrgStructureScreenState extends State<OrgStructureScreen> {
  final Set<String> _expandedIds = {'national', 'state'};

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
          ...DemoData.orgHierarchy.asMap().entries.map((entry) {
            final i = entry.key;
            final level = entry.value;
            final expanded = _expandedIds.contains(level.id);
            return GsapEntrance(
              delay: Duration(milliseconds: i * 55),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InstitutionalCard(
                  borderColor: expanded
                      ? AppColors.primary.withValues(alpha: 0.45)
                      : AppColors.border,
                  onTap: () => setState(() {
                    if (expanded) {
                      _expandedIds.remove(level.id);
                    } else {
                      _expandedIds.add(level.id);
                    }
                  }),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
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
                                    fontSize: 15,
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
                                  padding: const EdgeInsets.only(bottom: 7),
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
          const DemoModeBanner(),
        ],
      ),
    );
  }
}

class MorchasScreen extends StatelessWidget {
  const MorchasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wings = DemoData.departments
        .where((d) => d.category.en == 'Wing')
        .toList();

    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'मोर्चे एवं प्रकोष्ठ', 'Morchas & Wings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...wings.asMap().entries.map((entry) {
            final w = entry.value;
            return GsapEntrance(
              delay: Duration(milliseconds: entry.key * 65),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InstitutionalCard(
                  padding: EdgeInsets.zero,
                  onTap: () => Navigator.of(context).push(
                    gsapPageRoute(DepartmentDetailScreen(department: w)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 115,
                        width: double.infinity,
                        color: const Color(0xFF0E3A18),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: Text(
                                  w.title.resolve(context),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            const EmblemLogo(size: 52),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          w.summary.resolve(context),
                          style: Theme.of(context).textTheme.bodyMedium,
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

class DepartmentsScreen extends StatelessWidget {
  const DepartmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'पार्टी विभाग (12)', 'Departments (12)'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GsapEntrance(
            child: InstitutionalCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: List.generate(DemoData.departments.length, (i) {
                  final d = DemoData.departments[i];
                  return Column(
                    children: [
                      ListTile(
                        leading: Text(
                          '${i + 1}.',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppColors.primary,
                          ),
                        ),
                        title: Text(
                          d.title.resolve(context),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                        subtitle: Text(
                          d.summary.resolve(context),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: StatusBadge(label: d.category.resolve(context)),
                        onTap: () => Navigator.of(context).push(
                          gsapPageRoute(DepartmentDetailScreen(department: d)),
                        ),
                      ),
                      if (i != DemoData.departments.length - 1)
                        const Divider(),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const DemoModeBanner(),
        ],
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const EmblemLogo(size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      department.title.resolve(context),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                department.summary.resolve(context),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 14),
              const DemoModeBanner(),
            ],
          ),
        ),
      ),
    );
  }
}

class AboutOrganizationScreen extends StatelessWidget {
  const AboutOrganizationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'पार्टी परिचय', 'About the Party'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: InstitutionalCard(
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
              const SizedBox(height: 14),
              Text(
                AppStrings.t(
                  context,
                  'राष्ट्रीय परिवर्तन पार्टी (अखंड भारत) एक संवैधानिक, अनुशासित और जन-केंद्रित संगठन के रूप में राष्ट्र निर्माण, पारदर्शी प्रशासन और सामाजिक समरसता के लिए प्रतिबद्ध है।',
                  'Rashtriya Parivartan Party (Akhand Bharat) is committed to constitutional governance, disciplined organization, transparent public service, and inclusive national development.',
                ),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VisionMissionScreen extends StatelessWidget {
  const VisionMissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pillars = [
      const BiText(
        'राष्ट्र प्रथम, जनहित सर्वोपरि की भावना के साथ नीति निर्माण',
        'Policy formulation guided by Nation First and Public Welfare Supreme',
      ),
      const BiText(
        'बूथ स्तर से राष्ट्रीय स्तर तक पारदर्शी और जवाबदेह संगठन',
        'Transparent and accountable organization from Booth to National level',
      ),
      const BiText(
        'युवा, महिला एवं किसान सशक्तिकरण के लिए ठोस पहल',
        'Dedicated initiatives for Youth, Women, and Farmers empowerment',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'दृष्टि एवं उद्देश्य', 'Vision & Mission'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: pillars
            .map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InstitutionalCard(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          p.resolve(context),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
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

class LeadershipInfoScreen extends StatelessWidget {
  const LeadershipInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final roles = DemoData.orgHierarchy.first.roles;
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'नेतृत्व जानकारी', 'Leadership Directory'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InstitutionalCard(
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Image.asset(
                    BrandConfig.presidentPortraitAsset,
                    width: 68,
                    height: 82,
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
                          'राष्ट्रीय अध्यक्ष',
                          'National President',
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.t(
                          context,
                          BrandConfig.nationalPresidentHi,
                          BrandConfig.nationalPresidentEn,
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.t(
                          context,
                          BrandConfig.partyNameHi,
                          BrandConfig.partyNameEn,
                        ),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          InstitutionalCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: List.generate(roles.length, (i) {
                return Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        roles[i].resolve(context),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        AppStrings.t(
                          context,
                          'आधिकारिक पद स्लॉट (डेमो)',
                          'Constitutional Position Slot (Demo)',
                        ),
                      ),
                    ),
                    if (i != roles.length - 1) const Divider(),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          const DemoModeBanner(),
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
        title: AppStrings.t(
          context,
          'बैठकें एवं कार्यक्रम',
          'Upcoming Events',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: DemoData.events
            .map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InstitutionalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusBadge(label: e.status.resolve(context)),
                          const Spacer(),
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
                      const SizedBox(height: 3),
                      Text(
                        e.location.resolve(context),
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

