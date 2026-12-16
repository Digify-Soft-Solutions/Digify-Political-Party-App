import type { SupabaseClient } from "@supabase/supabase-js";
import {
  AdminRole,
  AdminUser,
  AnnouncementItem,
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
import type {
  BannerPlacementKey,
  DemoBannerPlacementRecord,
  DemoLeadershipRecord,
  DemoOfficeRecord,
  FeedbackCategory,
  FeedbackItem,
  FeedbackStatus,
  HierarchyLevelKey,
  MobileApprovalSubmission,
  OfficeType,
  OrgAnalyticsFilter,
  OrgUnitNode,
  OrgUnitSummary,
  SubmissionReviewStatus,
} from "@/types/phase1Demo";

export const EMPTY_SITE_SETTINGS: SiteSettingsState = {
  partyNameHi: "",
  partyNameEn: "",
  mottoHi: "",
  officialWebsite: "",
  contactMobile: "",
  officialEmail: "",
  nationalHqEn: "",
  centralOfficeEn: "",
  registeredOfficeEn: "",
  defaultLanguage: "en",
  maintenanceMode: false,
  privacyPolicyEn: "",
  privacyPolicyHi: "",
  termsHi: "",
  termsEn: "",
  updatedAt: "",
};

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
    mobileNumber: (r as { mobile_number?: string | null }).mobile_number ?? undefined,
    role: r.role as AdminRole,
    isActive: Boolean(r.is_active),
    lastLoginAt: toIstDisplay(r.updated_at),
    createdAt: toDateOnly(r.created_at),
  }));

  const settings: SiteSettingsState = { ...EMPTY_SITE_SETTINGS };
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

export type DatabaseConnectionStatus =
  | "connecting"
  | "connected"
  | "setup_pending"
  | "unavailable";

function isMissingPhase2ObjectError(err: { code?: string; message?: string } | null): boolean {
  if (!err) return false;
  const code = err.code ?? "";
  const msg = (err.message ?? "").toLowerCase();
  return (
    code === "42P01" ||
    code === "42883" ||
    code === "PGRST205" ||
    code === "PGRST202" ||
    msg.includes("does not exist") ||
    msg.includes("could not find the table") ||
    msg.includes("could not find the function")
  );
}

export async function fetchPhase2OrgUnits(
  supabase: SupabaseClient
): Promise<{ orgUnits: OrgUnitNode[]; setupPending: boolean; error: string | null }> {
  const { data, error } = await supabase
    .from("org_units")
    .select("id, name_en, name_hi, level, parent_id")
    .eq("is_active", true)
    .order("name_en", { ascending: true });

  if (error) {
    if (isMissingPhase2ObjectError(error)) {
      return { orgUnits: [], setupPending: true, error: null };
    }
    return { orgUnits: [], setupPending: false, error: error.message };
  }

  const orgUnits: OrgUnitNode[] = (data ?? []).map((row) => ({
    id: row.id as string,
    nameEn: row.name_en as string,
    nameHi: row.name_hi as string,
    level: row.level as HierarchyLevelKey,
    parentId: (row.parent_id as string | null) ?? null,
  }));

  return { orgUnits, setupPending: false, error: null };
}

