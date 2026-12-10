"use client";

import React, { useState } from "react";
import Image from "next/image";
import { Edit3, Globe, MapPin, UserCheck, X } from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { StatusBadge } from "@/components/common/UiPrimitives";
import { PublishConfirmationModal } from "@/components/modals/WorkflowModals";
import { AccessibleModalFrame } from "@/components/modals/CentralConfirmationModal";
import { useAdminData } from "@/contexts/AdminDataContext";
import { useConfirmationModal } from "@/contexts/ConfirmationModalContext";
import { formatVertical } from "@/lib/formatters";
import { LeadershipRecord } from "@/types";

export default function LeadershipPage() {
  const { leadership, setLeadership, settings, recordDemoAudit } = useAdminData();
  const { showSuccess } = useConfirmationModal();

  const [editing, setEditing] = useState<LeadershipRecord | null>(null);
  const [holderNameEn, setHolderNameEn] = useState("");
  const [holderNameHi, setHolderNameHi] = useState("");
  const [bioEn, setBioEn] = useState("");
  const [publishTarget, setPublishTarget] = useState<LeadershipRecord | null>(null);

  return (
    <AdminShell title="Leadership & Office Directory" breadcrumb="Public Content / Leadership & Offices">
      <div className="space-y-5">
        {/* Office Locations Summary */}
        <div className="bg-white rounded border border-rpp-border overflow-hidden">
          <div className="px-4 py-2.5 border-b border-rpp-border-light bg-slate-50/70 flex items-center gap-2">
            <MapPin className="w-4 h-4 text-rpp-green" />
            <h2 className="text-xs font-bold text-rpp-text">Official Party Offices</h2>
          </div>
          <div className="grid grid-cols-1 md:grid-cols-3 divide-y md:divide-y-0 md:divide-x divide-rpp-border-light text-xs">
            <div className="p-3.5">
              <div className="font-bold text-rpp-text">National Headquarters</div>
              <div className="text-rpp-muted mt-0.5 leading-relaxed">{settings.nationalHqEn}</div>
            </div>
            <div className="p-3.5">
              <div className="font-bold text-rpp-text">Central Office</div>
              <div className="text-rpp-muted mt-0.5 leading-relaxed">{settings.centralOfficeEn}</div>
            </div>
            <div className="p-3.5">
              <div className="font-bold text-rpp-text">Registered Office</div>
              <div className="text-rpp-muted mt-0.5 leading-relaxed">{settings.registeredOfficeEn}</div>
            </div>
          </div>
        </div>

        {/* Designations Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {leadership.map((item) => (
            <div
              key={item.id}
              className="bg-white rounded-md border border-rpp-border p-4 flex flex-col justify-between space-y-3"
            >
              <div className="space-y-3">
                <div className="flex items-center justify-between gap-2">
                  <StatusBadge label={formatVertical(item.vertical)} tone="blue" />
                  <StatusBadge
                    label={item.appointmentStatus === "confirmed" ? "Confirmed" : "To be appointed"}
                    tone={item.appointmentStatus === "confirmed" ? "green" : "neutral"}
                  />
                </div>

                <div className="flex items-start gap-3">
                  {item.portraitUrl ? (
                    <Image
                      src={item.portraitUrl}
                      alt={item.holderNameEn || item.designationEn}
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
                    <div className="text-xs font-extrabold text-rpp-text leading-snug">
                      {item.designationEn}
                    </div>
                    <div className="text-[11px] font-semibold text-rpp-green mt-0.5">
                      {item.designationHi}
                    </div>
                    <div className="text-xs font-bold text-rpp-text mt-1.5">
                      {item.holderNameEn || "To be appointed"}
                    </div>
                    {item.holderNameHi && (
                      <div className="text-[11px] text-rpp-muted">{item.holderNameHi}</div>
                    )}
                  </div>
                </div>

                <p className="text-[11px] text-rpp-muted leading-relaxed">{item.bioEn}</p>
              </div>

              <div className="pt-2.5 border-t border-rpp-border-light flex items-center justify-between gap-2">
                <button
                  type="button"
                  onClick={() => {
                    setEditing(item);
                    setHolderNameEn(item.holderNameEn);
                    setHolderNameHi(item.holderNameHi);
                    setBioEn(item.bioEn);
                  }}
                  className="inline-flex items-center gap-1 px-3 py-1.5 rounded border border-rpp-border text-[11px] font-semibold hover:bg-slate-50"
                >
                  <Edit3 className="w-3 h-3" />
                  Edit Record
                </button>
                <button
                  type="button"
                  onClick={() => setPublishTarget(item)}
                  className="inline-flex items-center gap-1 px-3 py-1.5 rounded border border-rpp-border text-[11px] font-semibold text-rpp-green hover:bg-rpp-green-soft"
                >
                  <Globe className="w-3 h-3" />
                  {item.isPublished ? "Published" : "Hidden"}
                </button>
              </div>
            </div>
          ))}
        </div>
      </div>

      <AccessibleModalFrame open={Boolean(editing)} onClose={() => setEditing(null)} maxWidthClass="max-w-md">
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <h3 className="text-sm font-bold text-rpp-text">Edit {editing?.designationEn}</h3>
          <button type="button" onClick={() => setEditing(null)} aria-label="Close" className="p-1.5 rounded-lg hover:bg-slate-100">
            <X className="w-4 h-4" />
          </button>
        </div>
        <div className="p-5 space-y-3">
          <div>
            <label className="block text-xs font-semibold mb-1">Office-Bearer Name (EN)</label>
            <input
              type="text"
              value={holderNameEn}
              onChange={(e) => setHolderNameEn(e.target.value)}
              placeholder="Leave blank if To be appointed"
              className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold mb-1">पदाधिकारी का नाम (HI)</label>
            <input
              type="text"
              value={holderNameHi}
              onChange={(e) => setHolderNameHi(e.target.value)}
              className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold mb-1">Public Biography / Note</label>
            <textarea
              rows={3}
              value={bioEn}
              onChange={(e) => setBioEn(e.target.value)}
              className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs"
            />
          </div>
          <div className="flex justify-end gap-2 pt-2">
            <button type="button" onClick={() => setEditing(null)} className="px-4 py-2 rounded-lg border border-rpp-border text-xs font-semibold">
              Cancel
            </button>
            <button
              type="button"
              onClick={() => {
                if (!editing) return;
                const status = holderNameEn.trim().length > 0 ? "confirmed" : "vacant";
                setLeadership((prev) =>
                  prev.map((l) =>
                    l.id === editing.id
                      ? { ...l, holderNameEn, holderNameHi, bioEn, appointmentStatus: status, updatedAt: "2026-12-10" }
                      : l
                  )
                );
                recordDemoAudit("UPDATE", "leadership_directory", editing.id, `Updated ${editing.designationEn}`);
                setEditing(null);
                showSuccess({ type: "update", message: "Leadership record updated locally." });
              }}
              className="px-4 py-2 rounded-lg bg-rpp-green text-white text-xs font-bold"
            >
              Save Changes
            </button>
          </div>
        </div>
      </AccessibleModalFrame>

      <PublishConfirmationModal
        open={Boolean(publishTarget)}
        title={publishTarget?.isPublished ? "Hide Designation from Public?" : "Publish Designation?"}
        consequence="Updates public visibility for this designation in the demonstration directory."
        confirmLabel="Confirm"
        onCancel={() => setPublishTarget(null)}
        onConfirm={() => {
          if (!publishTarget) return;
          setLeadership((prev) =>
            prev.map((l) => (l.id === publishTarget.id ? { ...l, isPublished: !l.isPublished } : l))
          );
          recordDemoAudit("PUBLISH", "leadership_directory", publishTarget.id, `Toggled visibility for ${publishTarget.designationEn}`);
          setPublishTarget(null);
          showSuccess({ type: "publish", message: "Leadership visibility updated (Demo)." });
        }}
      />
    </AdminShell>
  );
}
