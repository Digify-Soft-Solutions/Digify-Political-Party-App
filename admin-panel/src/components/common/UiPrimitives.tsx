"use client";

import React, { useEffect, useMemo, useRef } from "react";
import { AlertCircle, ChevronLeft, ChevronRight, Inbox, RotateCcw, X } from "lucide-react";
import { PageSizeDropdown } from "@/components/dropdowns/PageSizeDropdown";
import { animateCounterValue, animateDrawerEnter } from "@/lib/gsap";

export function StatusBadge({
  label,
  tone = "neutral",
}: {
  label: string;
  tone?: "green" | "amber" | "red" | "blue" | "neutral";
}) {
  const styles: Record<string, string> = {
    green: "bg-[#EAF4EE] text-[#15803D] border-[#C5E0CF]",
    amber: "bg-[#FFFBEB] text-[#B45309] border-[#FDE68A]",
    red: "bg-[#FEF2F2] text-[#B42318] border-[#FECACA]",
    blue: "bg-[#EFF6FF] text-[#2563EB] border-[#BFDBFE]",
    neutral: "bg-[#F8FAFC] text-[#475569] border-[#E2E8F0]",
  };
  return (
    <span
      className={`inline-flex items-center px-2 py-0.5 rounded-md text-[11px] font-semibold border whitespace-nowrap ${styles[tone]}`}
    >
      {label}
    </span>
  );
}

export type ModuleAccent =
  | "emerald"
  | "blue"
  | "indigo"
  | "slate_blue"
  | "purple"
  | "amber"
  | "teal"
  | "slate";

const ACCENT_BAR: Record<ModuleAccent, string> = {
  emerald: "bg-[#047857]",
  blue: "bg-[#2563EB]",
  indigo: "bg-[#4F46E5]",
  slate_blue: "bg-[#334155]",
  purple: "bg-[#7C3AED]",
  amber: "bg-[#D97706]",
  teal: "bg-[#0D9488]",
  slate: "bg-[#475569]",
};

export function PageHeader({
  title,
  description,
  actions,
  accent = "emerald",
}: {
  title: string;
  description?: string;
  actions?: React.ReactNode;
  accent?: ModuleAccent;
}) {
  return (
    <div className="flex flex-wrap items-start justify-between gap-4 pb-4 border-b border-[#E2E8F0]">
      <div className="min-w-0 flex items-start gap-3">
        <span className={`w-1 h-8 rounded-full mt-0.5 shrink-0 ${ACCENT_BAR[accent]}`} />
        <div className="min-w-0">
          <h1 className="text-[26px] leading-[1.2] font-semibold tracking-[-0.02em] text-[#0F172A]">
            {title}
          </h1>
          {description ? (
            <p className="text-[13px] text-[#475569] mt-1">{description}</p>
          ) : null}
        </div>
      </div>
      {actions ? <div className="flex flex-wrap items-center gap-2.5 shrink-0">{actions}</div> : null}
    </div>
  );
}

export function MetricCard({
  label,
  numericValue,
  displayFormatter,
  supportingText,
  icon,
  accentColor = "#059669",
  tintBg = "#ECFDF5",
  loading = false,
  error,
}: {
  label: string;
  numericValue: number;
  displayFormatter?: (n: number) => string;
  supportingText: string;
  icon: React.ReactNode;
  accentColor?: string;
  tintBg?: string;
  loading?: boolean;
  error?: string | null;
}) {
  const valRef = useRef<HTMLDivElement>(null);
  const prevRef = useRef<number>(numericValue);
  const formatter = useMemo(
    () => displayFormatter ?? ((n: number) => n.toLocaleString("en-IN")),
    [displayFormatter]
  );

  useEffect(() => {
    if (loading || error) return;
    if (prevRef.current !== numericValue && valRef.current) {
      animateCounterValue(valRef.current, prevRef.current, numericValue, formatter);
    }
    prevRef.current = numericValue;
  }, [numericValue, loading, error, formatter]);

  return (
    <div
      data-gsap-card
      style={{ borderTop: `3px solid ${accentColor}` }}
      className="ent-card p-5 flex flex-col justify-between min-h-[132px] transition-all duration-150 hover:-translate-y-0.5 hover:shadow-card"
    >
      <div className="flex items-center justify-between gap-2">
        <span className="text-[13px] font-semibold text-[#475569]">{label}</span>
        <span
          style={{ backgroundColor: tintBg, color: accentColor }}
          className="w-9 h-9 rounded-lg flex items-center justify-center shrink-0"
        >
          {icon}
        </span>
      </div>
      {loading ? (
        <div className="mt-3 space-y-2">
          <div className="h-8 w-24 rounded bg-[#F1F5F9] animate-pulse" />
          <div className="h-3.5 w-36 rounded bg-[#F1F5F9] animate-pulse" />
        </div>
      ) : error ? (
        <div className="mt-3 text-xs font-medium text-[#B42318]">Unavailable: {error}</div>
      ) : (
        <>
          <div
            ref={valRef}
            className="text-[32px] leading-[1.15] font-semibold tracking-[-0.02em] text-[#0F172A] tabular-nums mt-2.5"
          >
            {formatter(numericValue)}
          </div>
          <p className="text-[12px] text-[#64748B] mt-1.5">{supportingText}</p>
        </>
      )}
    </div>
  );
}

