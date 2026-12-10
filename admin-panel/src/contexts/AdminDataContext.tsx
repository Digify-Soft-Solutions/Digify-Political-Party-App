"use client";

import React, { createContext, useContext, useEffect, useState } from "react";
import { formatNowIstTimestamp } from "@/lib/formatters";
import {
  AdminRole,
  AdminUser,
  AnnouncementItem,
  AuditLogItem,
  ConstitutionArticleItem,
  HeroBannerItem,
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

interface SessionUser {
  email: string;
  fullName: string;
  role: AdminRole;
  isDemo: true;
}

const DEMO_SESSION_KEY = "rpp_demo_admin_session";

export function isDemoAuthAllowed(): boolean {
  if (process.env.NEXT_PUBLIC_ALLOW_DEMO_AUTH === "false") return false;
  return process.env.NODE_ENV !== "production" || process.env.NEXT_PUBLIC_APP_ENV === "development";
}

interface AdminDataContextValue {
  sessionUser: SessionUser | null;
  authHydrated: boolean;
  loginDemo: (email: string, role?: AdminRole) => void;
  logoutDemo: () => void;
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
}

const AdminDataContext = createContext<AdminDataContextValue | undefined>(undefined);

export function AdminDataProvider({ children }: { children: React.ReactNode }) {
  const [sessionUser, setSessionUser] = useState<SessionUser | null>(null);
  const [authHydrated, setAuthHydrated] = useState(false);
  const [announcements, setAnnouncements] = useState<AnnouncementItem[]>(INITIAL_ANNOUNCEMENTS);
  const [banners, setBanners] = useState<HeroBannerItem[]>(INITIAL_BANNERS);
  const [documents, setDocuments] = useState<OfficialDocumentItem[]>(INITIAL_DOCUMENTS);
  const [articles, setArticles] = useState<ConstitutionArticleItem[]>(INITIAL_CONSTITUTION_ARTICLES);
  const [leadership, setLeadership] = useState<LeadershipRecord[]>(INITIAL_LEADERSHIP);
  const [issues, setIssues] = useState<TechnicalIssueItem[]>(INITIAL_TECH_ISSUES);
  const [adminUsers, setAdminUsers] = useState<AdminUser[]>(INITIAL_ADMIN_USERS);
  const [auditLogs, setAuditLogs] = useState<AuditLogItem[]>(INITIAL_AUDIT_LOGS);
  const [settings, setSettings] = useState<SiteSettingsState>(INITIAL_SITE_SETTINGS);

  useEffect(() => {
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
  }, []);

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

  const logoutDemo = () => {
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

  return (
    <AdminDataContext.Provider
      value={{
        sessionUser,
        authHydrated,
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

