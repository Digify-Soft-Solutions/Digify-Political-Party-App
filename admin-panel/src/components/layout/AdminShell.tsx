"use client";

import React, { useEffect, useMemo, useRef, useState } from "react";
import Image from "next/image";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import gsap from "gsap";
import {
  ChevronRight,
  Command,
  FileText,
  Image as ImageIcon,
  LayoutDashboard,
  Megaphone,
  Menu,
  MessageSquareText,
  PanelLeftClose,
  PanelLeftOpen,
  Search,
  Settings,
  Shield,
  Users,
  X,
} from "lucide-react";
import { useAdminData } from "@/contexts/AdminDataContext";
import { ProfileMenuDropdown } from "@/components/dropdowns/ProfileMenuDropdown";
import { ErrorBanner, TableSkeleton } from "@/components/common/UiPrimitives";
import { animateModalEnter, animatePageEntrance, prefersReducedMotion } from "@/lib/gsap";
import type { AdminRole } from "@/types";

interface NavItem {
  href: string;
  label: string;
  icon: React.ReactNode;
  roles?: AdminRole[];
}

interface NavGroup {
  group: string;
  items: NavItem[];
}

const NAV_GROUPS: NavGroup[] = [
  {
    group: "Overview",
    items: [
      { href: "/dashboard", label: "Dashboard", icon: <LayoutDashboard className="w-[18px] h-[18px] stroke-[1.75]" /> },
    ],
  },
  {
    group: "Content Management",
    items: [
      { href: "/announcements", label: "Announcements", icon: <Megaphone className="w-[18px] h-[18px] stroke-[1.75]" /> },
      { href: "/media", label: "Banners & Media", icon: <ImageIcon className="w-[18px] h-[18px] stroke-[1.75]" /> },
      { href: "/documents", label: "Docs & Constitution", icon: <FileText className="w-[18px] h-[18px] stroke-[1.75]" /> },
    ],
  },
  {
    group: "Organization",
    items: [
      { href: "/leadership", label: "Leadership & Offices", icon: <Users className="w-[18px] h-[18px] stroke-[1.75]" /> },
    ],
  },
  {
    group: "Administration",
    items: [
      {
        href: "/feedback",
        label: "Feedback Received",
        icon: <MessageSquareText className="w-[18px] h-[18px] stroke-[1.75]" />,
        roles: ["super_admin", "support_admin"],
      },
      {
        href: "/access",
        label: "Users & Access",
        icon: <Shield className="w-[18px] h-[18px] stroke-[1.75]" />,
        roles: ["super_admin"],
      },
      { href: "/settings", label: "Settings & Privacy", icon: <Settings className="w-[18px] h-[18px] stroke-[1.75]" /> },
    ],
  },
];

