"use client";

import React, { useMemo, useState } from "react";
import { Edit3, Globe, Plus, Search, Trash2, X } from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { EmptyState, PaginationControls, StatusBadge } from "@/components/common/UiPrimitives";
import { StatusFilterDropdown } from "@/components/dropdowns/StatusFilterDropdown";
import { DateFilterDropdown } from "@/components/dropdowns/DateFilterDropdown";
import {
  DeleteConfirmationModal,
  PublishConfirmationModal,
  ReviewBeforeSubmitModal,
} from "@/components/modals/WorkflowModals";
import { AccessibleModalFrame } from "@/components/modals/CentralConfirmationModal";
import { useAdminData } from "@/contexts/AdminDataContext";
import { useConfirmationModal } from "@/contexts/ConfirmationModalContext";
import { matchesDateFilter } from "@/lib/formatters";
import { AnnouncementItem, PublishStatus } from "@/types";

export default function AnnouncementsPage() {
  const {
    isLiveSupabase,
    announcements,
    setAnnouncements,
    recordDemoAudit,
    saveAnnouncementDb,
    deleteAnnouncementDb,
  } = useAdminData();
  const { showSuccess, showError } = useConfirmationModal();

  const [query, setQuery] = useState("");
  const [statusFilter, setStatusFilter] = useState("all");
  const [dateFilter, setDateFilter] = useState("all");
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);

  const [formOpen, setFormOpen] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [titleHi, setTitleHi] = useState("");
  const [titleEn, setTitleEn] = useState("");
  const [summaryHi, setSummaryHi] = useState("");
  const [summaryEn, setSummaryEn] = useState("");
  const [tagEn, setTagEn] = useState("Notice");
  const [tagHi, setTagHi] = useState("सूचना");
  const [reviewOpen, setReviewOpen] = useState(false);

  const [publishTarget, setPublishTarget] = useState<AnnouncementItem | null>(null);
  const [deleteTarget, setDeleteTarget] = useState<AnnouncementItem | null>(null);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return announcements.filter((a) => {
      if (statusFilter !== "all" && a.status !== statusFilter) return false;
      if (!matchesDateFilter(a.updatedAt, dateFilter)) return false;
      if (!q) return true;
      return (
        a.titleEn.toLowerCase().includes(q) ||
        a.titleHi.toLowerCase().includes(q) ||
        a.tagEn.toLowerCase().includes(q)
      );
    });
  }, [announcements, query, statusFilter, dateFilter]);

  const paged = filtered.slice((page - 1) * pageSize, page * pageSize);

  const openCreate = () => {
    setEditingId(null);
    setTitleHi("");
    setTitleEn("");
    setSummaryHi("");
    setSummaryEn("");
    setTagEn("Notice");
    setTagHi("सूचना");
    setFormOpen(true);
  };

  const openEdit = (item: AnnouncementItem) => {
    setEditingId(item.id);
    setTitleHi(item.titleHi);
    setTitleEn(item.titleEn);
    setSummaryHi(item.summaryHi);
    setSummaryEn(item.summaryEn);
    setTagEn(item.tagEn);
    setTagHi(item.tagHi);
    setFormOpen(true);
  };

  const handleValidateAndReview = (e: React.FormEvent) => {
    e.preventDefault();
    if (titleEn.trim().length < 3 || titleHi.trim().length < 3) {
      showError({
        title: "Validation Error",
        message: "Both Hindi and English titles (at least 3 characters) are required.",
      });
      return;
    }
    setReviewOpen(true);
  };

  const handleSaveConfirmed = async () => {
    setReviewOpen(false);
    const today = "2026-12-10";
    if (isLiveSupabase) {
      const existing = editingId ? announcements.find((a) => a.id === editingId) : undefined;
      const err = await saveAnnouncementDb(
        {
          id: editingId || "",
          titleHi,
          titleEn,
          summaryHi,
          summaryEn,
          tagHi,
          tagEn,
          status: existing?.status || "draft",
          publishedAt: existing?.publishedAt || null,
          updatedAt: today,
        },
        !editingId
      );
      if (err) {
        showError({ title: "Database Error", message: err });
        return;
      }
      setFormOpen(false);
      showSuccess({
        type: editingId ? "update" : "create",
        message: editingId ? "Announcement updated in Supabase." : "Draft announcement saved to Supabase.",
      });
      return;
    }

    if (editingId) {
      setAnnouncements((prev) =>
        prev.map((a) =>
          a.id === editingId
            ? { ...a, titleHi, titleEn, summaryHi, summaryEn, tagHi, tagEn, updatedAt: today }
            : a
        )
      );
      recordDemoAudit("UPDATE", "announcements", editingId, `Updated announcement: ${titleEn}`);
      showSuccess({ type: "update", message: "Announcement updated in local demonstration store." });
    } else {
      const id = `ann-demo-${Date.now().toString().slice(-4)}`;
      const created: AnnouncementItem = {
        id,
        titleHi,
        titleEn,
        summaryHi,
        summaryEn,
        tagHi,
        tagEn,
        status: "draft",
        publishedAt: null,
        updatedAt: today,
      };
      setAnnouncements((prev) => [created, ...prev]);
      recordDemoAudit("CREATE", "announcements", id, `Created draft announcement: ${titleEn}`);
      showSuccess({ type: "create", message: "Draft announcement created locally." });
    }
    setFormOpen(false);
  };

  const handleTogglePublish = async () => {
    if (!publishTarget) return;
    const nextStatus: PublishStatus =
      publishTarget.status === "published" ? "archived" : "published";
    if (isLiveSupabase) {
      const err = await saveAnnouncementDb(
        { ...publishTarget, status: nextStatus },
        false
      );
      if (err) {
        showError({ title: "Database Error", message: err });
        return;
      }
      setPublishTarget(null);
      showSuccess({
        type: nextStatus === "published" ? "publish" : "archive",
        message: `Announcement status updated to ${nextStatus} in Supabase.`,
      });
      return;
    }
    setAnnouncements((prev) =>
      prev.map((a) =>
        a.id === publishTarget.id
          ? {
              ...a,
              status: nextStatus,
              publishedAt: nextStatus === "published" ? "2026-12-10" : a.publishedAt,
              updatedAt: "2026-12-10",
            }
          : a
      )
    );
    recordDemoAudit(
      nextStatus === "published" ? "PUBLISH" : "ARCHIVE",
      "announcements",
      publishTarget.id,
      `${nextStatus === "published" ? "Published" : "Archived"} announcement: ${publishTarget.titleEn}`
    );
    setPublishTarget(null);
    showSuccess({
      type: nextStatus === "published" ? "publish" : "archive",
      message: `Announcement status updated to ${nextStatus} (Demo).`,
    });
  };

  return (
    <AdminShell title="Announcements Management" breadcrumb="Public Content / Announcements">
      <div className="space-y-4">
        {/* Flat Integrated Toolbar */}
        <div className="flex flex-wrap items-center justify-between gap-2.5 pb-1">
          <div className="flex flex-wrap items-center gap-2.5 flex-1 min-w-[220px]">
            <div className="relative flex-1 min-w-[190px] max-w-xs">
              <Search className="w-4 h-4 text-rpp-muted absolute left-3 top-1/2 -translate-y-1/2" />
              <input
                type="text"
                value={query}
                onChange={(e) => {
                  setQuery(e.target.value);
                  setPage(1);
                }}
                placeholder="Search Hindi / English title..."
                className="w-full h-9 rounded-md border border-rpp-border bg-white pl-9 pr-3 text-xs focus:outline-none focus:border-rpp-green"
              />
            </div>
            <StatusFilterDropdown
              value={statusFilter}
              onChange={(v) => {
                setStatusFilter(v);
                setPage(1);
              }}
            />
            <DateFilterDropdown
              value={dateFilter}
              onChange={(v) => {
                setDateFilter(v);
                setPage(1);
              }}
            />
            <span className="text-[11px] font-semibold text-rpp-muted px-1">
              {filtered.length} {filtered.length === 1 ? "result" : "results"}
            </span>
          </div>

          <button
            type="button"
            onClick={openCreate}
            className="h-9 inline-flex items-center gap-1.5 px-4 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-xs font-bold text-white transition-colors"
          >
            <Plus className="w-4 h-4" />
            New Announcement
          </button>
        </div>

        {/* Desktop Table + Mobile Stacked Cards */}
        <div className="bg-white rounded border border-rpp-border overflow-hidden">
          {paged.length === 0 ? (
            <EmptyState
              title="No matching announcements"
              description="Try clearing search filters or create a new bilingual announcement."
              actionLabel="Create Announcement"
              onAction={openCreate}
            />
          ) : (
            <>
              {/* Mobile Cards (< 768px) */}
              <div className="md:hidden divide-y divide-rpp-border-light">
                {paged.map((item) => (
                  <div key={item.id} className="p-4 space-y-2.5">
                    <div className="flex items-start justify-between gap-2">
                      <StatusBadge
                        label={item.status.toUpperCase()}
                        tone={
                          item.status === "published"
                            ? "green"
                            : item.status === "draft"
                              ? "amber"
                              : "neutral"
                        }
                      />
                      <span className="text-[11px] font-mono text-rpp-muted">{item.updatedAt}</span>
                    </div>
                    <div>
                      <div className="text-xs font-bold text-rpp-text">{item.titleEn}</div>
                      <div className="text-[11px] text-rpp-muted mt-0.5">{item.titleHi}</div>
                    </div>
                    <div className="flex items-center justify-between pt-1">
                      <span className="text-[11px] font-semibold text-rpp-muted">{item.tagEn}</span>
                      <div className="inline-flex items-center gap-1.5">
                        <button
                          type="button"
                          onClick={() => openEdit(item)}
                          className="p-1.5 rounded-lg border border-rpp-border-light text-rpp-text"
                          aria-label="Edit"
                        >
                          <Edit3 className="w-3.5 h-3.5" />
                        </button>
                        <button
                          type="button"
                          onClick={() => setPublishTarget(item)}
                          className="p-1.5 rounded-lg border border-rpp-border-light text-rpp-green"
                          aria-label={item.status === "published" ? "Archive" : "Publish"}
                        >
                          <Globe className="w-3.5 h-3.5" />
                        </button>
                        <button
                          type="button"
                          onClick={() => setDeleteTarget(item)}
                          className="p-1.5 rounded-lg border border-rpp-border-light text-rpp-red"
                          aria-label="Delete"
                        >
                          <Trash2 className="w-3.5 h-3.5" />
                        </button>
                      </div>
                    </div>
                  </div>
                ))}
              </div>

              {/* Desktop Table (>= 768px) */}
              <div className="hidden md:block overflow-x-auto">
                <table className="w-full text-left border-collapse">
                  <thead>
                    <tr className="border-b border-rpp-border bg-slate-50 text-[11px] font-bold uppercase tracking-wider text-rpp-muted">
                      <th className="py-3 px-4">Title (EN / HI)</th>
                      <th className="py-3 px-4">Tag</th>
                      <th className="py-3 px-4">Status</th>
                      <th className="py-3 px-4">Updated</th>
                      <th className="py-3 px-4 text-right">Actions</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-rpp-border-light text-xs">
                    {paged.map((item) => (
                      <tr key={item.id} className="hover:bg-slate-50/80 transition-colors">
                        <td className="py-3 px-4 max-w-md">
                          <div className="font-bold text-rpp-text">{item.titleEn}</div>
                          <div className="text-[11px] text-rpp-muted mt-0.5">{item.titleHi}</div>
                        </td>
                        <td className="py-3 px-4 whitespace-nowrap font-semibold text-rpp-muted">
                          {item.tagEn}
                        </td>
                        <td className="py-3 px-4">
                          <StatusBadge
                            label={item.status.toUpperCase()}
                            tone={
                              item.status === "published"
                                ? "green"
                                : item.status === "draft"
                                  ? "amber"
                                  : "neutral"
                            }
                          />
                        </td>
                        <td className="py-3 px-4 whitespace-nowrap font-mono text-[11px] text-rpp-muted">
                          {item.updatedAt}
                        </td>
                        <td className="py-3 px-4 text-right whitespace-nowrap">
                          <div className="inline-flex items-center gap-1.5">
                            <button
                              type="button"
                              onClick={() => openEdit(item)}
                              className="p-1.5 rounded-lg border border-rpp-border-light hover:bg-slate-100 text-rpp-text"
                              title="Edit"
                            >
                              <Edit3 className="w-3.5 h-3.5" />
                            </button>
                            <button
                              type="button"
                              onClick={() => setPublishTarget(item)}
                              className="p-1.5 rounded-lg border border-rpp-border-light hover:bg-rpp-green-soft text-rpp-green"
                              title={item.status === "published" ? "Archive" : "Publish"}
                            >
                              <Globe className="w-3.5 h-3.5" />
                            </button>
                            <button
                              type="button"
                              onClick={() => setDeleteTarget(item)}
                              className="p-1.5 rounded-lg border border-rpp-border-light hover:bg-rpp-red-soft text-rpp-red"
                              title="Delete"
                            >
                              <Trash2 className="w-3.5 h-3.5" />
                            </button>
                          </div>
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

      {/* Create / Edit Modal */}
      <AccessibleModalFrame open={formOpen} onClose={() => setFormOpen(false)} maxWidthClass="max-w-xl">
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <h3 className="text-sm font-bold text-rpp-text">
            {editingId ? "Edit Announcement" : "Create Bilingual Announcement"}
          </h3>
          <button type="button" onClick={() => setFormOpen(false)} aria-label="Close" className="p-1.5 rounded-lg hover:bg-slate-100">
            <X className="w-4 h-4" />
          </button>
        </div>
        <form onSubmit={handleValidateAndReview} className="p-5 space-y-3.5">
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-semibold mb-1">Title (English) *</label>
              <input
                type="text"
                value={titleEn}
                onChange={(e) => setTitleEn(e.target.value)}
                className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs"
              />
            </div>
            <div>
              <label className="block text-xs font-semibold mb-1">शीर्षक (हिन्दी) *</label>
              <input
                type="text"
                value={titleHi}
                onChange={(e) => setTitleHi(e.target.value)}
                className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs"
              />
            </div>
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-semibold mb-1">Tag (EN)</label>
              <input
                type="text"
                value={tagEn}
                onChange={(e) => setTagEn(e.target.value)}
                className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs"
              />
            </div>
            <div>
              <label className="block text-xs font-semibold mb-1">टैग (HI)</label>
              <input
                type="text"
                value={tagHi}
                onChange={(e) => setTagHi(e.target.value)}
                className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs"
              />
            </div>
          </div>
          <div>
            <label className="block text-xs font-semibold mb-1">Summary (English)</label>
            <textarea
              rows={2}
              value={summaryEn}
              onChange={(e) => setSummaryEn(e.target.value)}
              className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold mb-1">सारांश (हिन्दी)</label>
            <textarea
              rows={2}
              value={summaryHi}
              onChange={(e) => setSummaryHi(e.target.value)}
              className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs"
            />
          </div>
          <div className="pt-2 flex justify-end gap-2">
            <button type="button" onClick={() => setFormOpen(false)} className="px-4 py-2 rounded-lg border border-rpp-border text-xs font-semibold">
              Cancel
            </button>
            <button type="submit" className="px-4 py-2 rounded-lg bg-rpp-green text-white text-xs font-bold">
              Review & Save
            </button>
          </div>
        </form>
      </AccessibleModalFrame>

      <ReviewBeforeSubmitModal
        open={reviewOpen}
        title="Review Announcement Before Saving"
        fields={[
          { label: "Title (EN)", value: titleEn },
          { label: "Title (HI)", value: titleHi },
          { label: "Tag", value: `${tagEn} / ${tagHi}` },
          { label: "Summary (EN)", value: summaryEn },
        ]}
        onReviewEdit={() => setReviewOpen(false)}
        onConfirm={handleSaveConfirmed}
      />

      <PublishConfirmationModal
        open={Boolean(publishTarget)}
        title={publishTarget?.status === "published" ? "Archive Announcement?" : "Publish Announcement?"}
        consequence={
          publishTarget?.status === "published"
            ? "Archiving removes this announcement from public mobile/web feeds."
            : "Publishing makes this bilingual announcement visible on public feeds once backend is connected."
        }
        confirmLabel={publishTarget?.status === "published" ? "Archive" : "Publish"}
        onCancel={() => setPublishTarget(null)}
        onConfirm={handleTogglePublish}
      />

      <DeleteConfirmationModal
        open={Boolean(deleteTarget)}
        title="Delete Announcement"
        entityName={deleteTarget?.titleEn || ""}
        onCancel={() => setDeleteTarget(null)}
        onConfirm={async (reason) => {
          if (!deleteTarget) return;
          if (isLiveSupabase) {
            const err = await deleteAnnouncementDb(deleteTarget.id);
            if (err) {
              showError({ title: "Delete Blocked", message: err });
              return;
            }
            setDeleteTarget(null);
            showSuccess({ type: "delete", message: "Announcement deleted from Supabase." });
            return;
          }
          setAnnouncements((prev) => prev.filter((a) => a.id !== deleteTarget.id));
          recordDemoAudit("DELETE", "announcements", deleteTarget.id, `Deleted announcement (${reason})`);
          setDeleteTarget(null);
          showSuccess({ type: "delete", message: "Announcement removed from local demo state." });
        }}
      />
    </AdminShell>
  );
}
