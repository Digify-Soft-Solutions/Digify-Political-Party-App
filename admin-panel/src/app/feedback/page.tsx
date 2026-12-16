"use client";

import React, { useMemo, useState } from "react";
import {
  Bot,
  CheckCircle2,
  MessageSquareText,
  RotateCcw,
  Search,
  Send,
  Settings2,
  X,
} from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { EmptyState, StatusBadge } from "@/components/common/UiPrimitives";
import { BaseDropdown } from "@/components/dropdowns/BaseDropdown";
import { AccessibleModalFrame } from "@/components/modals/CentralConfirmationModal";
import { PublishConfirmationModal } from "@/components/modals/WorkflowModals";
import { useAdminData } from "@/contexts/AdminDataContext";
import { useConfirmationModal } from "@/contexts/ConfirmationModalContext";
import { usePhase1Demo } from "@/contexts/Phase1DemoContext";
import { FeedbackCategory, FeedbackItem, FeedbackStatus } from "@/types/phase1Demo";

const CATEGORY_LABELS: Record<FeedbackCategory, string> = {
  general: "General Feedback",
  suggestion: "Suggestions",
  membership: "Membership Issues",
  application: "Application Issues",
  organization: "Organizational Issues",
  other: "Other",
};

const STATUS_LABELS: Record<FeedbackStatus, string> = {
  new: "New",
  under_review: "Under Review",
  replied: "Replied",
  resolved: "Resolved",
};