export function AdminShell({
  title,
  breadcrumb,
  children,
  onGuardedNavigate,
}: {
  title: string;
  breadcrumb: string;
  children: React.ReactNode;
  onGuardedNavigate?: (href: string) => void;
}) {
  const pathname = usePathname();
  const router = useRouter();
  const {
    isLiveSupabase,
    sessionUser,
    authHydrated,
    dataLoading,
    dataError,
    dbStatus,
    refreshData,
    logoutDemo,
  } = useAdminData();

  const [collapsed, setCollapsed] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);
  const [cmdOpen, setCmdOpen] = useState(false);
  const [cmdQuery, setCmdQuery] = useState("");

  const sidebarRef = useRef<HTMLElement>(null);
  const drawerRef = useRef<HTMLDivElement>(null);
  const shellRef = useRef<HTMLDivElement>(null);
  const mainContentRef = useRef<HTMLDivElement>(null);
  const lastAnimatedPathRef = useRef<string | null>(null);
  const cmdDialogRef = useRef<HTMLDivElement>(null);
  const cmdInputRef = useRef<HTMLInputElement>(null);

  const authorizedGroups = useMemo(() => {
    const role = sessionUser?.role;
    return NAV_GROUPS.map((g) => ({
      ...g,
      items: g.items.filter((item) => !item.roles || (role && item.roles.includes(role))),
    })).filter((g) => g.items.length > 0);
  }, [sessionUser?.role]);

  const authorizedRoutes = useMemo(
    () => authorizedGroups.flatMap((g) => g.items.map((i) => ({ ...i, group: g.group }))),
    [authorizedGroups]
  );

  const filteredCommands = useMemo(() => {
    const q = cmdQuery.trim().toLowerCase();
    if (!q) return authorizedRoutes;
    return authorizedRoutes.filter(
      (r) => r.label.toLowerCase().includes(q) || r.group.toLowerCase().includes(q)
    );
  }, [authorizedRoutes, cmdQuery]);

  const dbStatusLabel =
    dbStatus === "connected"
      ? "Database Connected"
      : dbStatus === "connecting"
        ? "Connecting"
        : dbStatus === "setup_pending"
          ? "Database Setup Pending"
          : "Database Unavailable";

  const dbStatusDot =
    dbStatus === "connected"
      ? "bg-[#15803D]"
      : dbStatus === "unavailable"
        ? "bg-[#B42318]"
        : "bg-[#B45309]";

  useEffect(() => {
    if (authHydrated && !sessionUser) {
      router.replace("/login");
    }
  }, [authHydrated, sessionUser, router]);

  useEffect(() => {
    if (lastAnimatedPathRef.current === pathname) return;
    lastAnimatedPathRef.current = pathname;
    return animatePageEntrance(mainContentRef.current);
  }, [pathname]);

  useEffect(() => {
    if (!sidebarRef.current || prefersReducedMotion()) return;
    gsap.to(sidebarRef.current, {
      width: collapsed ? 72 : 248,
      duration: 0.26,
      ease: "power2.inOut",
    });
  }, [collapsed]);

  useEffect(() => {
    if (!mobileOpen || !drawerRef.current || prefersReducedMotion()) return;
    const ctx = gsap.context(() => {
      gsap.fromTo(
        drawerRef.current,
        { x: -248 },
        { x: 0, duration: 0.26, ease: "power2.out", clearProps: "transform" }
      );
    }, drawerRef);
    return () => ctx.revert();
  }, [mobileOpen]);

  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "k") {
        e.preventDefault();
        setCmdQuery("");
        setCmdOpen((prev) => !prev);
      } else if (e.key === "Escape" && cmdOpen) {
        setCmdOpen(false);
      }
    };
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [cmdOpen]);

  useEffect(() => {
    if (cmdOpen) {
      animateModalEnter(cmdDialogRef.current);
      setTimeout(() => cmdInputRef.current?.focus(), 20);
    }
  }, [cmdOpen]);

  const navigate = (href: string) => {
    setMobileOpen(false);
    setCmdOpen(false);
    if (onGuardedNavigate) {
      onGuardedNavigate(href);
    } else {
      router.push(href);
    }
  };

  if (!sessionUser) {
    return (
      <div className="rpp-enterprise-shell min-h-[100dvh] flex items-center justify-center text-xs font-medium text-[#64748B]">
        Redirecting to administrator sign-in...
      </div>
    );
  }

  const renderNav = (isCompact: boolean) => (
    <nav
      className="flex-1 overflow-y-auto lg:overflow-y-visible [@media(max-height:740px)]:overflow-y-auto px-3 py-3.5 space-y-3.5"
      aria-label="Admin navigation"
    >
      {authorizedGroups.map((grp, grpIdx) => (
        <div
          key={grp.group}
          className={grpIdx > 0 ? "pt-4 border-t border-[#374151]" : ""}
        >
          {!isCompact && (
            <p className="px-2.5 mb-1.5 text-[10px] font-semibold uppercase tracking-wider text-[#94A3B8]">
              {grp.group}
            </p>
          )}
          <div className="space-y-0.5">
            {grp.items.map((item) => {
              const active = pathname === item.href;
              return (
                <Link
                  key={item.href}
                  href={item.href}
                  onClick={(e) => {
                    if (onGuardedNavigate) {
                      e.preventDefault();
                      navigate(item.href);
                    } else {
                      setMobileOpen(false);
                    }
                  }}
                  title={isCompact ? item.label : undefined}
                  aria-label={isCompact ? item.label : undefined}
                  className={`relative flex items-center gap-3 px-2.5 py-2 rounded-[6px] text-[13px] transition-all duration-150 ${
                    active
                      ? "bg-[#065F46] text-[#FFFFFF] font-medium shadow-subtle"
                      : "text-[#E2E8F0] hover:bg-[#1F2937] hover:text-[#FFFFFF] font-normal"
                  } ${isCompact ? "justify-center" : ""}`}
                >
                  {active && !isCompact && (
                    <span className="absolute left-0 top-1.5 bottom-1.5 w-[3px] rounded-r bg-[#34D399]" />
                  )}
                  <span className={`shrink-0 transition-colors ${active ? "text-[#34D399]" : "text-[#94A3B8]"}`}>
                    {item.icon}
                  </span>
                  {!isCompact && <span className="truncate">{item.label}</span>}
                </Link>
              );
            })}
          </div>
        </div>
      ))}
    </nav>
  );

  return (
    <div ref={shellRef} className="rpp-enterprise-shell min-h-[100dvh] flex">
      {/* Desktop Permanently Fixed Dark Charcoal Sidebar (100dvh) */}
      <aside
        ref={sidebarRef}
        style={{ width: 248 }}
        className="hidden lg:flex lg:fixed lg:inset-y-0 lg:left-0 lg:z-40 lg:h-[100dvh] flex-col shrink-0 bg-[#111827] border-r border-[#1F2937] overflow-hidden"
      >
        <div className="h-16 px-3.5 border-b border-[#374151] flex items-center justify-between gap-2">
          <div className="flex items-center gap-2.5 min-w-0">
            <Image
              src="/assets/images/rpp_emblem.png"
              alt="RPP Akhand Bharat Emblem"
              width={32}
              height={32}
              className="rounded-full shrink-0 object-contain bg-white p-0.5"
            />
            {!collapsed && (
              <div className="min-w-0">
                <div className="text-[13px] font-semibold text-[#FFFFFF] truncate leading-tight">
                  RPP Akhand Bharat
                </div>
                <div className="text-[11px] font-medium text-[#34D399] truncate">
                  Administration Console
                </div>
              </div>
            )}
          </div>
          <button
            type="button"
            onClick={() => setCollapsed((c) => !c)}
            aria-label={collapsed ? "Expand sidebar" : "Collapse sidebar"}
            title={collapsed ? "Expand sidebar" : "Collapse sidebar"}
            className="p-1.5 rounded-md text-[#94A3B8] hover:bg-[#1F2937] hover:text-[#FFFFFF] shrink-0 transition-colors"
          >
            {collapsed ? (
              <PanelLeftOpen className="w-4 h-4" />
            ) : (
              <PanelLeftClose className="w-4 h-4" />
            )}
          </button>
        </div>

        {renderNav(collapsed)}

        {!collapsed && (
          <div className="px-4 py-3 border-t border-[#374151] bg-[#1F2937] text-[11px] text-[#94A3B8]">
            <p className="font-medium text-[#E2E8F0] flex items-center gap-2">
              <span className={`w-2 h-2 rounded-full ${dbStatusDot}`} />
              {dbStatusLabel}
            </p>
            <p className="mt-0.5 truncate">
              {dbStatus === "connected"
                ? "Live Supabase synchronized"
                : dbStatus === "connecting"
                  ? "Verifying database connection"
                  : dbStatus === "setup_pending"
                    ? "Database setup pending"
                    : dataError || "Check database configuration"}
            </p>
          </div>
        )}
      </aside>

      {/* Mobile / Tablet Dark Charcoal Slide-over Drawer */}
      {mobileOpen && (
        <div className="fixed inset-0 z-50 lg:hidden flex">
          <div
            onClick={() => setMobileOpen(false)}
            className="fixed inset-0 bg-[#0F172A]/50"
          />
          <div
            ref={drawerRef}
            className="relative z-10 w-[248px] max-w-[82vw] bg-[#111827] h-full border-r border-[#374151] shadow-elevated flex flex-col"
          >
            <div className="h-16 px-3.5 border-b border-[#374151] flex items-center justify-between">
              <div className="flex items-center gap-2.5">
                <Image
                  src="/assets/images/rpp_emblem.png"
                  alt="RPP Emblem"
                  width={28}
                  height={28}
                  className="rounded-full bg-white p-0.5"
                />
                <span className="text-[13px] font-semibold text-[#FFFFFF]">
                  Administration Console
                </span>
              </div>
              <button
                type="button"
                onClick={() => setMobileOpen(false)}
                aria-label="Close navigation menu"
                className="p-1.5 rounded-md text-[#94A3B8] hover:bg-[#1F2937] hover:text-[#FFFFFF]"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            {renderNav(false)}
          </div>
        </div>
      )}

      {/* Main Content Column — Unified Single-Page Scrolling */}
      <div
        className={`flex-1 min-w-0 flex flex-col transition-[padding] duration-[260ms] ease-in-out ${
          collapsed ? "lg:pl-[72px]" : "lg:pl-[248px]"
        }`}
      >
        <header className="h-16 bg-white border-b border-[#E2E8F0] sticky top-0 z-30 px-4 md:px-5 lg:px-7 flex items-center justify-between gap-4">
          <div className="flex items-center gap-3 min-w-0">
            <button
              type="button"
              onClick={() => setMobileOpen(true)}
              aria-label="Open navigation menu"
              className="lg:hidden p-2 rounded-md border border-[#CBD5E1] text-[#172B24] hover:bg-[#F1F5F9]"
            >
              <Menu className="w-4 h-4" />
            </button>
            <div className="min-w-0">
              <div className="hidden sm:flex items-center gap-1.5 text-[11px] font-medium text-[#64748B]">
                <span>RPP Admin</span>
                <ChevronRight className="w-3 h-3" />
                <span className="truncate text-[#475569]">{breadcrumb}</span>
              </div>
              <div className="text-[14px] font-semibold text-[#172B24] truncate lg:hidden">
                {title}
              </div>
            </div>
          </div>

          <div className="flex items-center gap-3 shrink-0">
            {/* Compact Command Interface Trigger */}
            <button
              type="button"
              onClick={() => {
                setCmdQuery("");
                setCmdOpen(true);
              }}
              aria-label="Open command navigation (Ctrl+K)"
              className="hidden sm:inline-flex items-center gap-2 px-3 py-1.5 rounded-md border border-[#E2E8F0] bg-[#F8FAFC] hover:bg-[#F1F5F9] text-[12px] text-[#64748B] transition-colors"
            >
              <Search className="w-3.5 h-3.5" />
              <span>Quick jump...</span>
              <kbd className="inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded bg-white border border-[#E2E8F0] text-[10px] font-medium text-[#475569]">
                <Command className="w-2.5 h-2.5" />K
              </kbd>
            </button>

            <span
              title={dbStatusLabel}
              className="hidden md:inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md text-[11px] font-medium bg-[#F8FAFC] text-[#475569] border border-[#E2E8F0]"
            >
              <span className={`w-1.5 h-1.5 rounded-full ${dbStatusDot}`} />
              {dbStatusLabel}
            </span>

            <ProfileMenuDropdown
              email={sessionUser.email}
              fullName={sessionUser.fullName}
              role={sessionUser.role}
              isDemo={sessionUser.isDemo}
              onOpenSettings={() => navigate("/settings")}
              onSignOut={async () => {
                if (!prefersReducedMotion() && shellRef.current) {
                  await new Promise<void>((resolve) => {
                    gsap.to(shellRef.current, {
                      opacity: 0,
                      y: 4,
                      duration: 0.18,
                      ease: "power2.in",
                      onComplete: resolve,
                    });
                  });
                }
                await logoutDemo();
                router.replace("/login");
              }}
            />
          </div>
        </header>

        <main className="flex-1 p-4 md:p-5 lg:p-7 max-w-[1600px] w-full mx-auto">
          <div ref={mainContentRef} className="space-y-6">
            {isLiveSupabase && dataError && (
              <ErrorBanner message={dataError} onRetry={() => void refreshData()} />
            )}
            {isLiveSupabase && dataLoading && !dataError ? (
              <div className="ent-card">
                <TableSkeleton rows={5} />
              </div>
            ) : (
              children
            )}
          </div>
        </main>
      </div>

      {/* Command Palette Modal (Authorized Routes Only) */}
      {cmdOpen && (
        <div className="fixed inset-0 z-50 flex items-start justify-center pt-[14vh] px-4">
          <div
            onClick={() => setCmdOpen(false)}
            className="fixed inset-0 bg-[#172B24]/35"
            aria-hidden="true"
          />
          <div
            ref={cmdDialogRef}
            role="dialog"
            aria-modal="true"
            aria-label="Quick Navigation"
            className="relative z-10 w-full max-w-lg bg-white rounded-[12px] border border-[#E2E8F0] shadow-elevated overflow-hidden"
          >
            <div className="flex items-center gap-2.5 px-4 py-3 border-b border-[#E2E8F0]">
              <Search className="w-4 h-4 text-[#64748B]" />
              <input
                ref={cmdInputRef}
                type="text"
                value={cmdQuery}
                onChange={(e) => setCmdQuery(e.target.value)}
                placeholder="Jump to an authorized console section..."
                className="flex-1 text-[13px] text-[#172B24] placeholder:text-[#64748B] focus:outline-none"
              />
              <button
                type="button"
                onClick={() => setCmdOpen(false)}
                className="text-[11px] font-medium text-[#64748B] px-1.5 py-0.5 rounded border border-[#E2E8F0]"
              >
                ESC
              </button>
            </div>
            <div className="max-h-72 overflow-y-auto p-2 space-y-0.5">
              {filteredCommands.length === 0 ? (
                <p className="py-6 text-center text-xs text-[#64748B]">
                  No matching authorized routes.
                </p>
              ) : (
                filteredCommands.map((item) => (
                  <button
                    key={item.href}
                    type="button"
                    onClick={() => navigate(item.href)}
                    className="w-full flex items-center justify-between px-3 py-2 rounded-md text-left hover:bg-[#F1F5F9] transition-colors"
                  >
                    <span className="flex items-center gap-2.5 text-[13px] font-medium text-[#172B24]">
                      <span className="text-[#176B48]">{item.icon}</span>
                      {item.label}
                    </span>
                    <span className="text-[11px] text-[#64748B]">{item.group}</span>
                  </button>
                ))
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
