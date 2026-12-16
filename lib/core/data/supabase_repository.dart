import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class LiveAnnouncement {
  final String id;
  final String titleHi;
  final String titleEn;
  final String summaryHi;
  final String summaryEn;
  final String tagHi;
  final String tagEn;
  final String publishedAt;

  const LiveAnnouncement({
    required this.id,
    required this.titleHi,
    required this.titleEn,
    required this.summaryHi,
    required this.summaryEn,
    required this.tagHi,
    required this.tagEn,
    required this.publishedAt,
  });
}

class LiveBanner {
  final String id;
  final String tagHi;
  final String tagEn;
  final String titleHi;
  final String titleEn;
  final String subtitleHi;
  final String subtitleEn;
  final String imageUrl;
  final String placement;
  final int sortOrder;

  const LiveBanner({
    required this.id,
    required this.tagHi,
    required this.tagEn,
    required this.titleHi,
    required this.titleEn,
    required this.subtitleHi,
    required this.subtitleEn,
    required this.imageUrl,
    required this.placement,
    required this.sortOrder,
  });
}

class LiveDocument {
  final String id;
  final String titleHi;
  final String titleEn;
  final String category;
  final String publicUrl;
  final int fileSizeBytes;
  final String updatedAt;

  const LiveDocument({
    required this.id,
    required this.titleHi,
    required this.titleEn,
    required this.category,
    required this.publicUrl,
    required this.fileSizeBytes,
    required this.updatedAt,
  });
}

class LiveConstitutionArticle {
  final String id;
  final int chapterNumber;
  final String chapterTitleHi;
  final String chapterTitleEn;
  final int articleNumber;
  final String titleHi;
  final String titleEn;
  final String bodyHi;
  final String bodyEn;

  const LiveConstitutionArticle({
    required this.id,
    required this.chapterNumber,
    required this.chapterTitleHi,
    required this.chapterTitleEn,
    required this.articleNumber,
    required this.titleHi,
    required this.titleEn,
    required this.bodyHi,
    required this.bodyEn,
  });
}

class LiveLeadershipItem {
  final String id;
  final String designationHi;
  final String designationEn;
  final String holderNameHi;
  final String holderNameEn;
  final String appointmentStatus;
  final String portraitUrl;
  final String orgLevel;
  final String geoAssignment;
  final int sortOrder;

  const LiveLeadershipItem({
    required this.id,
    required this.designationHi,
    required this.designationEn,
    required this.holderNameHi,
    required this.holderNameEn,
    required this.appointmentStatus,
    required this.portraitUrl,
    required this.orgLevel,
    required this.geoAssignment,
    required this.sortOrder,
  });
}

class LivePartyOffice {
  final String id;
  final String officeName;
  final String officeType;
  final String orgLevel;
  final String stateName;
  final String address;
  final String contactInfo;

  const LivePartyOffice({
    required this.id,
    required this.officeName,
    required this.officeType,
    required this.orgLevel,
    required this.stateName,
    required this.address,
    required this.contactInfo,
  });
}

class LiveOrgUnit {
  final String id;
  final String code;
  final String nameEn;
  final String nameHi;
  final String level;
  final String? parentId;

  const LiveOrgUnit({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameHi,
    required this.level,
    required this.parentId,
  });
}

class LiveMemberProfile {
  final String id;
  final String membershipCode;
  final String fullName;
  final String gender;
  final String mobileNumber;
  final String orgUnitId;
  final String membershipTier;
  final bool isOfficeBearer;
  final String status;

  const LiveMemberProfile({
    required this.id,
    required this.membershipCode,
    required this.fullName,
    required this.gender,
    required this.mobileNumber,
    required this.orgUnitId,
    required this.membershipTier,
    required this.isOfficeBearer,
    required this.status,
  });
}

class LiveFundReceipt {
  final String id;
  final double amountInr;
  final String purpose;
  final String paymentStatus;
  final String receiptNumber;
  final String collectedAt;

