"use client";

import React, { createContext, useCallback, useContext, useEffect, useState } from "react";
import { formatNowIstTimestamp } from "@/lib/formatters";
import { isSupabaseConfigured } from "@/lib/supabase/env";
import { createSupabaseBrowserClient } from "@/lib/supabase/client";
import {
  dbUploadPrivateDraft,
  fetchActiveAdminProfile,
  fetchAllAdminModules,
} from "@/lib/supabase/dataService";
import {
  AdminRole,
  AdminUser,
  AnnouncementItem,
  AuditLogItem,
  ConstitutionArticleItem,
  HeroBannerItem,
  IssueStatus,
  LeadershipRecord,
  OfficialDocumentItem,
  SiteSettingsState,
  TechnicalIssueItem,
} from "@/types";
import {
  INITIAL_ADMIN_USERS,
  INITIAL_ANNOUNCEMENTS,
  INITIAL_AUDIT_LOGS,
  INITIAL_BANNERS,
  INITIAL_CONSTITUTION_ARTICLES,
  INITIAL_DOCUMENTS,
  INITIAL_LEADERSHIP,
  INITIAL_SITE_SETTINGS,
  INITIAL_TECH_ISSUES,
} from "@/data/syntheticStore";

export interface SessionUser {
  id?: string;
  email: string;
  fullName: string;
  role: AdminRole;
  isDemo: boolean;
}

const DEMO_SESSION_KEY = "rpp_demo_admin_session";

export function isDemoAuthAllowed(): boolean {
  if (isSupabaseConfigured()) return false;
  if (process.env.NEXT_PUBLIC_ALLOW_DEMO_AUTH === "false") return false;
  return process.env.NODE_ENV !== "production" || process.env.NEXT_PUBLIC_APP_ENV === "development";
}

interface AdminDataContextValue {
  isLiveSupabase: boolean;
  sessionUser: SessionUser | null;
  authHydrated: boolean;
  dataLoading: boolean;
  dataError: string | null;
  refreshData: () => Promise<void>;
  loginWithPassword: (email: string, password: string) => Promise<{ ok: boolean; error?: string }>;
  loginDemo: (email: string, role?: AdminRole) => void;
  logoutDemo: () => Promise<void>;
  announcements: AnnouncementItem[];
  setAnnouncements: React.Dispatch<React.SetStateAction<AnnouncementItem[]>>;
  banners: HeroBannerItem[];
  setBanners: React.Dispatch<React.SetStateAction<HeroBannerItem[]>>;
  documents: OfficialDocumentItem[];
  setDocuments: React.Dispatch<React.SetStateAction<OfficialDocumentItem[]>>;
  articles: ConstitutionArticleItem[];
  setArticles: React.Dispatch<React.SetStateAction<ConstitutionArticleItem[]>>;
  leadership: LeadershipRecord[];
  setLeadership: React.Dispatch<React.SetStateAction<LeadershipRecord[]>>;
  issues: TechnicalIssueItem[];
  setIssues: React.Dispatch<React.SetStateAction<TechnicalIssueItem[]>>;
  adminUsers: AdminUser[];
  setAdminUsers: React.Dispatch<React.SetStateAction<AdminUser[]>>;
  auditLogs: AuditLogItem[];
  recordDemoAudit: (
    action: AuditLogItem["action"],
    entityTable: string,
    entityId: string,
    summary: string
  ) => void;
  settings: SiteSettingsState;
  setSettings: React.Dispatch<React.SetStateAction<SiteSettingsState>>;
  saveAnnouncementDb: (item: AnnouncementItem, isNew: boolean) => Promise<string | null>;
  deleteAnnouncementDb: (id: string) => Promise<string | null>;
  uploadAndCreateDocumentDb: (file: File) => Promise<string | null>;
  togglePublishDocumentDb: (doc: OfficialDocumentItem) => Promise<string | null>;
  createIssueDb: (iss: TechnicalIssueItem) => Promise<string | null>;
  updateIssueStatusDb: (id: string, status: IssueStatus, assignedNote: string) => Promise<string | null>;
  updateAdminRoleDb: (userId: string, role: AdminRole) => Promise<string | null>;
  toggleAdminActiveDb: (userId: string, nextActive: boolean) => Promise<string | null>;
  saveSettingsDb: (next: SiteSettingsState) => Promise<string | null>;
}

const AdminDataContext = createContext<AdminDataContextValue | undefined>(undefined);

