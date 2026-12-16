"use client";

import React, { useState } from "react";
import Image from "next/image";
import {
  Building2,
  CheckCircle2,
  Edit3,
  Eye,
  Inbox,
  MapPin,
  Plus,
  RotateCcw,
  UserCheck,
  X,
  XCircle,
} from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { EmptyState, StatusBadge } from "@/components/common/UiPrimitives";
import { BaseDropdown } from "@/components/dropdowns/BaseDropdown";
import { AccessibleModalFrame } from "@/components/modals/CentralConfirmationModal";
import { PublishConfirmationModal } from "@/components/modals/WorkflowModals";
import { useAdminData } from "@/contexts/AdminDataContext";
import { useConfirmationModal } from "@/contexts/ConfirmationModalContext";
import { usePhase1Demo } from "@/contexts/Phase1DemoContext";
import { CONFIGURABLE_HIERARCHY_LEVELS } from "@/data/phase1DemoRepository";
import {
  DemoLeadershipRecord,
  DemoOfficeRecord,
  HierarchyLevelKey,
  MobileApprovalSubmission,
  OfficeType,
} from "@/types/phase1Demo";

export default function LeadershipPage() {
  const { settings } = useAdminData();
  const {
    demoLeadership,
    saveLeadership,
    toggleLeadershipPublish,
    demoOffices,
    saveOffice,
    submissions,
    reviewSubmission,
    liveLoading,
    leadershipError,
    officesError,
    submissionsError,
  } = usePhase1Demo();
  const { showSuccess, showError } = useConfirmationModal();

  const [activeTab, setActiveTab] = useState<"leadership" | "offices" | "submissions">("leadership");

  // Leadership Create / Edit / View
  const [ldrModalOpen, setLdrModalOpen] = useState(false);
  const [editingLdr, setEditingLdr] = useState<DemoLeadershipRecord | null>(null);
  const [viewingLdr, setViewingLdr] = useState<DemoLeadershipRecord | null>(null);
  const [lDesignationEn, setLDesignationEn] = useState("");
  const [lDesignationHi, setLDesignationHi] = useState("");
  const [lHolderEn, setLHolderEn] = useState("");
  const [lHolderHi, setLHolderHi] = useState("");
  const [lLevel, setLLevel] = useState<HierarchyLevelKey>("state");
  const [lGeo, setLGeo] = useState("");
  const [lStatus, setLStatus] = useState<"confirmed" | "vacant">("confirmed");
  const [lOrder, setLOrder] = useState("1");
  const [lPublished, setLPublished] = useState<"published" | "draft">("draft");
  const [lPortrait, setLPortrait] = useState("");
  const [confirmPublishLdr, setConfirmPublishLdr] = useState<DemoLeadershipRecord | null>(null);

  // Office Create / Edit / View
  const [officeModalOpen, setOfficeModalOpen] = useState(false);
  const [editingOffice, setEditingOffice] = useState<DemoOfficeRecord | null>(null);
  const [viewingOffice, setViewingOffice] = useState<DemoOfficeRecord | null>(null);
  const [oName, setOName] = useState("");
  const [oType, setOType] = useState<OfficeType>("State Office");
  const [oLevel, setOLevel] = useState<HierarchyLevelKey>("state");
  const [oState, setOState] = useState("Uttar Pradesh");
  const [oGeo, setOGeo] = useState("");
  const [oAddress, setOAddress] = useState("");
  const [oContact, setOContact] = useState("");
  const [oStatus, setOStatus] = useState<"active" | "inactive">("active");

  // Submission Review
  const [reviewingSub, setReviewingSub] = useState<MobileApprovalSubmission | null>(null);
  const [reviewDecision, setReviewDecision] = useState<"approved" | "returned" | "rejected">("approved");
  const [reviewNote, setReviewNote] = useState("");

  const pendingCount = submissions.filter((s) => s.status === "pending").length;

  const openCreateLeadership = () => {
    setEditingLdr(null);
    setLDesignationEn("");
    setLDesignationHi("");
    setLHolderEn("");
    setLHolderHi("");
    setLLevel("state");
    setLGeo("");
    setLStatus("confirmed");
    setLOrder(String(demoLeadership.length + 1));
    setLPublished("draft");
    setLPortrait("");
    setLdrModalOpen(true);
  };

  const openEditLeadership = (rec: DemoLeadershipRecord) => {
    setEditingLdr(rec);
    setLDesignationEn(rec.designationEn);
    setLDesignationHi(rec.designationHi);
    setLHolderEn(rec.holderNameEn);
    setLHolderHi(rec.holderNameHi);
    setLLevel(rec.level);
    setLGeo(rec.geoAssignment);
    setLStatus(rec.appointmentStatus);
    setLOrder(String(rec.sortOrder));
    setLPublished(rec.isPublished ? "published" : "draft");
    setLPortrait(rec.portraitUrl);
    setLdrModalOpen(true);
  };

  const handleSaveLeadership = async (e: React.FormEvent) => {
    e.preventDefault();
    if (lDesignationEn.trim().length < 2) {
      showError({ title: "Validation Error", message: "Designation (English) is required." });
      return;
    }
    const today = new Date().toISOString().slice(0, 10);
    const payload = {
      designationEn: lDesignationEn.trim(),
      designationHi: lDesignationHi.trim() || lDesignationEn.trim(),
      holderNameEn: lHolderEn.trim() || "To be appointed",
      holderNameHi: lHolderHi.trim() || "नियुक्ति लंबित",
      portraitUrl: lPortrait.trim(),
      level: lLevel,
      geoAssignment: lGeo.trim() || "National",
      appointmentStatus: lStatus,
      sortOrder: Math.max(1, Number(lOrder) || 1),
      isPublished: lPublished === "published",
      updatedAt: today,
    };

    if (editingLdr) {
      const err = await saveLeadership({ ...editingLdr, ...payload }, false);
      if (err) {
        showError({ title: "Update Failed", message: err });
        return;
      }
      setLdrModalOpen(false);
      showSuccess({
        type: "update",
        message: "Leadership record updated.",
      });
      return;
    }

    const err = await saveLeadership(
      { ...payload, id: "", source: "admin" },
      true
    );
    if (err) {
      showError({ title: "Create Failed", message: err });
      return;
    }
    setLdrModalOpen(false);
    showSuccess({
      type: "create",
      message: "Leadership record created.",
    });
  };

  const openCreateOffice = () => {
    setEditingOffice(null);
    setOName("");
    setOType("State Office");
    setOLevel("state");
    setOState("Uttar Pradesh");
    setOGeo("");
    setOAddress("");
    setOContact("");
    setOStatus("active");
    setOfficeModalOpen(true);
  };

  const openEditOffice = (off: DemoOfficeRecord) => {
    setEditingOffice(off);
    setOName(off.officeName);
    setOType(off.officeType);
    setOLevel(off.level);
    setOState(off.stateName);
    setOGeo(off.geoAssignment);
    setOAddress(off.address);
    setOContact(off.contactInfo);
    setOStatus(off.status);
    setOfficeModalOpen(true);
  };

  const handleSaveOffice = async (e: React.FormEvent) => {
    e.preventDefault();
    if (oName.trim().length < 3 || oAddress.trim().length < 5) {
      showError({
        title: "Validation Error",
        message: "Office name and address are required.",
      });
      return;
    }
    const today = new Date().toISOString().slice(0, 10);
    const payload = {
      officeName: oName.trim(),
      officeType: oType,
      level: oLevel,
      stateName: oState.trim(),
      geoAssignment: oGeo.trim() || oState.trim(),
      address: oAddress.trim(),
      contactInfo: oContact.trim() || "Pending",
      status: oStatus,
      updatedAt: today,
    };

    if (editingOffice) {
      const err = await saveOffice({ ...editingOffice, ...payload }, false);
      if (err) {
        showError({ title: "Update Failed", message: err });
        return;
      }
      setOfficeModalOpen(false);
      showSuccess({ type: "update", message: "Office record updated." });
      return;
    }

    const err = await saveOffice(
      { ...payload, id: "", source: "admin" },
      true
    );
    if (err) {
      showError({ title: "Create Failed", message: err });
      return;
    }
    setOfficeModalOpen(false);
    showSuccess({ type: "create", message: "Office record created." });
  };

  return (
    <AdminShell title="Leadership & Office Directory" breadcrumb="Public Content / Leadership & Offices">
      <div className="space-y-5">
        {(leadershipError || officesError || submissionsError) ? (
          <div className="rounded border border-red-300 bg-red-50 px-3 py-2 text-xs text-red-800">
            <strong>Database error:</strong> {leadershipError || officesError || submissionsError}
          </div>
        ) : null}
        {liveLoading ? (
          <div className="rounded border border-rpp-border bg-slate-50 px-3 py-2 text-xs text-rpp-muted">
            Loading leadership, offices &amp; approval submissions...
          </div>
        ) : null}
        {/* Live Settings Offices Banner */}
        <div className="bg-white rounded border border-rpp-border overflow-hidden">
          <div className="px-4 py-2.5 border-b border-rpp-border-light bg-slate-50/70 flex flex-wrap items-center justify-between gap-2">
            <div className="flex items-center gap-2">
              <span className="w-1 h-4 rounded-full bg-[#7C3AED]" />
              <MapPin className="w-4 h-4 text-[#7C3AED]" />
              <h2 className="text-xs font-bold text-[#0F172A]">Official Party Offices (Settings)</h2>
            </div>
            <StatusBadge label="Leadership & Offices Directory" tone="green" />
          </div>
          <div className="grid grid-cols-1 md:grid-cols-3 divide-y md:divide-y-0 md:divide-x divide-rpp-border-light text-xs">
            <div className="p-3.5">
              <div className="font-bold text-rpp-text">National Headquarters</div>
              <div className="text-rpp-muted mt-0.5 leading-relaxed">
                {settings.nationalHqEn || "Not configured"}
              </div>
            </div>
            <div className="p-3.5">
              <div className="font-bold text-rpp-text">Central Office</div>
              <div className="text-rpp-muted mt-0.5 leading-relaxed">
                {settings.centralOfficeEn || "Not configured"}
              </div>
            </div>
            <div className="p-3.5">
              <div className="font-bold text-rpp-text">Registered Office</div>
              <div className="text-rpp-muted mt-0.5 leading-relaxed">
                {settings.registeredOfficeEn || "Not configured"}
              </div>
            </div>
          </div>
        </div>

        {/* Underline Tabs */}
        <div className="border-b border-rpp-border flex flex-wrap items-center justify-between gap-3">
          <div className="flex items-center gap-6 text-xs font-bold">
            <button
              type="button"
              onClick={() => setActiveTab("leadership")}
              className={`pb-2.5 border-b-2 transition-colors ${
                activeTab === "leadership"
                  ? "border-rpp-green text-rpp-green"
                  : "border-transparent text-rpp-muted hover:text-rpp-text"
              }`}
            >
              Leadership Directory ({demoLeadership.length})
            </button>
            <button
              type="button"
              onClick={() => setActiveTab("offices")}
              className={`pb-2.5 border-b-2 transition-colors ${
                activeTab === "offices"
                  ? "border-rpp-green text-rpp-green"
                  : "border-transparent text-rpp-muted hover:text-rpp-text"
              }`}
            >
              Offices Management ({demoOffices.length})
            </button>
            <button
              type="button"
              onClick={() => setActiveTab("submissions")}
              className={`pb-2.5 border-b-2 transition-colors inline-flex items-center gap-1.5 ${
                activeTab === "submissions"
                  ? "border-rpp-green text-rpp-green"
                  : "border-transparent text-rpp-muted hover:text-rpp-text"
              }`}
            >
              Mobile Submissions Review
              {pendingCount > 0 && (
                <span className="px-1.5 py-0.5 rounded-full bg-amber-100 text-amber-800 text-[10px]">
                  {pendingCount}
                </span>
              )}
            </button>
          </div>

          {activeTab === "leadership" && (
            <button
              type="button"
              onClick={openCreateLeadership}
              className="mb-2 inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-xs font-bold text-white"
            >
              <Plus className="w-4 h-4" />
              Create Leadership Record
            </button>
          )}
          {activeTab === "offices" && (
            <button
              type="button"
              onClick={openCreateOffice}
              className="mb-2 inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-xs font-bold text-white"
            >
              <Plus className="w-4 h-4" />
              Create Office
            </button>
          )}
        </div>

        {/* Tab 1: Leadership Directory */}
        {activeTab === "leadership" && (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
            {demoLeadership.map((item) => (
              <div
                key={item.id}
                className="bg-white rounded-md border border-rpp-border p-4 flex flex-col justify-between space-y-3"
              >
                <div className="space-y-3">
                  <div className="flex flex-wrap items-center justify-between gap-1.5">
                    <StatusBadge label={`${item.level.toUpperCase()} • #${item.sortOrder}`} tone="blue" />
                    <StatusBadge
                      label={item.appointmentStatus === "confirmed" ? "Confirmed" : "Vacant"}
                      tone={item.appointmentStatus === "confirmed" ? "green" : "neutral"}
                    />
                  </div>
                  <div className="flex items-start gap-3">
                    {item.portraitUrl ? (
                      <Image
                        src={item.portraitUrl}
                        alt={item.holderNameEn}
                        width={56}
                        height={68}
                        className="w-14 h-[68px] rounded object-cover border border-rpp-border shrink-0"
                      />
                    ) : (
                      <div className="w-14 h-[68px] rounded bg-slate-100 border border-rpp-border-light text-rpp-muted flex items-center justify-center shrink-0">
                        <UserCheck className="w-5 h-5" />
                      </div>
                    )}
                    <div className="min-w-0">
                      <div className="text-xs font-extrabold text-rpp-text">{item.designationEn}</div>
                      <div className="text-[11px] font-semibold text-rpp-green">{item.designationHi}</div>
                      <div className="text-xs font-bold text-rpp-text mt-1">{item.holderNameEn}</div>
                      <div className="text-[11px] text-rpp-muted">{item.geoAssignment}</div>
                    </div>
                  </div>
                </div>

                <div className="pt-2.5 border-t border-rpp-border-light flex flex-wrap items-center justify-between gap-2">
                  <div className="flex items-center gap-1.5">
                    <button
                      type="button"
                      onClick={() => setViewingLdr(item)}
                      className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border text-[11px] font-semibold hover:bg-slate-50"
                    >
                      <Eye className="w-3 h-3" />
                      View
                    </button>
                    <button
                      type="button"
                      onClick={() => openEditLeadership(item)}
                      className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border text-[11px] font-semibold hover:bg-slate-50"
                    >
                      <Edit3 className="w-3 h-3" />
                      Edit
                    </button>
                  </div>
                  <button
                    type="button"
                    onClick={() => setConfirmPublishLdr(item)}
                    className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border text-[11px] font-semibold text-rpp-green hover:bg-rpp-green-soft"
                  >
                    {item.isPublished ? "Published" : "Draft"}
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}

        {/* Tab 2: Offices Management */}
        {activeTab === "offices" && (
          <div className="bg-white rounded border border-rpp-border overflow-hidden">
            {demoOffices.length === 0 ? (
              <EmptyState title="No offices added" description="Create an office record to begin." />
            ) : (
              <div className="divide-y divide-rpp-border-light">
                {demoOffices.map((off) => (
                  <div
                    key={off.id}
                    className="p-4 flex flex-col sm:flex-row sm:items-center justify-between gap-3"
                  >
                    <div className="space-y-1">
                      <div className="flex flex-wrap items-center gap-2">
                        <Building2 className="w-4 h-4 text-rpp-green" />
                        <span className="text-xs font-extrabold text-rpp-text">{off.officeName}</span>
                        <StatusBadge label={off.officeType} tone="blue" />
                        <StatusBadge
                          label={off.status === "active" ? "Active" : "Inactive"}
                          tone={off.status === "active" ? "green" : "red"}
                        />
                      </div>
                      <div className="text-[11px] text-rpp-muted">
                        {off.stateName} ({off.geoAssignment}) • {off.address}
                      </div>
                      <div className="text-[11px] text-rpp-muted">Contact: {off.contactInfo}</div>
                    </div>
                    <div className="flex items-center gap-2 shrink-0">
                      <button
                        type="button"
                        onClick={() => setViewingOffice(off)}
                        className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border text-[11px] font-semibold hover:bg-slate-50"
                      >
                        <Eye className="w-3.5 h-3.5" />
                        View
                      </button>
                      <button
                        type="button"
                        onClick={() => openEditOffice(off)}
                        className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border text-[11px] font-semibold hover:bg-slate-50"
                      >
                        <Edit3 className="w-3.5 h-3.5" />
                        Edit
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        )}

        {/* Tab 3: Mobile Submissions Review Workflow */}
        {activeTab === "submissions" && (
          <div className="bg-white rounded border border-rpp-border overflow-hidden">
            {submissions.length === 0 ? (
              <EmptyState
                title="No pending mobile submissions"
                description="Submissions from authorized office-bearers on the mobile app appear here for approval."
              />
            ) : (
              <div className="divide-y divide-rpp-border-light">
                {submissions.map((sub) => (
                  <div
                    key={sub.id}
                    className="p-4 flex flex-col md:flex-row md:items-center justify-between gap-3"
                  >
                    <div className="space-y-1">
                      <div className="flex flex-wrap items-center gap-2">
                        <Inbox className="w-4 h-4 text-rpp-green" />
                        <span className="text-xs font-extrabold text-rpp-text">
                          {sub.submissionType === "leadership"
                            ? sub.leadershipDraft?.designationEn
                            : sub.officeDraft?.officeName}
                        </span>
                        <StatusBadge
                          label={sub.submissionType === "leadership" ? "Leadership" : "Office"}
                          tone="blue"
                        />
                        <StatusBadge
                          label={sub.status.toUpperCase()}
                          tone={
                            sub.status === "approved"
                              ? "green"
                              : sub.status === "pending"
                                ? "amber"
                                : "red"
                          }
                        />
                      </div>
                      <div className="text-[11px] text-rpp-muted">
                        Submitted by {sub.submittedByName} ({sub.submittedByRole}) • {sub.submittedAt}
                      </div>
                      {sub.reviewNote && (
                        <div className="text-[11px] text-rpp-text">Review Note: {sub.reviewNote}</div>
                      )}
                    </div>

                    {sub.status === "pending" && (
                      <div className="flex flex-wrap items-center gap-1.5 shrink-0">
                        <button
                          type="button"
                          onClick={() => {
                            setReviewingSub(sub);
                            setReviewDecision("approved");
                            setReviewNote("");
                          }}
                          className="inline-flex items-center gap-1 px-3 py-1.5 rounded bg-rpp-green text-white text-[11px] font-bold"
                        >
                          <CheckCircle2 className="w-3.5 h-3.5" />
                          Approve
                        </button>
                        <button
                          type="button"
                          onClick={() => {
                            setReviewingSub(sub);
                            setReviewDecision("returned");
                            setReviewNote("");
                          }}
                          className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-amber-300 text-amber-800 text-[11px] font-semibold hover:bg-amber-50"
                        >
                          <RotateCcw className="w-3.5 h-3.5" />
                          Return
                        </button>
                        <button
                          type="button"
                          onClick={() => {
                            setReviewingSub(sub);
                            setReviewDecision("rejected");
                            setReviewNote("");
                          }}
                          className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-red-200 text-rpp-red text-[11px] font-semibold hover:bg-rpp-red-soft"
                        >
                          <XCircle className="w-3.5 h-3.5" />
                          Reject
                        </button>
                      </div>
                    )}
                  </div>
                ))}
              </div>
            )}
          </div>
        )}
      </div>

      {/* Create / Edit Leadership Modal */}
      <AccessibleModalFrame open={ldrModalOpen} onClose={() => setLdrModalOpen(false)} maxWidthClass="max-w-lg">
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <h3 className="text-sm font-bold text-rpp-text">
            {editingLdr ? "Edit Leadership Record" : "Create Leadership Record"}
          </h3>
          <button type="button" onClick={() => setLdrModalOpen(false)} aria-label="Close" className="p-1.5 rounded-lg hover:bg-slate-100">
            <X className="w-4 h-4" />
          </button>
        </div>
        <form onSubmit={handleSaveLeadership} className="p-5 space-y-3 text-xs">
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block font-semibold mb-1">Designation (EN) *</label>
              <input type="text" required value={lDesignationEn} onChange={(e) => setLDesignationEn(e.target.value)} className="w-full rounded-md border border-rpp-border px-3 py-2" />
            </div>
            <div>
              <label className="block font-semibold mb-1">पदनाम (HI)</label>
              <input type="text" value={lDesignationHi} onChange={(e) => setLDesignationHi(e.target.value)} className="w-full rounded-md border border-rpp-border px-3 py-2" />
            </div>
            <div>
              <label className="block font-semibold mb-1">Office-Bearer Name (EN)</label>
              <input type="text" value={lHolderEn} onChange={(e) => setLHolderEn(e.target.value)} className="w-full rounded-md border border-rpp-border px-3 py-2" />
            </div>
            <div>
              <label className="block font-semibold mb-1">पदाधिकारी का नाम (HI)</label>
              <input type="text" value={lHolderHi} onChange={(e) => setLHolderHi(e.target.value)} className="w-full rounded-md border border-rpp-border px-3 py-2" />
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <BaseDropdown<HierarchyLevelKey>
              label="Organizational Level"
              ariaLabel="Organizational Level"
              value={lLevel}
              onChange={setLLevel}
              options={CONFIGURABLE_HIERARCHY_LEVELS.filter((l) => l.enabled).map((l) => ({
                value: l.key,
                label: l.label,
              }))}
            />
            <div>
              <label className="block font-semibold mb-1">Geographical Assignment</label>
              <input type="text" value={lGeo} onChange={(e) => setLGeo(e.target.value)} placeholder="e.g. Uttar Pradesh • Lucknow" className="w-full rounded-md border border-rpp-border px-3 py-2" />
            </div>
          </div>

          <div className="grid grid-cols-3 gap-2.5">
            <BaseDropdown<"confirmed" | "vacant">
              label="Appointment"
              ariaLabel="Appointment"
              value={lStatus}
              onChange={setLStatus}
              options={[
                { value: "confirmed", label: "Confirmed" },
                { value: "vacant", label: "Vacant" },
              ]}
            />
            <div>
              <label className="block font-semibold mb-1">Display Order</label>
              <input type="number" min={1} value={lOrder} onChange={(e) => setLOrder(e.target.value)} className="w-full rounded-md border border-rpp-border px-3 py-2" />
            </div>
            <BaseDropdown<"published" | "draft">
              label="Visibility"
              ariaLabel="Visibility"
              value={lPublished}
              onChange={setLPublished}
              options={[
                { value: "published", label: "Published" },
                { value: "draft", label: "Draft" },
              ]}
            />
          </div>

          <div className="flex justify-end gap-2 pt-2">
            <button type="button" onClick={() => setLdrModalOpen(false)} className="px-4 py-2 rounded-md border border-rpp-border font-semibold">Cancel</button>
            <button type="submit" className="px-4 py-2 rounded-md bg-rpp-green text-white font-bold">Save Record</button>
          </div>
        </form>
      </AccessibleModalFrame>

      {/* View Leadership Modal */}
      <AccessibleModalFrame open={Boolean(viewingLdr)} onClose={() => setViewingLdr(null)} maxWidthClass="max-w-md">
        {viewingLdr && (
          <div className="p-5 space-y-3 text-xs">
            <div className="flex items-center justify-between border-b border-rpp-border-light pb-3">
              <h3 className="text-sm font-bold text-rpp-text">{viewingLdr.designationEn}</h3>
              <button type="button" onClick={() => setViewingLdr(null)} aria-label="Close"><X className="w-4 h-4" /></button>
            </div>
            <div className="space-y-1.5">
              <div><span className="text-rpp-muted">Hindi Designation:</span> <strong>{viewingLdr.designationHi}</strong></div>
              <div><span className="text-rpp-muted">Office-Bearer:</span> <strong>{viewingLdr.holderNameEn}</strong></div>
              <div><span className="text-rpp-muted">Level & Geo:</span> <strong>{viewingLdr.level} — {viewingLdr.geoAssignment}</strong></div>
              <div><span className="text-rpp-muted">Source:</span> <strong>{viewingLdr.source === "mobile_submission" ? "Mobile App Submission (Approved)" : "Admin Panel"}</strong></div>
            </div>
          </div>
        )}
      </AccessibleModalFrame>

      {/* Publish Confirmation */}
      <PublishConfirmationModal
        open={Boolean(confirmPublishLdr)}
        title={confirmPublishLdr?.isPublished ? "Move Leadership Record to Draft?" : "Publish Leadership Record?"}
        consequence="Updates public visibility in the leadership directory."
        confirmLabel="Confirm"
        onCancel={() => setConfirmPublishLdr(null)}
        onConfirm={async () => {
          if (!confirmPublishLdr) return;
          const err = await toggleLeadershipPublish(
            confirmPublishLdr.id,
            !confirmPublishLdr.isPublished
          );
          if (err) {
            showError({ title: "Publish Update Failed", message: err });
            return;
          }
          setConfirmPublishLdr(null);
          showSuccess({ type: "publish", message: "Leadership visibility updated." });
        }}
      />

      {/* Create / Edit Office Modal */}
      <AccessibleModalFrame open={officeModalOpen} onClose={() => setOfficeModalOpen(false)} maxWidthClass="max-w-lg">
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <h3 className="text-sm font-bold text-rpp-text">
            {editingOffice ? "Edit Office Record" : "Create Office Record"}
          </h3>
          <button type="button" onClick={() => setOfficeModalOpen(false)} aria-label="Close"><X className="w-4 h-4" /></button>
        </div>
        <form onSubmit={handleSaveOffice} className="p-5 space-y-3 text-xs">
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block font-semibold mb-1">Office Name *</label>
              <input type="text" required value={oName} onChange={(e) => setOName(e.target.value)} className="w-full rounded-md border border-rpp-border px-3 py-2" />
            </div>
            <BaseDropdown<OfficeType>
              label="Office Type"
              ariaLabel="Office Type"
              value={oType}
              onChange={setOType}
              options={[
                { value: "National HQ", label: "National HQ" },
                { value: "Central Office", label: "Central Office" },
                { value: "State Office", label: "State Office" },
                { value: "District Office", label: "District Office" },
                { value: "Block Office", label: "Block Office" },
              ]}
            />
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-2.5">
            <BaseDropdown<HierarchyLevelKey>
              label="Level"
              ariaLabel="Level"
              value={oLevel}
              onChange={setOLevel}
              options={CONFIGURABLE_HIERARCHY_LEVELS.filter((l) => l.enabled).map((l) => ({
                value: l.key,
                label: l.label,
              }))}
            />
            <div>
              <label className="block font-semibold mb-1">State *</label>
              <input type="text" required value={oState} onChange={(e) => setOState(e.target.value)} className="w-full rounded-md border border-rpp-border px-3 py-2" />
            </div>
            <BaseDropdown<"active" | "inactive">
              label="Status"
              ariaLabel="Status"
              value={oStatus}
              onChange={setOStatus}
              options={[
                { value: "active", label: "Active" },
                { value: "inactive", label: "Inactive" },
              ]}
            />
          </div>
          <div>
            <label className="block font-semibold mb-1">Geographical Assignment</label>
            <input type="text" value={oGeo} onChange={(e) => setOGeo(e.target.value)} placeholder="e.g. Lucknow Division • Lucknow" className="w-full rounded-md border border-rpp-border px-3 py-2" />
          </div>
          <div>
            <label className="block font-semibold mb-1">Office Address *</label>
            <textarea rows={2} required value={oAddress} onChange={(e) => setOAddress(e.target.value)} className="w-full rounded-md border border-rpp-border px-3 py-2" />
          </div>
          <div>
            <label className="block font-semibold mb-1">Official Contact Information</label>
            <input type="text" value={oContact} onChange={(e) => setOContact(e.target.value)} placeholder="+91 ..." className="w-full rounded-md border border-rpp-border px-3 py-2" />
          </div>
          <div className="flex justify-end gap-2 pt-2">
            <button type="button" onClick={() => setOfficeModalOpen(false)} className="px-4 py-2 rounded-md border border-rpp-border font-semibold">Cancel</button>
            <button type="submit" className="px-4 py-2 rounded-md bg-rpp-green text-white font-bold">Save Office</button>
          </div>
        </form>
      </AccessibleModalFrame>

      {/* View Office Modal */}
      <AccessibleModalFrame open={Boolean(viewingOffice)} onClose={() => setViewingOffice(null)} maxWidthClass="max-w-md">
        {viewingOffice && (
          <div className="p-5 space-y-2.5 text-xs">
            <div className="flex items-center justify-between border-b border-rpp-border-light pb-3">
              <h3 className="text-sm font-bold text-rpp-text">{viewingOffice.officeName}</h3>
              <button type="button" onClick={() => setViewingOffice(null)} aria-label="Close"><X className="w-4 h-4" /></button>
            </div>
            <div><span className="text-rpp-muted">Type & Level:</span> <strong>{viewingOffice.officeType} ({viewingOffice.level})</strong></div>
            <div><span className="text-rpp-muted">Location:</span> <strong>{viewingOffice.stateName} — {viewingOffice.geoAssignment}</strong></div>
            <div><span className="text-rpp-muted">Address:</span> <strong>{viewingOffice.address}</strong></div>
            <div><span className="text-rpp-muted">Contact:</span> <strong>{viewingOffice.contactInfo}</strong></div>
          </div>
        )}
      </AccessibleModalFrame>

      {/* Mobile Submission Review Modal */}
      <AccessibleModalFrame open={Boolean(reviewingSub)} onClose={() => setReviewingSub(null)} maxWidthClass="max-w-md">
        {reviewingSub && (
          <div className="p-5 space-y-3.5 text-xs">
            <div className="flex items-center justify-between border-b border-rpp-border-light pb-3">
              <h3 className="text-sm font-bold text-rpp-text">
                {reviewDecision === "approved"
                  ? "Approve Mobile Submission"
                  : reviewDecision === "returned"
                    ? "Return Submission for Correction"
                    : "Reject Submission"}
              </h3>
              <button type="button" onClick={() => setReviewingSub(null)} aria-label="Close"><X className="w-4 h-4" /></button>
            </div>
            <p className="text-rpp-muted">
              Submitted by <strong>{reviewingSub.submittedByName}</strong>.
            </p>
            <div>
              <label className="block font-semibold mb-1">
                {reviewDecision === "approved" ? "Approval Note (Optional)" : "Reason / Correction Note *"}
              </label>
              <textarea
                rows={3}
                value={reviewNote}
                onChange={(e) => setReviewNote(e.target.value)}
                placeholder="Enter review note..."
                className="w-full rounded-md border border-rpp-border px-3 py-2"
              />
            </div>
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setReviewingSub(null)} className="px-4 py-2 rounded-md border border-rpp-border font-semibold">Cancel</button>
              <button
                type="button"
                onClick={async () => {
                  if (reviewDecision !== "approved" && reviewNote.trim().length < 4) {
                    showError({
                      title: "Reason Required",
                      message: "Please provide a clear reason when returning or rejecting a submission.",
                    });
                    return;
                  }
                  const err = await reviewSubmission(reviewingSub.id, reviewDecision, reviewNote);
                  if (err) {
                    showError({ title: "Review Failed", message: err });
                    return;
                  }
                  setReviewingSub(null);
                  showSuccess({
                    type: "update",
                    message: `Submission ${reviewDecision}.`,
                  });
                }}
                className={`px-4 py-2 rounded-md text-white font-bold ${
                  reviewDecision === "rejected" ? "bg-rpp-red" : "bg-rpp-green"
                }`}
              >
                Confirm {reviewDecision.charAt(0).toUpperCase() + reviewDecision.slice(1)}
              </button>
            </div>
          </div>
        )}
      </AccessibleModalFrame>
    </AdminShell>
  );
}
