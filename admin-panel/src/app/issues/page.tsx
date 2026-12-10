"use client";

import React, { useMemo, useState } from "react";
import { Plus, Search, X } from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { EmptyState, PaginationControls, StatusBadge } from "@/components/common/UiPrimitives";
import { StatusFilterDropdown } from "@/components/dropdowns/StatusFilterDropdown";
import { SeverityDropdown } from "@/components/dropdowns/SeverityDropdown";
import { BaseDropdown } from "@/components/dropdowns/BaseDropdown";
import { useAdminData } from "@/contexts/AdminDataContext";
import { useConfirmationModal } from "@/contexts/ConfirmationModalContext";
import { AccessibleModalFrame } from "@/components/modals/CentralConfirmationModal";
import { formatIssueStatus, formatPlatform } from "@/lib/formatters";
import { IssuePlatform, IssueSeverity, IssueStatus, TechnicalIssueItem } from "@/types";

export default function TechnicalIssuesPage() {
  const {
    isLiveSupabase,
    issues,
    setIssues,
    recordDemoAudit,
    createIssueDb,
    updateIssueStatusDb,
  } = useAdminData();
  const { showSuccess, showError } = useConfirmationModal();

  const [query, setQuery] = useState("");
  const [platform, setPlatform] = useState("all");
  const [severity, setSeverity] = useState("all");
  const [status, setStatus] = useState("all");
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);

  const [createOpen, setCreateOpen] = useState(false);
  const [title, setTitle] = useState("");
  const [newPlatform, setNewPlatform] = useState<IssuePlatform>("admin_web");
  const [newSeverity, setNewSeverity] = useState<IssueSeverity>("medium");
  const [description, setDescription] = useState("");
  const [selectedIssue, setSelectedIssue] = useState<TechnicalIssueItem | null>(null);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return issues.filter((i) => {
      if (platform !== "all" && i.platform !== platform) return false;
      if (severity !== "all" && i.severity !== severity) return false;
      if (status !== "all" && i.status !== status) return false;
      if (!q) return true;
      return i.title.toLowerCase().includes(q) || i.description.toLowerCase().includes(q);
    });
  }, [issues, query, platform, severity, status]);

  const paged = filtered.slice((page - 1) * pageSize, page * pageSize);

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    if (title.trim().length < 4) {
      showError({ title: "Validation Error", message: "Please provide a descriptive issue title." });
      return;
    }
    const id = `iss-${Date.now().toString().slice(-4)}`;
    const item: TechnicalIssueItem = {
      id,
      title: title.trim(),
      platform: newPlatform,
      severity: newSeverity,
      status: "open",
      description: description.trim() || "No additional notes provided.",
      assignedNote: "Pending triage",
      reportedBy: "support.demo@rpp-dev.example",
      createdAt: "2026-12-10",
      updatedAt: "2026-12-10",
    };
    if (isLiveSupabase) {
      const err = await createIssueDb(item);
      if (err) {
        showError({ title: "Database Error", message: err });
        return;
      }
      setCreateOpen(false);
      setTitle("");
      setDescription("");
      showSuccess({ type: "create", message: "Technical issue saved to Supabase." });
      return;
    }
    setIssues((prev) => [item, ...prev]);
    recordDemoAudit("CREATE", "technical_issues", id, `Created technical issue: ${item.title}`);
    setCreateOpen(false);
    setTitle("");
    setDescription("");
    showSuccess({ type: "create", message: "Technical issue logged in demo tracker." });
  };

  return (
    <AdminShell title="Technical Issue Management" breadcrumb="Administration / Technical Issues">
      <div className="space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-2.5 pb-1">
          <div className="flex flex-wrap items-center gap-2.5 flex-1">
            <div className="relative flex-1 min-w-[180px] max-w-xs">
              <Search className="w-4 h-4 text-rpp-muted absolute left-3 top-1/2 -translate-y-1/2" />
              <input
                type="text"
                value={query}
                onChange={(e) => {
                  setQuery(e.target.value);
                  setPage(1);
                }}
                placeholder="Search issues..."
                className="w-full h-9 rounded-md border border-rpp-border bg-white pl-9 pr-3 text-xs focus:outline-none focus:border-rpp-green"
              />
            </div>
            <BaseDropdown
              ariaLabel="Filter by platform"
              value={platform}
              onChange={(v) => {
                setPlatform(v);
                setPage(1);
              }}
              options={[
                { value: "all", label: "All Platforms" },
                { value: "mobile_android", label: "Android Application" },
                { value: "mobile_ios", label: "iOS Application" },
                { value: "admin_web", label: "Admin Portal" },
                { value: "website", label: "Public Website" },
                { value: "backend", label: "Backend / Database" },
              ]}
            />
            <SeverityDropdown
              value={severity}
              onChange={(v) => {
                setSeverity(v);
                setPage(1);
              }}
            />
            <StatusFilterDropdown
              value={status}
              onChange={(v) => {
                setStatus(v);
                setPage(1);
              }}
              options={[
                { value: "all", label: "All Statuses" },
                { value: "open", label: "Open" },
                { value: "in_progress", label: "In Progress" },
                { value: "resolved", label: "Resolved" },
                { value: "closed", label: "Closed" },
              ]}
            />
            <span className="text-[11px] font-semibold text-rpp-muted px-1">
              {filtered.length} {filtered.length === 1 ? "issue" : "issues"}
            </span>
          </div>

          <button
            type="button"
            onClick={() => setCreateOpen(true)}
            className="h-9 inline-flex items-center gap-1.5 px-4 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-xs font-bold text-white transition-colors"
          >
            <Plus className="w-4 h-4" />
            Log Issue
          </button>
        </div>

        <div className="bg-white rounded border border-rpp-border overflow-hidden">
          {paged.length === 0 ? (
            <EmptyState
              title="No technical issues match your filters"
              description="Adjust filters or log a new technical support issue."
            />
          ) : (
            <>
              {/* Mobile Cards (< 768px) */}
              <div className="md:hidden divide-y divide-rpp-border-light">
                {paged.map((iss) => (
                  <div key={iss.id} className="p-4 space-y-2.5">
                    <div className="flex items-center justify-between gap-2">
                      <StatusBadge
                        label={iss.severity.toUpperCase()}
                        tone={iss.severity === "critical" || iss.severity === "high" ? "red" : iss.severity === "medium" ? "amber" : "neutral"}
                      />
                      <StatusBadge
                        label={formatIssueStatus(iss.status)}
                        tone={iss.status === "resolved" || iss.status === "closed" ? "green" : iss.status === "in_progress" ? "blue" : "amber"}
                      />
                    </div>
                    <div className="text-xs font-bold text-rpp-text">{iss.title}</div>
                    <div className="text-[11px] text-rpp-muted">{formatPlatform(iss.platform)} • {iss.reportedBy}</div>
                    <button
                      type="button"
                      onClick={() => setSelectedIssue(iss)}
                      className="w-full py-1.5 rounded border border-rpp-border text-xs font-semibold text-rpp-text hover:bg-slate-50"
                    >
                      View / Update Status
                    </button>
                  </div>
                ))}
              </div>

              {/* Desktop Table (>= 768px) */}
              <div className="hidden md:block overflow-x-auto">
                <table className="w-full text-left border-collapse">
                  <thead>
                    <tr className="border-b border-rpp-border bg-slate-50 text-[11px] font-bold uppercase tracking-wider text-rpp-muted">
                      <th className="py-3 px-4">Issue</th>
                      <th className="py-3 px-4">Platform</th>
                      <th className="py-3 px-4">Severity</th>
                      <th className="py-3 px-4">Status</th>
                      <th className="py-3 px-4 text-right">Details</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-rpp-border-light text-xs">
                    {paged.map((iss) => (
                      <tr key={iss.id} className="hover:bg-slate-50/80 transition-colors">
                        <td className="py-3 px-4">
                          <div className="font-bold text-rpp-text">{iss.title}</div>
                          <div className="text-[11px] text-rpp-muted mt-0.5">{iss.reportedBy}</div>
                        </td>
                        <td className="py-3 px-4 font-semibold text-rpp-muted whitespace-nowrap">
                          {formatPlatform(iss.platform)}
                        </td>
                        <td className="py-3 px-4">
                          <StatusBadge
                            label={iss.severity.toUpperCase()}
                            tone={iss.severity === "critical" || iss.severity === "high" ? "red" : iss.severity === "medium" ? "amber" : "neutral"}
                          />
                        </td>
                        <td className="py-3 px-4">
                          <StatusBadge
                            label={formatIssueStatus(iss.status)}
                            tone={iss.status === "resolved" || iss.status === "closed" ? "green" : iss.status === "in_progress" ? "blue" : "amber"}
                          />
                        </td>
                        <td className="py-3 px-4 text-right">
                          <button
                            type="button"
                            onClick={() => setSelectedIssue(iss)}
                            className="px-3 py-1.5 rounded-lg border border-rpp-border text-[11px] font-semibold hover:bg-slate-50"
                          >
                            View / Update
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

      <AccessibleModalFrame open={createOpen} onClose={() => setCreateOpen(false)} maxWidthClass="max-w-md">
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <h3 className="text-sm font-bold text-rpp-text">Log Technical Issue</h3>
          <button type="button" onClick={() => setCreateOpen(false)} aria-label="Close" className="p-1.5 rounded-lg hover:bg-slate-100">
            <X className="w-4 h-4" />
          </button>
        </div>
        <form onSubmit={handleCreate} className="p-5 space-y-3">
          <div>
            <label className="block text-xs font-semibold mb-1">Issue Title *</label>
            <input type="text" value={title} onChange={(e) => setTitle(e.target.value)} className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs" />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <BaseDropdown<IssuePlatform>
              label="Platform"
              ariaLabel="Issue platform"
              value={newPlatform}
              onChange={setNewPlatform}
              options={[
                { value: "admin_web", label: "Admin Portal" },
                { value: "mobile_android", label: "Android Application" },
                { value: "mobile_ios", label: "iOS Application" },
                { value: "website", label: "Public Website" },
                { value: "backend", label: "Backend / Database" },
              ]}
            />
            <SeverityDropdown
              label="Severity"
              includeAll={false}
              value={newSeverity}
              onChange={(v) => setNewSeverity(v as IssueSeverity)}
            />
          </div>
          <div>
            <label className="block text-xs font-semibold mb-1">Description</label>
            <textarea rows={3} value={description} onChange={(e) => setDescription(e.target.value)} className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs" />
          </div>
          <div className="flex justify-end gap-2 pt-2">
            <button type="button" onClick={() => setCreateOpen(false)} className="px-4 py-2 rounded-lg border border-rpp-border text-xs font-semibold">Cancel</button>
            <button type="submit" className="px-4 py-2 rounded-lg bg-rpp-green text-white text-xs font-bold">Submit Issue</button>
          </div>
        </form>
      </AccessibleModalFrame>

      <AccessibleModalFrame open={Boolean(selectedIssue)} onClose={() => setSelectedIssue(null)} maxWidthClass="max-w-md">
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <h3 className="text-sm font-bold text-rpp-text">Issue Details ({selectedIssue?.id})</h3>
          <button type="button" onClick={() => setSelectedIssue(null)} aria-label="Close" className="p-1.5 rounded-lg hover:bg-slate-100">
            <X className="w-4 h-4" />
          </button>
        </div>
        {selectedIssue && (
          <div className="p-5 space-y-3 text-xs">
            <div className="font-bold text-rpp-text">{selectedIssue.title}</div>
            <div className="text-[11px] font-semibold text-rpp-green">{formatPlatform(selectedIssue.platform)}</div>
            <p className="text-rpp-muted">{selectedIssue.description}</p>
            <BaseDropdown<IssueStatus>
              label="Update Status"
              ariaLabel="Update issue status"
              value={selectedIssue.status}
              onChange={async (nextStatus) => {
                if (isLiveSupabase) {
                  const err = await updateIssueStatusDb(
                    selectedIssue.id,
                    nextStatus,
                    selectedIssue.assignedNote
                  );
                  if (err) {
                    showError({ title: "Permission / Update Error", message: err });
                    return;
                  }
                  setSelectedIssue(null);
                  showSuccess({ type: "update", message: `Issue marked ${formatIssueStatus(nextStatus)} in Supabase.` });
                  return;
                }
                setIssues((prev) =>
                  prev.map((i) => (i.id === selectedIssue.id ? { ...i, status: nextStatus, updatedAt: "2026-12-10" } : i))
                );
                recordDemoAudit("UPDATE", "technical_issues", selectedIssue.id, `Changed issue status to ${formatIssueStatus(nextStatus)}`);
                setSelectedIssue(null);
                showSuccess({ type: "update", message: `Issue marked ${formatIssueStatus(nextStatus)} (Demo).` });
              }}
              options={[
                { value: "open", label: "Open" },
                { value: "in_progress", label: "In Progress" },
                { value: "resolved", label: "Resolved" },
                { value: "closed", label: "Closed" },
              ]}
            />
          </div>
        )}
      </AccessibleModalFrame>
    </AdminShell>
  );
}