export async function fetchPhase2OrgAggregates(
  supabase: SupabaseClient,
  orgUnits: OrgUnitNode[],
  filter: OrgAnalyticsFilter
): Promise<{
  totals: OrgUnitSummary;
  stateBoxes: OrgUnitSummary[];
  childBreakdown: OrgUnitSummary[];
  setupPending: boolean;
  error: string | null;
}> {
  const activeUnitId =
    filter.gramPanchayatId ||
    filter.blockId ||
    filter.districtId ||
    filter.divisionId ||
    filter.stateId ||
    filter.zoneId ||
    null;

  const activeUnit =
    (activeUnitId ? orgUnits.find((u) => u.id === activeUnitId) : null) ||
    orgUnits.find((u) => u.level === "national") || {
      id: "national",
      nameEn: "India (National)",
      nameHi: "भारत (राष्ट्रीय)",
      level: filter.level,
      parentId: null,
    };

  const { data: rpcData, error: rpcErr } = await supabase.rpc("get_hierarchy_analytics", {
    p_unit_id: activeUnitId,
    p_gender: filter.gender,
  });

  if (rpcErr) {
    if (isMissingPhase2ObjectError(rpcErr)) {
      return {
        totals: {
          unitId: activeUnit.id,
          unitNameEn: activeUnit.nameEn,
          unitNameHi: activeUnit.nameHi,
          level: activeUnit.level,
          membersCount: 0,
          officeBearersCount: 0,
          fundsCollectedInr: 0,
        },
        stateBoxes: [],
        childBreakdown: [],
        setupPending: true,
        error: null,
      };
    }
    return {
      totals: {
        unitId: activeUnit.id,
        unitNameEn: activeUnit.nameEn,
        unitNameHi: activeUnit.nameHi,
        level: activeUnit.level,
        membersCount: 0,
        officeBearersCount: 0,
        fundsCollectedInr: 0,
      },
      stateBoxes: [],
      childBreakdown: [],
      setupPending: false,
      error: rpcErr.message,
    };
  }

  const row = Array.isArray(rpcData) ? rpcData[0] : rpcData;
  const totals: OrgUnitSummary = {
    unitId: activeUnit.id,
    unitNameEn: activeUnit.nameEn,
    unitNameHi: activeUnit.nameHi,
    level: activeUnit.level,
    membersCount: Number(row?.members_count ?? 0),
    officeBearersCount: Number(row?.office_bearers_count ?? 0),
    fundsCollectedInr: Number(row?.funds_collected_inr ?? 0),
  };

  if (orgUnits.length === 0) {
    return { totals, stateBoxes: [], childBreakdown: [], setupPending: false, error: null };
  }

  const collectScope = (rootId: string): Set<string> => {
    const scope = new Set<string>([rootId]);
    let changed = true;
    while (changed) {
      changed = false;
      for (const u of orgUnits) {
        if (u.parentId && scope.has(u.parentId) && !scope.has(u.id)) {
          scope.add(u.id);
          changed = true;
        }
      }
    }
    return scope;
  };

  const { data: membersData, error: membersErr } = await supabase
    .from("party_members")
    .select("id, org_unit_id, gender, is_office_bearer")
    .eq("status", "active");

  if (membersErr) {
    return {
      totals,
      stateBoxes: [],
      childBreakdown: [],
      setupPending: isMissingPhase2ObjectError(membersErr),
      error: isMissingPhase2ObjectError(membersErr) ? null : membersErr.message,
    };
  }

  const { data: fundsData, error: fundsErr } = await supabase
    .from("fund_collections")
    .select("org_unit_id, member_id, amount_inr")
    .eq("payment_status", "verified");

  if (fundsErr) {
    return {
      totals,
      stateBoxes: [],
      childBreakdown: [],
      setupPending: isMissingPhase2ObjectError(fundsErr),
      error: isMissingPhase2ObjectError(fundsErr) ? null : fundsErr.message,
    };
  }

  const memberGenderMap = new Map<string, string>();
  for (const m of membersData ?? []) {
    memberGenderMap.set(m.id as string, m.gender as string);
  }

  const summarize = (unit: OrgUnitNode): OrgUnitSummary => {
    const scope = collectScope(unit.id);
    let membersCount = 0;
    let officeBearersCount = 0;
    let fundsCollectedInr = 0;

    for (const m of membersData ?? []) {
      if (!scope.has(m.org_unit_id as string)) continue;
      if (filter.gender !== "all" && m.gender !== filter.gender) continue;
      membersCount += 1;
      if (m.is_office_bearer) officeBearersCount += 1;
    }

    for (const f of fundsData ?? []) {
      if (!scope.has(f.org_unit_id as string)) continue;
      if (filter.gender !== "all") {
        const mGender = f.member_id ? memberGenderMap.get(f.member_id as string) : null;
        if (mGender !== filter.gender) continue;
      }
      fundsCollectedInr += Number(f.amount_inr ?? 0);
    }

    return {
      unitId: unit.id,
      unitNameEn: unit.nameEn,
      unitNameHi: unit.nameHi,
      level: unit.level,
      membersCount,
      officeBearersCount,
      fundsCollectedInr,
    };
  };

  const stateUnits = orgUnits.filter(
    (u) =>
      u.level === "state" &&
      (!filter.zoneId || u.parentId === filter.zoneId) &&
      (!filter.stateId || u.id === filter.stateId)
  );
  const stateBoxes = stateUnits.map(summarize);

  const nextLevelMap: Record<HierarchyLevelKey, HierarchyLevelKey | null> = {
    national: "zone",
    zone: "state",
    state: "division",
    division: "district",
    district: "block",
    block: "gram_panchayat",
    gram_panchayat: null,
    tehsil: null,
    booth: null,
  };
  const childLevel = nextLevelMap[activeUnit.level];
  const childUnits = childLevel
    ? orgUnits.filter((u) => u.parentId === activeUnit.id)
    : [activeUnit];
  const childBreakdown = childUnits.map(summarize);

  return { totals, stateBoxes, childBreakdown, setupPending: false, error: null };
}