export function EnterpriseTabs<T extends string>({
  tabs,
  activeTab,
  onChange,
}: {
  tabs: { key: T; label: string; count?: number }[];
  activeTab: T;
  onChange: (key: T) => void;
}) {
  return (
    <div
      role="tablist"
      className="flex items-center gap-6 border-b border-[#E2E8F0] overflow-x-auto"
    >
      {tabs.map((tab) => {
        const isActive = tab.key === activeTab;
        return (
          <button
            key={tab.key}
            role="tab"
            type="button"
            aria-selected={isActive}
            onClick={() => onChange(tab.key)}
            className={`relative pb-3 pt-1 text-[13px] font-medium whitespace-nowrap transition-colors flex items-center gap-2 ${
              isActive
                ? "text-[#176B48] font-semibold"
                : "text-[#64748B] hover:text-[#172B24]"
            }`}
          >
            <span>{tab.label}</span>
            {typeof tab.count === "number" && (
              <span
                className={`px-1.5 py-0.5 rounded text-[11px] tabular-nums ${
                  isActive
                    ? "bg-[#EAF4EE] text-[#176B48]"
                    : "bg-[#F1F5F9] text-[#64748B]"
                }`}
              >
                {tab.count}
              </span>
            )}
            {isActive && (
              <span className="absolute inset-x-0 bottom-0 h-[2px] bg-[#176B48] rounded-t" />
            )}
          </button>
        );
      })}
    </div>
  );
}

