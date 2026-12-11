"use client";

import React, { useEffect, useRef, useState } from "react";
import Image from "next/image";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import gsap from "gsap";
import {
  ChevronRight,
  FileText,
  Image as ImageIcon,
  LayoutDashboard,
  Megaphone,
  Menu,
  PanelLeftClose,
  PanelLeftOpen,
  Settings,
  Shield,
  Users,
  X,
} from "lucide-react";
import { useAdminData } from "@/contexts/AdminDataContext";
import { ProfileMenuDropdown } from "@/components/dropdowns/ProfileMenuDropdown";
import { ErrorBanner, TableSkeleton } from "@/components/common/UiPrimitives";
import { prefersReducedMotion } from "@/lib/gsap";

interface NavGroup {
  group: string;
  items: { href: string; label: string; icon: React.ReactNode }[];
}

const NAV_GROUPS: NavGroup[] = [
  {
    group: "Overview",
    items: [
      { href: "/dashboard", label: "Dashboard", icon: <LayoutDashboard className="w-4 h-4" /> },
    ],
  },
  {
    group: "Public Content",
    items: [
      { href: "/announcements", label: "Announcements", icon: <Megaphone className="w-4 h-4" /> },
      { href: "/media", label: "Banners & Media", icon: <ImageIcon className="w-4 h-4" /> },
      { href: "/documents", label: "Docs & Constitution", icon: <FileText className="w-4 h-4" /> },
      { href: "/leadership", label: "Leadership & Offices", icon: <Users className="w-4 h-4" /> },
    ],
  },
  {
    group: "Administration",
    items: [
      { href: "/access", label: "Users & Access", icon: <Shield className="w-4 h-4" /> },
      { href: "/settings", label: "Settings & Privacy", icon: <Settings className="w-4 h-4" /> },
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
    refreshData,
    logoutDemo,
  } = useAdminData();
  const [collapsed, setCollapsed] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);
  const drawerRef = useRef<HTMLDivElement>(null);
  const shellRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (authHydrated && !sessionUser) {
      router.replace("/login");
    }
  }, [authHydrated, sessionUser, router]);

  useEffect(() => {
    if (!mobileOpen || !drawerRef.current || prefersReducedMotion()) return;
    const ctx = gsap.context(() => {
      gsap.fromTo(
        drawerRef.current,
        { x: -260 },
        { x: 0, duration: 0.24, ease: "power3.out", clearProps: "transform" }
      );
    }, drawerRef);
    return () => ctx.revert();
  }, [mobileOpen]);

  const navigate = (href: string) => {
    setMobileOpen(false);
    if (onGuardedNavigate) {
      onGuardedNavigate(href);
    } else {
      router.push(href);
    }
  };

  if (!sessionUser) {
    return (
      <div className="min-h-[100dvh] flex items-center justify-center bg-rpp-bg text-xs font-semibold text-rpp-muted">
        Redirecting to administrator sign-in...
      </div>
    );
  }

  const renderNav = (isCompact: boolean) => (
    <nav className="flex-1 overflow-y-auto px-2.5 py-3 space-y-5" aria-label="Admin navigation">
      {NAV_GROUPS.map((grp) => (
        <div key={grp.group}>
          {!isCompact && (
            <p className="px-2.5 mb-1.5 text-[10px] font-bold uppercase tracking-wider text-rpp-muted">
              {grp.group}
            </p>
          )}
          <div className="space-y-1">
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
                  className={`relative flex items-center gap-2.5 px-2.5 py-2 rounded-md text-xs font-semibold transition-colors ${
                    active
                      ? "bg-rpp-green-soft/75 text-rpp-green border border-emerald-200/80"
                      : "text-rpp-text hover:bg-slate-100/80 border border-transparent"
                  } ${isCompact ? "justify-center" : ""}`}
                >
                  {active && !isCompact && (
                    <span className="absolute left-0 top-1.5 bottom-1.5 w-[3px] rounded-r bg-rpp-green" />
                  )}
                  <span className={`shrink-0 ${active ? "text-rpp-green" : "text-rpp-muted"}`}>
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
    <div ref={shellRef} className="min-h-[100dvh] bg-rpp-bg flex">
      {/* Desktop Sidebar */}
      <aside
        className={`hidden lg:flex flex-col shrink-0 bg-white border-r border-rpp-border transition-all duration-200 ${
          collapsed ? "w-[72px]" : "w-[248px]"
        }`}
      >
        <div className="h-14 px-3 border-b border-rpp-border-light flex items-center justify-between gap-2">
          <div className="flex items-center gap-2.5 min-w-0">
            <Image
              src="/assets/images/rpp_emblem.png"
              alt="RPP Emblem"
              width={32}
              height={32}
              className="rounded-full shrink-0 object-contain"
            />
            {!collapsed && (
              <div className="min-w-0">
                <div className="text-xs font-extrabold text-rpp-text truncate">RPP Akhand Bharat</div>
                <div className="text-[10px] font-semibold text-rpp-green truncate">Admin Console</div>
              </div>
            )}
          </div>
          <button
            type="button"
            onClick={() => setCollapsed((v) => !v)}
            aria-label={collapsed ? "Expand sidebar" : "Collapse sidebar"}
            className="p-1.5 rounded text-rpp-muted hover:bg-slate-100 hover:text-rpp-text"
          >
            {collapsed ? <PanelLeftOpen className="w-4 h-4" /> : <PanelLeftClose className="w-4 h-4" />}
          </button>
        </div>
        {renderNav(collapsed)}
        {!collapsed && (
          <div className="p-3 border-t border-rpp-border-light bg-slate-50 text-[10px] text-rpp-muted">
            {isLiveSupabase ? (
              <>
                <p className="font-bold text-rpp-text flex items-center gap-1.5">
                  <span
                    className={`w-1.5 h-1.5 rounded-full ${
                      dataError ? "bg-red-500" : dataLoading ? "bg-amber-500" : "bg-emerald-500"
                    }`}
                  />
                  {dataError
                    ? "Connection unavailable"
                    : dataLoading
                      ? "Connecting..."
                      : "Connected"}
                </p>
                <p className="mt-0.5">
                  {dataError ? "Please retry or check internet" : "System online"}
                </p>
              </>
            ) : (
              <>
                <p className="font-bold text-rpp-text">Phase 1 Frontend Demo</p>
                <p className="mt-0.5">Synthetic data only • Supabase disconnected</p>
              </>
            )}
          </div>
        )}
      </aside>

      {/* Mobile / Tablet Slide-over Drawer */}
      {mobileOpen && (
        <div className="fixed inset-0 z-50 lg:hidden flex">
          <div
            onClick={() => setMobileOpen(false)}
            className="fixed inset-0 bg-slate-900/45"
          />
          <div
            ref={drawerRef}
            className="relative z-10 w-64 max-w-[82vw] bg-white h-full border-r border-rpp-border flex flex-col shadow-elevated"
          >
            <div className="h-14 px-3 border-b border-rpp-border-light flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Image
                  src="/assets/images/rpp_emblem.png"
                  alt="RPP Emblem"
                  width={28}
                  height={28}
                  className="rounded-full"
                />
                <span className="text-xs font-extrabold text-rpp-text">RPP Admin Console</span>
              </div>
              <button
                type="button"
                onClick={() => setMobileOpen(false)}
                aria-label="Close navigation menu"
                className="p-1.5 rounded text-rpp-muted hover:bg-slate-100"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            {renderNav(false)}
          </div>
        </div>
      )}

      {/* Main Content Column */}
      <div className="flex-1 min-w-0 flex flex-col">
        <header className="bg-white border-b border-rpp-border sticky top-0 z-30">
          <div className="h-14 px-4 sm:px-6 flex items-center justify-between gap-3">
            <div className="flex items-center gap-2.5 min-w-0">
              <button
                type="button"
                onClick={() => setMobileOpen(true)}
                aria-label="Open navigation menu"
                className="lg:hidden p-1.5 rounded border border-rpp-border text-rpp-text hover:bg-slate-50"
              >
                <Menu className="w-4 h-4" />
              </button>
              <div className="min-w-0">
                <div className="hidden sm:flex items-center gap-1 text-[10px] font-semibold text-rpp-muted">
                  <span>RPP Admin</span>
                  <ChevronRight className="w-3 h-3" />
                  <span className="truncate">{breadcrumb}</span>
                </div>
                <h1 className="text-sm sm:text-base font-extrabold text-rpp-text truncate">
                  {title}
                </h1>
              </div>
            </div>

            <div className="flex items-center gap-2.5 shrink-0">
              <span
                title={
                  isLiveSupabase
                    ? dataError
                      ? "Connection unavailable"
                      : "Connected"
                    : "Demonstration mode"
                }
                className="hidden md:inline-flex items-center gap-1.5 px-2 py-0.5 rounded text-[10px] font-bold bg-slate-100 text-rpp-text border border-rpp-border-light"
              >
                <span
                  className={`w-1.5 h-1.5 rounded-full ${
                    isLiveSupabase
                      ? dataError
                        ? "bg-red-500"
                        : dataLoading
                          ? "bg-amber-500"
                          : "bg-emerald-500"
                      : "bg-amber-500"
                  }`}
                />
                {isLiveSupabase ? (dataError ? "Connection unavailable" : "Connected") : "Demo Mode"}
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
                        y: 6,
                        duration: 0.2,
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
          </div>
          <div className="h-[2px] bg-gradient-to-r from-rpp-green via-rpp-green to-rpp-red/80 w-full" />
        </header>

        <main className="flex-1 p-4 sm:p-6 max-w-7xl w-full mx-auto space-y-4">
          {isLiveSupabase && dataError && (
            <ErrorBanner message={dataError} onRetry={() => void refreshData()} />
          )}
          {isLiveSupabase && dataLoading ? <TableSkeleton rows={5} /> : children}
        </main>
      </div>
    </div>
  );
}