export async function fetchFeedbackInboxLive(
  supabase: SupabaseClient
): Promise<{ items: FeedbackItem[]; autoAck: string; error: string | null }> {
  const [fbRes, repRes, ackRes] = await Promise.all([
    supabase
      .from("member_feedback")
      .select("id, category, sender_name, sender_contact, subject, message, status, created_at")
      .order("created_at", { ascending: false })
      .limit(100),
    supabase
      .from("feedback_replies")
      .select("id, feedback_id, author_label, is_automated, message, created_at")
      .order("created_at", { ascending: true })
      .limit(300),
    supabase
      .from("site_settings")
      .select("value_json")
      .eq("key", "feedback_auto_reply")
      .maybeSingle(),
  ]);

  if (fbRes.error) return { items: [], autoAck: "", error: fbRes.error.message };
  if (repRes.error) return { items: [], autoAck: "", error: repRes.error.message };

  const repliesByFb = new Map<string, FeedbackItem["replies"]>();
  for (const r of repRes.data ?? []) {
    const fid = r.feedback_id as string;
    const list = repliesByFb.get(fid) ?? [];
    list.push({
      id: r.id as string,
      authorName: r.author_label as string,
      isAutomated: Boolean(r.is_automated),
      message: r.message as string,
      createdAt: toIstDisplay(r.created_at as string),
    });
    repliesByFb.set(fid, list);
  }

  const items: FeedbackItem[] = (fbRes.data ?? []).map((f) => ({
    id: f.id as string,
    category: f.category as FeedbackCategory,
    senderName: f.sender_name as string,
    senderContact: (f.sender_contact as string | null) ?? "",
    subject: f.subject as string,
    message: f.message as string,
    status: f.status as FeedbackStatus,
    createdAt: toIstDisplay(f.created_at as string),
    replies: repliesByFb.get(f.id as string) ?? [],
  }));

  const ackVal = (ackRes.data?.value_json as { message?: string } | null)?.message ?? "";
  return { items, autoAck: ackVal, error: null };
}

export async function replyToFeedbackLive(
  supabase: SupabaseClient,
  feedbackId: string,
  authorAdminId: string | undefined,
  authorLabel: string,
  message: string
): Promise<string | null> {
  const { error: repErr } = await supabase.from("feedback_replies").insert({
    feedback_id: feedbackId,
    author_admin_id: authorAdminId ?? null,
    author_label: authorLabel,
    is_automated: false,
    message: message.trim(),
  });
  if (repErr) return repErr.message;

  const { error: fbErr } = await supabase
    .from("member_feedback")
    .update({ status: "replied" })
    .eq("id", feedbackId);
  return fbErr ? fbErr.message : null;
}