  const LiveFundReceipt({
    required this.id,
    required this.amountInr,
    required this.purpose,
    required this.paymentStatus,
    required this.receiptNumber,
    required this.collectedAt,
  });
}

class LiveFeedbackReply {
  final String id;
  final String authorLabel;
  final bool isAutomated;
  final String message;
  final String createdAt;

  const LiveFeedbackReply({
    required this.id,
    required this.authorLabel,
    required this.isAutomated,
    required this.message,
    required this.createdAt,
  });
}

class LiveFeedbackItem {
  final String id;
  final String category;
  final String subject;
  final String message;
  final String status;
  final String createdAt;
  final List<LiveFeedbackReply> replies;

  const LiveFeedbackItem({
    required this.id,
    required this.category,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
    required this.replies,
  });
}

class LiveOrgSubmission {
  final String id;
  final String submissionType;
  final String orgUnitId;
  final String status;
  final String reviewNote;
  final String createdAt;
  final Map<String, dynamic> payload;

  const LiveOrgSubmission({
    required this.id,
    required this.submissionType,
    required this.orgUnitId,
    required this.status,
    required this.reviewNote,
    required this.createdAt,
    required this.payload,
  });
}

class RppSupabaseRepository extends ChangeNotifier {
  RppSupabaseRepository._();
  static final RppSupabaseRepository instance = RppSupabaseRepository._();

  static const Duration _timeout = Duration(seconds: 12);
  static const Duration _cacheTtl = Duration(minutes: 2);

  final Map<String, DateTime> _moduleLastFetch = {};
  final Map<String, Future<void>> _moduleInFlight = {};
  final Map<String, bool> _moduleLoading = {};
  final Map<String, String?> _moduleError = {};

  List<LiveAnnouncement> announcements = const [];
  List<LiveBanner> banners = const [];
  List<LiveDocument> documents = const [];
  List<LiveConstitutionArticle> articles = const [];
  List<LiveLeadershipItem> leadership = const [];
  List<LivePartyOffice> offices = const [];
  List<LiveOrgUnit> orgUnits = const [];
  String privacySummaryEn = '';
  String privacySummaryHi = '';

  bool _memberLoading = false;
  String? _memberError;
  LiveMemberProfile? myProfile;
  List<LiveFundReceipt> myReceipts = const [];
  List<LiveFeedbackItem> myFeedback = const [];
  List<LiveOrgSubmission> mySubmissions = const [];

  bool get announcementsLoading => _moduleLoading['announcements'] ?? false;
  String? get announcementsError => _moduleError['announcements'];
  bool get bannersLoading => _moduleLoading['hero_banners'] ?? false;
  String? get bannersError => _moduleError['hero_banners'];
  bool get documentsLoading => _moduleLoading['official_documents'] ?? false;
  String? get documentsError => _moduleError['official_documents'];
  bool get articlesLoading => _moduleLoading['constitution_articles'] ?? false;
  String? get articlesError => _moduleError['constitution_articles'];
  bool get leadershipLoading => _moduleLoading['leadership_directory'] ?? false;
  String? get leadershipError => _moduleError['leadership_directory'];
  bool get officesLoading => _moduleLoading['party_offices'] ?? false;
  String? get officesError => _moduleError['party_offices'];
  bool get orgUnitsLoading => _moduleLoading['org_units'] ?? false;
  String? get orgUnitsError => _moduleError['org_units'];

  bool get publicLoading => _moduleLoading.values.any((v) => v);
  String? get publicError {
    for (final err in _moduleError.values) {
      if (err != null && err.isNotEmpty) return err;
    }
    return null;
  }

  bool get memberLoading => _memberLoading;
  String? get memberError => _memberError;

  User? get currentUser => SupabaseConfig.clientOrNull?.auth.currentUser;
  bool get isAuthenticated => currentUser != null;