export function AdminDataProvider({ children }: { children: React.ReactNode }) {
  const isLiveSupabase = isSupabaseConfigured();

  const [sessionUser, setSessionUser] = useState<SessionUser | null>(null);
  const [authHydrated, setAuthHydrated] = useState(false);
  const [dataLoading, setDataLoading] = useState(false);
  const [dataError, setDataError] = useState<string | null>(null);

  const [announcements, setAnnouncements] = useState<AnnouncementItem[]>(
    isLiveSupabase ? [] : INITIAL_ANNOUNCEMENTS
  );
  const [banners, setBanners] = useState<HeroBannerItem[]>(
    isLiveSupabase ? [] : INITIAL_BANNERS
  );
  const [documents, setDocuments] = useState<OfficialDocumentItem[]>(
    isLiveSupabase ? [] : INITIAL_DOCUMENTS
  );
  const [articles, setArticles] = useState<ConstitutionArticleItem[]>(
    isLiveSupabase ? [] : INITIAL_CONSTITUTION_ARTICLES
  );
  const [leadership, setLeadership] = useState<LeadershipRecord[]>(
    isLiveSupabase ? [] : INITIAL_LEADERSHIP
  );
  const [issues, setIssues] = useState<TechnicalIssueItem[]>(
    isLiveSupabase ? [] : INITIAL_TECH_ISSUES
  );
  const [adminUsers, setAdminUsers] = useState<AdminUser[]>(
    isLiveSupabase ? [] : INITIAL_ADMIN_USERS
  );
  const [auditLogs, setAuditLogs] = useState<AuditLogItem[]>(
    isLiveSupabase ? [] : INITIAL_AUDIT_LOGS
  );
  const [settings, setSettings] = useState<SiteSettingsState>(INITIAL_SITE_SETTINGS);

  const refreshData = useCallback(async () => {
    if (!isLiveSupabase) return;
    setDataLoading(true);
    setDataError(null);
    try {
      const supabase = createSupabaseBrowserClient();
      const loaded = await fetchAllAdminModules(supabase);
      setAnnouncements(loaded.announcements);
      setBanners(loaded.banners);
      setDocuments(loaded.documents);
      setArticles(loaded.articles);
      setLeadership(loaded.leadership);
      setIssues(loaded.issues);
      setAdminUsers(loaded.adminUsers);
      setAuditLogs(loaded.auditLogs);
      setSettings(loaded.settings);
      if (loaded.errors.length > 0) {
        setDataError(`Database query issue: ${loaded.errors[0]}`);
      }
    } catch (err) {
      setDataError(err instanceof Error ? err.message : "Failed to load database records.");
    } finally {
      setDataLoading(false);
    }
  }, [isLiveSupabase]);

  useEffect(() => {
    if (isLiveSupabase) {
      let active = true;
      (async () => {
        try {
          const supabase = createSupabaseBrowserClient();
          const {
            data: { user },
          } = await supabase.auth.getUser();
          if (user && active) {
            const { profile } = await fetchActiveAdminProfile(supabase, user.id);
            if (profile && active) {
              setSessionUser({
                id: profile.id,
                email: profile.email,
                fullName: profile.fullName,
                role: profile.role,
                isDemo: false,
              });
              await refreshData();
            } else {
              await supabase.auth.signOut();
            }
          }
        } catch {
          // Safe fallback to unauthenticated state
        } finally {
          if (active) setAuthHydrated(true);
        }
      })();
      return () => {
        active = false;
      };
    }

    try {
      if (isDemoAuthAllowed()) {
        const raw = window.sessionStorage.getItem(DEMO_SESSION_KEY);
        if (raw) {
          const parsed = JSON.parse(raw) as Partial<SessionUser>;
          if (parsed?.email && parsed?.role && parsed?.isDemo === true) {
            // Hydrate client-only sessionStorage after mount to avoid SSR mismatch
            // eslint-disable-next-line react-hooks/set-state-in-effect
            setSessionUser({
              email: parsed.email,
              fullName: parsed.fullName || "Demo Administrator",
              role: parsed.role,
              isDemo: true,
            });
          }
        }
      }
    } catch {
      // Ignore malformed storage
    } finally {
      setAuthHydrated(true);
    }
  }, [isLiveSupabase, refreshData]);

  const loginWithPassword = async (
    email: string,
    password: string
  ): Promise<{ ok: boolean; error?: string }> => {
    if (!isLiveSupabase) {
      if (!isDemoAuthAllowed()) {
        return { ok: false, error: "Authentication is not configured in this environment." };
      }
      loginDemo(email, "super_admin");
      return { ok: true };
    }

    const supabase = createSupabaseBrowserClient();
    const { data, error } = await supabase.auth.signInWithPassword({
      email: email.trim(),
      password,
    });
    if (error || !data.user) {
      return { ok: false, error: error?.message || "Invalid email or password." };
    }

    const { profile, error: profErr } = await fetchActiveAdminProfile(supabase, data.user.id);
    if (!profile) {
      await supabase.auth.signOut();
      return {
        ok: false,
        error: profErr || "Administrator account is inactive or unauthorized.",
      };
    }

    setSessionUser({
      id: profile.id,
      email: profile.email,
      fullName: profile.fullName,
      role: profile.role,
      isDemo: false,
    });
    await refreshData();
    return { ok: true };
  };

  const loginDemo = (email: string, role: AdminRole = "super_admin") => {
    if (!isDemoAuthAllowed()) return;
    const matched = adminUsers.find((u) => u.email.toLowerCase() === email.toLowerCase());
    const user: SessionUser = {
      email: matched?.email || email,
      fullName: matched?.fullName || "Demo Administrator",
      role: matched?.role || role,
      isDemo: true,
    };
    setSessionUser(user);
    try {
      window.sessionStorage.setItem(DEMO_SESSION_KEY, JSON.stringify(user));
    } catch {
      // Ignore storage quota errors
    }
  };

  const logoutDemo = async () => {
    if (isLiveSupabase) {
      const supabase = createSupabaseBrowserClient();
      await supabase.auth.signOut();
      setAnnouncements([]);
      setBanners([]);
      setDocuments([]);
      setArticles([]);
      setLeadership([]);
      setIssues([]);
      setAdminUsers([]);
      setAuditLogs([]);
    }
    setSessionUser(null);
    try {
      window.sessionStorage.removeItem(DEMO_SESSION_KEY);
    } catch {
      // Ignore storage errors
    }
  };

  const recordDemoAudit = (
    action: AuditLogItem["action"],
    entityTable: string,
    entityId: string,
    summary: string
  ) => {
    if (isLiveSupabase) return; // Server triggers handle real audit logs
    const entry: AuditLogItem = {
      id: `aud-demo-${Date.now().toString().slice(-5)}`,
      actorEmail: sessionUser?.email || "superadmin.demo@rpp-dev.example",
      actorRole: sessionUser?.role || "super_admin",
      action,
      entityTable,
      entityId,
      summary,
      createdAt: formatNowIstTimestamp(),
    };
    setAuditLogs((prev) => [entry, ...prev]);
  };

  const saveAnnouncementDb = async (
    item: AnnouncementItem,
    isNew: boolean
  ): Promise<string | null> => {
    if (!isLiveSupabase) return null;
    const supabase = createSupabaseBrowserClient();
    const payload = {
      title_hi: item.titleHi,
      title_en: item.titleEn,
      summary_hi: item.summaryHi,
      summary_en: item.summaryEn,
      tag_hi: item.tagHi,
      tag_en: item.tagEn,
      status: item.status,
      published_at: item.status === "published" ? new Date().toISOString() : null,
    };
    const { error } = isNew
      ? await supabase.from("announcements").insert(payload)
      : await supabase.from("announcements").update(payload).eq("id", item.id);
    if (error) return error.message;
    await refreshData();
    return null;
  };

  const deleteAnnouncementDb = async (id: string): Promise<string | null> => {
    if (!isLiveSupabase) return null;
    const supabase = createSupabaseBrowserClient();
    const { error } = await supabase.from("announcements").delete().eq("id", id);
    if (error) return error.message;
    await refreshData();
    return null;
  };

  const uploadAndCreateDocumentDb = async (file: File): Promise<string | null> => {
    if (!isLiveSupabase) return null;
    const supabase = createSupabaseBrowserClient();
    const { path, error: upErr } = await dbUploadPrivateDraft(
      supabase,
      "private-docs-drafts",
      file
    );
    if (upErr) return upErr;

    const { error: dbErr } = await supabase.from("official_documents").insert({
      title_hi: file.name,
      title_en: file.name,
      category: "general",
      doc_status: "registration_draft",
      storage_bucket: "private-docs-drafts",
      storage_path: path,
      file_size_bytes: file.size,
      is_published: false,
    });
    if (dbErr) {
      await supabase.storage.from("private-docs-drafts").remove([path]);
      return dbErr.message;
    }
    await refreshData();
    return null;
  };

  const togglePublishDocumentDb = async (doc: OfficialDocumentItem): Promise<string | null> => {
    if (!isLiveSupabase) return null;
    const supabase = createSupabaseBrowserClient();
    const nextPublished = !doc.isPublished;

    if (nextPublished) {
      const { data: blob, error: dlErr } = await supabase.storage
        .from(doc.bucket)
        .download(doc.fileName);
      if (dlErr || !blob) return dlErr?.message || "Failed to download draft PDF.";

      const { error: upErr } = await supabase.storage
        .from("public-docs")
        .upload(doc.fileName, blob, { contentType: "application/pdf", upsert: true });
      if (upErr) return upErr.message;

      const { error: dbErr } = await supabase
        .from("official_documents")
        .update({
          doc_status: "approved",
          storage_bucket: "public-docs",
          is_published: true,
          published_at: new Date().toISOString(),
        })
        .eq("id", doc.id);
      if (dbErr) {
        await supabase.storage.from("public-docs").remove([doc.fileName]);
        return dbErr.message;
      }
      await supabase.rpc("log_storage_publication", {
        p_action: "PUBLISH_ASSET",
        p_public_bucket: "public-docs",
        p_public_path: doc.fileName,
        p_draft_source: `${doc.bucket}/${doc.fileName}`,
      });
    } else {
      const { error: dbErr } = await supabase
        .from("official_documents")
        .update({
          doc_status: "registration_draft",
          storage_bucket: "private-docs-drafts",
          is_published: false,
          published_at: null,
        })
        .eq("id", doc.id);
      if (dbErr) return dbErr.message;
      await supabase.storage.from("public-docs").remove([doc.fileName]);
      await supabase.rpc("log_storage_publication", {
        p_action: "UNPUBLISH_ASSET",
        p_public_bucket: "public-docs",
        p_public_path: doc.fileName,
        p_draft_source: null,
      });
    }

    await refreshData();
    return null;
  };

  const createIssueDb = async (iss: TechnicalIssueItem): Promise<string | null> => {
    if (!isLiveSupabase) return null;
    const supabase = createSupabaseBrowserClient();
    const { error } = await supabase.from("technical_issues").insert({
      title: iss.title,
      platform: iss.platform,
      severity: iss.severity,
      status: iss.status,
      description: iss.description,
      assigned_note: iss.assignedNote || null,
    });
    if (error) return error.message;
    await refreshData();
    return null;
  };

  const updateIssueStatusDb = async (
    id: string,
    status: IssueStatus,
    assignedNote: string
  ): Promise<string | null> => {
    if (!isLiveSupabase) return null;
    const supabase = createSupabaseBrowserClient();
    const { error } = await supabase
      .from("technical_issues")
      .update({ status, assigned_note: assignedNote })
      .eq("id", id);
    if (error) return error.message;
    await refreshData();
    return null;
  };

  const updateAdminRoleDb = async (userId: string, role: AdminRole): Promise<string | null> => {
    if (!isLiveSupabase) return null;
    const supabase = createSupabaseBrowserClient();
    const { error } = await supabase.from("admin_users").update({ role }).eq("id", userId);
    if (error) return error.message;
    await refreshData();
    return null;
  };

  const toggleAdminActiveDb = async (
    userId: string,
    nextActive: boolean
  ): Promise<string | null> => {
    if (!isLiveSupabase) return null;
    const supabase = createSupabaseBrowserClient();
    const { error } = await supabase
      .from("admin_users")
      .update({ is_active: nextActive })
      .eq("id", userId);
    if (error) return error.message;
    await refreshData();
    return null;
  };

  const saveSettingsDb = async (next: SiteSettingsState): Promise<string | null> => {
    if (!isLiveSupabase) return null;
    const supabase = createSupabaseBrowserClient();
    const { error } = await supabase.from("site_settings").upsert([
      {
        key: "contact_config",
        value_json: {
          contactMobile: next.contactMobile,
          officialEmail: next.officialEmail,
          termsEn: next.termsEn,
          defaultLanguage: next.defaultLanguage,
        },
        is_public: false,
      },
      {
        key: "privacy_policy_summary",
        value_json: { en: next.privacyPolicyEn, hi: next.privacyPolicyHi },
        is_public: true,
      },
    ]);
    if (error) return error.message;
    await refreshData();
    return null;
  };

  return (
    <AdminDataContext.Provider
      value={{
        isLiveSupabase,
        sessionUser,
        authHydrated,
        dataLoading,
        dataError,
        refreshData,
        loginWithPassword,
        loginDemo,
        logoutDemo,
        announcements,
        setAnnouncements,
        banners,
        setBanners,
        documents,
        setDocuments,
        articles,
        setArticles,
        leadership,
        setLeadership,
        issues,
        setIssues,
        adminUsers,
        setAdminUsers,
        auditLogs,
        recordDemoAudit,
        settings,
        setSettings,
        saveAnnouncementDb,
        deleteAnnouncementDb,
        uploadAndCreateDocumentDb,
        togglePublishDocumentDb,
        createIssueDb,
        updateIssueStatusDb,
        updateAdminRoleDb,
        toggleAdminActiveDb,
        saveSettingsDb,
      }}
    >
      {children}
    </AdminDataContext.Provider>
  );
}

export function useAdminData() {
  const ctx = useContext(AdminDataContext);
  if (!ctx) {
    throw new Error("useAdminData must be used inside AdminDataProvider");
  }
  return ctx;
}
