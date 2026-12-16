import 'package:material_ui/material_ui.dart';
import '../../core/data/phase1_demo_models.dart';
import '../../core/data/phase1_demo_repository.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';

/// Explicitly restricted Authorized-Role Analytics Preview.
/// Never exposed to ordinary public users; demonstrates future state-wise summary integration.
class AuthorizedAnalyticsPreviewScreen extends StatefulWidget {
  const AuthorizedAnalyticsPreviewScreen({super.key});

  @override
  State<AuthorizedAnalyticsPreviewScreen> createState() =>
      _AuthorizedAnalyticsPreviewScreenState();
}

class _AuthorizedAnalyticsPreviewScreenState
    extends State<AuthorizedAnalyticsPreviewScreen> {
  GenderFilter _gender = GenderFilter.all;
  String? _selectedStateId;

  @override
  Widget build(BuildContext context) {
    final states = LocalPhase1MobileRepository.demoStateAnalytics
        .where((s) => _selectedStateId == null || s.unitId == _selectedStateId)
        .toList();

    final factor = _gender == GenderFilter.all
        ? 1.0
        : _gender == GenderFilter.male
            ? 0.61
            : 0.39;

    final totalMembers =
        states.fold<int>(0, (acc, s) => acc + (s.membersCount * factor).round());
    final totalBearers = states.fold<int>(
        0, (acc, s) => acc + (s.officeBearersCount * factor).round());
    final totalFunds = states.fold<int>(
        0, (acc, s) => acc + (s.fundsCollectedInr * factor).round());

    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(
          context,
          'संगठन सांख्यिकी (अधिकृत पूर्वावलोकन)',
          'Org Analytics (Authorized Preview)',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InstitutionalCard(
            backgroundColor: AppColors.primarySoft,
            child: Text(
              AppStrings.t(
                context,
                'केवल अधिकृत पदाधिकारी पूर्वावलोकन: सार्वजनिक उपयोगकर्ताओं के लिए यह निजी आँकड़े प्रदर्शित नहीं होते।',
                'Authorized-Role Preview Only: Private organizational and financial statistics are never shown to public users.',
              ),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<GenderFilter>(
                  initialValue: _gender,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(context, 'लिंग', 'Gender'),
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: GenderFilter.all,
                      child: Text(AppStrings.t(context, 'सभी', 'All')),
                    ),
                    DropdownMenuItem(
                      value: GenderFilter.male,
                      child: Text(AppStrings.t(context, 'पुरुष', 'Male')),
                    ),
                    DropdownMenuItem(
                      value: GenderFilter.female,
                      child: Text(AppStrings.t(context, 'महिला', 'Female')),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _gender = v);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String?>(
                  initialValue: _selectedStateId,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(context, 'प्रदेश', 'State'),
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(AppStrings.t(context, 'सभी प्रदेश', 'All States')),
                    ),
                    ...LocalPhase1MobileRepository.demoStateAnalytics.map(
                      (s) => DropdownMenuItem<String?>(
                        value: s.unitId,
                        child: Text(AppStrings.t(context, s.unitNameHi, s.unitNameEn)),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _selectedStateId = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _StatBox(
                label: AppStrings.t(context, 'सदस्य', 'Members'),
                value: '$totalMembers',
              ),
              const SizedBox(width: 8),
              _StatBox(
                label: AppStrings.t(context, 'पदाधिकारी', 'Bearers'),
                value: '$totalBearers',
              ),
              const SizedBox(width: 8),
              _StatBox(
                label: AppStrings.t(context, 'कोष', 'Funds'),
                value: '₹$totalFunds',
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...states.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InstitutionalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.t(context, s.unitNameHi, s.unitNameEn),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Members: ${(s.membersCount * factor).round()}'),
                        Text('Bearers: ${(s.officeBearersCount * factor).round()}'),
                        Text(
                          '₹${(s.fundsCollectedInr * factor).round()}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InstitutionalCard(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