  void bindAuthListener() {
    final client = SupabaseConfig.clientOrNull;
    if (client == null) return;
    client.auth.onAuthStateChange.listen((_) {
      if (isAuthenticated) {
        unawaited(refreshMemberData());
      } else {
        myProfile = null;
        myReceipts = const [];
        myFeedback = const [];
        mySubmissions = const [];
        _memberError = null;
        notifyListeners();
      }
    });
  }

  Future<T> _withRetry<T>(Future<T> Function() op) async {
    try {
      return await op().timeout(_timeout);
    } on PostgrestException catch (e) {
      // Do not retry deterministic schema/permission errors (4xx).
      final code = e.code ?? '';
      if (code.startsWith('42') || code == 'PGRST116' || code == 'PGRST204') {
        rethrow;
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return await op().timeout(_timeout);
    } catch (_) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return await op().timeout(_timeout);
    }
  }

  Future<void> _ensureModule(
    String key,
    Future<void> Function(SupabaseClient client) loader, {
    bool force = false,
  }) async {
    if (!force) {
      final last = _moduleLastFetch[key];
      if (last != null && DateTime.now().difference(last) < _cacheTtl) {
        return;
      }
    }
    final existing = _moduleInFlight[key];
    if (existing != null) return existing;

    final client = SupabaseConfig.clientOrNull;
    if (client == null) {
      _moduleError[key] = 'Supabase is not configured for this build.';
      notifyListeners();
      return;
    }

    final future = () async {
      _moduleLoading[key] = true;
      _moduleError[key] = null;
      notifyListeners();
      try {
        await _withRetry(() => loader(client));
        _moduleLastFetch[key] = DateTime.now();
      } catch (e) {
        _moduleError[key] = e.toString();
        debugPrint('[RPP Supabase] $key fetch error: $e');
      } finally {
        _moduleLoading[key] = false;
        _moduleInFlight.remove(key);
        notifyListeners();
      }
    }();

    _moduleInFlight[key] = future;
    return future;
  }

  Future<void> ensureAnnouncementsLoaded({bool force = false}) =>
      _ensureModule('announcements', _loadAnnouncements, force: force);
  Future<void> refreshAnnouncements() =>
      ensureAnnouncementsLoaded(force: true);

  Future<void> ensureBannersLoaded({bool force = false}) =>
      _ensureModule('hero_banners', _loadBanners, force: force);
  Future<void> refreshBanners() => ensureBannersLoaded(force: true);

  Future<void> ensureDocumentsLoaded({bool force = false}) =>
      _ensureModule('official_documents', _loadDocuments, force: force);
  Future<void> refreshDocuments() => ensureDocumentsLoaded(force: true);

  Future<void> ensureConstitutionLoaded({bool force = false}) =>
      _ensureModule('constitution_articles', _loadConstitution, force: force);
  Future<void> refreshConstitution() =>
      ensureConstitutionLoaded(force: true);

  Future<void> ensureLeadershipLoaded({bool force = false}) =>
      _ensureModule('leadership_directory', _loadLeadership, force: force);
  Future<void> refreshLeadership() => ensureLeadershipLoaded(force: true);

  Future<void> ensureOfficesLoaded({bool force = false}) =>
      _ensureModule('party_offices', _loadOffices, force: force);
  Future<void> refreshOffices() => ensureOfficesLoaded(force: true);

  Future<void> ensureOrgUnitsLoaded({bool force = false}) =>
      _ensureModule('org_units', _loadOrgUnits, force: force);
  Future<void> refreshOrgUnits() => ensureOrgUnitsLoaded(force: true);

  Future<void> ensureSettingsLoaded({bool force = false}) =>
      _ensureModule('site_settings', _loadSettings, force: force);

  /// Lightweight startup / home refresh: fetches only modules shown on Home.
  Future<void> ensureHomeLoaded({bool force = false}) => Future.wait([
        ensureAnnouncementsLoaded(force: force),
        ensureBannersLoaded(force: force),
        ensureSettingsLoaded(force: force),
      ]);

