"use client";

import React from "react";
import { AlertCircle, ChevronLeft, ChevronRight, Inbox, RotateCcw } from "lucide-react";
import { PageSizeDropdown } from "@/components/dropdowns/PageSizeDropdown";

export function StatusBadge({
  label,
  tone = "neutral",
}: {
  label: string;
  tone?: "green" | "amber" | "red" | "blue" | "neutral";
}) {
  const styles: Record<string, string> = {
    green: "bg-rpp-green-soft text-rpp-green border-emerald-200",
    amber: "bg-amber-50 text-amber-800 border-amber-200",
    red: "bg-rpp-red-soft text-rpp-red border-red-200",
    blue: "bg-sky-50 text-sky-700 border-sky-200",
    neutral: "bg-slate-100 text-rpp-muted border-rpp-border-light",
  };
  return (
    <span
      className={`inline-flex items-center px-2 py-0.5 rounded text-[11px] font-bold border whitespace-nowrap ${styles[tone]}`}
    >
      {label}
    </span>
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
    <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 px-4 py-3 border-t border-rpp-border-light bg-slate-50/70 text-xs text-rpp-muted">
      <div className="flex flex-wrap items-center gap-3">
        <span>
          Showing <strong className="text-rpp-text">{start}</strong>–
          <strong className="text-rpp-text">{end}</strong> of{" "}
          <strong className="text-rpp-text">{total}</strong>
        </span>
        {onPageSizeChange && <PageSizeDropdown value={pageSize} onChange={onPageSizeChange} />}
      </div>

      <div className="flex items-center gap-2">
        <button
          type="button"
          disabled={page <= 1}
          onClick={() => onPageChange(Math.max(1, page - 1))}
          className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border bg-white hover:bg-slate-100 text-xs font-semibold text-rpp-text disabled:opacity-40 disabled:cursor-not-allowed"
        >
          <ChevronLeft className="w-3.5 h-3.5" />
          Previous
        </button>
        <span className="px-2 font-mono text-[11px] font-bold text-rpp-text">
          Page {page} of {totalPages}
        </span>
        <button
          type="button"
          disabled={page >= totalPages}
          onClick={() => onPageChange(Math.min(totalPages, page + 1))}
          className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border bg-white hover:bg-slate-100 text-xs font-semibold text-rpp-text disabled:opacity-40 disabled:cursor-not-allowed"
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
    <div className="p-4 space-y-3" aria-busy="true" aria-label="Loading content">
      {Array.from({ length: rows }).map((_, i) => (
        <div key={i} className="h-11 rounded bg-slate-100 animate-pulse" />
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
    <div className="py-10 px-4 text-center flex flex-col items-center">
      <div className="w-11 h-11 rounded-full bg-slate-100 text-rpp-muted flex items-center justify-center mb-3">
        <Inbox className="w-5 h-5" />
      </div>
      <h4 className="text-sm font-bold text-rpp-text">{title}</h4>
      <p className="text-xs text-rpp-muted mt-1 max-w-sm">{description}</p>
      {actionLabel && onAction && (
        <button
          type="button"
          onClick={onAction}
          className="mt-4 px-4 py-2 rounded bg-rpp-green hover:bg-rpp-green-dark text-xs font-semibold text-white"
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
    <div className="rounded border border-red-200 bg-rpp-red-soft px-4 py-3 flex flex-wrap items-center justify-between gap-3">
      <div className="flex items-center gap-2.5 text-xs font-semibold text-rpp-red">
        <AlertCircle className="w-4 h-4 shrink-0" />
        <span>{message}</span>
      </div>
      {onRetry && (
        <button
          type="button"
          onClick={onRetry}
          className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded border border-red-200 bg-white text-xs font-semibold text-rpp-red hover:bg-red-50"
        >
          <RotateCcw className="w-3.5 h-3.5" />
          Retry
        </button>
      )}
    </div>
  );
}

