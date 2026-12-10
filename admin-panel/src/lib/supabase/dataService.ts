import type { SupabaseClient } from "@supabase/supabase-js";
import {
  AdminRole,
  AdminUser,
  AnnouncementItem,
  AuditLogItem,
  ConstitutionArticleItem,
  HeroBannerItem,
  IssuePlatform,
  IssueSeverity,
  IssueStatus,
  LeadershipRecord,
  OfficialDocumentItem,
  PublishStatus,
  SiteSettingsState,
  TechnicalIssueItem,
} from "@/types";
import { INITIAL_SITE_SETTINGS } from "@/data/syntheticStore";

export interface ActiveAdminProfile {
  id: string;
  email: string;
  fullName: string;
  role: AdminRole;
  isActive: boolean;
}

export interface LoadedAdminModules {
  announcements: AnnouncementItem[];
  banners: HeroBannerItem[];
  documents: OfficialDocumentItem[];
  articles: ConstitutionArticleItem[];
  leadership: LeadershipRecord[];
  issues: TechnicalIssueItem[];
  adminUsers: AdminUser[];
  auditLogs: AuditLogItem[];
  settings: SiteSettingsState;
  errors: string[];
}

function toDateOnly(iso: string | null | undefined): string {
  if (!iso) return "";
  return iso.slice(0, 10);
}

function toIstDisplay(iso: string | null | undefined): string {
  if (!iso) return "";
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return iso;
  return (
    d.toLocaleString("sv-SE", { timeZone: "Asia/Kolkata", hour12: false }).slice(0, 16) + " IST"
  );
}

export async function fetchActiveAdminProfile(
  supabase: SupabaseClient,
  userId: string
): Promise<{ profile: ActiveAdminProfile | null; error: string | null }> {
  const { data, error } = await supabase
    .from("admin_users")
    .select("id, email, full_name, role, is_active")
    .eq("id", userId)
    .maybeSingle();

  if (error) {
    return { profile: null, error: error.message };
  }
  if (!data || !data.is_active) {
    return {
      profile: null,
      error: "Administrator account is inactive or not registered in admin_users.",
    };
  }

  return {
    profile: {
      id: data.id,
      email: data.email,
      fullName: data.full_name,
      role: data.role as AdminRole,
      isActive: Boolean(data.is_active),
    },
    error: null,
  };
}

