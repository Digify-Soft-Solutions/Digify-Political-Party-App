import 'package:flutter/foundation.dart';
import 'phase1_demo_models.dart';

class LocalPhase1MobileRepository extends ChangeNotifier
    implements Phase1MobileRepository {
  LocalPhase1MobileRepository._();

  static final LocalPhase1MobileRepository instance =
      LocalPhase1MobileRepository._();

  static const String autoAckMessage =
      'Thank you for sharing your feedback with Rashtriya Parivartan Party (Akhand Bharat). Your feedback has been received and will be reviewed by the concerned team.';

  final List<PlacementBannerRecord> _banners = const [
    PlacementBannerRecord(
      id: 'ban-top-1',
      tagHi: 'आधिकारिक राष्ट्रीय पोर्टल',
      tagEn: 'OFFICIAL NATIONAL PORTAL',
      titleHi: 'राष्ट्रीय परिवर्तन पार्टी (अखंड भारत)',
      titleEn: 'Rashtriya Parivartan Party (Akhand Bharat)',
      subtitleHi: 'राष्ट्रीय अध्यक्ष श्री अनेंद्र कुमार सिंह के नेतृत्व में',
      subtitleEn: 'Led by National President Shri Anendra Kumar Singh',
      imageAsset: 'assets/images/president_banner.jpg',
      placement: BannerPlacementKey.homeTopCarousel,
      sortOrder: 1,
      isActive: true,
    ),
    PlacementBannerRecord(
      id: 'ban-top-2',
      tagHi: 'सदस्यता अभियान',
      tagEn: 'MEMBERSHIP DRIVE',
      titleHi: 'संगठन से जुड़ें, परिवर्तन का हिस्सा बनें',
      titleEn: 'Join the Organization, Be Part of the Change',
      subtitleHi: 'प्राथमिक (₹100), सक्रिय (₹500) एवं आजीवन (₹11,000) सदस्यता',
      subtitleEn: 'Primary (₹100), Active (₹500) & Lifetime (₹11,000)',
      imageAsset: 'assets/images/banner_1_unity.jpg',
      placement: BannerPlacementKey.homeTopCarousel,
      sortOrder: 2,
      isActive: true,
    ),
    PlacementBannerRecord(
      id: 'ban-mid-1',
      tagHi: 'संकल्प एवं दृष्टि',
      tagEn: 'VISION & PLEDGE',
      titleHi: 'विकसित भारत 2035 एवं राष्ट्र निर्माण 2040',
      titleEn: 'Viksit Bharat 2035 & Nation Building 2040',
      subtitleHi: 'रोज़गार, डिजिटल प्रगति और सशक्त राष्ट्रीय सुरक्षा',
      subtitleEn: 'Employment, Digital Progress & Strong National Security',
      imageAsset: 'assets/images/banner_2_viksit_bharat.jpg',
      placement: BannerPlacementKey.homeMiddleSection,
      sortOrder: 1,
      isActive: true,
    ),
    PlacementBannerRecord(
      id: 'ban-mem-1',
      tagHi: 'मोर्चा एवं जनशक्ति',
      tagEn: 'MORCHAS & EMPOWERMENT',
      titleHi: 'किसान, युवा एवं महिला सशक्तिकरण',
      titleEn: 'Farmers, Youth & Women Empowerment',
      subtitleHi: 'संविधान अनुच्छेद 20–22 के अंतर्गत संगठित जनभागीदारी',
      subtitleEn: 'Organized Civic Participation under Articles 20–22',
      imageAsset: 'assets/images/banner_3_morchas.jpg',
      placement: BannerPlacementKey.membershipPage,
      sortOrder: 1,
      isActive: true,
    ),
    PlacementBannerRecord(
      id: 'ban-ann-1',
      tagHi: 'राष्ट्र हित • जन हित',
      tagEn: 'RASHTRA HIT • JAN HIT',
      titleHi: 'भ्रष्टाचार-मुक्त शासन एवं सामाजिक न्याय',
      titleEn: 'Corruption-Free Governance & Social Justice',
      subtitleHi: 'राष्ट्रीय से बूथ स्तर तक पारदर्शी संवैधानिक ढाँचा',
      subtitleEn: 'Transparent Constitutional Framework',
      imageAsset: 'assets/images/banner_4_governance.jpg',
      placement: BannerPlacementKey.announcementsPage,
      sortOrder: 1,
      isActive: true,
    ),
  ];

  final List<FeedbackRecord> _feedbackList = [
    FeedbackRecord(
      id: 'fb-mob-1',
      category: FeedbackCategory.general,
      senderName: 'Demo Member',
      senderContact: '+91 98XXX XX418',
      subject: 'Constitution PDF readability on mobile',
      message: 'The bilingual constitution chapters are clear and helpful.',
      status: FeedbackStatus.replied,
      createdAt: '2026-12-14 12:05 IST',
      replies: const [
        FeedbackReply(
          id: 'rep-m-1',
          authorName: 'Automated Acknowledgement',
          isAutomated: true,
          message: autoAckMessage,
          createdAt: '2026-12-14 12:05 IST',
        ),
        FeedbackReply(
          id: 'rep-m-2',
          authorName: 'Admin Support (Demo)',
          isAutomated: false,
          message:
              'Thank you. Official approved PDFs are being organized in Docs & Constitution.',
          createdAt: '2026-12-14 15:20 IST',
        ),
      ],
    ),
  ];

  final List<LeadershipDirRecord> _leadership = const [
    LeadershipDirRecord(
      id: 'ldr-1',
      designationHi: 'राष्ट्रीय अध्यक्ष',
      designationEn: 'National President',
      holderNameHi: 'श्री अनेंद्र कुमार सिंह',
      holderNameEn: 'Shri Anendra Kumar Singh',
      level: HierarchyLevelKey.national,
      geoAssignment: 'India (National)',
      isConfirmed: true,
      portraitAsset: 'assets/images/president_portrait.jpg',
    ),
    LeadershipDirRecord(
      id: 'ldr-2',
      designationHi: 'प्रदेश प्रमुख — उत्तर प्रदेश',
      designationEn: 'State Head — Uttar Pradesh',
      holderNameHi: 'नियुक्ति लंबित',
      holderNameEn: 'To be appointed',
      level: HierarchyLevelKey.state,
      geoAssignment: 'Uttar Pradesh',
      isConfirmed: false,
    ),
    LeadershipDirRecord(
      id: 'ldr-3',
      designationHi: 'ज़िला अध्यक्ष — लखनऊ',
      designationEn: 'District President — Lucknow',
      holderNameHi: 'नियुक्ति लंबित',
      holderNameEn: 'To be appointed',
      level: HierarchyLevelKey.district,
      geoAssignment: 'Uttar Pradesh • Lucknow',
      isConfirmed: false,
    ),
  ];

  final List<OfficeDirRecord> _offices = const [
    OfficeDirRecord(
      id: 'off-1',
      officeName: 'National Headquarters (Demo)',
      officeType: 'National HQ',
      level: HierarchyLevelKey.national,
      stateName: 'Delhi',
      address: 'New Delhi — Official Address Pending Confirmation',
      contactInfo: '+91 11-XXXX-XXXX (Demo)',
      isActive: true,
    ),
    OfficeDirRecord(
      id: 'off-2',
      officeName: 'Uttar Pradesh State Office (Demo)',
      officeType: 'State Office',
      level: HierarchyLevelKey.state,
      stateName: 'Uttar Pradesh',
      address: 'Gomti Nagar, Lucknow (Demo Sample)',
      contactInfo: '+91 522-XXX-XXXX (Demo)',
      isActive: true,
    ),
  ];

  final List<MobileOrgSubmission> _submissions = [
    const MobileOrgSubmission(
      id: 'sub-m-1',
      type: 'Leadership',
      title: 'District Coordinator — Lucknow',
      level: HierarchyLevelKey.district,
      geoAssignment: 'Uttar Pradesh • Lucknow',
      submittedAt: '2026-12-16 10:05 IST',
      status: SubmissionStatus.pending,
    ),
  ];

  // Isolated demonstration analytics (for Authorized-Role Preview only)
  static const List<OrgUnitSummary> demoStateAnalytics = [
    OrgUnitSummary(
      unitId: 'st-up',
      unitNameEn: 'Uttar Pradesh',
      unitNameHi: 'उत्तर प्रदेश',
      level: HierarchyLevelKey.state,
      membersCount: 1185,
      officeBearersCount: 67,
      fundsCollectedInr: 361000,
    ),
    OrgUnitSummary(
      unitId: 'st-rj',
      unitNameEn: 'Rajasthan',
      unitNameHi: 'राजस्थान',
      level: HierarchyLevelKey.state,
      membersCount: 625,
      officeBearersCount: 37,
      fundsCollectedInr: 200500,
    ),
    OrgUnitSummary(
      unitId: 'st-mp',
      unitNameEn: 'Madhya Pradesh',
      unitNameHi: 'मध्य प्रदेश',
      level: HierarchyLevelKey.state,
      membersCount: 435,
      officeBearersCount: 26,
      fundsCollectedInr: 123000,
    ),
    OrgUnitSummary(
      unitId: 'st-dl',
      unitNameEn: 'Delhi',
      unitNameHi: 'दिल्ली',
      level: HierarchyLevelKey.state,
      membersCount: 505,
      officeBearersCount: 32,
      fundsCollectedInr: 246000,
    ),
  ];

  @override
  List<PlacementBannerRecord> getBannersForPlacement(BannerPlacementKey placement) {
    final items = _banners
        .where((b) => b.isActive && b.placement == placement)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return items;
  }

  @override
  List<FeedbackRecord> getMyFeedback() => List.unmodifiable(_feedbackList);

  @override
  FeedbackRecord submitFeedback({
    required FeedbackCategory category,
    required String senderName,
    required String senderContact,
    required String subject,
    required String message,
  }) {
    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} IST';
    final created = FeedbackRecord(
      id: 'fb-mob-${now.millisecondsSinceEpoch}',
      category: category,
      senderName: senderName.trim(),
      senderContact: senderContact.trim(),
      subject: subject.trim(),
      message: message.trim(),
      status: FeedbackStatus.newItem,
      createdAt: stamp,
      replies: [
        FeedbackReply(
          id: 'rep-auto-${now.millisecondsSinceEpoch}',
          authorName: 'Automated Acknowledgement',
          isAutomated: true,
          message: autoAckMessage,
          createdAt: stamp,
        ),
      ],
    );
    _feedbackList.insert(0, created);
    notifyListeners();
    return created;
  }

  @override
  List<LeadershipDirRecord> getLeadershipDirectory() =>
      List.unmodifiable(_leadership);

  @override
  List<OfficeDirRecord> getOfficeDirectory() => List.unmodifiable(_offices);

  @override
  List<MobileOrgSubmission> getMySubmissions() =>
      List.unmodifiable(_submissions);

  @override
  MobileOrgSubmission submitOrgProposal({
    required String type,
    required String title,
    required HierarchyLevelKey level,
    required String geoAssignment,
  }) {
    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} IST';
    final sub = MobileOrgSubmission(
      id: 'sub-${now.millisecondsSinceEpoch}',
      type: type,
      title: title.trim(),
      level: level,
      geoAssignment: geoAssignment.trim(),
      submittedAt: stamp,
      status: SubmissionStatus.pending,
    );
    _submissions.insert(0, sub);
    notifyListeners();
    return sub;
  }
}