export default function FeedbackPage() {
  const { sessionUser } = useAdminData();
  const {
    feedbackItems,
    autoAckMessage,
    saveAutoAckMessage,
    replyToFeedback,
    updateFeedbackStatus,
    liveLoading,
    feedbackError,
  } = usePhase1Demo();
  const { showSuccess, showError } = useConfirmationModal();

  const [query, setQuery] = useState("");
  const [categoryFilter, setCategoryFilter] = useState<"all" | FeedbackCategory>("all");
  const [statusFilter, setStatusFilter] = useState<"all" | FeedbackStatus>("all");
  const [dateFilter, setDateFilter] = useState<"all" | "today" | "7d" | "30d">("all");

  const [selected, setSelected] = useState<FeedbackItem | null>(null);
  const [replyText, setReplyText] = useState("");
  const [reviewReplyOpen, setReviewReplyOpen] = useState(false);

  const [autoReplyOpen, setAutoReplyOpen] = useState(false);
  const [autoDraft, setAutoDraft] = useState(autoAckMessage);

  const activeItem = useMemo(
    () => (selected ? feedbackItems.find((f) => f.id === selected.id) || selected : null),
    [selected, feedbackItems]
  );

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    const todayStr = new Date().toISOString().slice(0, 10);
    return feedbackItems.filter((item) => {
      if (categoryFilter !== "all" && item.category !== categoryFilter) return false;
      if (statusFilter !== "all" && item.status !== statusFilter) return false;
      if (dateFilter === "today" && !item.createdAt.startsWith(todayStr)) return false;
      if (!q) return true;
      return (
        item.subject.toLowerCase().includes(q) ||
        item.message.toLowerCase().includes(q) ||
        item.senderName.toLowerCase().includes(q) ||
        item.senderContact.toLowerCase().includes(q)
      );
    });
  }, [feedbackItems, query, categoryFilter, statusFilter, dateFilter]);

  const handleOpenReplyReview = (e: React.FormEvent) => {
    e.preventDefault();
    if (!activeItem) return;
    if (replyText.trim().length < 3) {
      showError({
        title: "Reply Required",
        message: "Please enter a reply message (at least 3 characters).",
      });
      return;
    }
    setReviewReplyOpen(true);
  };

  const handleConfirmReply = async () => {
    if (!activeItem) return;
    const err = await replyToFeedback(
      activeItem.id,
      sessionUser?.fullName || "Administrator",
      replyText.trim()
    );
    if (err) {
      showError({ title: "Reply Failed", message: err });
      return;
    }
    setReplyText("");
    setReviewReplyOpen(false);
    showSuccess({
      type: "update",
      message: "Reply saved and status updated.",
    });
  };

  return (
    <AdminShell title="Feedback Received" breadcrumb="Administration / Feedback Received">
      <div className="space-y-4">
        {feedbackError ? (
          <div className="rounded border border-red-300 bg-red-50 px-3 py-2 text-xs text-red-800">
            <strong>Database error:</strong> {feedbackError}
          </div>
        ) : null}
        {liveLoading ? (
          <div className="rounded border border-rpp-border bg-slate-50 px-3 py-2 text-xs text-rpp-muted">
            Loading feedback from database...
          </div>
        ) : null}
        {/* Header & Auto-Acknowledgement Config */}
        <div className="flex flex-wrap items-center justify-between gap-3 pb-3 border-b border-rpp-border-light">
          <div>
            <div className="flex flex-wrap items-center gap-2">
              <h2 className="text-sm font-bold text-[#0F172A] flex items-center gap-2">
                <span className="w-1 h-4 rounded-full bg-[#D97706]" />
                Member & Citizen Feedback Inbox
              </h2>
              <StatusBadge label="Feedback Inbox" tone="amber" />
            </div>
            <p className="text-xs text-rpp-muted mt-0.5">
              Review member feedback, send official replies, and configure the automated acknowledgement message.
            </p>
          </div>
          <button
            type="button"
            onClick={() => {
              setAutoDraft(autoAckMessage);
              setAutoReplyOpen(true);
            }}
            className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-md border border-rpp-border bg-white hover:bg-slate-50 text-xs font-bold text-rpp-text"
          >
            <Settings2 className="w-4 h-4 text-rpp-green" />
            Automated Acknowledgement
          </button>
        </div>

        {/* Search & Filters */}
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-12 gap-2.5">
          <div className="lg:col-span-5 relative">
            <Search className="w-4 h-4 text-rpp-muted absolute left-3 top-1/2 -translate-y-1/2" />
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Search subject, message, sender..."
              className="w-full h-9 rounded-md border border-rpp-border bg-white pl-9 pr-3 text-xs focus:outline-none focus:border-rpp-green"
            />
          </div>
          <div className="lg:col-span-3">
            <BaseDropdown<"all" | FeedbackCategory>
              ariaLabel="Filter by category"
              value={categoryFilter}
              onChange={setCategoryFilter}
              options={[
                { value: "all", label: "All Categories" },
                ...Object.entries(CATEGORY_LABELS).map(([k, v]) => ({
                  value: k as FeedbackCategory,
                  label: v,
                })),
              ]}
            />
          </div>
          <div className="lg:col-span-2">
            <BaseDropdown<"all" | FeedbackStatus>
              ariaLabel="Filter by status"
              value={statusFilter}
              onChange={setStatusFilter}
              options={[
                { value: "all", label: "All Statuses" },
                { value: "new", label: "New" },
                { value: "under_review", label: "Under Review" },
                { value: "replied", label: "Replied" },
                { value: "resolved", label: "Resolved" },
              ]}
            />
          </div>
          <div className="lg:col-span-2">
            <BaseDropdown<"all" | "today" | "7d" | "30d">
              ariaLabel="Filter by date"
              value={dateFilter}
              onChange={setDateFilter}
              options={[
                { value: "all", label: "All Dates" },
                { value: "today", label: "Today" },
                { value: "7d", label: "Last 7 Days" },
                { value: "30d", label: "Last 30 Days" },
              ]}
            />
          </div>
        </div>

        {/* Inbox Table & Mobile Cards */}
        <div className="bg-white rounded border border-rpp-border overflow-hidden">
          {filtered.length === 0 ? (
            <EmptyState
              title="No feedback matches your filters"
              description="Adjust your search, category, or status filters."
            />
          ) : (
            <>
              <div className="md:hidden divide-y divide-rpp-border-light">
                {filtered.map((fb) => (
                  <div key={fb.id} className="p-4 space-y-2">
                    <div className="flex items-start justify-between gap-2">
                      <div className="min-w-0">
                        <div className="text-xs font-bold text-rpp-text">{fb.subject}</div>
                        <div className="text-[11px] text-rpp-muted">
                          {fb.senderName} • {CATEGORY_LABELS[fb.category]}
                        </div>
                      </div>
                      <StatusBadge
                        label={STATUS_LABELS[fb.status]}
                        tone={
                          fb.status === "new"
                            ? "green"
                            : fb.status === "under_review"
                              ? "amber"
                              : "neutral"
                        }
                      />
                    </div>
                    <button
                      type="button"
                      onClick={() => {
                        setSelected(fb);
                        setReplyText("");
                      }}
                      className="inline-flex items-center gap-1 px-3 py-1.5 rounded border border-rpp-border text-[11px] font-bold text-rpp-green hover:bg-rpp-green-soft"
                    >
                      <MessageSquareText className="w-3.5 h-3.5" />
                      Open & Reply
                    </button>
                  </div>
                ))}
              </div>

              <div className="hidden md:block overflow-x-auto">
                <table className="w-full text-left border-collapse">
                  <thead>
                    <tr className="border-b border-rpp-border bg-slate-50 text-[11px] font-bold uppercase tracking-wider text-rpp-muted">
                      <th className="py-3 px-4">Subject & Sender</th>
                      <th className="py-3 px-4">Category</th>
                      <th className="py-3 px-4">Status</th>
                      <th className="py-3 px-4">Received</th>
                      <th className="py-3 px-4 text-right">Action</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-rpp-border-light text-xs">
                    {filtered.map((fb) => (
                      <tr key={fb.id} className="hover:bg-slate-50/80 transition-colors">
                        <td className="py-3 px-4 max-w-md">
                          <div className="font-bold text-rpp-text truncate">{fb.subject}</div>
                          <div className="text-[11px] text-rpp-muted truncate">
                            {fb.senderName} ({fb.senderContact})
                          </div>
                        </td>
                        <td className="py-3 px-4 whitespace-nowrap text-rpp-text">
                          {CATEGORY_LABELS[fb.category]}
                        </td>
                        <td className="py-3 px-4 whitespace-nowrap">
                          <StatusBadge
                            label={STATUS_LABELS[fb.status]}
                            tone={
                              fb.status === "new"
                                ? "green"
                                : fb.status === "under_review"
                                  ? "amber"
                                  : "neutral"
                            }
                          />
                        </td>
                        <td className="py-3 px-4 whitespace-nowrap text-rpp-muted">
                          {fb.createdAt}
                        </td>
                        <td className="py-3 px-4 text-right whitespace-nowrap">
                          <button
                            type="button"
                            onClick={() => {
                              setSelected(fb);
                              setReplyText("");
                            }}
                            className="inline-flex items-center gap-1 px-3 py-1.5 rounded border border-rpp-border text-[11px] font-bold text-rpp-green hover:bg-rpp-green-soft"
                          >
                            <MessageSquareText className="w-3.5 h-3.5" />
                            View & Reply
                          </button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </>
          )}
        </div>
      </div>

      {/* Feedback Detail & Reply Modal */}
      <AccessibleModalFrame
        open={Boolean(activeItem)}
        onClose={() => setSelected(null)}
        maxWidthClass="max-w-2xl"
      >
        {activeItem && (
          <>
            <div className="px-5 py-4 border-b border-rpp-border-light flex items-start justify-between gap-3">
              <div>
                <div className="flex flex-wrap items-center gap-2">
                  <h3 className="text-sm font-bold text-rpp-text">{activeItem.subject}</h3>
                  <StatusBadge label={STATUS_LABELS[activeItem.status]} tone="green" />
                </div>
                <p className="text-[11px] text-rpp-muted mt-0.5">
                  {activeItem.senderName} • {activeItem.senderContact} •{" "}
                  {CATEGORY_LABELS[activeItem.category]}
                </p>
              </div>
              <button
                type="button"
                onClick={() => setSelected(null)}
                aria-label="Close"
                className="p-1.5 rounded-lg hover:bg-slate-100"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            <div className="p-5 space-y-4 text-xs max-h-[75vh] overflow-y-auto">
              <div className="rounded-md border border-rpp-border-light bg-slate-50 p-3.5 space-y-1">
                <div className="text-[11px] font-bold text-rpp-muted">
                  Original Submission ({activeItem.createdAt})
                </div>
                <p className="text-rpp-text leading-relaxed">{activeItem.message}</p>
              </div>

              {/* Reply History */}
              <div className="space-y-2">
                <div className="text-xs font-bold text-rpp-text">
                  Reply & Acknowledgement History ({activeItem.replies.length})
                </div>
                {activeItem.replies.map((rep) => (
                  <div
                    key={rep.id}
                    className={`rounded-md border p-3 space-y-1 ${
                      rep.isAutomated
                        ? "border-emerald-200 bg-rpp-green-soft/60"
                        : "border-rpp-border bg-white"
                    }`}
                  >
                    <div className="flex items-center justify-between gap-2 text-[11px]">
                      <span className="font-bold text-rpp-text inline-flex items-center gap-1">
                        {rep.isAutomated && <Bot className="w-3.5 h-3.5 text-rpp-green" />}
                        {rep.authorName}
                      </span>
                      <span className="text-rpp-muted">{rep.createdAt}</span>
                    </div>
                    <p className="text-rpp-text leading-relaxed">{rep.message}</p>
                  </div>
                ))}
              </div>

              {/* Manual Reply Composer */}
              <form onSubmit={handleOpenReplyReview} className="space-y-2.5 pt-2 border-t border-rpp-border-light">
                <label className="block font-bold text-rpp-text">Compose Administrative Reply</label>
                <textarea
                  rows={3}
                  value={replyText}
                  onChange={(e) => setReplyText(e.target.value)}
                  placeholder="Write your response to this feedback..."
                  className="w-full rounded-md border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-green"
                />
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div className="flex items-center gap-2">
                    {activeItem.status !== "resolved" ? (
                      <button
                        type="button"
                        onClick={async () => {
                          const err = await updateFeedbackStatus(activeItem.id, "resolved");
                          if (err) {
                            showError({ title: "Update Failed", message: err });
                            return;
                          }
                          showSuccess({
                            type: "update",
                            message: "Feedback marked as resolved.",
                          });
                        }}
                        className="inline-flex items-center gap-1 px-3 py-1.5 rounded border border-rpp-border text-[11px] font-semibold text-rpp-text hover:bg-slate-50"
                      >
                        <CheckCircle2 className="w-3.5 h-3.5 text-rpp-green" />
                        Mark Resolved
                      </button>
                    ) : (
                      <button
                        type="button"
                        onClick={async () => {
                          const err = await updateFeedbackStatus(activeItem.id, "under_review");
                          if (err) {
                            showError({ title: "Update Failed", message: err });
                            return;
                          }
                          showSuccess({
                            type: "update",
                            message: "Feedback reopened for review.",
                          });
                        }}
                        className="inline-flex items-center gap-1 px-3 py-1.5 rounded border border-rpp-border text-[11px] font-semibold text-rpp-text hover:bg-slate-50"
                      >
                        <RotateCcw className="w-3.5 h-3.5 text-amber-700" />
                        Reopen Feedback
                      </button>
                    )}
                  </div>
                  <button
                    type="submit"
                    className="inline-flex items-center gap-1.5 px-4 py-2 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-white text-xs font-bold"
                  >
                    <Send className="w-3.5 h-3.5" />
                    Review & Send Reply
                  </button>
                </div>
              </form>
            </div>
          </>
        )}
      </AccessibleModalFrame>

      {/* Review Reply Confirmation Modal */}
      <PublishConfirmationModal
        open={reviewReplyOpen}
        title="Review Administrative Reply"
        consequence={`Send reply to ${activeItem?.senderName || "sender"}: "${replyText.trim()}".`}
        confirmLabel="Confirm & Record Reply"
        onCancel={() => setReviewReplyOpen(false)}
        onConfirm={handleConfirmReply}
      />

      {/* Automated Acknowledgement Settings Modal */}
      <AccessibleModalFrame
        open={autoReplyOpen}
        onClose={() => setAutoReplyOpen(false)}
        maxWidthClass="max-w-lg"
      >
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <h3 className="text-sm font-bold text-rpp-text">
            Automated Acknowledgement Message
          </h3>
          <button
            type="button"
            onClick={() => setAutoReplyOpen(false)}
            aria-label="Close"
            className="p-1.5 rounded-lg hover:bg-slate-100"
          >
            <X className="w-4 h-4" />
          </button>
        </div>
        <div className="p-5 space-y-3 text-xs">
          <p className="text-rpp-muted leading-relaxed">
            This message is automatically shown as an instant acknowledgement whenever feedback is submitted in the Mobile App.
          </p>
          <textarea
            rows={4}
            value={autoDraft}
            onChange={(e) => setAutoDraft(e.target.value)}
            className="w-full rounded-md border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-green"
          />
          <div className="flex justify-end gap-2 pt-1">
            <button
              type="button"
              onClick={() => setAutoReplyOpen(false)}
              className="px-4 py-2 rounded-md border border-rpp-border text-xs font-semibold"
            >
              Cancel
            </button>
            <button
              type="button"
              onClick={async () => {
                if (autoDraft.trim().length < 10) {
                  showError({
                    title: "Validation Error",
                    message: "Automated acknowledgement must be at least 10 characters.",
                  });
                  return;
                }
                const err = await saveAutoAckMessage(autoDraft.trim());
                if (err) {
                  showError({ title: "Save Failed", message: err });
                  return;
                }
                setAutoReplyOpen(false);
                showSuccess({
                  type: "settings",
                  message: "Automated acknowledgement template saved.",
                });
              }}
              className="px-4 py-2 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-white text-xs font-bold"
            >
              Save Template
            </button>
          </div>
        </div>
      </AccessibleModalFrame>
    </AdminShell>
  );
}