  Future<void> ensurePublicLoaded({bool force = false}) => Future.wait([
        ensureAnnouncementsLoaded(force: force),
        ensureBannersLoaded(force: force),
        ensureDocumentsLoaded(force: force),
        ensureConstitutionLoaded(force: force),
        ensureLeadershipLoaded(force: force),
        ensureOfficesLoaded(force: force),
        ensureOrgUnitsLoaded(force: force),
        ensureSettingsLoaded(force: force),
      ]);

  Future<void> refreshPublicData() => ensurePublicLoaded(force: true);

  Future<void> _loadAnnouncements(SupabaseClient client) async {
    final rows = await client
        .from('announcements')
        .select(
            'id, title_hi, title_en, summary_hi, summary_en, tag_hi, tag_en, status, published_at')
        .eq('status', 'published')
        .order('published_at', ascending: false)
        .limit(50);

    announcements = (rows as List).map((r) {
      final m = r as Map<String, dynamic>;
      return LiveAnnouncement(
        id: m['id'] as String,
        titleHi: (m['title_hi'] as String?) ?? '',
        titleEn: (m['title_en'] as String?) ?? '',
        summaryHi: (m['summary_hi'] as String?) ?? '',
        summaryEn: (m['summary_en'] as String?) ?? '',
        tagHi: (m['tag_hi'] as String?) ?? '',
        tagEn: (m['tag_en'] as String?) ?? '',
        publishedAt: ((m['published_at'] as String?) ?? '').split('T').first,
      );
    }).toList();
    debugPrint('[RPP Supabase] announcements loaded: ${announcements.length}');
  }

  Future<void> _loadBanners(SupabaseClient client) async {
    // Note: anon SELECT grant on hero_banners does not include `placement`;
    // default placement to 'home_top_carousel' until granted.
    final rows = await client
        .from('hero_banners')
        .select(
            'id, tag_hi, tag_en, title_hi, title_en, subtitle_hi, subtitle_en, image_bucket, image_path, sort_order')
        .eq('is_active', true)
        .order('sort_order', ascending: true)
        .limit(30);

    banners = (rows as List).map((r) {
      final m = r as Map<String, dynamic>;
      final bucket = (m['image_bucket'] as String?) ?? '';
      final path = (m['image_path'] as String?) ?? '';
      final url = bucket == 'public-media' && path.isNotEmpty
          ? client.storage.from('public-media').getPublicUrl(path)
          : '';
      return LiveBanner(
        id: m['id'] as String,
        tagHi: (m['tag_hi'] as String?) ?? '',
        tagEn: (m['tag_en'] as String?) ?? '',
        titleHi: (m['title_hi'] as String?) ?? '',
        titleEn: (m['title_en'] as String?) ?? '',
        subtitleHi: (m['subtitle_hi'] as String?) ?? '',
        subtitleEn: (m['subtitle_en'] as String?) ?? '',
        imageUrl: url,
        placement: (m['placement'] as String?) ?? 'home_top_carousel',
        sortOrder: (m['sort_order'] as num?)?.toInt() ?? 1,
      );
    }).toList();
  }

  Future<void> _loadDocuments(SupabaseClient client) async {
    final rows = await client
        .from('official_documents')
        .select(
            'id, title_hi, title_en, category, storage_bucket, storage_path, file_size_bytes, updated_at')
        .eq('is_published', true)
        .order('updated_at', ascending: false)
        .limit(50);

    documents = (rows as List).map((r) {
      final m = r as Map<String, dynamic>;
      final bucket = (m['storage_bucket'] as String?) ?? '';
      final path = (m['storage_path'] as String?) ?? '';
      final url = bucket == 'public-docs' && path.isNotEmpty
          ? client.storage.from('public-docs').getPublicUrl(path)
          : '';
      return LiveDocument(
        id: m['id'] as String,
        titleHi: (m['title_hi'] as String?) ?? '',
        titleEn: (m['title_en'] as String?) ?? '',
        category: (m['category'] as String?) ?? 'general',
        publicUrl: url,
        fileSizeBytes: (m['file_size_bytes'] as num?)?.toInt() ?? 0,
        updatedAt: ((m['updated_at'] as String?) ?? '').split('T').first,
      );
    }).toList();
  }