export async function updateFeedbackStatusLive(
  supabase: SupabaseClient,
  feedbackId: string,
  status: FeedbackStatus
): Promise<string | null> {
  const { error } = await supabase
    .from("member_feedback")
    .update({ status })
    .eq("id", feedbackId);
  return error ? error.message : null;
}

export async function saveAutoAckMessageLive(
  supabase: SupabaseClient,
  message: string
): Promise<string | null> {
  const { error } = await supabase
    .from("site_settings")
    .update({ value_json: { message: message.trim() } })
    .eq("key", "feedback_auto_reply");
  return error ? error.message : null;
}

export async function fetchLeadershipLive(
  supabase: SupabaseClient
): Promise<{ items: DemoLeadershipRecord[]; error: string | null }> {
  const { data, error } = await supabase
    .from("leadership_directory")
    .select(
      "id, designation_en, designation_hi, holder_name_en, holder_name_hi, portrait_path, appointment_status, sort_order, is_published, updated_at, org_level, geo_assignment, source"
    )
    .order("sort_order", { ascending: true })
    .limit(100);

  if (error) return { items: [], error: error.message };

  const items: DemoLeadershipRecord[] = (data ?? []).map((r) => ({
    id: r.id as string,
    designationEn: r.designation_en as string,
    designationHi: r.designation_hi as string,
    holderNameEn: r.holder_name_en as string,
    holderNameHi: r.holder_name_hi as string,
    portraitUrl: (r.portrait_path as string | null) ?? "",
    level: ((r.org_level as HierarchyLevelKey | null) ?? "national") as HierarchyLevelKey,
    geoAssignment: (r.geo_assignment as string | null) ?? "",
    appointmentStatus: (r.appointment_status as "confirmed" | "vacant") ?? "confirmed",
    sortOrder: Number(r.sort_order ?? 1),
    isPublished: Boolean(r.is_published),
    source: (r.source as "admin" | "mobile_submission") ?? "admin",
    updatedAt: toDateOnly(r.updated_at as string),
  }));

  return { items, error: null };
}

export async function upsertLeadershipLive(
  supabase: SupabaseClient,
  rec: DemoLeadershipRecord,
  isNew: boolean
): Promise<{ id: string; error: string | null }> {
  const payload = {
    vertical: rec.level,
    designation_en: rec.designationEn.trim(),
    designation_hi: rec.designationHi.trim(),
    holder_name_en: rec.holderNameEn.trim(),
    holder_name_hi: rec.holderNameHi.trim(),
    appointment_status: rec.appointmentStatus,
    portrait_path: rec.portraitUrl.trim() || null,
    sort_order: rec.sortOrder,
    is_published: rec.isPublished,
    org_level: rec.level,
    geo_assignment: rec.geoAssignment.trim(),
    source: rec.source,
  };

  if (isNew) {
    const { data, error } = await supabase
      .from("leadership_directory")
      .insert(payload)
      .select("id")
      .single();
    return { id: (data?.id as string) ?? "", error: error ? error.message : null };
  }

  const { error } = await supabase
    .from("leadership_directory")
    .update(payload)
    .eq("id", rec.id);
  return { id: rec.id, error: error ? error.message : null };
}

export async function toggleLeadershipPublishLive(
  supabase: SupabaseClient,
  id: string,
  nextPublished: boolean
): Promise<string | null> {
  const { error } = await supabase
    .from("leadership_directory")
    .update({ is_published: nextPublished })
    .eq("id", id);
  return error ? error.message : null;
}

