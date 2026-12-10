"use client";

import React, { useMemo, useState } from "react";
import { Eye, Search, Shield, X } from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { EmptyState, PaginationControls, StatusBadge } from "@/components/common/UiPrimitives";
import { BaseDropdown } from "@/components/dropdowns/BaseDropdown";
import { DateFilterDropdown } from "@/components/dropdowns/DateFilterDropdown";
import { useAdminData } from "@/contexts/AdminDataContext";
import { AccessibleModalFrame } from "@/components/modals/CentralConfirmationModal";
import { formatRole, matchesDateFilter } from "@/lib/formatters";
import { AuditLogItem } from "@/types";

export default function AuditLogsPage() {
  const { auditLogs } = useAdminData();

  const [query, setQuery] = useState("");
  const [actionFilter, setActionFilter] = useState("all");
  const [dateFilter, setDateFilter] = useState("all");
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);
  const [selected, setSelected] = useState<AuditLogItem | null>(null);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return auditLogs.filter((l) => {
      if (actionFilter !== "all" && l.action !== actionFilter) return false;
      if (!matchesDateFilter(l.createdAt, dateFilter)) return false;
      if (!q) return true;
      return (
        l.summary.toLowerCase().includes(q) ||
        l.actorEmail.toLowerCase().includes(q) ||
        l.entityTable.toLowerCase().includes(q)
      );
    });
  }, [auditLogs, query, actionFilter, dateFilter]);

  const paged = filtered.slice((page - 1) * pageSize, page * pageSize);

  return (
    <AdminShell title="Administrative Audit Logs" breadcrumb="Administration / Audit Logs">
      <div className="space-y-4">
        <div className="rounded-xl border border-rpp-border-light bg-white px-4 py-2.5 flex items-center gap-2 text-xs text-rpp-muted">
          <Shield className="w-4 h-4 text-rpp-green shrink-0" />
          <span>
            <strong className="text-rpp-text">Immutable Audit Log:</strong> Entries are written
            automatically via server-side PostgreSQL triggers and cannot be altered by clients.
          </span>
        </div>

        <div className="flex flex-wrap items-center gap-2.5 pb-1">
          <div className="relative flex-1 min-w-[180px] max-w-xs">
            <Search className="w-4 h-4 text-rpp-muted absolute left-3 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              value={query}
              onChange={(e) => {
                setQuery(e.target.value);
                setPage(1);
              }}
              placeholder="Search actor, table, or summary..."
              className="w-full h-9 rounded-md border border-rpp-border bg-white pl-9 pr-3 text-xs focus:outline-none focus:border-rpp-green"
            />
          </div>
          <BaseDropdown
            ariaLabel="Filter by action"
            value={actionFilter}
            onChange={(v) => {
              setActionFilter(v);
              setPage(1);
            }}
            options={[
              { value: "all", label: "All Actions" },
              { value: "CREATE", label: "Create" },
              { value: "UPDATE", label: "Update" },
              { value: "PUBLISH", label: "Publish" },
              { value: "ARCHIVE", label: "Archive" },
              { value: "DELETE", label: "Delete" },
              { value: "ROLE_CHANGE", label: "Role Change" },
              { value: "SETTINGS", label: "Settings" },
            ]}
            className="min-w-[140px]"
          />
          <DateFilterDropdown
            value={dateFilter}
            onChange={(v) => {
              setDateFilter(v);
              setPage(1);
            }}
          />
          <span className="text-[11px] font-semibold text-rpp-muted px-1">
            {filtered.length} {filtered.length === 1 ? "entry" : "entries"}
          </span>
        </div>

        <div className="bg-white rounded border border-rpp-border overflow-hidden">
          {paged.length === 0 ? (
            <EmptyState
              title="No audit activity matched"
              description="Try clearing the search query or action/date filter."
            />
          ) : (
            <>
              {/* Mobile Cards (< 768px) */}
              <div className="md:hidden divide-y divide-rpp-border-light">
                {paged.map((log) => (
                  <div key={log.id} className="p-4 space-y-2">
                    <div className="flex items-center justify-between gap-2">
                      <StatusBadge
                        label={log.action}
                        tone={log.action === "DELETE" ? "red" : log.action === "PUBLISH" ? "green" : "blue"}
                      />
                      <span className="text-[10px] font-mono text-rpp-muted">{log.createdAt}</span>
                    </div>
                    <p className="text-xs font-semibold text-rpp-text">{log.summary}</p>
                    <div className="flex items-center justify-between gap-2 pt-1">
                      <span className="text-[11px] font-mono text-rpp-muted truncate">{log.actorEmail}</span>
                      <button
                        type="button"
                        onClick={() => setSelected(log)}
                        className="inline-flex items-center gap-1 px-2.5 py-1 rounded border border-rpp-border text-[11px] font-semibold shrink-0"
                      >
                        <Eye className="w-3 h-3" />
                        Inspect
                      </button>
                    </div>
                  </div>
                ))}
              </div>

              {/* Desktop Table (>= 768px) */}
              <div className="hidden md:block overflow-x-auto">
                <table className="w-full text-left border-collapse">
                  <thead>
                    <tr className="border-b border-rpp-border bg-slate-50 text-[11px] font-bold uppercase tracking-wider text-rpp-muted">
                      <th className="py-3 px-4">Timestamp</th>
                      <th className="py-3 px-4">Actor</th>
                      <th className="py-3 px-4">Action</th>
                      <th className="py-3 px-4">Summary</th>
                      <th className="py-3 px-4 text-right">Detail</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-rpp-border-light text-xs">
                    {paged.map((log) => (
                      <tr key={log.id} className="hover:bg-slate-50/80 transition-colors">
                        <td className="py-3 px-4 font-mono text-[11px] whitespace-nowrap text-rpp-muted">
                          {log.createdAt}
                        </td>
                        <td className="py-3 px-4 font-mono text-[11px]">{log.actorEmail}</td>
                        <td className="py-3 px-4">
                          <StatusBadge
                            label={log.action}
                            tone={log.action === "DELETE" ? "red" : log.action === "PUBLISH" ? "green" : "blue"}
                          />
                        </td>
                        <td className="py-3 px-4 max-w-md truncate">{log.summary}</td>
                        <td className="py-3 px-4 text-right">
                          <button
                            type="button"
                            onClick={() => setSelected(log)}
                            className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg border border-rpp-border text-[11px] font-semibold hover:bg-slate-50"
                          >
                            <Eye className="w-3 h-3" />
                            Inspect
                          </button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </>
          )}

          <PaginationControls
            page={page}
            pageSize={pageSize}
            total={filtered.length}
            onPageChange={setPage}
            onPageSizeChange={(s) => {
              setPageSize(s);
              setPage(1);
            }}
          />
        </div>
      </div>

      <AccessibleModalFrame open={Boolean(selected)} onClose={() => setSelected(null)} maxWidthClass="max-w-md" align="right">
        <div className="p-5 space-y-4">
          <div className="flex items-center justify-between border-b border-rpp-border-light pb-3">
            <h3 className="text-sm font-bold text-rpp-text">Audit Event Detail</h3>
            <button type="button" onClick={() => setSelected(null)} aria-label="Close" className="p-1.5 rounded-lg hover:bg-slate-100">
              <X className="w-4 h-4" />
            </button>
          </div>
          {selected && (
            <div className="space-y-2.5 text-xs">
              <div><span className="text-rpp-muted">Event ID:</span> <span className="font-mono font-bold">{selected.id}</span></div>
              <div><span className="text-rpp-muted">Timestamp:</span> <span className="font-mono">{selected.createdAt}</span></div>
              <div><span className="text-rpp-muted">Actor:</span> <span className="font-mono">{selected.actorEmail}</span></div>
              <div><span className="text-rpp-muted">Role:</span> <span className="font-bold">{formatRole(selected.actorRole)}</span></div>
              <div><span className="text-rpp-muted">Target Table:</span> <span className="font-mono">{selected.entityTable}</span></div>
              <div><span className="text-rpp-muted">Target ID:</span> <span className="font-mono">{selected.entityId}</span></div>
              <div className="rounded-lg bg-rpp-bg border border-rpp-border-light p-3">
                <div className="text-[11px] font-bold text-rpp-muted mb-1">Summary</div>
                <p className="font-medium text-rpp-text">{selected.summary}</p>
              </div>
            </div>
          )}
        </div>
      </AccessibleModalFrame>
    </AdminShell>
  );
}
