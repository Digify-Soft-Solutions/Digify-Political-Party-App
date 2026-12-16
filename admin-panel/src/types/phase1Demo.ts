export type HierarchyLevelKey =
  | "national"
  | "zone"
  | "state"
  | "division"
  | "district"
  | "block"
  | "gram_panchayat"
  | "tehsil"
  | "booth";

export interface HierarchyLevelConfig {
  key: HierarchyLevelKey;
  label: string;
  labelHi: string;
  enabled: boolean;
}

export interface OrgUnitNode {
  id: string;
  nameEn: string;
  nameHi: string;
  level: HierarchyLevelKey;
  parentId: string | null;
}

export type GenderFilter = "all" | "male" | "female";

export interface OrgAnalyticsFilter {
  level: HierarchyLevelKey;
  zoneId: string | null;
  stateId: string | null;
  divisionId: string | null;
  districtId: string | null;
  blockId: string | null;
  gramPanchayatId: string | null;
  gender: GenderFilter;
}

export interface OrgUnitSummary {
  unitId: string;
  unitNameEn: string;
  unitNameHi: string;
  level: HierarchyLevelKey;
  membersCount: number;
  officeBearersCount: number;
  fundsCollectedInr: number;
}

export type FeedbackCategory =
  | "general"
  | "suggestion"
  | "membership"
  | "application"
  | "organization"
  | "other";

export type FeedbackStatus = "new" | "under_review" | "replied" | "resolved";

export interface FeedbackReply {
  id: string;
  authorName: string;
  isAutomated: boolean;
  message: string;
  createdAt: string;
}

export interface FeedbackItem {
  id: string;
  category: FeedbackCategory;
  senderName: string;
  senderContact: string;
  subject: string;
  message: string;
  status: FeedbackStatus;
  createdAt: string;
  replies: FeedbackReply[];
}

export type BannerPlacementKey =
  | "home_top_carousel"
  | "home_middle_section"
  | "membership_page"
  | "announcements_page";

export interface BannerPlacementOption {
  key: BannerPlacementKey;
  label: string;
  description: string;
  recommendedSize: string;
}

export interface DemoBannerPlacementRecord {
  id: string;
  titleEn: string;
  titleHi: string;
  tagEn: string;
  imageUrl: string;
  placement: BannerPlacementKey;
  sortOrder: number;
  isActive: boolean;
  isPublished: boolean;
  updatedAt: string;
}

export interface DemoLeadershipRecord {
  id: string;
  designationEn: string;
  designationHi: string;
  holderNameEn: string;
  holderNameHi: string;
  portraitUrl: string;
  level: HierarchyLevelKey;
  geoAssignment: string;
  appointmentStatus: "confirmed" | "vacant";
  sortOrder: number;
  isPublished: boolean;
  source: "admin" | "mobile_submission";
  updatedAt: string;
}

export type OfficeType = "National HQ" | "Central Office" | "State Office" | "District Office" | "Block Office";

export interface DemoOfficeRecord {
  id: string;
  officeName: string;
  officeType: OfficeType;
  level: HierarchyLevelKey;
  stateName: string;
  geoAssignment: string;
  address: string;
  contactInfo: string;
  status: "active" | "inactive";
  source: "admin" | "mobile_submission";
  updatedAt: string;
}

export type SubmissionReviewStatus = "pending" | "approved" | "returned" | "rejected";

export interface MobileApprovalSubmission {
  id: string;
  submissionType: "leadership" | "office";
  submittedByName: string;
  submittedByRole: string;
  submittedAt: string;
  status: SubmissionReviewStatus;
  reviewNote: string;
  leadershipDraft?: Omit<DemoLeadershipRecord, "id" | "source" | "updatedAt">;
  officeDraft?: Omit<DemoOfficeRecord, "id" | "source" | "updatedAt">;
}

export interface Phase1Repository {
  getHierarchyLevels(): HierarchyLevelConfig[];
  getOrgUnits(): OrgUnitNode[];
  computeAnalytics(filter: OrgAnalyticsFilter): {
    totals: OrgUnitSummary;
    stateBoxes: OrgUnitSummary[];
    childBreakdown: OrgUnitSummary[];
  };
}