export async function fetchPartyOfficesLive(
  supabase: SupabaseClient
): Promise<{ items: DemoOfficeRecord[]; error: string | null }> {
  const { data, error } = await supabase
    .from("party_offices")
    .select(
      "id, office_name, office_type, org_level, state_name, address, contact_info, is_active, is_published, source, updated_at"
    )
    .order("updated_at", { ascending: false })
    .limit(100);

  if (error) return { items: [], error: error.message };

  const items: DemoOfficeRecord[] = (data ?? []).map((r) => ({
    id: r.id as string,
    officeName: r.office_name as string,
    officeType: r.office_type as OfficeType,
    level: r.org_level as HierarchyLevelKey,
    stateName: r.state_name as string,
    geoAssignment: r.state_name as string,
    address: r.address as string,
    contactInfo: (r.contact_info as string | null) ?? "",
    status: r.is_active ? "active" : "inactive",
    source: (r.source as "admin" | "mobile_submission") ?? "admin",
    updatedAt: toDateOnly(r.updated_at as string),
  }));

  return { items, error: null };
}

export async function upsertPartyOfficeLive(
  supabase: SupabaseClient,
  office: DemoOfficeRecord,
  isNew: boolean,
  updatedBy?: string
): Promise<{ id: string; error: string | null }> {
  const payload = {
    office_name: office.officeName.trim(),
    office_type: office.officeType,
    org_level: office.level,
    state_name: office.stateName.trim(),
    address: office.address.trim(),
    contact_info: office.contactInfo.trim() || null,
    is_active: office.status === "active",
    is_published: office.status === "active",
    source: office.source,
    updated_by: updatedBy ?? null,
  };

  if (isNew) {
    const { data, error } = await supabase
      .from("party_offices")
      .insert(payload)
      .select("id")
      .single();
    return { id: (data?.id as string) ?? "", error: error ? error.message : null };
  }

  const { error } = await supabase
    .from("party_offices")
    .update(payload)
    .eq("id", office.id);
  return { id: office.id, error: error ? error.message : null };
}

export async function fetchOrgSubmissionsLive(
  supabase: SupabaseClient
): Promise<{ items: MobileApprovalSubmission[]; error: string | null }> {
  const { data, error } = await supabase
    .from("org_approval_submissions")
    .select("id, submission_type, submitted_by_name, payload_json, status, review_note, created_at")
    .order("created_at", { ascending: false })
    .limit(100);

  if (error) return { items: [], error: error.message };

  const items: MobileApprovalSubmission[] = (data ?? []).map((r) => {
    const p = (r.payload_json ?? {}) as Record<string, unknown>;
    const type = r.submission_type as "leadership" | "office";
    return {
      id: r.id as string,
      submissionType: type,
      submittedByName: r.submitted_by_name as string,
      submittedByRole: (p.submittedByRole as string) || "Office Bearer",
      submittedAt: toIstDisplay(r.created_at as string),
      status: r.status as SubmissionReviewStatus,
      reviewNote: (r.review_note as string) ?? "",
      leadershipDraft:
        type === "leadership"
          ? {
              designationEn: String(p.designationEn ?? ""),
              designationHi: String(p.designationHi ?? ""),
              holderNameEn: String(p.holderNameEn ?? ""),
              holderNameHi: String(p.holderNameHi ?? ""),
              portraitUrl: String(p.portraitUrl ?? ""),
              level: (p.org_level as HierarchyLevelKey) || "district",
              geoAssignment: String(p.geoAssignment ?? ""),
              appointmentStatus: "confirmed",
              sortOrder: Number(p.sortOrder ?? 10),
              isPublished: false,
            }
          : undefined,
      officeDraft:
        type === "office"
          ? {
              officeName: String(p.officeName ?? ""),
              officeType: (p.officeType as OfficeType) || "District Office",
              level: (p.org_level as HierarchyLevelKey) || "district",
              stateName: String(p.stateName ?? ""),
              geoAssignment: String(p.geoAssignment ?? ""),
              address: String(p.address ?? ""),
              contactInfo: String(p.contactInfo ?? ""),
              status: "active",
            }
          : undefined,
    };
  });

  return { items, error: null };
}

