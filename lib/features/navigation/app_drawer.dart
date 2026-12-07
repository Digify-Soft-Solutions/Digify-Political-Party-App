import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/config/brand_config.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';
import '../account/account_screens.dart';
import '../documents/documents_screens.dart';
import '../information/information_screens.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key, required this.onSelectTab});

  final ValueChanged<int> onSelectTab;

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  bool _leadershipExpanded = false;

  void _openPage(Widget page) {
    Navigator.of(context).pop();
    Navigator.of(context).push(gsapPageRoute(page));
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Emblem Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(bottom: BorderSide(color: AppColors.borderLight)),
              ),
              child: Column(
                children: [
                  const EmblemLogo(size: 64),
                  const SizedBox(height: 10),
                  Text(
                    AppStrings.t(
                      context,
                      BrandConfig.partyNameHi,
                      BrandConfig.partyNameEn,
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    BrandConfig.mottoHi,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),

            // Drawer Menu List
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _DrawerTile(
                    icon: Icons.home_outlined,
                    label: AppStrings.t(context, 'होम', 'Home'),
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onSelectTab(0);
                    },
                  ),
                  _DrawerTile(
                    icon: Icons.info_outline_rounded,
                    label: AppStrings.t(context, 'पार्टी परिचय', 'The Party'),
                    onTap: () => _openPage(const AboutOrganizationScreen()),
                  ),
                  // Expandable Leadership
                  ListTile(
                    leading: const Icon(
                      Icons.military_tech_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    title: Text(
                      AppStrings.t(context, 'नेतृत्व', 'Leadership'),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: AnimatedRotation(
                      turns: _leadershipExpanded ? 0.25 : 0.0,
                      duration: const Duration(milliseconds: 180),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    onTap: () => setState(
                      () => _leadershipExpanded = !_leadershipExpanded,
                    ),
                  ),
                  GsapExpandableSection(
                    expanded: _leadershipExpanded,
                    child: Container(
                      color: AppColors.secondaryBackground,
                      child: Column(
                        children: [
                          _SubDrawerTile(
                            label: AppStrings.t(
                              context,
                              'संवैधानिक नेतृत्व',
                              'National Leadership',
                            ),
                            onTap: () =>
                                _openPage(const LeadershipInfoScreen()),
                          ),
                          _SubDrawerTile(
                            label: AppStrings.t(
                              context,
                              'दृष्टि एवं उद्देश्य',
                              'Vision & Mission',
                            ),
                            onTap: () =>
                                _openPage(const VisionMissionScreen()),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(),
                  _DrawerTile(
                    icon: Icons.groups_outlined,
                    label: AppStrings.t(context, 'मोर्चे एवं प्रकोष्ठ', 'Morchas & Wings'),
                    onTap: () => _openPage(const MorchasScreen()),
                  ),
                  _DrawerTile(
                    icon: Icons.grid_view_outlined,
                    label: AppStrings.t(context, '12 विभाग', '12 Departments'),
                    onTap: () => _openPage(const DepartmentsScreen()),
                  ),
                  _DrawerTile(
                    icon: Icons.account_tree_outlined,
                    label: AppStrings.t(context, 'संगठन संरचना', 'Organisation'),
                    onTap: () => _openPage(const OrgStructureScreen()),
                  ),
                  _DrawerTile(
                    icon: Icons.gavel_outlined,
                    label: AppStrings.t(context, 'संविधान एवं साहित्य', 'Constitution & Literature'),
                    onTap: () => _openPage(const PartyConstitutionScreen()),
                  ),
                  _DrawerTile(
                    icon: Icons.folder_copy_outlined,
                    label: AppStrings.t(context, 'दस्तावेज़ केंद्र', 'Documents Centre'),
                    onTap: () => _openPage(const DocumentsCentreScreen()),
                  ),
                  _DrawerTile(
                    icon: Icons.event_available_outlined,
                    label: AppStrings.t(context, 'आगामी कार्यक्रम', 'Upcoming Events'),
                    onTap: () => _openPage(const MeetingsEventsScreen()),
                  ),
                  _DrawerTile(
                    icon: Icons.badge_outlined,
                    label: AppStrings.t(context, 'पार्टी से जुड़ें', 'Join Party'),
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onSelectTab(2);
                    },
                  ),
                  _DrawerTile(
                    icon: Icons.support_agent_outlined,
                    label: AppStrings.t(context, 'संपर्क करें', 'Contact Us'),
                    onTap: () => _openPage(const ContactSupportScreen()),
                  ),
                  _DrawerTile(
                    icon: Icons.settings_outlined,
                    label: AppStrings.t(context, 'सेटिंग्स', 'Settings'),
                    onTap: () => _openPage(const AccountSettingsScreen()),
                  ),
                ],
              ),
            ),

            // Pinned Social Footer Row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.borderLight)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _SocialCircle(
                    color: const Color(0xFF1877F2),
                    icon: Icons.facebook_rounded,
                    label: 'Facebook',
                  ),
                  _SocialCircle(
                    color: Colors.black,
                    icon: Icons.alternate_email_rounded,
                    label: 'X / Twitter',
                  ),
                  _SocialCircle(
                    color: AppColors.accent,
                    icon: Icons.play_arrow_rounded,
                    label: 'YouTube',
                  ),
                  _SocialCircle(
                    color: const Color(0xFFE4405F),
                    icon: Icons.camera_alt_outlined,
                    label: 'Instagram',
                  ),
                  _SocialCircle(
                    color: const Color(0xFF25D366),
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'WhatsApp',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: AppColors.primary, size: 22),
          title: Text(
            label,
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.primary,
          ),
          onTap: onTap,
        ),
        const Divider(),
      ],
    );
  }
}

class _SubDrawerTile extends StatelessWidget {
  const _SubDrawerTile({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 56, right: 16),
      title: Text(
        label,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
    );
  }
}

class _SocialCircle extends StatelessWidget {
  const _SocialCircle({
    required this.color,
    required this.icon,
    required this.label,
  });

  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return GsapScaleTap(
      onTap: () {
        showDemoSuccessModal(
          context: context,
          title: label,
          message: AppStrings.t(
            context,
            'आधिकारिक $label चैनल लिंक (डेमो पूर्वावलोकन)।',
            'Official $label channel link (Demonstration preview).',
          ),
        );
      },
      child: CircleAvatar(
        radius: 17,
        backgroundColor: color,
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

