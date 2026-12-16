"use client";

import React, { useEffect, useMemo, useRef, useState } from "react";
import Link from "next/link";
import {
  ArrowRight,
  Building2,
  Calendar,
  ChevronRight,
  FileText,
  Filter,
  FilterX,
  Image as ImageIcon,
  IndianRupee,
  Megaphone,
  MessageSquareText,
  Plus,
  Users,
} from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { BaseDropdown } from "@/components/dropdowns/BaseDropdown";
import {
  EmptyState,
  ErrorBanner,
  MetricCard,
  StatusBadge,
} from "@/components/common/UiPrimitives";
import { useAdminData } from "@/contexts/AdminDataContext";
import { usePhase1Demo } from "@/contexts/Phase1DemoContext";
import {
  CONFIGURABLE_HIERARCHY_LEVELS,
  DEMO_ORG_UNITS,
  phase1DemoRepository,
} from "@/data/phase1DemoRepository";
import { createSupabaseBrowserClient } from "@/lib/supabase/client";
import { fetchPhase2OrgAggregates } from "@/lib/supabase/dataService";
import { animateCardStagger, animateFilterPanel } from "@/lib/gsap";
import {
  GenderFilter,
  HierarchyLevelKey,
  OrgAnalyticsFilter,
  OrgUnitSummary,
} from "@/types/phase1Demo";

const INITIAL_FILTER: OrgAnalyticsFilter = {
  level: "national",
  zoneId: null,
  stateId: null,
  divisionId: null,
  districtId: null,
  blockId: null,
  gramPanchayatId: null,
  gender: "all",
};

function formatInr(amount: number): string {
  return `₹${amount.toLocaleString("en-IN")}`;
}