  Future<void> _loadConstitution(SupabaseClient client) async {
    final rows = await client
        .from('constitution_articles')
        .select(
            'id, chapter_number, chapter_title_hi, chapter_title_en, article_number, title_hi, title_en, body_hi, body_en')
        .eq('is_published', true)
        .order('chapter_number', ascending: true)
        .order('article_number', ascending: true)
        .limit(100);

    articles = (rows as List).map((r) {
      final m = r as Map<String, dynamic>;
      return LiveConstitutionArticle(
        id: m['id'] as String,
        chapterNumber: (m['chapter_number'] as num?)?.toInt() ?? 1,
        chapterTitleHi: (m['chapter_title_hi'] as String?) ?? '',
        chapterTitleEn: (m['chapter_title_en'] as String?) ?? '',
        articleNumber: (m['article_number'] as num?)?.toInt() ?? 1,
        titleHi: (m['title_hi'] as String?) ?? '',
        titleEn: (m['title_en'] as String?) ?? '',
        bodyHi: (m['body_hi'] as String?) ?? '',
        bodyEn: (m['body_en'] as String?) ?? '',
      );
    }).toList();
  }

  Future<void> _loadLeadership(SupabaseClient client) async {
    final rows = await client
        .from('leadership_directory')
        .select(
            'id, designation_hi, designation_en, holder_name_hi, holder_name_en, appointment_status, portrait_path, sort_order')
        .eq('is_published', true)
        .order('sort_order', ascending: true)
        .limit(50);

    leadership = (rows as List).map((r) {
      final m = r as Map<String, dynamic>;
      final pPath = (m['portrait_path'] as String?) ?? '';
      final url = pPath.startsWith('http')
          ? pPath
          : (pPath.isNotEmpty && !pPath.startsWith('/')
              ? client.storage.from('public-media').getPublicUrl(pPath)
              : '');
      return LiveLeadershipItem(
        id: m['id'] as String,
        designationHi: (m['designation_hi'] as String?) ?? '',
        designationEn: (m['designation_en'] as String?) ?? '',
        holderNameHi: (m['holder_name_hi'] as String?) ?? '',
        holderNameEn: (m['holder_name_en'] as String?) ?? '',
        appointmentStatus: (m['appointment_status'] as String?) ?? 'confirmed',
        portraitUrl: url,
        orgLevel: 'national',
        geoAssignment: '',
        sortOrder: (m['sort_order'] as num?)?.toInt() ?? 1,
      );
    }).toList();
  }

  Future<void> _loadOffices(SupabaseClient client) async {
    final rows = await client
        .from('party_offices')
        .select(
            'id, office_name, office_type, org_level, state_name, address, contact_info')
        .eq('is_published', true)
        .eq('is_active', true)
        .order('state_name', ascending: true)
        .limit(100);

    offices = (rows as List).map((r) {
      final m = r as Map<String, dynamic>;
      return LivePartyOffice(
        id: m['id'] as String,
        officeName: (m['office_name'] as String?) ?? '',
        officeType: (m['office_type'] as String?) ?? '',
        orgLevel: (m['org_level'] as String?) ?? '',
        stateName: (m['state_name'] as String?) ?? '',
        address: (m['address'] as String?) ?? '',
        contactInfo: (m['contact_info'] as String?) ?? '',
      );
    }).toList();
  }

  Future<void> _loadOrgUnits(SupabaseClient client) async {
    final rows = await client
        .from('org_units')
        .select('id, code, name_en, name_hi, level, parent_id')
        .order('name_en', ascending: true)
        .limit(300);

    orgUnits = (rows as List).map((r) {
      final m = r as Map<String, dynamic>;
      return LiveOrgUnit(
        id: m['id'] as String,
        code: (m['code'] as String?) ?? '',
        nameEn: (m['name_en'] as String?) ?? '',
        nameHi: (m['name_hi'] as String?) ?? '',
        level: (m['level'] as String?) ?? '',
        parentId: m['parent_id'] as String?,
      );
    }).toList();
  }

