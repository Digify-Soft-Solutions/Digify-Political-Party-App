import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/config/brand_config.dart';
import '../../core/data/demo_data.dart';
import '../../core/data/party_content.dart';
import '../../core/data/phase1_demo_models.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/placement_banner_section.dart';
import 'authorized_analytics_preview_screen.dart';

/// Tab 3: My RPP — Join / OTP Preview OR Authenticated Member Dashboard Preview
class MyRppTabScreen extends StatefulWidget {
  const MyRppTabScreen({super.key, required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  @override
  State<MyRppTabScreen> createState() => _MyRppTabScreenState();
}

class _MyRppTabScreenState extends State<MyRppTabScreen> {
  final _mobileCtrl = TextEditingController(text: '98XXX XX418');
  bool _certified = true;
  bool _showMemberDashboard = false;

  @override
  void dispose() {
    _mobileCtrl.dispose();
    super.dispose();
  }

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
        title: Text(AppStrings.t(context, 'पार्टी से जुड़ें', 'Join Party')),
        actions: [
          TextButton(
            onPressed: () =>
                setState(() => _showMemberDashboard = !_showMemberDashboard),
            child: Text(
              _showMemberDashboard
                  ? AppStrings.t(context, 'OTP दृश्य', 'OTP View')
                  : AppStrings.t(context, 'सदस्य दृश्य', 'Member View'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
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
      body: _showMemberDashboard
          ? const _MemberHubBody()
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Branded Top Strip
                  Container(
                    color: AppColors.primary,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const EmblemLogo(size: 32),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            AppStrings.t(
                              context,
                              BrandConfig.partyNameHi,
                              BrandConfig.partyNameEn,
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Missed Call + OTP Card
                  const PlacementBannerSection(
                    placement: BannerPlacementKey.membershipPage,
                  ),
                  GsapEntrance(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: InstitutionalCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Center(child: EmblemLogo(size: 76)),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                                border: Border.all(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    AppStrings.t(
                                      context,
                                      'सदस्यता जानकारी एवं पूर्वावलोकन',
                                      'Membership Information & Preview',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    AppStrings.t(
                                      context,
                                      'प्राथमिक (₹100/वर्ष) • सक्रिय (₹500/वर्ष) • आजीवन (₹11,000)\nऑनलाइन पंजीकरण व भुगतान अभी सक्रिय नहीं है।',
                                      'Primary (₹100/yr) • Active (₹500/yr) • Lifetime (₹11,000)\nLive registration & payments are not active in this phase.',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textPrimary,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              AppStrings.t(
                                context,
                                'मोबाइल नंबर दर्ज करें *',
                                'Enter Your Mobile Number *',
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 13,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondaryBackground,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                    border:
                                        Border.all(color: AppColors.border),
                                  ),
                                  child: const Text(
                                    '🇮🇳 +91',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _mobileCtrl,
                                    keyboardType: TextInputType.phone,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    showDemoSuccessModal(
                                      context: context,
                                      title: AppStrings.t(
                                        context,
                                        'डेमो OTP सत्यापन सफल',
                                        'Demo OTP Verified',
                                      ),
                                      message: AppStrings.t(
                                        context,
                                        'यह UI/UX प्रदर्शन प्रवाह है। अब सदस्य डैशबोर्ड खुल रहा है।',
                                        'This is a UI/UX demonstration flow. Opening Member Dashboard preview.',
                                      ),
                                      onContinue: () => setState(
                                        () => _showMemberDashboard = true,
                                      ),
                                    );
                                  },
                                  child: Text(
                                    AppStrings.t(
                                      context,
                                      'OTP भेजें',
                                      'Send OTP',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              activeColor: AppColors.primary,
                              controlAffinity: ListTileControlAffinity.leading,
                              value: _certified,
                              onChanged: (v) =>
                                  setState(() => _certified = v ?? true),
                              title: Text(
                                AppStrings.t(
                                  context,
                                  'मैं प्रमाणित करता/करती हूँ कि दी गई जानकारी सही है (डेमो सहमति)।',
                                  'I certify that the provided information is correct (Demo consent).',
                                ),
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          setState(() => _showMemberDashboard = true),
                      icon: const Icon(Icons.badge_outlined, size: 18),
                      label: Text(
                        AppStrings.t(
                          context,
                          'सदस्य डैशबोर्ड व डिजिटल ID कार्ड देखें →',
                          'Preview Member Dashboard & Digital ID Card →',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
    );
  }
}

class MembershipHubScreen extends StatelessWidget {
  const MembershipHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'सदस्यता केंद्र', 'Membership Centre'),
      ),
      body: const _MemberHubBody(),
    );
  }
}

class _MemberHubBody extends StatefulWidget {
  const _MemberHubBody();

  @override
  State<_MemberHubBody> createState() => _MemberHubBodyState();
}

class _MemberHubBodyState extends State<_MemberHubBody> {
  String _expandedTierId = 'active';

  @override
  Widget build(BuildContext context) {
    final m = DemoData.memberProfile;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GsapEntrance(
          child: InstitutionalCard(
            borderColor: AppColors.primary.withValues(alpha: 0.4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const EmblemLogo(size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.t(context, m.tierHi, m.tierEn),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            '${m.membershipId} • ${m.validUntil}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: AppStrings.t(context, 'सक्रिय', 'Active'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          gsapPageRoute(const DigitalIdCardScreen()),
                        ),
                        icon: const Icon(Icons.badge_outlined, size: 18),
                        label: Text(
                          AppStrings.t(context, 'आईडी कार्ड', 'ID Card'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          gsapPageRoute(const MembershipCertificateScreen()),
                        ),
                        icon: const Icon(
                          Icons.workspace_premium_outlined,
                          size: 18,
                        ),
                        label: Text(
                          AppStrings.t(context, 'प्रमाण-पत्र', 'Certificate'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        InstitutionalCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.assignment_ind_outlined,
                  color: AppColors.primary,
                ),
                title: Text(
                  AppStrings.t(
                    context,
                    'व्यक्तिगत सदस्यता अभिलेख',
                    'Personal Membership Record',
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  gsapPageRoute(const PersonalMembershipRecordScreen()),
                ),
              ),
              if (!kReleaseMode) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.analytics_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    AppStrings.t(
                      context,
                      'संगठन सांख्यिकी (अधिकृत पूर्वावलोकन)',
                      'Org Analytics (Authorized Preview)',
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    gsapPageRoute(const AuthorizedAnalyticsPreviewScreen()),
                  ),
                ),
              ],
              const Divider(),
              ListTile(
                leading: const Icon(
                  Icons.receipt_long_outlined,
                  color: AppColors.primary,
                ),
                title: Text(
                  AppStrings.t(
                    context,
                    'वित्तीय रसीद इतिहास',
                    'Financial Receipt History',
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  gsapPageRoute(const FinancialReceiptHistoryScreen()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionHeader(
          title: AppStrings.t(
            context,
            'सदस्यता श्रेणियाँ (संविधान अनुसार)',
            'Membership Tiers (Per Constitution)',
          ),
        ),
        const SizedBox(height: 10),
        ...DemoData.membershipTiers.map((tier) {
          final expanded = _expandedTierId == tier.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InstitutionalCard(
              borderColor:
                  tier.isCurrentDemo ? AppColors.primary : AppColors.border,
              onTap: () => setState(() {
                _expandedTierId = expanded ? '' : tier.id;
              }),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tier.title.resolve(context),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${tier.fee.resolve(context)} • ${tier.validity.resolve(context)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(),
                          const SizedBox(height: 8),
                          Text(
                            tier.summary.resolve(context),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          ...tier.benefits.map(
                            (b) => Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      b.resolve(context),
                                      style: const TextStyle(fontSize: 13),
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
          );
        }),
        const SizedBox(height: 14),
        SectionHeader(
          title: AppStrings.t(
            context,
            'पात्रता, अधिकार, कर्तव्य एवं शपथ (अनुच्छेद 8–10)',
            'Eligibility, Rights, Duties & Oath (Art. 8–10)',
          ),
        ),
        const SizedBox(height: 10),
        InstitutionalCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.t(context, 'पात्रता शर्तें', 'Membership Eligibility'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              ...PartyContent.membershipEligibility.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• ${e.resolve(context)}'),
                ),
              ),
              const Divider(height: 18),
              Text(
                AppStrings.t(context, 'सदस्यता अधिकार', 'Membership Rights'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              ...PartyContent.membershipRights.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• ${e.resolve(context)}'),
                ),
              ),
              const Divider(height: 18),
              Text(
                AppStrings.t(context, 'सदस्यता कर्तव्य', 'Membership Duties'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              ...PartyContent.membershipDuties.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• ${e.resolve(context)}'),
                ),
              ),
              const Divider(height: 18),
              Text(
                AppStrings.t(context, 'सदस्यता शपथ', 'Membership Oath'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                PartyContent.preambleStatusNote.resolve(context),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const DemoModeBanner(),
      ],
    );
  }
}

class PersonalMembershipRecordScreen extends StatelessWidget {
  const PersonalMembershipRecordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = DemoData.memberProfile;
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(
          context,
          'व्यक्तिगत सदस्यता अभिलेख',
          'Personal Membership Record',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InstitutionalCard(
            child: Column(
              children: [
                const EmblemLogo(size: 56),
                const SizedBox(height: 10),
                Text(
                  AppStrings.t(context, m.nameHi, m.nameEn),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  m.membershipId,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          InstitutionalCard(
            child: Column(
              children: [
                _RecordRow(
                  label: AppStrings.t(context, 'श्रेणी', 'Tier'),
                  value: AppStrings.t(context, m.tierHi, m.tierEn),
                ),
                const Divider(height: 18),
                _RecordRow(
                  label: AppStrings.t(context, 'शुल्क', 'Fee'),
                  value: AppStrings.t(context, m.annualFeeHi, m.annualFeeEn),
                ),
                const Divider(height: 18),
                _RecordRow(
                  label: AppStrings.t(context, 'वैधता', 'Valid Until'),
                  value: m.validUntil,
                ),
                const Divider(height: 18),
                _RecordRow(
                  label: AppStrings.t(context, 'प्रदेश / जिला', 'State / District'),
                  value: AppStrings.t(
                    context,
                    '${m.stateHi} • ${m.districtHi}',
                    '${m.stateEn} • ${m.districtEn}',
                  ),
                ),
                const Divider(height: 18),
                _RecordRow(
                  label: AppStrings.t(context, 'विधानसभा / बूथ', 'Assembly / Booth'),
                  value: AppStrings.t(
                    context,
                    '${m.assemblyHi} • ${m.boothHi}',
                    '${m.assemblyEn} • ${m.boothEn}',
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

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class DigitalIdCardScreen extends StatelessWidget {
  const DigitalIdCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = DemoData.memberProfile;
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(
          context,
          'डिजिटल सदस्यता पहचान पत्र',
          'Digital Membership ID Card',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: GsapEntrance(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  color: AppColors.primary,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const EmblemLogo(size: 38),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              BrandConfig.partyNameHi,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              BrandConfig.partyNameEn,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(height: 4, color: AppColors.accent),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 68,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.secondaryBackground,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.person_outline_rounded,
                              size: 38,
                              color: AppColors.textSecondary,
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
                                    'डेमो पहचान पत्र',
                                    'DEMO ID PREVIEW',
                                  ),
                                  color: AppColors.accent,
                                  backgroundColor: AppColors.accentSoft,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  AppStrings.t(context, m.nameHi, m.nameEn),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  AppStrings.t(context, m.tierHi, m.tierEn),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 12),
                      _RecordRow(
                        label: AppStrings.t(context, 'सदस्यता संख्या', 'ID'),
                        value: m.membershipId,
                      ),
                      const SizedBox(height: 8),
                      _RecordRow(
                        label: AppStrings.t(context, 'बूथ इकाई', 'Booth'),
                        value: AppStrings.t(context, m.boothHi, m.boothEn),
                      ),
                      const SizedBox(height: 8),
                      _RecordRow(
                        label: AppStrings.t(context, 'वैधता', 'Valid Until'),
                        value: m.validUntil,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MembershipCertificateScreen extends StatelessWidget {
  const MembershipCertificateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = DemoData.memberProfile;
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'सदस्यता प्रमाण-पत्र', 'Certificate Preview'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: GsapEntrance(
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.primary, width: 2),
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.6)),
              ),
              child: Column(
                children: [
                  const EmblemLogo(size: 62),
                  const SizedBox(height: 10),
                  const Text(
                    BrandConfig.partyNameHi,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const Text(
                    BrandConfig.mottoHi,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.t(
                      context,
                      'सदस्यता प्रमाण-पत्र (प्रदर्शन)',
                      'CERTIFICATE OF MEMBERSHIP (DEMO)',
                    ),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.t(context, m.nameHi, m.nameEn),
                    style: const TextStyle(
                      fontSize: 18.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.t(
                      context,
                      '${m.tierHi} (${m.membershipId}) — यह केवल UI/UX प्रदर्शन प्रमाण-पत्र है।',
                      '${m.tierEn} (${m.membershipId}) — UI/UX demonstration certificate preview only.',
                    ),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FinancialReceiptHistoryScreen extends StatelessWidget {
  const FinancialReceiptHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(
          context,
          'वित्तीय रसीद इतिहास',
          'Financial Receipt History',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: DemoData.receipts
            .map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InstitutionalCard(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.receipt_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.title.resolve(context),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${r.receiptNo} • ${r.date}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        r.amount,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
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

