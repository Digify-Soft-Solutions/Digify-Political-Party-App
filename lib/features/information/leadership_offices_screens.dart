import 'package:material_ui/material_ui.dart';
import '../../core/data/supabase_repository.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';

class LeadershipAndOfficesDirectoryScreen extends StatefulWidget {
  const LeadershipAndOfficesDirectoryScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<LeadershipAndOfficesDirectoryScreen> createState() =>
      _LeadershipAndOfficesDirectoryScreenState();
}

class _LeadershipAndOfficesDirectoryScreenState
    extends State<LeadershipAndOfficesDirectoryScreen> {
  late int _tabIndex;
  String? _levelFilter;

  String _subType = 'leadership';
  final _titleCtrl = TextEditingController();
  final _geoCtrl = TextEditingController();
  String _subLevel = 'district';
  bool _submitting = false;

  static const _activeLevels = <String>[
    'national',
    'zone',
    'state',
    'division',
    'district',
    'block',
    'gram_panchayat',
  ];

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab;
    RppSupabaseRepository.instance.addListener(_onUpdate);
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    RppSupabaseRepository.instance.removeListener(_onUpdate);
    _titleCtrl.dispose();
    _geoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isHindi = AppStrings.t(context, 'hi', 'en') == 'hi';
    final repo = RppSupabaseRepository.instance;
    final leaders = repo.leadership
        .where((l) => _levelFilter == null || l.orgLevel == _levelFilter)
        .toList();
    final offices = repo.offices
        .where((o) => _levelFilter == null || o.orgLevel == _levelFilter)
        .toList();
    final canSubmit = repo.isAuthenticated &&
        (repo.myProfile?.isOfficeBearer ?? false) &&
        repo.myProfile?.status == 'active';

    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'नेतृत्व एवं कार्यालय', 'Leadership & Offices'),
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                _TabPill(
                  label: AppStrings.t(context, 'नेतृत्व', 'Leadership'),
                  selected: _tabIndex == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                const SizedBox(width: 8),
                _TabPill(
                  label: AppStrings.t(context, 'कार्यालय', 'Offices'),
                  selected: _tabIndex == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
                if (canSubmit) ...[
                  const SizedBox(width: 8),
                  _TabPill(
                    label: AppStrings.t(context, 'प्रस्ताव भेजें', 'Submit'),
                    selected: _tabIndex == 2,
                    onTap: () => setState(() => _tabIndex = 2),
                  ),
                ],
              ],
            ),
          ),
          if (_tabIndex != 2)
            Container(
              color: AppColors.background,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(AppStrings.t(context, 'सभी स्तर', 'All Levels')),
                        selected: _levelFilter == null,
                        onSelected: (_) => setState(() => _levelFilter = null),
                      ),
                    ),
                    ..._activeLevels.map(
                      (lvl) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(lvl.replaceAll('_', ' ').toUpperCase()),
                          selected: _levelFilter == lvl,
                          onSelected: (_) => setState(() => _levelFilter = lvl),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: _tabIndex == 0
                ? _buildLeadershipList(context, repo, leaders, isHindi)
                : _tabIndex == 1
                    ? _buildOfficesList(context, repo, offices)
                    : _buildSubmissionTab(context, repo),
          ),
        ],
      ),
    );
  }

  Widget _buildLeadershipList(
    BuildContext context,
    RppSupabaseRepository repo,
    List<LiveLeadershipItem> leaders,
    bool isHindi,
  ) {
    return RefreshIndicator(
      onRefresh: () => repo.refreshLeadership(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (repo.leadershipLoading && leaders.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (repo.leadershipError != null && leaders.isEmpty)
            InstitutionalCard(
              child: Column(
                children: [
                  Text(
                    repo.leadershipError!,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => repo.refreshLeadership(),
                    child: Text(AppStrings.t(context, 'पुनः प्रयास करें', 'Retry')),
                  ),
                ],
              ),
            )
          else if (leaders.isEmpty)
            InstitutionalCard(
              child: Text(
                AppStrings.t(
                  context,
                  'अभी कोई प्रकाशित नेतृत्व रिकॉर्ड उपलब्ध नहीं है।',
                  'No published leadership records available yet.',
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            ...leaders.map(
              (l) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InstitutionalCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.primarySoft,
                        backgroundImage: l.portraitUrl.isNotEmpty
                            ? NetworkImage(l.portraitUrl)
                            : null,
                        child: l.portraitUrl.isEmpty
                            ? const Icon(Icons.person_outline, color: AppColors.primary)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isHindi ? l.designationHi : l.designationEn,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isHindi ? l.holderNameHi : l.holderNameEn,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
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

  Widget _buildOfficesList(
    BuildContext context,
    RppSupabaseRepository repo,
    List<LivePartyOffice> offices,
  ) {
    return RefreshIndicator(
      onRefresh: () => repo.refreshOffices(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (repo.officesLoading && offices.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (repo.officesError != null && offices.isEmpty)
            InstitutionalCard(
              child: Column(
                children: [
                  Text(
                    repo.officesError!,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => repo.refreshOffices(),
                    child: Text(AppStrings.t(context, 'पुनः प्रयास करें', 'Retry')),
                  ),
                ],
              ),
            )
          else if (offices.isEmpty)
            InstitutionalCard(
              child: Text(
                AppStrings.t(
                  context,
                  'अभी कोई प्रकाशित कार्यालय रिकॉर्ड उपलब्ध नहीं है।',
                  'No published party office records available yet.',
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            ...offices.map(
              (o) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InstitutionalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusBadge(label: o.officeType),
                          Text(
                            o.stateName,
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        o.officeName,
                        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(o.address, style: Theme.of(context).textTheme.bodyMedium),
                      if (o.contactInfo.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          o.contactInfo,
                          style: const TextStyle(fontSize: 12, color: AppColors.primary),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSubmissionTab(BuildContext context, RppSupabaseRepository repo) {
    final profile = repo.myProfile;
    return RefreshIndicator(
      onRefresh: () => repo.refreshMemberData(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InstitutionalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.t(
                    context,
                    'प्रशासनिक स्वीकृति हेतु प्रस्ताव भेजें',
                    'Submit Leadership / Office Proposal for Review',
                  ),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _subType,
                  decoration: const InputDecoration(labelText: 'Submission Type'),
                  items: const [
                    DropdownMenuItem(value: 'leadership', child: Text('Leadership')),
                    DropdownMenuItem(value: 'office', child: Text('Party Office')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _subType = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _subLevel,
                  decoration: const InputDecoration(labelText: 'Organizational Level'),
                  items: _activeLevels
                      .map((l) => DropdownMenuItem(value: l, child: Text(l.toUpperCase())))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _subLevel = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Designation / Office Name *',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _geoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Geographic Assignment / Address *',
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: _submitting || profile == null
                      ? null
                      : () async {
                          if (_titleCtrl.text.trim().length < 3) return;
                          setState(() => _submitting = true);
                          final err = await repo.submitOrgApproval(
                            submissionType: _subType,
                            submittedByName: profile.fullName,
                            orgUnitId: profile.orgUnitId,
                            payloadJson: {
                              'org_level': _subLevel,
                              if (_subType == 'leadership') ...{
                                'designationEn': _titleCtrl.text.trim(),
                                'designationHi': _titleCtrl.text.trim(),
                                'holderNameEn': profile.fullName,
                                'holderNameHi': profile.fullName,
                                'geoAssignment': _geoCtrl.text.trim(),
                              } else ...{
                                'officeName': _titleCtrl.text.trim(),
                                'officeType': 'District Office',
                                'stateName': _geoCtrl.text.trim(),
                                'address': _geoCtrl.text.trim(),
                              },
                            },
                          );
                          if (!context.mounted) return;
                          setState(() => _submitting = false);
                          if (err != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(err), backgroundColor: Colors.red.shade700),
                            );
                          } else {
                            _titleCtrl.clear();
                            _geoCtrl.clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Submitted for Admin review.')),
                            );
                          }
                        },
                  child: Text(_submitting ? 'Submitting...' : 'Submit for Approval'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...repo.mySubmissions.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InstitutionalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusBadge(label: s.status.toUpperCase()),
                        Text(s.createdAt, style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${s.submissionType.toUpperCase()} • ${s.payload['designationEn'] ?? s.payload['officeName'] ?? ''}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (s.reviewNote.isNotEmpty)
                      Text('Review Note: ${s.reviewNote}', style: const TextStyle(fontSize: 12)),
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

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.secondaryBackground,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
