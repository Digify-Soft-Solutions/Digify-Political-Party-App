import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/config/brand_config.dart';
import '../../core/data/supabase_repository.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';
import 'feedback_screens.dart';
import '../information/information_screens.dart';

/// Tab 5: Account, Settings, Support & Share Hub
class AccountHubScreen extends StatelessWidget {
  const AccountHubScreen({super.key, required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final repo = RppSupabaseRepository.instance;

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
            child: ListenableBuilder(
              listenable: repo,
              builder: (context, _) {
                final m = repo.myProfile;
                final titleText = m != null
                    ? m.fullName
                    : (repo.isAuthenticated
                        ? (repo.currentUser?.email ?? 'Authenticated User')
                        : AppStrings.t(context, 'सदस्य साइन इन', 'Member Sign In'));
                final subText = m != null
                    ? '${m.membershipCode} • ${m.mobileNumber}'
                    : (repo.isAuthenticated
                        ? AppStrings.t(context, 'प्रोफ़ाइल देखें', 'View profile & receipts')
                        : AppStrings.t(context, 'प्रोफ़ाइल व रसीदों के लिए साइन इन करें', 'Sign in for profile & receipts'));
                final initials = titleText.trim().isNotEmpty
                    ? titleText.trim()[0].toUpperCase()
                    : 'R';
                return InstitutionalCard(
                  onTap: () => Navigator.of(context).push(
                    gsapPageRoute(const ProfileScreen()),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.primarySoft,
                        child: Text(
                          initials,
                          style: const TextStyle(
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
                              titleText,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              subText,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                );
              },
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

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _busy = false;
  String? _authErr;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = RppSupabaseRepository.instance;
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'प्रोफ़ाइल', 'Profile'),
      ),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          if (!repo.isAuthenticated) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                InstitutionalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const EmblemLogo(size: 52),
                      const SizedBox(height: 12),
                      Text(
                        AppStrings.t(context, 'सदस्य साइन इन', 'Member Sign In'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _passCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Password'),
                      ),
                      if (_authErr != null) ...[
                        const SizedBox(height: 8),
                        Text(_authErr!, style: TextStyle(color: Colors.red.shade700, fontSize: 12)),
                      ],
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: _busy
                            ? null
                            : () async {
                                setState(() {
                                  _busy = true;
                                  _authErr = null;
                                });
                                final err = await repo.signIn(_emailCtrl.text, _passCtrl.text);
                                if (mounted) {
                                  setState(() {
                                    _busy = false;
                                    _authErr = err;
                                  });
                                }
                              },
                        child: Text(_busy ? 'Signing in...' : 'Sign In'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          final m = repo.myProfile;
          return RefreshIndicator(
            onRefresh: () => repo.refreshMemberData(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                InstitutionalCard(
                  child: Column(
                    children: [
                      const EmblemLogo(size: 56),
                      const SizedBox(height: 10),
                      Text(
                        m?.fullName ?? (repo.currentUser?.email ?? 'Member'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (m != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${m.membershipCode} • ${m.membershipTier.toUpperCase()} (${m.status})',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Divider(height: 22),
                        Text('${m.mobileNumber} • ${repo.currentUser?.email ?? ''}'),
                      ] else ...[
                        const SizedBox(height: 6),
                        Text(
                          AppStrings.t(
                            context,
                            'कोई सदस्यता रिकॉर्ड लिंक नहीं है।',
                            'No party membership record linked to this account yet.',
                          ),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                      const SizedBox(height: 14),
                      OutlinedButton(
                        onPressed: () => repo.signOut(),
                        child: Text(AppStrings.t(context, 'साइन आउट', 'Sign Out')),
                      ),
                    ],
                  ),
                ),
                if (repo.myReceipts.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.t(context, 'सत्यापित रसीदें', 'Fund Receipts'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ...repo.myReceipts.map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InstitutionalCard(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.receiptNumber, style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text('${r.purpose} • ${r.collectedAt}', style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '₹${r.amountInr.toStringAsFixed(0)}',
                                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                                ),
                                StatusBadge(label: r.paymentStatus.toUpperCase()),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RppSupabaseRepository.instance;
    final isHindi = AppStrings.t(context, 'hi', 'en') == 'hi';
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'सूचनाएँ', 'Notifications'),
      ),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: () => repo.refreshAnnouncements(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: repo.announcements.isEmpty
                  ? [
                      InstitutionalCard(
                        child: Text(
                          AppStrings.t(
                            context,
                            'अभी कोई नई सूचना नहीं है।',
                            'No announcements or notifications available.',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ]
                  : repo.announcements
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
                                        isHindi ? n.titleHi : n.titleEn,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    StatusBadge(label: isHindi ? n.tagHi : n.tagEn),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isHindi ? n.summaryHi : n.summaryEn,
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
        },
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
            onTap: () => Navigator.of(context).push(
              gsapPageRoute(const FeedbackAndSuggestionsScreen()),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.rate_review_outlined,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.t(
                          context,
                          'प्रतिक्रिया एवं सुझाव भेजें',
                          'Feedback & Suggestions',
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.t(
                          context,
                          'सुझाव भेजें और मेरी प्रतिक्रिया इतिहास देखें',
                          'Submit feedback and view reply history',
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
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

