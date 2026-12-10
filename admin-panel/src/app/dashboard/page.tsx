"use client";

import React, { useEffect, useRef } from "react";
import Link from "next/link";
import {
  ArrowRight,
  Calendar,
  FileText,
  History,
  Image as ImageIcon,
  Layers,
  Megaphone,
  Plus,
  ShieldAlert,
  Wrench,
} from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { StatusBadge } from "@/components/common/UiPrimitives";
import { useAdminData } from "@/contexts/AdminDataContext";
import { animateCardStagger } from "@/lib/gsap";

export default function DashboardPage() {
  const {
    isLiveSupabase,
    dataError,
    announcements,
    banners,
    documents,
    articles,
    issues,
    auditLogs,
  } = useAdminData();
  const gridRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    return animateCardStagger(gridRef.current);
  }, []);

  const publishedAnnouncements = announcements.filter((a) => a.status === "published").length;
  const draftAnnouncements = announcements.filter((a) => a.status === "draft").length;
  const activeBanners = banners.filter((b) => b.isActive).length;
  const publishedDocs = documents.filter((d) => d.isPublished).length;
  const openIssues = issues.filter((i) => i.status === "open" || i.status === "in_progress").length;
  const resolvedIssues = issues.filter((i) => i.status === "resolved" || i.status === "closed").length;
  const completeArticles = articles.filter((a) => a.isCompleteFromSource).length;

  const todayLabel = new Date().toLocaleDateString("en-IN", {
    weekday: "short",
    day: "2-digit",
    month: "short",
    year: "numeric",
  });

  const kpis = [
    {
      label: "Published Announcements",
      value: publishedAnnouncements,
      sub: `${draftAnnouncements} draft • ${announcements.length} total`,
      href: "/announcements",
      icon: <Megaphone className="w-4 h-4 text-rpp-green" />,
      toneBg: "bg-rpp-green-soft border-emerald-200",
    },
    {
      label: "Official Documents",
      value: publishedDocs,
      sub: `${documents.length} files • ${completeArticles}/${articles.length} verified articles`,
      href: "/documents",
      icon: <FileText className="w-4 h-4 text-rpp-green" />,
      toneBg: "bg-rpp-green-soft border-emerald-200",
    },
    {
      label: "Active Hero Banners",
      value: activeBanners,
      sub: `${banners.length - activeBanners} in private drafts`,
      href: "/media",
      icon: <ImageIcon className="w-4 h-4 text-rpp-green" />,
      toneBg: "bg-rpp-green-soft border-emerald-200",
    },
    {
      label: "Open Technical Issues",
      value: openIssues,
      sub: `${resolvedIssues} resolved • ${issues.length} total`,
      href: "/issues",
      icon: <Wrench className="w-4 h-4 text-rpp-red" />,
      toneBg: "bg-rpp-red-soft border-red-200",
    },
  ];

  const contentBreakdown = [
    {
      label: "Announcements",
      published: publishedAnnouncements,
      total: announcements.length,
      note: `${publishedAnnouncements} Published / ${draftAnnouncements} Draft`,
    },
    {
      label: "Hero Banners",
      published: activeBanners,
      total: banners.length,
      note: `${activeBanners} Active / ${banners.length - activeBanners} Draft`,
    },
    {
      label: "Official Documents",
      published: publishedDocs,
      total: documents.length,
      note: `${publishedDocs} Public / ${documents.length - publishedDocs} Draft`,
    },
    {
      label: "Constitution Source",
      published: completeArticles,
      total: articles.length,
      note: `${completeArticles} Complete / ${articles.length - completeArticles} Pending`,
    },
  ];

  return (
    <AdminShell title="Dashboard Overview" breadcrumb="Dashboard">
      <div ref={gridRef} className="space-y-5">
        {/* Flat Overview Header */}
        <section
          data-gsap-card
          className="pb-3 border-b border-rpp-border flex flex-wrap items-center justify-between gap-3"
        >
          <div>
            <h2 className="text-sm font-extrabold text-rpp-text">
              Institutional Content & Operations Summary
            </h2>
            <p className="text-xs text-rpp-muted mt-0.5">
              Centralized overview of public content, documents, banners, and platform issues.
            </p>
          </div>
          <div className="flex flex-wrap items-center gap-2.5">
            <span className="inline-flex items-center gap-1.5 px-2.5 py-1.5 rounded border border-rpp-border bg-white text-[11px] font-semibold text-rpp-muted">
              <Calendar className="w-3.5 h-3.5 text-rpp-green" />
              {todayLabel}
            </span>
            <Link
              href="/announcements"
              className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-xs font-bold text-white transition-colors"
            >
              <Plus className="w-3.5 h-3.5" />
              New Announcement
            </Link>
          </div>
        </section>

        {/* Compact Uniform KPI Strip */}
        <section className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-3.5">
          {kpis.map((kpi) => (
            <Link
              key={kpi.label}
              href={kpi.href}
              data-gsap-card
              className="bg-white rounded-md border border-rpp-border p-4 hover:border-rpp-green transition-colors flex flex-col justify-between min-h-[104px]"
            >
              <div className="flex items-start justify-between gap-2">
                <span className="text-xs font-bold text-rpp-muted leading-snug">{kpi.label}</span>
                <div className={`w-7 h-7 rounded border flex items-center justify-center shrink-0 ${kpi.toneBg}`}>
                  {kpi.icon}
                </div>
              </div>
              <div className="mt-2.5">
                <div className="text-2xl font-extrabold text-rpp-text tracking-tight">{kpi.value}</div>
                <p className="text-[11px] text-rpp-muted mt-0.5 truncate">{kpi.sub}</p>
              </div>
            </Link>
          ))}
        </section>

        {/* Main Content Grid: Activity + Publishing Summary + Quick Actions */}
        <section className="grid grid-cols-1 lg:grid-cols-12 gap-5 items-start">
          {/* Left Column: Recent Activity + Content Breakdown */}
          <div className="lg:col-span-7 space-y-5">
            <div
              data-gsap-card
              className="bg-white rounded border border-rpp-border overflow-hidden"
            >
              <div className="px-4 py-3 border-b border-rpp-border-light flex items-center justify-between bg-slate-50/60">
                <div className="flex items-center gap-2">
                  <History className="w-4 h-4 text-rpp-green" />
                  <h2 className="text-xs sm:text-sm font-bold text-rpp-text">
                    Recent Administrative Activity
                  </h2>
                </div>
                <Link
                  href="/audit-logs"
                  className="text-xs font-bold text-rpp-green hover:underline inline-flex items-center gap-1"
                >
                  View All
                  <ArrowRight className="w-3 h-3" />
                </Link>
              </div>
              <div className="divide-y divide-rpp-border-light">
                {auditLogs.slice(0, 5).map((log) => (
                  <div
                    key={log.id}
                    className="px-4 py-2.5 flex items-center justify-between gap-3 hover:bg-slate-50/70 transition-colors"
                  >
                    <div className="min-w-0">
                      <p className="text-xs font-semibold text-rpp-text truncate">{log.summary}</p>
                      <p className="text-[11px] text-rpp-muted mt-0.5 truncate">
                        {log.actorEmail}
                      </p>
                    </div>
                    <div className="shrink-0 text-right">
                      <StatusBadge
                        label={log.action}
                        tone={log.action === "DELETE" ? "red" : "green"}
                      />
                      <div className="text-[10px] font-mono text-rpp-muted mt-1">{log.createdAt}</div>
                    </div>
                  </div>
                ))}
              </div>
            </div>

            {/* Compact Public Content Readiness Summary */}
            <div
              data-gsap-card
              className="bg-white rounded border border-rpp-border overflow-hidden"
            >
              <div className="px-4 py-3 border-b border-rpp-border-light flex items-center gap-2 bg-slate-50/60">
                <Layers className="w-4 h-4 text-rpp-green" />
                <h2 className="text-xs sm:text-sm font-bold text-rpp-text">
                  Public Content Availability
                </h2>
              </div>
              <div className="divide-y divide-rpp-border-light">
                {contentBreakdown.map((item) => {
                  const pct = item.total > 0 ? Math.round((item.published / item.total) * 100) : 0;
                  return (
                    <div key={item.label} className="px-4 py-2.5 flex items-center gap-4">
                      <div className="min-w-0 flex-1">
                        <div className="flex items-center justify-between text-xs mb-1">
                          <span className="font-bold text-rpp-text">{item.label}</span>
                          <span className="text-[11px] text-rpp-muted">{item.note}</span>
                        </div>
                        <div className="h-1.5 rounded-sm bg-slate-200 overflow-hidden">
                          <div
                            className="h-full bg-rpp-green transition-all"
                            style={{ width: `${pct}%` }}
                          />
                        </div>
                      </div>
                      <span className="font-mono text-xs font-bold text-rpp-green w-10 text-right shrink-0">
                        {pct}%
                      </span>
                    </div>
                  );
                })}
              </div>
            </div>
          </div>

          {/* Right Column: Quick Actions */}
          <div data-gsap-card className="lg:col-span-5 space-y-4">
            <div className="bg-white rounded border border-rpp-border overflow-hidden">
              <div className="px-4 py-3 border-b border-rpp-border-light bg-slate-50/60">
                <h2 className="text-xs sm:text-sm font-bold text-rpp-text">Quick Administrative Actions</h2>
              </div>
              <div className="divide-y divide-rpp-border-light">
                {[
                  {
                    label: "Manage Bilingual Announcements",
                    desc: "Create, review, and publish Hindi/English notices",
                    href: "/announcements",
                    icon: <Megaphone className="w-4 h-4 text-rpp-green" />,
                  },
                  {
                    label: "Order & Preview Hero Banners",
                    desc: "Control mobile carousel visibility and ordering",
                    href: "/media",
                    icon: <ImageIcon className="w-4 h-4 text-rpp-green" />,
                  },
                  {
                    label: "Review Constitution & Documents",
                    desc: "Inspect PDF drafts and 14-chapter articles",
                    href: "/documents",
                    icon: <FileText className="w-4 h-4 text-rpp-green" />,
                  },
                  {
                    label: "Update Leadership & Offices",
                    desc: "Maintain confirmed designations and HQ info",
                    href: "/leadership",
                    icon: <Wrench className="w-4 h-4 text-rpp-green" />,
                  },
                ].map((act) => (
                  <Link
                    key={act.href}
                    href={act.href}
                    className="flex items-center justify-between gap-3 px-4 py-3 hover:bg-slate-50/80 transition-colors"
                  >
                    <div className="flex items-center gap-3 min-w-0">
                      <span className="shrink-0">{act.icon}</span>
                      <div className="min-w-0">
                        <div className="text-xs font-bold text-rpp-text truncate">{act.label}</div>
                        <div className="text-[11px] text-rpp-muted truncate">{act.desc}</div>
                      </div>
                    </div>
                    <ArrowRight className="w-3.5 h-3.5 text-rpp-green shrink-0" />
                  </Link>
                ))}
              </div>
            </div>

            <div className="rounded border border-rpp-border bg-white px-4 py-3 flex items-start gap-2.5">
              <ShieldAlert
                className={`w-4 h-4 shrink-0 mt-0.5 ${
                  isLiveSupabase && !dataError ? "text-rpp-green" : "text-amber-600"
                }`}
              />
              <div className="text-[11px] text-rpp-muted leading-relaxed">
                {isLiveSupabase ? (
                  dataError ? (
                    <>
                      <span className="font-bold text-rpp-text">Connection Notice:</span> Unable
                      to verify all database tables. Use Retry above to reconnect.
                    </>
                  ) : (
                    <>
                      <span className="font-bold text-rpp-text">System Status:</span> Connected to
                      Supabase PostgreSQL &amp; Storage with Row Level Security active. Deferred
                      modules remain excluded.
                    </>
                  )
                ) : (
                  <>
                    <span className="font-bold text-rpp-text">Development Notice:</span> Synthetic
                    demo data is active; Supabase Auth &amp; remote PostgreSQL remain disconnected.
                  </>
                )}
              </div>
            </div>
          </div>
        </section>
      </div>
    </AdminShell>
  );
}
