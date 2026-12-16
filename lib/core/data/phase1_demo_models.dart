enum HierarchyLevelKey {
  national,
  zone,
  state,
  division,
  district,
  block,
  gramPanchayat,
}

String hierarchyLevelLabel(HierarchyLevelKey level, bool isHindi) {
  switch (level) {
    case HierarchyLevelKey.national:
      return isHindi ? 'राष्ट्रीय' : 'National';
    case HierarchyLevelKey.zone:
      return isHindi ? 'ज़ोन' : 'Zone';
    case HierarchyLevelKey.state:
      return isHindi ? 'प्रदेश' : 'State';
    case HierarchyLevelKey.division:
      return isHindi ? 'संभाग' : 'Division';
    case HierarchyLevelKey.district:
      return isHindi ? 'जिला' : 'District';
    case HierarchyLevelKey.block:
      return isHindi ? 'ब्लॉक' : 'Block';
    case HierarchyLevelKey.gramPanchayat:
      return isHindi ? 'ग्राम पंचायत' : 'Gram Panchayat';
  }
}

enum GenderFilter { all, male, female }

class OrgUnitNode {
  const OrgUnitNode({
    required this.id,
    required this.nameEn,
    required this.nameHi,
    required this.level,
    this.parentId,
  });

  final String id;
  final String nameEn;
  final String nameHi;
  final HierarchyLevelKey level;
  final String? parentId;
}

class OrgUnitSummary {
  const OrgUnitSummary({
    required this.unitId,
    required this.unitNameEn,
    required this.unitNameHi,
    required this.level,
    required this.membersCount,
    required this.officeBearersCount,
    required this.fundsCollectedInr,
  });

  final String unitId;
  final String unitNameEn;
  final String unitNameHi;
  final HierarchyLevelKey level;
  final int membersCount;
  final int officeBearersCount;
  final int fundsCollectedInr;
}

enum FeedbackCategory {
  general,
  suggestion,
  membership,
  application,
  organization,
  other,
}

enum FeedbackStatus { newItem, underReview, replied, resolved }

class FeedbackReply {
  const FeedbackReply({
    required this.id,
    required this.authorName,
    required this.isAutomated,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String authorName;
  final bool isAutomated;
  final String message;
  final String createdAt;
}

class FeedbackRecord {
  const FeedbackRecord({
    required this.id,
    required this.category,
    required this.senderName,
    required this.senderContact,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
    required this.replies,
  });

  final String id;
  final FeedbackCategory category;
  final String senderName;
  final String senderContact;
  final String subject;
  final String message;
  final FeedbackStatus status;
  final String createdAt;
  final List<FeedbackReply> replies;
}

enum BannerPlacementKey {
  homeTopCarousel,
  homeMiddleSection,
  membershipPage,
  announcementsPage,
}

class PlacementBannerRecord {
  const PlacementBannerRecord({
    required this.id,
    required this.tagHi,
    required this.tagEn,
    required this.titleHi,
    required this.titleEn,
    required this.subtitleHi,
    required this.subtitleEn,
    required this.imageAsset,
    required this.placement,
    required this.sortOrder,
    required this.isActive,
  });

  final String id;
  final String tagHi;
  final String tagEn;
  final String titleHi;
  final String titleEn;
  final String subtitleHi;
  final String subtitleEn;
  final String imageAsset;
  final BannerPlacementKey placement;
  final int sortOrder;
  final bool isActive;
}

class LeadershipDirRecord {
  const LeadershipDirRecord({
    required this.id,
    required this.designationHi,
    required this.designationEn,
    required this.holderNameHi,
    required this.holderNameEn,
    required this.level,
    required this.geoAssignment,
    required this.isConfirmed,
    this.portraitAsset,
  });

  final String id;
  final String designationHi;
  final String designationEn;
  final String holderNameHi;
  final String holderNameEn;
  final HierarchyLevelKey level;
  final String geoAssignment;
  final bool isConfirmed;
  final String? portraitAsset;
}

class OfficeDirRecord {
  const OfficeDirRecord({
    required this.id,
    required this.officeName,
    required this.officeType,
    required this.level,
    required this.stateName,
    required this.address,
    required this.contactInfo,
    required this.isActive,
  });

  final String id;
  final String officeName;
  final String officeType;
  final HierarchyLevelKey level;
  final String stateName;
  final String address;
  final String contactInfo;
  final bool isActive;
}

enum SubmissionStatus { pending, approved, returnedForCorrection, rejected }

class MobileOrgSubmission {
  const MobileOrgSubmission({
    required this.id,
    required this.type,
    required this.title,
    required this.level,
    required this.geoAssignment,
    required this.submittedAt,
    required this.status,
    this.reviewNote = '',
  });

  final String id;
  final String type; // 'Leadership' | 'Office'
  final String title;
  final HierarchyLevelKey level;
  final String geoAssignment;
  final String submittedAt;
  final SubmissionStatus status;
  final String reviewNote;
}

abstract class Phase1MobileRepository {
  List<PlacementBannerRecord> getBannersForPlacement(BannerPlacementKey placement);
  List<FeedbackRecord> getMyFeedback();
  FeedbackRecord submitFeedback({
    required FeedbackCategory category,
    required String senderName,
    required String senderContact,
    required String subject,
    required String message,
  });
  List<LeadershipDirRecord> getLeadershipDirectory();
  List<OfficeDirRecord> getOfficeDirectory();
  List<MobileOrgSubmission> getMySubmissions();
  MobileOrgSubmission submitOrgProposal({
    required String type,
    required String title,
    required HierarchyLevelKey level,
    required String geoAssignment,
  });
}