  Future<void> _loadSettings(SupabaseClient client) async {
    // RLS site_settings_public_read restricts anon to is_public = true;
    // do not select/filter is_public (not granted to anon).
    final rows = await client
        .from('site_settings')
        .select('key, value_json')
        .limit(10);

    for (final r in (rows as List)) {
      final m = r as Map<String, dynamic>;
      if (m['key'] == 'privacy_policy_summary') {
        final val = (m['value_json'] as Map<String, dynamic>?) ?? {};
        privacySummaryEn = (val['en'] as String?) ?? '';
        privacySummaryHi = (val['hi'] as String?) ?? '';
      }
    }
  }

  Future<String?> signIn(String email, String password) async {
    final client = SupabaseConfig.clientOrNull;
    if (client == null) return 'Supabase is not configured.';
    try {
      await client.auth
          .signInWithPassword(email: email.trim(), password: password)
          .timeout(_timeout);
      await refreshMemberData();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    final client = SupabaseConfig.clientOrNull;
    if (client == null) return;
    await client.auth.signOut();
  }

  Future<void> refreshMemberData() async {
    final client = SupabaseConfig.clientOrNull;
    final user = currentUser;
    if (client == null || user == null) return;

    _memberLoading = true;
    _memberError = null;
    notifyListeners();

    try {
      final profileRow = await client
          .from('party_members')
          .select('id, membership_code, full_name, gender, mobile_number, org_unit_id, membership_tier, is_office_bearer, status')
          .eq('auth_user_id', user.id)
          .maybeSingle()
          .timeout(_timeout);

      if (profileRow != null) {
        myProfile = LiveMemberProfile(
          id: profileRow['id'] as String,
          membershipCode: (profileRow['membership_code'] as String?) ?? '',
          fullName: (profileRow['full_name'] as String?) ?? '',
          gender: (profileRow['gender'] as String?) ?? '',
          mobileNumber: (profileRow['mobile_number'] as String?) ?? '',
          orgUnitId: (profileRow['org_unit_id'] as String?) ?? '',
          membershipTier: (profileRow['membership_tier'] as String?) ?? 'primary',
          isOfficeBearer: (profileRow['is_office_bearer'] as bool?) ?? false,
          status: (profileRow['status'] as String?) ?? 'active',
        );

        final recRows = await client
            .from('fund_collections')
            .select('id, amount_inr, purpose, payment_status, receipt_number, collected_at')
            .eq('member_id', myProfile!.id)
            .order('collected_at', ascending: false)
            .limit(50)
            .timeout(_timeout);

        myReceipts = (recRows as List).map((r) {
          final m = r as Map<String, dynamic>;
          return LiveFundReceipt(
            id: m['id'] as String,
            amountInr: (m['amount_inr'] as num?)?.toDouble() ?? 0,
            purpose: (m['purpose'] as String?) ?? '',
            paymentStatus: (m['payment_status'] as String?) ?? 'pending',
            receiptNumber: (m['receipt_number'] as String?) ?? '',
            collectedAt: ((m['collected_at'] as String?) ?? '').split('T').first,
          );
        }).toList();
      } else {
        myProfile = null;
        myReceipts = const [];
      }

      final fbRows = await client
          .from('member_feedback')
          .select('id, category, subject, message, status, created_at')
          .eq('auth_user_id', user.id)
          .order('created_at', ascending: false)
          .limit(50)
          .timeout(_timeout);

      final repRows = await client
          .from('feedback_replies')
          .select('id, feedback_id, author_label, is_automated, message, created_at')
          .order('created_at', ascending: true)
          .limit(200)
          .timeout(_timeout);

      final repliesByFb = <String, List<LiveFeedbackReply>>{};
      for (final r in (repRows as List)) {
        final m = r as Map<String, dynamic>;
        final fid = m['feedback_id'] as String;
        repliesByFb.putIfAbsent(fid, () => []).add(
              LiveFeedbackReply(
                id: m['id'] as String,
                authorLabel: (m['author_label'] as String?) ?? '',
                isAutomated: (m['is_automated'] as bool?) ?? false,
                message: (m['message'] as String?) ?? '',
                createdAt: ((m['created_at'] as String?) ?? '').split('T').first,
              ),
            );
      }

      myFeedback = (fbRows as List).map((r) {
        final m = r as Map<String, dynamic>;
        final id = m['id'] as String;
        return LiveFeedbackItem(
          id: id,
          category: (m['category'] as String?) ?? 'general',
          subject: (m['subject'] as String?) ?? '',
          message: (m['message'] as String?) ?? '',
          status: (m['status'] as String?) ?? 'new',
          createdAt: ((m['created_at'] as String?) ?? '').split('T').first,
          replies: repliesByFb[id] ?? const [],
        );
      }).toList();

      final subRows = await client
          .from('org_approval_submissions')
          .select('id, submission_type, org_unit_id, status, review_note, created_at, payload_json')
          .eq('submitted_by_auth_id', user.id)
          .order('created_at', ascending: false)
          .limit(50)
          .timeout(_timeout);

      mySubmissions = (subRows as List).map((r) {
        final m = r as Map<String, dynamic>;
        return LiveOrgSubmission(
          id: m['id'] as String,
          submissionType: (m['submission_type'] as String?) ?? 'leadership',
          orgUnitId: (m['org_unit_id'] as String?) ?? '',
          status: (m['status'] as String?) ?? 'pending',
          reviewNote: (m['review_note'] as String?) ?? '',
          createdAt: ((m['created_at'] as String?) ?? '').split('T').first,
          payload: (m['payload_json'] as Map<String, dynamic>?) ?? const {},
        );
      }).toList();
    } catch (e) {
      _memberError = e.toString();
    } finally {
      _memberLoading = false;
      notifyListeners();
    }
  }

  Future<String?> submitFeedback({
    required String category,
    required String senderName,
    required String senderContact,
    required String subject,
    required String message,
  }) async {
    final client = SupabaseConfig.clientOrNull;
    if (client == null || !isAuthenticated) {
      return 'Please sign in first to submit feedback.';
    }
    try {
      await client.rpc('submit_member_feedback', params: {
        'p_category': category,
        'p_sender_name': senderName.trim(),
        'p_sender_contact': senderContact.trim(),
        'p_subject': subject.trim(),
        'p_message': message.trim(),
      }).timeout(_timeout);
      await refreshMemberData();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> submitOrgApproval({
    required String submissionType,
    required String submittedByName,
    required String orgUnitId,
    required Map<String, dynamic> payloadJson,
  }) async {
    final client = SupabaseConfig.clientOrNull;
    final user = currentUser;
    if (client == null || user == null) {
      return 'Please sign in as an active office-bearer.';
    }
    try {
      await client.from('org_approval_submissions').insert({
        'submission_type': submissionType,
        'submitted_by_auth_id': user.id,
        'submitted_by_name': submittedByName.trim(),
        'org_unit_id': orgUnitId,
        'payload_json': payloadJson,
        'status': 'pending',
        'review_note': '',
      }).timeout(_timeout);
      await refreshMemberData();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateMyProfile({
    required String fullName,
    required String mobileNumber,
  }) async {
    final client = SupabaseConfig.clientOrNull;
    if (client == null || myProfile == null) return 'No active member profile.';
    try {
      await client
          .from('party_members')
          .update({
            'full_name': fullName.trim(),
            'mobile_number': mobileNumber.trim(),
          })
          .eq('id', myProfile!.id)
          .timeout(_timeout);
      await refreshMemberData();
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}

