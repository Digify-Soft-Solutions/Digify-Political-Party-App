export type AdminRole = "super_admin" | "content_editor" | "support_admin";

export type PublishStatus = "draft" | "published" | "archived";

export type IssuePlatform =
  | "mobile_android"
  | "mobile_ios"
  | "admin_web"
  | "website"
  | "backend";

export type IssueSeverity = "low" | "medium" | "high" | "critical";
export type IssueStatus = "open" | "in_progress" | "resolved" | "closed";

export interface AdminUser {
  id: string;
  email: string;
  fullName: string;
  mobileNumber?: string;
  role: AdminRole;
  isActive: boolean;
  lastLoginAt: string;
  createdAt: string;
}

export interface AnnouncementItem {
  id: string;
  titleHi: string;
  titleEn: string;
  summaryHi: string;
  summaryEn: string;
  tagHi: string;
  tagEn: string;
  status: PublishStatus;
  publishedAt: string | null;
  updatedAt: string;
}

export interface HeroBannerItem {
  id: string;
  tagHi: string;
  tagEn: string;
  titleHi: string;
  titleEn: string;
  subtitleHi: string;
  subtitleEn: string;
  imageUrl: string;
  bucket: "public-media" | "private-media-drafts";
  sortOrder: number;
  isActive: boolean;
  updatedAt: string;
}

export interface OfficialDocumentItem {
  id: string;
  titleHi: string;
  titleEn: string;
  category: "constitution" | "circular" | "policy" | "general";
  docStatus: "registration_draft" | "approved" | "archived";
  bucket: "public-docs" | "private-docs-drafts";
  fileName: string;
  fileSizeLabel: string;
  version: string;
  isPublished: boolean;
  updatedAt: string;
}

export interface ConstitutionArticleItem {
  id: string;
  chapterNumber: number;
  chapterTitleHi: string;
  chapterTitleEn: string;
  articleNumber: number;
  titleHi: string;
  titleEn: string;
  bodyHi: string;
  bodyEn: string;
  isCompleteFromSource: boolean;
  isPublished: boolean;
  updatedAt: string;
}

export interface LeadershipRecord {
  id: string;
  vertical: "national" | "mens" | "womens";
  designationHi: string;
  designationEn: string;
  holderNameHi: string;
  holderNameEn: string;
  bioEn: string;
  appointmentStatus: "confirmed" | "vacant";
  portraitUrl: string | null;
  sortOrder: number;
  isPublished: boolean;
  updatedAt: string;
}

export interface TechnicalIssueItem {
  id: string;
  title: string;
  platform: IssuePlatform;
  severity: IssueSeverity;
  status: IssueStatus;
  description: string;
  assignedNote: string;
  reportedBy: string;
  createdAt: string;
  updatedAt: string;
}

export interface AuditLogItem {
  id: string;
  actorEmail: string;
  actorRole: AdminRole;
  action: "CREATE" | "UPDATE" | "PUBLISH" | "ARCHIVE" | "DELETE" | "ROLE_CHANGE" | "SETTINGS";
  entityTable: string;
  entityId: string;
  summary: string;
  createdAt: string;
}

export interface SiteSettingsState {
  partyNameHi: string;
  partyNameEn: string;
  mottoHi: string;
  officialWebsite: string;
  contactMobile: string;
  officialEmail: string;
  nationalHqEn: string;
  centralOfficeEn: string;
  registeredOfficeEn: string;
  defaultLanguage: "en" | "hi";
  maintenanceMode: boolean;
  privacyPolicyHi: string;
  privacyPolicyEn: string;
  termsHi: string;
  termsEn: string;
  updatedAt: string;
}