export async function reviewOrgSubmissionLive(
  supabase: SupabaseClient,
  submission: MobileApprovalSubmission,
  decision: "approved" | "returned" | "rejected",
  reviewNote: string,
  reviewerId?: string
): Promise<string | null> {
  const { error } = await supabase.rpc("review_org_submission", {
    p_submission_id: submission.id,
    p_decision: decision,
    p_review_note: reviewNote.trim(),
  });
  if (error) return error.message;

  if (decision === "approved") {
    if (submission.submissionType === "leadership" && submission.leadershipDraft) {
      const res = await upsertLeadershipLive(
        supabase,
        {
          ...submission.leadershipDraft,
          id: "",
          source: "mobile_submission",
          updatedAt: "",
        },
        true
      );
      return res.error;
    }
    if (submission.submissionType === "office" && submission.officeDraft) {
      const res = await upsertPartyOfficeLive(
        supabase,
        {
          ...submission.officeDraft,
          id: "",
          source: "mobile_submission",
          updatedAt: "",
        },
        true,
        reviewerId
      );
      return res.error;
    }
  }
  return null;
}

export async function fetchBannerPlacementsLive(
  supabase: SupabaseClient
): Promise<{ items: DemoBannerPlacementRecord[]; error: string | null }> {
  const { data, error } = await supabase
    .from("hero_banners")
    .select("id, tag_en, title_en, title_hi, image_bucket, image_path, placement, sort_order, is_active, updated_at")
    .order("sort_order", { ascending: true })
    .limit(50);

  if (error) return { items: [], error: error.message };

  const items: DemoBannerPlacementRecord[] = (data ?? []).map((r) => {
    const imageUrl =
      r.image_bucket === "public-media" && r.image_path
        ? supabase.storage.from("public-media").getPublicUrl(r.image_path as string).data.publicUrl
        : (r.image_path as string | null) ?? "";
    return {
      id: r.id as string,
      titleEn: r.title_en as string,
      titleHi: r.title_hi as string,
      tagEn: r.tag_en as string,
      imageUrl,
      placement: ((r.placement as BannerPlacementKey | null) ?? "home_top_carousel") as BannerPlacementKey,
      sortOrder: Number(r.sort_order ?? 1),
      isActive: Boolean(r.is_active),
      isPublished: Boolean(r.is_active),
      updatedAt: toDateOnly(r.updated_at as string),
    };
  });

  return { items, error: null };
}

export async function upsertBannerPlacementLive(
  supabase: SupabaseClient,
  banner: DemoBannerPlacementRecord,
  isNew: boolean
): Promise<{ id: string; error: string | null }> {
  const payload = {
    tag_en: banner.tagEn.trim() || "CAMPAIGN",
    tag_hi: banner.tagEn.trim() || "अभियान",
    title_en: banner.titleEn.trim(),
    title_hi: banner.titleHi.trim(),
    subtitle_en: "",
    subtitle_hi: "",
    image_bucket: "private-media-drafts",
    image_path: banner.imageUrl.trim() || "pending",
    placement: banner.placement,
    sort_order: banner.sortOrder,
    is_active: banner.isActive,
  };

  if (isNew) {
    const { data, error } = await supabase
      .from("hero_banners")
      .insert(payload)
      .select("id")
      .single();
    return { id: (data?.id as string) ?? "", error: error ? error.message : null };
  }

  const { error } = await supabase
    .from("hero_banners")
    .update({
      tag_en: payload.tag_en,
      title_en: payload.title_en,
      title_hi: payload.title_hi,
      placement: payload.placement,
      sort_order: payload.sort_order,
      is_active: payload.is_active,
    })
    .eq("id", banner.id);
  return { id: banner.id, error: error ? error.message : null };
}

export async function deleteBannerPlacementLive(
  supabase: SupabaseClient,
  id: string
): Promise<string | null> {
  const { error } = await supabase.from("hero_banners").delete().eq("id", id);
  return error ? error.message : null;
}