export async function fetchAllAdminModules(
  supabase: SupabaseClient
): Promise<LoadedAdminModules> {
  const errors: string[] = [];

  const [
    annRes,
    banRes,
    docRes,
    artRes,
    leadRes,
    issRes,
    usrRes,
    audRes,
    setRes,
  ] = await Promise.all([
    supabase
      .from("announcements")
      .select("id, title_hi, title_en, summary_hi, summary_en, tag_hi, tag_en, status, published_at, updated_at")
      .order("updated_at", { ascending: false })
      .limit(100),
    supabase
      .from("hero_banners")
      .select("id, tag_hi, tag_en, title_hi, title_en, subtitle_hi, subtitle_en, image_bucket, image_path, sort_order, is_active, updated_at")
      .order("sort_order", { ascending: true })
      .limit(50),
    supabase
      .from("official_documents")
      .select("id, title_hi, title_en, category, doc_status, storage_bucket, storage_path, file_size_bytes, is_published, updated_at")
      .order("updated_at", { ascending: false })
      .limit(100),
    supabase
      .from("constitution_articles")
      .select("id, chapter_number, chapter_title_hi, chapter_title_en, article_number, title_hi, title_en, body_hi, body_en, is_complete_from_source, is_published, updated_at")
      .order("article_number", { ascending: true })
      .limit(50),
    supabase
      .from("leadership_directory")
      .select("id, vertical, designation_hi, designation_en, holder_name_hi, holder_name_en, appointment_status, portrait_path, sort_order, is_published, updated_at")
      .order("sort_order", { ascending: true })
      .limit(50),
    supabase
      .from("technical_issues")
      .select("id, title, platform, severity, status, description, assigned_note, created_at, updated_at")
      .order("created_at", { ascending: false })
      .limit(100),
    supabase
      .from("admin_users")
      .select("id, email, full_name, role, is_active, created_at, updated_at")
      .order("created_at", { ascending: true })
      .limit(50),
    supabase
      .from("admin_audit_logs")
      .select("id, actor_email, action, entity_table, entity_id, summary, created_at")
      .order("created_at", { ascending: false })
      .limit(100),
    supabase
      .from("site_settings")
      .select("key, value_json, updated_at")
      .limit(30),
  ]);

  if (annRes.error) errors.push(`announcements: ${annRes.error.message}`);
  if (banRes.error) errors.push(`hero_banners: ${banRes.error.message}`);
  if (docRes.error) errors.push(`official_documents: ${docRes.error.message}`);
  if (artRes.error) errors.push(`constitution_articles: ${artRes.error.message}`);
  if (leadRes.error) errors.push(`leadership_directory: ${leadRes.error.message}`);
  if (issRes.error) errors.push(`technical_issues: ${issRes.error.message}`);
  if (usrRes.error) errors.push(`admin_users: ${usrRes.error.message}`);
  if (audRes.error) errors.push(`admin_audit_logs: ${audRes.error.message}`);
  if (setRes.error) errors.push(`site_settings: ${setRes.error.message}`);

  const announcements: AnnouncementItem[] = (annRes.data ?? []).map((r) => ({
    id: r.id,
    titleHi: r.title_hi,
    titleEn: r.title_en,
    summaryHi: r.summary_hi,
    summaryEn: r.summary_en,
    tagHi: r.tag_hi,
    tagEn: r.tag_en,
    status: r.status as PublishStatus,
    publishedAt: r.published_at ? toDateOnly(r.published_at) : null,
    updatedAt: toDateOnly(r.updated_at),
  }));

  const banners: HeroBannerItem[] = (banRes.data ?? []).map((r) => {
    const imageUrl =
      r.image_bucket === "public-media" && r.image_path
        ? supabase.storage.from("public-media").getPublicUrl(r.image_path).data.publicUrl
        : "/assets/images/banner_1_unity.jpg";
    return {
      id: r.id,
      tagHi: r.tag_hi,
      tagEn: r.tag_en,
      titleHi: r.title_hi,
      titleEn: r.title_en,
      subtitleHi: r.subtitle_hi ?? "",
      subtitleEn: r.subtitle_en ?? "",
      imageUrl,
      bucket: r.image_bucket as HeroBannerItem["bucket"],
      sortOrder: r.sort_order,
      isActive: Boolean(r.is_active),
      updatedAt: toDateOnly(r.updated_at),
    };
  });

  const documents: OfficialDocumentItem[] = (docRes.data ?? []).map((r) => ({
    id: r.id,
    titleHi: r.title_hi,
    titleEn: r.title_en,
    category: (r.category as OfficialDocumentItem["category"]) || "general",
    docStatus: (r.doc_status as OfficialDocumentItem["docStatus"]) || "registration_draft",
    bucket: (r.storage_bucket as OfficialDocumentItem["bucket"]) || "private-docs-drafts",
    fileName: r.storage_path,
    fileSizeLabel: `${Math.max(1, Math.round((r.file_size_bytes || 1024) / 1024))} KB`,
    version: r.is_published ? "Published" : "Draft",
    isPublished: Boolean(r.is_published),
    updatedAt: toDateOnly(r.updated_at),
  }));

  const articles: ConstitutionArticleItem[] = (artRes.data ?? []).map((r) => ({
    id: r.id,
    chapterNumber: r.chapter_number,
    chapterTitleHi: r.chapter_title_hi,
    chapterTitleEn: r.chapter_title_en,
    articleNumber: r.article_number,
    titleHi: r.title_hi,
    titleEn: r.title_en,
    bodyHi: r.body_hi,
    bodyEn: r.body_en,
    isCompleteFromSource: Boolean(r.is_complete_from_source),
    isPublished: Boolean(r.is_published),
    updatedAt: toDateOnly(r.updated_at),
  }));

  const leadership: LeadershipRecord[] = (leadRes.data ?? []).map((r) => ({
    id: r.id,
    vertical: r.vertical as LeadershipRecord["vertical"],
    designationHi: r.designation_hi,
    designationEn: r.designation_en,
    holderNameHi: r.holder_name_hi ?? "",
    holderNameEn: r.holder_name_en ?? "",
    appointmentStatus: r.appointment_status as LeadershipRecord["appointmentStatus"],
    portraitUrl: r.portrait_path || undefined,
    bioEn: "",
    sortOrder: r.sort_order,
    isPublished: Boolean(r.is_published),
    updatedAt: toDateOnly(r.updated_at),
  }));

  const issues: TechnicalIssueItem[] = (issRes.data ?? []).map((r) => ({
    id: r.id,
    title: r.title,
    platform: r.platform as IssuePlatform,
    severity: r.severity as IssueSeverity,
    status: r.status as IssueStatus,
    description: r.description,
    reportedBy: "Admin User",
    assignedNote: r.assigned_note ?? "",
    createdAt: toDateOnly(r.created_at),
    updatedAt: toDateOnly(r.updated_at),
  }));

  const adminUsers: AdminUser[] = (usrRes.data ?? []).map((r) => ({
    id: r.id,
    email: r.email,
    fullName: r.full_name,
    role: r.role as AdminRole,
    isActive: Boolean(r.is_active),
    lastLoginAt: toIstDisplay(r.updated_at),
    createdAt: toDateOnly(r.created_at),
  }));

  const auditLogs: AuditLogItem[] = (audRes.data ?? []).map((r) => ({
    id: r.id,
    actorEmail: r.actor_email || "system",
    actorRole: "super_admin",
    action: (r.action === "INSERT"
      ? "CREATE"
      : r.action === "PUBLISH_ASSET"
        ? "PUBLISH"
        : r.action === "UNPUBLISH_ASSET"
          ? "ARCHIVE"
          : r.action) as AuditLogItem["action"],
    entityTable: r.entity_table,
    entityId: r.entity_id,
    summary: r.summary,
    createdAt: toIstDisplay(r.created_at),
  }));

  const settings: SiteSettingsState = { ...INITIAL_SITE_SETTINGS };
  for (const row of setRes.data ?? []) {
    const val = (row.value_json ?? {}) as Record<string, string>;
    if (row.key === "party_identity" || row.key === "dev_placeholder_identity") {
      if (val.website) settings.officialWebsite = val.website;
    } else if (row.key === "office_locations" || row.key === "dev_placeholder_offices") {
      if (val.hq_en || val.national_hq_en) settings.nationalHqEn = val.hq_en || val.national_hq_en;
      if (val.central_en || val.central_office_en)
        settings.centralOfficeEn = val.central_en || val.central_office_en;
      if (val.registered_office_en) settings.registeredOfficeEn = val.registered_office_en;
    } else if (row.key === "privacy_policy_summary" || row.key === "dev_privacy_policy_summary") {
      if (val.en) settings.privacyPolicyEn = val.en;
      if (val.hi) settings.privacyPolicyHi = val.hi;
    } else if (row.key === "contact_config") {
      if (val.contactMobile) settings.contactMobile = val.contactMobile;
      if (val.officialEmail) settings.officialEmail = val.officialEmail;
      if (val.termsEn) settings.termsEn = val.termsEn;
      if (val.defaultLanguage === "hi" || val.defaultLanguage === "en") {
        settings.defaultLanguage = val.defaultLanguage;
      }
    }
    settings.updatedAt = toDateOnly(row.updated_at) || settings.updatedAt;
  }

  return {
    announcements,
    banners,
    documents,
    articles,
    leadership,
    issues,
    adminUsers,
    auditLogs,
    settings,
    errors,
  };
}

export async function dbUploadPrivateDraft(
  supabase: SupabaseClient,
  bucket: "private-media-drafts" | "private-docs-drafts",
  file: File
): Promise<{ path: string; error: string | null }> {
  const isPdf = bucket === "private-docs-drafts";
  const maxBytes = isPdf ? 10 * 1024 * 1024 : 2 * 1024 * 1024;
  if (file.size <= 0 || file.size > maxBytes) {
    return { path: "", error: `File size must be under ${isPdf ? "10 MB" : "2 MB"}.` };
  }
  const allowed = isPdf
    ? ["application/pdf"]
    : ["image/jpeg", "image/png", "image/webp"];
  if (!allowed.includes(file.type)) {
    return { path: "", error: `Unsupported file type: ${file.type}` };
  }

  const cleanName = file.name.replace(/[^a-zA-Z0-9._-]/g, "_");
  const path = `${Date.now()}_${cleanName}`;
  const { error } = await supabase.storage.from(bucket).upload(path, file, {
    contentType: file.type,
    upsert: false,
  });

  if (error) return { path: "", error: error.message };
  return { path, error: null };
}
