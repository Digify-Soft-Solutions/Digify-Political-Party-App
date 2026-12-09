import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/config/brand_config.dart';
import '../../core/data/demo_data.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';
import '../information/information_screens.dart';

/// Tab 5: Account, Settings, Support & Share Hub
class AccountHubScreen extends StatelessWidget {
  const AccountHubScreen({super.key, required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final m = DemoData.memberProfile;

    final items = [
      (
        Icons.person_outline_rounded,
        AppStrings.t(context, 'मेरा प्रोफ़ाइल', 'Profile'),
        const ProfileScreen(),
      ),
      (
        Icons.notifications_none_rounded,
        AppStrings.t(context, 'सूचनाएँ', 'Notifications'),
        const NotificationsScreen(),
      ),
      (
        Icons.account_tree_outlined,
        AppStrings.t(context, 'संगठन संरचना', 'Organisation'),
        const OrgStructureScreen(),
      ),
      (
        Icons.groups_outlined,
        AppStrings.t(context, 'मोर्चे एवं प्रकोष्ठ', 'Morchas & Wings'),
        const MorchasScreen(),
      ),
      (
        Icons.settings_outlined,
        AppStrings.t(context, 'सेटिंग्स एवं भाषा', 'Settings & Language'),
        const AccountSettingsScreen(),
      ),
      (
        Icons.privacy_tip_outlined,
        AppStrings.t(context, 'गोपनीयता नीति', 'Privacy Policy'),
        const PrivacyPolicyScreen(),
      ),
      (
        Icons.description_outlined,
        AppStrings.t(context, 'नियम एवं शर्तें', 'Terms & Conditions'),
        const TermsConditionsScreen(),
      ),
      (
        Icons.support_agent_outlined,
        AppStrings.t(context, 'संपर्क एवं सहायता', 'Contact Us'),
        const ContactSupportScreen(),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: onOpenDrawer,
        ),
        titleSpacing: 0,
        title: Text(AppStrings.t(context, 'मेरा खाता एवं साझा करें', 'Account & Share')),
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
        padding: const EdgeInsets.all(16),
        children: [
          GsapEntrance(
            child: InstitutionalCard(
              onTap: () => Navigator.of(context).push(
                gsapPageRoute(const ProfileScreen()),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primarySoft,
                    child: Text(
                      'AS',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.t(context, m.nameHi, m.nameEn),
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${m.membershipId} • ${m.mobile}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          GsapEntrance(
            delay: const Duration(milliseconds: 70),
            child: InstitutionalCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: List.generate(items.length, (i) {
                  final item = items[i];
                  return Column(
                    children: [
                      ListTile(
                        leading: Icon(item.$1, color: AppColors.primary),
                        title: Text(
                          item.$2,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          gsapPageRoute(item.$3),
                        ),
                      ),
                      if (i != items.length - 1) const Divider(),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () {
              showDemoSuccessModal(
                context: context,
                title: AppStrings.t(context, 'ऐप साझा करें', 'Share App (Demo)'),
                message: AppStrings.t(
                  context,
                  'राष्ट्रीय परिवर्तन पार्टी (अखंड भारत) ऐप शेयर लिंक पूर्वावलोकन।',
                  'Share link preview for Rashtriya Parivartan Party (Akhand Bharat).',
                ),
              );
            },
            icon: const Icon(Icons.share_outlined, size: 18),
            label: Text(AppStrings.t(context, 'ऐप साझा करें', 'Share App')),
          ),
          const SizedBox(height: 14),
          const DemoModeBanner(),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = DemoData.memberProfile;
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'प्रोफ़ाइल', 'Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: InstitutionalCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const EmblemLogo(size: 56),
              const SizedBox(height: 10),
              Text(
                AppStrings.t(context, m.nameHi, m.nameEn),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                '${m.membershipId} • ${AppStrings.t(context, m.tierHi, m.tierEn)}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 10),
              Text('${m.mobile} • ${m.email}'),
              const SizedBox(height: 6),
              Text(
                AppStrings.t(
                  context,
                  '${m.assemblyHi}, ${m.districtHi}',
                  '${m.assemblyEn}, ${m.districtEn}',
                ),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'सूचनाएँ', 'Notifications'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: DemoData.notifications
            .map(
              (n) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InstitutionalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              n.title.resolve(context),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Text(
                            n.time,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        n.body.resolve(context),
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

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  bool _alerts = true;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'सेटिंग्स', 'Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InstitutionalCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.translate_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    AppStrings.t(context, 'भाषा बदलें', 'Change Language'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(locale.isHindi ? 'हिन्दी (Hindi)' : 'English'),
                  trailing: const LanguageTogglePill(),
                ),
                const Divider(),
                SwitchListTile(
                  activeThumbColor: AppColors.primary,
                  value: _alerts,
                  onChanged: (v) => setState(() => _alerts = v),
                  title: Text(
                    AppStrings.t(
                      context,
                      'सूचना अलर्ट (डेमो)',
                      'Notification Alerts (Demo)',
                    ),
                    style: const TextStyle(fontWeight: FontWeight.w600),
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

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'गोपनीयता नीति', 'Privacy Policy'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: InstitutionalCard(
          child: Text(
            AppStrings.t(
              context,
              'यह UI/UX प्रदर्शन संस्करण है। इस चरण में कोई व्यक्तिगत डेटा एकत्र या सर्वर पर भेजा नहीं जाता है।',
              'This is a UI/UX demonstration build. No personal data is collected or transmitted in this phase.',
            ),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
}

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'नियम एवं शर्तें', 'Terms & Conditions'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: InstitutionalCard(
          child: Text(
            AppStrings.t(
              context,
              'राष्ट्रीय परिवर्तन पार्टी (अखंड भारत) मोबाइल ऐप प्रदर्शन नियम एवं शर्तें।',
              'Rashtriya Parivartan Party (Akhand Bharat) mobile app demonstration terms and conditions.',
            ),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
}

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pending = AppStrings.t(context, 'पुष्टि लंबित', 'Pending confirmation');
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'संपर्क करें', 'Contact Us'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
                    style: const TextStyle(fontWeight: FontWeight.w700),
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
                    AppStrings.t(context, 'केंद्रीय कार्यालय', 'Central Office'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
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
                    Icons.home_work_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    AppStrings.t(
                      context,
                      'पंजीकृत कार्यालय',
                      'Registered Office',
                    ),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    AppStrings.t(
                      context,
                      BrandConfig.registeredOfficeHi,
                      BrandConfig.registeredOfficeEn,
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.phone_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    AppStrings.t(context, 'मोबाइल नंबर', 'Mobile Number'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(BrandConfig.contactMobile),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.language_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    AppStrings.t(context, 'आधिकारिक वेबसाइट', 'Official Website'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    AppStrings.t(
                      context,
                      '${BrandConfig.officialWebsite} (शीघ्र लाइव)',
                      '${BrandConfig.officialWebsite} (Launching soon)',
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
                    'अतिरिक्त संपर्क विवरण (पुष्टि लंबित)',
                    'Additional Contact Details (Pending Confirmation)',
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.t(
                    context,
                    '• आधिकारिक ईमेल: $pending\n• सोशल मीडिया लिंक: $pending\n• कार्यालय समय: $pending',
                    '• Official email address: $pending\n• Official social media URLs: $pending\n• Official office timings: $pending',
                  ),
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppColors.textSecondary,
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