export function EnterpriseDrawer({
  open,
  onClose,
  title,
  subtitle,
  children,
  widthClass = "max-w-xl",
}: {
  open: boolean;
  onClose: () => void;
  title: string;
  subtitle?: string;
  children: React.ReactNode;
  widthClass?: string;
}) {
  const panelRef = useRef<HTMLDivElement>(null);
  const onCloseRef = useRef(onClose);

  useEffect(() => {
    onCloseRef.current = onClose;
  }, [onClose]);

  useEffect(() => {
    if (!open) return;
    animateDrawerEnter(panelRef.current);
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") onCloseRef.current();
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [open]);

  if (!open) return null;

  return (
    <div className="fixed inset-0 z-50 flex justify-end">
      <div
        onClick={onClose}
        className="fixed inset-0 bg-[#172B24]/30 backdrop-blur-[1px]"
        aria-hidden="true"
      />
      <div
        ref={panelRef}
        role="dialog"
        aria-modal="true"
        aria-label={title}
        className={`relative z-10 w-full ${widthClass} bg-white h-full border-l border-[#E2E8F0] shadow-elevated flex flex-col`}
      >
        <div className="px-6 py-4 border-b border-[#E2E8F0] flex items-start justify-between gap-4">
          <div className="min-w-0">
            <h2 className="text-[16px] font-semibold text-[#172B24] truncate">{title}</h2>
            {subtitle ? <p className="text-[12px] text-[#64748B] mt-0.5">{subtitle}</p> : null}
          </div>
          <button
            type="button"
            onClick={onClose}
            aria-label="Close drawer"
            className="p-1.5 rounded-md text-[#64748B] hover:bg-[#F1F5F9] hover:text-[#172B24]"
          >
            <X className="w-4 h-4" />
          </button>
        </div>
        <div className="flex-1 overflow-y-auto p-6">{children}</div>
      </div>
    </div>
  );
}

export function PaginationControls({
  page,
  pageSize,
  total,
  onPageChange,
  onPageSizeChange,
}: {
  page: number;
  pageSize: number;
  total: number;
  onPageChange: (next: number) => void;
  onPageSizeChange?: (size: number) => void;
}) {
  const totalPages = Math.max(1, Math.ceil(total / pageSize));
  const start = total === 0 ? 0 : (page - 1) * pageSize + 1;
  const end = Math.min(page * pageSize, total);

  return (
    <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 px-4 py-3 border-t border-[#E2E8F0] bg-[#F8FAFC] text-xs text-[#64748B]">
      <div className="flex flex-wrap items-center gap-3 tabular-nums">
        <span>
          Showing <strong className="text-[#172B24]">{start}</strong>–
          <strong className="text-[#172B24]">{end}</strong> of{" "}
          <strong className="text-[#172B24]">{total}</strong>
        </span>
        {onPageSizeChange && <PageSizeDropdown value={pageSize} onChange={onPageSizeChange} />}
      </div>

      <div className="flex items-center gap-2">
        <button
          type="button"
          disabled={page <= 1}
          onClick={() => onPageChange(Math.max(1, page - 1))}
          className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-md border border-[#CBD5E1] bg-white hover:bg-[#F1F5F9] text-xs font-medium text-[#172B24] disabled:opacity-40 disabled:cursor-not-allowed"
        >
          <ChevronLeft className="w-3.5 h-3.5" />
          Previous
        </button>
        <span className="px-2 tabular-nums text-[12px] font-medium text-[#475569]">
          Page {page} of {totalPages}
        </span>
        <button
          type="button"
          disabled={page >= totalPages}
          onClick={() => onPageChange(Math.min(totalPages, page + 1))}
          className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-md border border-[#CBD5E1] bg-white hover:bg-[#F1F5F9] text-xs font-medium text-[#172B24] disabled:opacity-40 disabled:cursor-not-allowed"
        >
          Next
          <ChevronRight className="w-3.5 h-3.5" />
        </button>
      </div>
    </div>
  );
}

export function TableSkeleton({ rows = 4 }: { rows?: number }) {
  return (
    <div className="p-4 space-y-2.5" aria-busy="true" aria-label="Loading content">
      {Array.from({ length: rows }).map((_, i) => (
        <div key={i} className="h-12 rounded-md bg-[#F1F5F9] animate-pulse" />
      ))}
    </div>
  );
}

export function EmptyState({
  title,
  description,
  actionLabel,
  onAction,
}: {
  title: string;
  description: string;
  actionLabel?: string;
  onAction?: () => void;
}) {
  return (
    <div className="py-8 px-4 text-center flex flex-col items-center">
      <div className="w-10 h-10 rounded-lg bg-[#F8FAFC] border border-[#E2E8F0] text-[#64748B] flex items-center justify-center mb-3">
        <Inbox className="w-4 h-4" />
      </div>
      <h4 className="text-[14px] font-semibold text-[#172B24]">{title}</h4>
      <p className="text-[12px] text-[#64748B] mt-1 max-w-md">{description}</p>
      {actionLabel && onAction && (
        <button
          type="button"
          onClick={onAction}
          className="mt-4 px-3.5 py-2 rounded-md bg-[#176B48] hover:bg-[#12583B] text-xs font-semibold text-white"
        >
          {actionLabel}
        </button>
      )}
    </div>
  );
}

export function ErrorBanner({
  message,
  onRetry,
}: {
  message: string;
  onRetry?: () => void;
}) {
  return (
    <div className="rounded-lg border border-[#FECACA] bg-[#FEF2F2] px-4 py-3 flex flex-wrap items-center justify-between gap-3">
      <div className="flex items-center gap-2.5 text-xs font-medium text-[#B42318]">
        <AlertCircle className="w-4 h-4 shrink-0" />
        <span>{message}</span>
      </div>
      {onRetry && (
        <button
          type="button"
          onClick={onRetry}
          className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md border border-[#FECACA] bg-white text-xs font-semibold text-[#B42318] hover:bg-[#FEF2F2]"
        >
          <RotateCcw className="w-3.5 h-3.5" />
          Retry
        </button>
      )}
    </div>
  );
}
