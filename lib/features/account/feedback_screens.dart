import 'package:material_ui/material_ui.dart';
import '../../core/data/supabase_repository.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';

class FeedbackAndSuggestionsScreen extends StatefulWidget {
  const FeedbackAndSuggestionsScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<FeedbackAndSuggestionsScreen> createState() =>
      _FeedbackAndSuggestionsScreenState();
}

class _FeedbackAndSuggestionsScreenState
    extends State<FeedbackAndSuggestionsScreen> {
  late int _tabIndex;
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  String _category = 'general';
  bool _submitting = false;
  bool _submittedSuccess = false;

  static const _categories = <String>[
    'general',
    'suggestion',
    'membership',
    'application',
    'organization',
    'other',
  ];

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab;
    RppSupabaseRepository.instance.addListener(_onRepoUpdate);
    if (RppSupabaseRepository.instance.isAuthenticated) {
      RppSupabaseRepository.instance.refreshMemberData();
    }
  }

  void _onRepoUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    RppSupabaseRepository.instance.removeListener(_onRepoUpdate);
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  String _categoryLabel(BuildContext context, String cat) {
    switch (cat) {
      case 'suggestion':
        return AppStrings.t(context, 'सुझाव', 'Suggestions');
      case 'membership':
        return AppStrings.t(context, 'सदस्यता संबंधी', 'Membership Issues');
      case 'application':
        return AppStrings.t(context, 'ऐप संबंधी समस्या', 'Application Issues');
      case 'organization':
        return AppStrings.t(context, 'संगठन संबंधी', 'Organizational Issues');
      case 'other':
        return AppStrings.t(context, 'अन्य', 'Other');
      default:
        return AppStrings.t(context, 'सामान्य प्रतिक्रिया', 'General Feedback');
    }
  }

  String _statusLabel(BuildContext context, String st) {
    switch (st) {
      case 'under_review':
        return AppStrings.t(context, 'समीक्षाधीन', 'Under Review');
      case 'replied':
        return AppStrings.t(context, 'उत्तर दिया गया', 'Replied');
      case 'resolved':
        return AppStrings.t(context, 'सुलझाया गया', 'Resolved');
      default:
        return AppStrings.t(context, 'नया', 'New');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    setState(() => _submitting = true);
    final err = await RppSupabaseRepository.instance.submitFeedback(
      category: _category,
      senderName: _nameCtrl.text,
      senderContact: _contactCtrl.text,
      subject: _subjectCtrl.text,
      message: _messageCtrl.text,
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: Colors.red.shade700),
      );
      return;
    }

    _nameCtrl.clear();
    _contactCtrl.clear();
    _subjectCtrl.clear();
    _messageCtrl.clear();
    setState(() {
      _submittedSuccess = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = RppSupabaseRepository.instance;
    final myFeedback = repo.myFeedback;

    return Scaffold(
      backgroundColor: AppColors.secondaryBackground,
      appBar: InstitutionalAppBar(
        title: AppStrings.t(context, 'प्रतिक्रिया एवं सुझाव', 'Feedback & Suggestions'),
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: _SegmentButton(
                    label: AppStrings.t(context, 'प्रतिक्रिया भेजें', 'Submit Feedback'),
                    selected: _tabIndex == 0,
                    onTap: () => setState(() => _tabIndex = 0),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SegmentButton(
                    label: AppStrings.t(
                      context,
                      'मेरी प्रतिक्रिया (${myFeedback.length})',
                      'My Feedback (${myFeedback.length})',
                    ),
                    selected: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: !repo.isAuthenticated
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: InstitutionalCard(
                        child: Text(
                          AppStrings.t(
                            context,
                            'प्रतिक्रिया भेजने और उत्तर देखने के लिए कृपया अपने खाते में साइन इन करें।',
                            'Please sign in to your account to submit feedback and track replies.',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  )
                : _tabIndex == 0
                    ? (_submittedSuccess
                        ? _buildSuccessView(context)
                        : _buildFormView(context))
                    : _buildMyFeedbackList(context, repo, myFeedback),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        InstitutionalCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.check_circle_outline, color: AppColors.primary, size: 44),
              const SizedBox(height: 10),
              Text(
                AppStrings.t(
                  context,
                  'आपकी प्रतिक्रिया सफलतापूर्वक दर्ज हो गई है।',
                  'Your feedback has been submitted to the organization.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => setState(() {
                  _submittedSuccess = false;
                  _tabIndex = 1;
                }),
                child: Text(AppStrings.t(context, 'मेरी प्रतिक्रिया देखें', 'View My Feedback')),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFormView(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: InputDecoration(
              labelText: AppStrings.t(context, 'श्रेणी', 'Category'),
              filled: true,
              fillColor: AppColors.background,
            ),
            items: _categories
                .map((c) => DropdownMenuItem(value: c, child: Text(_categoryLabel(context, c))))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _category = v);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: AppStrings.t(context, 'पूरा नाम *', 'Full Name *'),
              filled: true,
              fillColor: AppColors.background,
            ),
            validator: (v) => (v == null || v.trim().length < 2)
                ? AppStrings.t(context, 'नाम आवश्यक है', 'Name is required')
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _contactCtrl,
            decoration: InputDecoration(
              labelText: AppStrings.t(context, 'मोबाइल / ईमेल', 'Mobile / Email'),
              filled: true,
              fillColor: AppColors.background,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _subjectCtrl,
            decoration: InputDecoration(
              labelText: AppStrings.t(context, 'विषय *', 'Subject *'),
              filled: true,
              fillColor: AppColors.background,
            ),
            validator: (v) => (v == null || v.trim().length < 3)
                ? AppStrings.t(context, 'विषय आवश्यक है', 'Subject is required')
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _messageCtrl,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: AppStrings.t(context, 'संदेश (कम से कम 10 अक्षर) *', 'Message (min 10 chars) *'),
              filled: true,
              fillColor: AppColors.background,
            ),
            validator: (v) => (v == null || v.trim().length < 10)
                ? AppStrings.t(context, 'कम से कम 10 अक्षर लिखें', 'Minimum 10 characters')
                : null,
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(AppStrings.t(context, 'प्रतिक्रिया भेजें', 'Submit Feedback')),
          ),
        ],
      ),
    );
  }

  Widget _buildMyFeedbackList(
    BuildContext context,
    RppSupabaseRepository repo,
    List<LiveFeedbackItem> items,
  ) {
    return RefreshIndicator(
      onRefresh: () => repo.refreshMemberData(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (repo.memberLoading && items.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (items.isEmpty)
            InstitutionalCard(
              child: Text(
                AppStrings.t(
                  context,
                  'आपने अभी तक कोई प्रतिक्रिया नहीं भेजी है।',
                  'You have not submitted any feedback yet.',
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            ...items.map(
              (fb) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InstitutionalCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusBadge(label: _statusLabel(context, fb.status)),
                          Text(
                            fb.createdAt,
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(fb.subject, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                      const SizedBox(height: 4),
                      Text(fb.message, style: Theme.of(context).textTheme.bodyMedium),
                      if (fb.replies.isNotEmpty) ...[
                        const Divider(height: 20),
                        ...fb.replies.map(
                          (rep) => Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${rep.authorLabel} • ${rep.createdAt}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(rep.message, style: const TextStyle(fontSize: 13)),
                              ],
                            ),
                          ),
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
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