export default function DashboardPage() {
  const {
    announcements,
    banners,
    documents,
    articles,
    sessionUser,
    isLiveSupabase,
    dataError,
    dbStatus,
    phase2SetupPending,
    liveOrgUnits,
  } = useAdminData();
  const { feedbackItems } = usePhase1Demo();

  const kpiGridRef = useRef<HTMLDivElement>(null);
  const extraFiltersRef = useRef<HTMLDivElement>(null);

  const [filter, setFilter] = useState<OrgAnalyticsFilter>(INITIAL_FILTER);
  const [showMoreFilters, setShowMoreFilters] = useState(false);
  const [analyticsLoading, setAnalyticsLoading] = useState(false);
  const [analyticsError, setAnalyticsError] = useState<string | null>(null);
  const [liveAnalytics, setLiveAnalytics] = useState<{
    totals: OrgUnitSummary;
    stateBoxes: OrgUnitSummary[];
    childBreakdown: OrgUnitSummary[];
  }>({
    totals: {
      unitId: "national",
      unitNameEn: "India (National)",
      unitNameHi: "भारत (राष्ट्रीय)",
      level: "national",
      membersCount: 0,
      officeBearersCount: 0,
      fundsCollectedInr: 0,
    },
    stateBoxes: [],
    childBreakdown: [],
  });

  const orgUnitsSource = isLiveSupabase ? liveOrgUnits : DEMO_ORG_UNITS;

  useEffect(() => {
    return animateCardStagger(kpiGridRef.current);
  }, []);

  useEffect(() => {
    if (showMoreFilters) {
      animateFilterPanel(extraFiltersRef.current);
    }
  }, [showMoreFilters]);

  useEffect(() => {
    if (!isLiveSupabase || phase2SetupPending || sessionUser?.role !== "super_admin") return;
    let active = true;
    void Promise.resolve().then(async () => {
      if (!active) return;
      setAnalyticsLoading(true);
      try {
        const supabase = createSupabaseBrowserClient();
        const res = await fetchPhase2OrgAggregates(supabase, liveOrgUnits, filter);
        if (!active) return;
        if (res.error) {
          setAnalyticsError(res.error);
        } else {
          setAnalyticsError(null);
          setLiveAnalytics({
            totals: res.totals,
            stateBoxes: res.stateBoxes,
            childBreakdown: res.childBreakdown,
          });
        }
      } catch (err) {
        if (active) {
          setAnalyticsError(err instanceof Error ? err.message : "Failed to load analytics.");
        }
      } finally {
        if (active) setAnalyticsLoading(false);
      }
    });
    return () => {
      active = false;
    };
  }, [isLiveSupabase, phase2SetupPending, sessionUser?.role, liveOrgUnits, filter]);

  const zones = useMemo(() => orgUnitsSource.filter((u) => u.level === "zone"), [orgUnitsSource]);
  const states = useMemo(
    () =>
      orgUnitsSource.filter(
        (u) => u.level === "state" && (!filter.zoneId || u.parentId === filter.zoneId)
      ),
    [orgUnitsSource, filter.zoneId]
  );
  const divisions = useMemo(
    () =>
      orgUnitsSource.filter(
        (u) => u.level === "division" && (!filter.stateId || u.parentId === filter.stateId)
      ),
    [orgUnitsSource, filter.stateId]
  );
  const districts = useMemo(
    () =>
      orgUnitsSource.filter(
        (u) =>
          u.level === "district" && (!filter.divisionId || u.parentId === filter.divisionId)
      ),
    [orgUnitsSource, filter.divisionId]
  );
  const blocks = useMemo(
    () =>
      orgUnitsSource.filter(
        (u) => u.level === "block" && (!filter.districtId || u.parentId === filter.districtId)
      ),
    [orgUnitsSource, filter.districtId]
  );
  const gramPanchayats = useMemo(
    () =>
      orgUnitsSource.filter(
        (u) =>
          u.level === "gram_panchayat" && (!filter.blockId || u.parentId === filter.blockId)
      ),
    [orgUnitsSource, filter.blockId]
  );

  const analytics = useMemo(() => {
    if (isLiveSupabase) return liveAnalytics;
    return phase1DemoRepository.computeAnalytics(filter);
  }, [filter, isLiveSupabase, liveAnalytics]);

  const activeLevelMeta =
    CONFIGURABLE_HIERARCHY_LEVELS.find((l) => l.key === analytics.totals.level) ||
    CONFIGURABLE_HIERARCHY_LEVELS[0];

  const breadcrumbs = useMemo(() => {
    const trail: { label: string; resetTo: Partial<OrgAnalyticsFilter> }[] = [
      { label: "National", resetTo: INITIAL_FILTER },
    ];
    const pushUnit = (id: string | null, resetTo: Partial<OrgAnalyticsFilter>) => {
      if (!id) return;
      const found = orgUnitsSource.find((u) => u.id === id);
      if (found) trail.push({ label: found.nameEn, resetTo });
    };
    pushUnit(filter.zoneId, {
      ...INITIAL_FILTER,
      level: "zone",
      zoneId: filter.zoneId,
      gender: filter.gender,
    });
    pushUnit(filter.stateId, {
      ...INITIAL_FILTER,
      level: "state",
      zoneId: filter.zoneId,
      stateId: filter.stateId,
      gender: filter.gender,
    });
    pushUnit(filter.divisionId, {
      ...INITIAL_FILTER,
      level: "division",
      zoneId: filter.zoneId,
      stateId: filter.stateId,
      divisionId: filter.divisionId,
      gender: filter.gender,
    });
    pushUnit(filter.districtId, {
      ...INITIAL_FILTER,
      level: "district",
      zoneId: filter.zoneId,
      stateId: filter.stateId,
      divisionId: filter.divisionId,
      districtId: filter.districtId,
      gender: filter.gender,
    });
    pushUnit(filter.blockId, {
      ...INITIAL_FILTER,
      level: "block",
      zoneId: filter.zoneId,
      stateId: filter.stateId,
      divisionId: filter.divisionId,
      districtId: filter.districtId,
      blockId: filter.blockId,
      gender: filter.gender,
    });
    pushUnit(filter.gramPanchayatId, filter);
    return trail;
  }, [filter, orgUnitsSource]);

  const hasActiveFilter = Boolean(
    filter.zoneId ||
      filter.stateId ||
      filter.divisionId ||
      filter.districtId ||
      filter.blockId ||
      filter.gramPanchayatId ||
      filter.gender !== "all"
  );

  const drillIntoUnit = (unitId: string, level: HierarchyLevelKey) => {
    const unit = orgUnitsSource.find((u) => u.id === unitId);
    if (!unit) return;
    if (level === "zone") {
      setFilter({ ...INITIAL_FILTER, level: "zone", zoneId: unitId, gender: filter.gender });
    } else if (level === "state") {
      setFilter({
        ...INITIAL_FILTER,
        level: "state",
        zoneId: unit.parentId,
        stateId: unitId,
        gender: filter.gender,
      });
    } else if (level === "division") {
      setFilter((prev) => ({
        ...prev,
        level: "division",
        divisionId: unitId,
        districtId: null,
        blockId: null,
        gramPanchayatId: null,
      }));
    } else if (level === "district") {
      setFilter((prev) => ({
        ...prev,
        level: "district",
        districtId: unitId,
        blockId: null,
        gramPanchayatId: null,
      }));
    } else if (level === "block") {
      setFilter((prev) => ({
        ...prev,
        level: "block",
        blockId: unitId,
        gramPanchayatId: null,
      }));
    } else if (level === "gram_panchayat") {
      setFilter((prev) => ({ ...prev, level: "gram_panchayat", gramPanchayatId: unitId }));
    }
  };

  const publishedAnnouncements = announcements.filter((a) => a.status === "published").length;
  const draftAnnouncements = announcements.filter((a) => a.status === "draft").length;
  const activeBanners = banners.filter((b) => b.isActive).length;
  const publishedDocs = documents.filter((d) => d.isPublished).length;
  const completeArticles = articles.filter((a) => a.isCompleteFromSource).length;
  const pendingFeedback = feedbackItems.filter(
    (f) => f.status === "new" || f.status === "under_review"
  ).length;

  const todayLabel = new Date().toLocaleDateString("en-IN", {
    weekday: "short",
    day: "2-digit",
    month: "short",
    year: "numeric",
  });

  const canFeedback =
    sessionUser?.role === "super_admin" || sessionUser?.role === "support_admin";

  return (
    <AdminShell title="Organization Overview" breadcrumb="Dashboard">
      <div className="space-y-6">
        {(dataError || analyticsError) && (
          <ErrorBanner message={(dataError || analyticsError) as string} />
        )}

        {isLiveSupabase && sessionUser && sessionUser.role !== "super_admin" && (
          <div className="rounded-lg border border-[#FDE68A] bg-[#FFFBEB] px-4 py-2.5 text-xs font-medium text-[#B45309]">
            Organizational membership and verified financial analytics are restricted to Super Admin.
          </div>
        )}

        {/* Section 1 — Branded Emerald Dashboard Header */}
        <section className="relative overflow-hidden rounded-lg bg-gradient-to-r from-[#064E3B] to-[#047857] px-6 py-5 text-white shadow-subtle">
          <div
            aria-hidden="true"
            className="pointer-events-none absolute -right-10 -top-10 h-44 w-44 rounded-full border border-white/10"
          />
          <div
            aria-hidden="true"
            className="pointer-events-none absolute right-12 -bottom-14 h-36 w-36 rounded-full border border-white/10"
          />
          <div className="relative z-10 flex flex-wrap items-center justify-between gap-4">
            <div className="min-w-0">
              <h1 className="text-[26px] leading-[1.2] font-semibold tracking-[-0.02em] text-[#FFFFFF]">
                Organization Overview
              </h1>
              <p className="text-[13px] text-[#D1FAE5] mt-1">
                Monitor organizational operations, membership, financial records and published content.
              </p>
            </div>
            <div className="flex flex-wrap items-center gap-2.5 shrink-0">
              <span className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md bg-white/10 border border-white/15 text-xs font-medium text-[#D1FAE5]">
                <Calendar className="w-3.5 h-3.5 text-[#FFFFFF]" />
                {todayLabel}
              </span>
              <Link
                href="/announcements"
                className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-md bg-white text-[#064E3B] hover:bg-[#ECFDF5] text-xs font-semibold transition-colors"
              >
                <Plus className="w-3.5 h-3.5" />
                New Announcement
              </Link>
            </div>
          </div>
        </section>

        {/* Section 2 — Color-Coded Executive KPI Cards */}
        <section
          ref={kpiGridRef}
          aria-label="Key Organizational Metrics"
          className="grid grid-cols-1 md:grid-cols-3 gap-4"
        >
          <MetricCard
            label="Total Members"
            numericValue={analytics.totals.membersCount}
            accentColor="#2563EB"
            tintBg="#EFF6FF"
            supportingText={
              analytics.totals.membersCount === 0
                ? "No members registered yet."
                : `${analytics.totals.unitNameEn} • ${
                    filter.gender === "all"
                      ? "All Genders"
                      : filter.gender === "male"
                        ? "Male Only"
                        : "Female Only"
                  }`
            }
            icon={<Users className="w-4 h-4" />}
            loading={analyticsLoading}
            error={analyticsError}
          />
          <MetricCard
            label="Total Office-Bearers"
            numericValue={analytics.totals.officeBearersCount}
            accentColor="#7C3AED"
            tintBg="#F5F3FF"
            supportingText={
              analytics.totals.officeBearersCount === 0
                ? "No office-bearers appointed yet."
                : `Active positions across ${activeLevelMeta.label}`
            }
            icon={<Building2 className="w-4 h-4" />}
            loading={analyticsLoading}
            error={analyticsError}
          />
          <MetricCard
            label="Verified Funds Collected"
            numericValue={analytics.totals.fundsCollectedInr}
            accentColor="#059669"
            tintBg="#ECFDF5"
            displayFormatter={formatInr}
            supportingText={
              analytics.totals.fundsCollectedInr === 0
                ? "No verified fund collections yet."
                : "Verified receipts (excluding refunded)"
            }
            icon={<IndianRupee className="w-4 h-4" />}
            loading={analyticsLoading}
            error={analyticsError}
          />
        </section>

        {/* Section 3 — Organizational Scope Toolbar & Section 4 — Organizational Distribution */}
        <section className="ent-card p-5 space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-3 pb-3 border-b border-[#E2E8F0]">
            <div className="flex flex-wrap items-center gap-2.5">
              <h2 className="text-[16px] font-semibold text-[#172B24]">
                Organizational Distribution
              </h2>
              <StatusBadge label={`Scope: ${activeLevelMeta.label}`} tone="green" />
              <StatusBadge
                label={
                  dbStatus === "connected"
                    ? "Database Connected"
                    : dbStatus === "connecting"
                      ? "Connecting"
                      : dbStatus === "setup_pending"
                        ? "Database Setup Pending"
                        : "Database Unavailable"
                }
                tone={
                  dbStatus === "connected"
                    ? "green"
                    : dbStatus === "unavailable"
                      ? "red"
                      : "amber"
                }
              />
            </div>

            <div className="flex items-center gap-2">
              <button
                type="button"
                onClick={() => setShowMoreFilters((v) => !v)}
                className="ent-btn-secondary inline-flex items-center gap-1.5 px-3 py-1.5 text-xs font-medium"
              >
                <Filter className="w-3.5 h-3.5 text-[#64748B]" />
                {showMoreFilters ? "Hide Sub-Filters" : "More Filters"}
              </button>
              {hasActiveFilter && (
                <button
                  type="button"
                  onClick={() => setFilter(INITIAL_FILTER)}
                  className="inline-flex items-center gap-1 px-3 py-1.5 rounded-md border border-[#FECACA] bg-[#FEF2F2] text-xs font-medium text-[#B42318]"
                >
                  <FilterX className="w-3.5 h-3.5" />
                  Reset Filters
                </button>
              )}
            </div>
          </div>

          {/* Primary Compact Filter Row */}
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3">
            <BaseDropdown<string>
              label="Organizational Scope"
              ariaLabel="Organizational Scope"
              value={filter.level}
              onChange={(v) => {
                if (v === "national") setFilter({ ...INITIAL_FILTER, gender: filter.gender });
              }}
              options={[
                { value: filter.level, label: activeLevelMeta.label },
                ...(filter.level !== "national"
                  ? [{ value: "national", label: "Reset to National" }]
                  : []),
              ]}
            />
            <BaseDropdown<string>
              label="Zone"
              ariaLabel="Filter by Zone"
              value={filter.zoneId || "all"}
              onChange={(v) =>
                setFilter({
                  ...INITIAL_FILTER,
                  level: v === "all" ? "national" : "zone",
                  zoneId: v === "all" ? null : v,
                  gender: filter.gender,
                })
              }
              options={[
                { value: "all", label: "All Zones" },
                ...zones.map((z) => ({ value: z.id, label: z.nameEn })),
              ]}
            />
            <BaseDropdown<string>
              label="State"
              ariaLabel="Filter by State"
              value={filter.stateId || "all"}
              onChange={(v) =>
                setFilter((prev) => ({
                  ...INITIAL_FILTER,
                  level: v === "all" ? (prev.zoneId ? "zone" : "national") : "state",
                  zoneId: prev.zoneId,
                  stateId: v === "all" ? null : v,
                  gender: prev.gender,
                }))
              }
              options={[
                { value: "all", label: "All States" },
                ...states.map((s) => ({ value: s.id, label: s.nameEn })),
              ]}
            />
            <BaseDropdown<GenderFilter>
              label="Gender"
              ariaLabel="Filter by Gender"
              value={filter.gender}
              onChange={(g) => setFilter((prev) => ({ ...prev, gender: g }))}
              options={[
                { value: "all", label: "All Genders" },
                { value: "male", label: "Male" },
                { value: "female", label: "Female" },
              ]}
            />
          </div>

          {/* Expandable Sub-Level Filters */}
          {showMoreFilters && (
            <div
              ref={extraFiltersRef}
              className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 pt-2 border-t border-[#E2E8F0]"
            >
              <BaseDropdown<string>
                label="Division"
                ariaLabel="Filter by Division"
                disabled={!filter.stateId && divisions.length === 0}
                value={filter.divisionId || "all"}
                onChange={(v) =>
                  setFilter((prev) => ({
                    ...prev,
                    level: v === "all" ? (prev.stateId ? "state" : "national") : "division",
                    divisionId: v === "all" ? null : v,
                    districtId: null,
                    blockId: null,
                    gramPanchayatId: null,
                  }))
                }
                options={[
                  { value: "all", label: "All Divisions" },
                  ...divisions.map((d) => ({ value: d.id, label: d.nameEn })),
                ]}
              />
              <BaseDropdown<string>
                label="District"
                ariaLabel="Filter by District"
                disabled={!filter.divisionId && districts.length === 0}
                value={filter.districtId || "all"}
                onChange={(v) =>
                  setFilter((prev) => ({
                    ...prev,
                    level: v === "all" ? (prev.divisionId ? "division" : "state") : "district",
                    districtId: v === "all" ? null : v,
                    blockId: null,
                    gramPanchayatId: null,
                  }))
                }
                options={[
                  { value: "all", label: "All Districts" },
                  ...districts.map((d) => ({ value: d.id, label: d.nameEn })),
                ]}
              />
              <BaseDropdown<string>
                label="Block"
                ariaLabel="Filter by Block"
                disabled={!filter.districtId && blocks.length === 0}
                value={filter.blockId || "all"}
                onChange={(v) =>
                  setFilter((prev) => ({
                    ...prev,
                    level: v === "all" ? (prev.districtId ? "district" : "state") : "block",
                    blockId: v === "all" ? null : v,
                    gramPanchayatId: null,
                  }))
                }
                options={[
                  { value: "all", label: "All Blocks" },
                  ...blocks.map((b) => ({ value: b.id, label: b.nameEn })),
                ]}
              />
              <BaseDropdown<string>
                label="Gram Panchayat"
                ariaLabel="Filter by Gram Panchayat"
                disabled={!filter.blockId && gramPanchayats.length === 0}
                value={filter.gramPanchayatId || "all"}
                onChange={(v) =>
                  setFilter((prev) => ({
                    ...prev,
                    level: v === "all" ? (prev.blockId ? "block" : "state") : "gram_panchayat",
                    gramPanchayatId: v === "all" ? null : v,
                  }))
                }
                options={[
                  { value: "all", label: "All Gram Panchayats" },
                  ...gramPanchayats.map((g) => ({ value: g.id, label: g.nameEn })),
                ]}
              />
            </div>
          )}

          {/* Hierarchy Breadcrumb Trail */}
          <nav aria-label="Hierarchy drill-down" className="flex flex-wrap items-center gap-1 text-xs">
            {breadcrumbs.map((bc, idx) => (
              <React.Fragment key={`${bc.label}-${idx}`}>
                {idx > 0 && <ChevronRight className="w-3.5 h-3.5 text-[#64748B]" />}
                <button
                  type="button"
                  onClick={() => setFilter((prev) => ({ ...prev, ...bc.resetTo }))}
                  className={`px-2 py-0.5 rounded font-medium transition-colors ${
                    idx === breadcrumbs.length - 1
                      ? "bg-[#EAF4EE] text-[#176B48]"
                      : "text-[#64748B] hover:text-[#172B24] hover:bg-[#F1F5F9]"
                  }`}
                >
                  {bc.label}
                </button>
              </React.Fragment>
            ))}
          </nav>

          {/* Regional Breakdown or Compact Empty State */}
          {orgUnitsSource.length === 0 ? (
            <EmptyState
              title="No organizational units configured yet."
              description="Regional analytics and state-wise breakdowns will appear automatically once organizational units are configured."
            />
          ) : analytics.stateBoxes.length === 0 ? (
            <EmptyState
              title="No states match the active filters"
              description="Reset filters to view the national and state-wise breakdown."
            />
          ) : (
            <div className="rounded-lg border border-[#E2E8F0] overflow-x-auto">
              <table className="w-full text-left border-collapse">
                <thead>
                  <tr className="border-b border-[#E2E8F0] bg-[#F8FAFC] text-[11px] font-semibold uppercase tracking-wider text-[#64748B]">
                    <th className="py-2.5 px-4">State Unit</th>
                    <th className="py-2.5 px-3 text-right">Members</th>
                    <th className="py-2.5 px-3 text-right">Office-Bearers</th>
                    <th className="py-2.5 px-4 text-right">Verified Funds</th>
                  </tr>
                </thead>
                <tbody>
                  {analytics.stateBoxes.map((st) => (
                    <tr key={st.unitId} className="ent-table-row text-[13px]">
                      <td className="px-4 py-2.5">
                        <button
                          type="button"
                          onClick={() => drillIntoUnit(st.unitId, "state")}
                          className="font-medium text-[#0F172A] hover:text-[#047857] flex items-center gap-1.5"
                        >
                          <span>{st.unitNameEn}</span>
                          <ArrowRight className="w-3 h-3 text-[#64748B]" />
                        </button>
                      </td>
                      <td className="px-3 py-2.5 text-right tabular-nums text-[#475569]">
                        {st.membersCount.toLocaleString("en-IN")}
                      </td>
                      <td className="px-3 py-2.5 text-right tabular-nums text-[#475569]">
                        {st.officeBearersCount.toLocaleString("en-IN")}
                      </td>
                      <td className="px-4 py-2.5 text-right tabular-nums font-medium text-[#047857]">
                        {formatInr(st.fundsCollectedInr)}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </section>

        {/* Section 5 — Quick Actions & Section 6 — Existing Content Overview */}
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
          <section className="lg:col-span-5 ent-card p-5 space-y-3">
            <h2 className="text-[15px] font-semibold text-[#172B24]">Quick Actions</h2>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
              <Link
                href="/announcements"
                className="flex items-center justify-between p-3 rounded-md border border-[#E2E8F0] hover:bg-[#F8FAFC] hover:border-[#C5E0CF] transition-colors"
              >
                <span className="flex items-center gap-2 text-[13px] font-medium text-[#172B24]">
                  <Megaphone className="w-4 h-4 text-[#176B48]" />
                  Create announcement
                </span>
                <ArrowRight className="w-3.5 h-3.5 text-[#64748B]" />
              </Link>
              <Link
                href="/media"
                className="flex items-center justify-between p-3 rounded-md border border-[#E2E8F0] hover:bg-[#F8FAFC] hover:border-[#C5E0CF] transition-colors"
              >
                <span className="flex items-center gap-2 text-[13px] font-medium text-[#172B24]">
                  <ImageIcon className="w-4 h-4 text-[#176B48]" />
                  Manage media
                </span>
                <ArrowRight className="w-3.5 h-3.5 text-[#64748B]" />
              </Link>
              {canFeedback && (
                <Link
                  href="/feedback"
                  className="flex items-center justify-between p-3 rounded-md border border-[#E2E8F0] hover:bg-[#F8FAFC] hover:border-[#C5E0CF] transition-colors"
                >
                  <span className="flex items-center gap-2 text-[13px] font-medium text-[#172B24]">
                    <MessageSquareText className="w-4 h-4 text-[#176B48]" />
                    Review feedback
                    {pendingFeedback > 0 && (
                      <span className="px-1.5 py-0.5 rounded bg-[#EAF4EE] text-[#176B48] text-[10px] tabular-nums">
                        {pendingFeedback}
                      </span>
                    )}
                  </span>
                  <ArrowRight className="w-3.5 h-3.5 text-[#64748B]" />
                </Link>
              )}
              <Link
                href="/leadership"
                className="flex items-center justify-between p-3 rounded-md border border-[#E2E8F0] hover:bg-[#F8FAFC] hover:border-[#C5E0CF] transition-colors"
              >
                <span className="flex items-center gap-2 text-[13px] font-medium text-[#172B24]">
                  <Users className="w-4 h-4 text-[#176B48]" />
                  Manage leadership
                </span>
                <ArrowRight className="w-3.5 h-3.5 text-[#64748B]" />
              </Link>
            </div>
          </section>

          <section className="lg:col-span-7 ent-card overflow-hidden">
            <div className="px-5 py-4 border-b border-[#E2E8F0] flex items-center justify-between">
              <h2 className="text-[15px] font-semibold text-[#172B24]">
                Published Content Overview
              </h2>
              <span className="text-xs text-[#64748B]">Live database counts</span>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse">
                <thead>
                  <tr className="border-b border-[#E2E8F0] bg-[#F8FAFC] text-[11px] font-semibold uppercase tracking-wider text-[#64748B]">
                    <th className="py-2.5 px-5">Module</th>
                    <th className="py-2.5 px-4 text-right">Published / Active</th>
                    <th className="py-2.5 px-4 text-right">Draft / Pending</th>
                    <th className="py-2.5 px-5 text-right">Total</th>
                  </tr>
                </thead>
                <tbody>
                  {[
                    {
                      label: "Announcements",
                      href: "/announcements",
                      pub: publishedAnnouncements,
                      draft: draftAnnouncements,
                      total: announcements.length,
                      icon: <Megaphone className="w-3.5 h-3.5 text-[#176B48]" />,
                    },
                    {
                      label: "Hero Banners",
                      href: "/media",
                      pub: activeBanners,
                      draft: banners.length - activeBanners,
                      total: banners.length,
                      icon: <ImageIcon className="w-3.5 h-3.5 text-[#176B48]" />,
                    },
                    {
                      label: "Official Documents",
                      href: "/documents",
                      pub: publishedDocs,
                      draft: documents.length - publishedDocs,
                      total: documents.length,
                      icon: <FileText className="w-3.5 h-3.5 text-[#176B48]" />,
                    },
                    {
                      label: "Constitution Source",
                      href: "/documents",
                      pub: completeArticles,
                      draft: articles.length - completeArticles,
                      total: articles.length,
                      icon: <FileText className="w-3.5 h-3.5 text-[#176B48]" />,
                    },
                  ].map((row) => (
                    <tr key={row.label} className="ent-table-row text-[13px]">
                      <td className="px-5 py-2.5">
                        <Link
                          href={row.href}
                          className="inline-flex items-center gap-2 font-medium text-[#172B24] hover:text-[#176B48]"
                        >
                          {row.icon}
                          {row.label}
                        </Link>
                      </td>
                      <td className="px-4 py-2.5 text-right tabular-nums text-[#15803D] font-medium">
                        {row.pub}
                      </td>
                      <td className="px-4 py-2.5 text-right tabular-nums text-[#64748B]">
                        {row.draft}
                      </td>
                      <td className="px-5 py-2.5 text-right tabular-nums font-semibold text-[#172B24]">
                        {row.total}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </section>
        </div>
      </div>
    </AdminShell>
  );
}
