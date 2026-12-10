"use client";

import React, { useCallback, useRef, useState } from "react";
import { AlertTriangle, CheckCircle2, Edit3, Globe, Loader2, Save, Trash2, X } from "lucide-react";
import { useModalAccessibility } from "./CentralConfirmationModal";

export interface ReviewSummaryField {
  label: string;
  value: string;
}

/* 1. Review Before Submit Modal (LIMS SectionReviewModal pattern) */
export function ReviewBeforeSubmitModal({
  open,
  title,
  subtitle = "Review the entered values carefully before confirming.",
  fields,
  confirmLabel = "Confirm & Continue",
  onReviewEdit,
  onConfirm,
}: {
  open: boolean;
  title: string;
  subtitle?: string;
  fields: ReviewSummaryField[];
  confirmLabel?: string;
  onReviewEdit: () => void;
  onConfirm: () => void;
}) {
  const cardRef = useRef<HTMLDivElement>(null);
  useModalAccessibility(open, cardRef, onReviewEdit);

  if (!open) return null;

  return (
    <div role="dialog" aria-modal="true" className="fixed inset-0 z-[90] flex items-center justify-center p-4 bg-slate-900/45">
      <div ref={cardRef} className="w-full max-w-lg max-h-[90dvh] overflow-y-auto bg-white rounded-lg border border-rpp-border shadow-lg">
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <div className="flex items-center gap-2.5">
            <div className="w-8 h-8 rounded-md bg-rpp-green-soft text-rpp-green flex items-center justify-center">
              <CheckCircle2 className="w-5 h-5" />
            </div>
            <div>
              <h3 className="text-sm font-bold text-rpp-text">{title}</h3>
              <p className="text-xs text-rpp-muted">{subtitle}</p>
            </div>
          </div>
          <button type="button" onClick={onReviewEdit} aria-label="Close review" className="p-1.5 rounded-lg text-rpp-muted hover:bg-slate-100">
            <X className="w-4 h-4" />
          </button>
        </div>

        <div className="p-5 grid grid-cols-1 sm:grid-cols-2 gap-2.5">
          {fields.map((f, i) => (
            <div key={i} className="rounded border border-rpp-border-light bg-rpp-bg px-3 py-2">
              <div className="text-[11px] font-semibold text-rpp-muted">{f.label}</div>
              <div className="text-xs font-semibold text-rpp-text mt-0.5 break-words">{f.value || "—"}</div>
            </div>
          ))}
        </div>

        <div className="px-5 py-3.5 border-t border-rpp-border-light bg-slate-50 flex flex-wrap items-center justify-end gap-2">
          <button
            type="button"
            onClick={onReviewEdit}
            className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded border border-rpp-border bg-white text-xs font-semibold text-rpp-text hover:bg-slate-50"
          >
            <Edit3 className="w-3.5 h-3.5" />
            Review & Edit
          </button>
          <button
            type="button"
            onClick={onConfirm}
            className="inline-flex items-center gap-1.5 px-4 py-2 rounded bg-rpp-green hover:bg-rpp-green-dark text-xs font-semibold text-white"
          >
            {confirmLabel}
          </button>
        </div>
      </div>
    </div>
  );
}

/* 2. Publish / Edit Confirmation Modal */
export function PublishConfirmationModal({
  open,
  title,
  consequence,
  confirmLabel = "Confirm Publish",
  isEdit = false,
  onCancel,
  onConfirm,
}: {
  open: boolean;
  title: string;
  consequence: string;
  confirmLabel?: string;
  isEdit?: boolean;
  onCancel: () => void;
  onConfirm: () => void;
}) {
  const cardRef = useRef<HTMLDivElement>(null);
  useModalAccessibility(open, cardRef, onCancel);

  if (!open) return null;

  return (
    <div role="dialog" aria-modal="true" className="fixed inset-0 z-[95] flex items-center justify-center p-4 bg-slate-900/45">
      <div ref={cardRef} className="w-full max-w-md bg-white rounded-lg border border-rpp-border shadow-lg overflow-hidden">
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center gap-3">
          <div className="w-8 h-8 rounded-md bg-rpp-green-soft text-rpp-green flex items-center justify-center shrink-0">
            {isEdit ? <Edit3 className="w-4 h-4" /> : <Globe className="w-4 h-4" />}
          </div>
          <div className="flex-1">
            <h3 className="text-sm font-bold text-rpp-text">{title}</h3>
          </div>
          <button type="button" onClick={onCancel} aria-label="Close" className="p-1.5 rounded-lg text-rpp-muted hover:bg-slate-100">
            <X className="w-4 h-4" />
          </button>
        </div>
        <div className="p-5 text-xs text-rpp-muted leading-relaxed">{consequence}</div>
        <div className="px-5 py-3.5 border-t border-rpp-border-light bg-slate-50 flex justify-end gap-2">
          <button type="button" onClick={onCancel} className="px-3.5 py-2 rounded border border-rpp-border bg-white text-xs font-semibold text-rpp-text hover:bg-slate-50">
            Cancel
          </button>
          <button type="button" onClick={onConfirm} className="px-4 py-2 rounded bg-rpp-green hover:bg-rpp-green-dark text-xs font-semibold text-white">
            {confirmLabel}
          </button>
        </div>
      </div>
    </div>
  );
}

export const EditConfirmationModal = PublishConfirmationModal;

/* 3. Delete Confirmation Modal (LIMS PermanentDeleteRecordModal pattern) */
export function DeleteConfirmationModal({
  open,
  title,
  entityName,
  consequence = "This action will remove the selected demonstration record.",
  requireTypedDelete = true,
  onCancel,
  onConfirm,
}: {
  open: boolean;
  title: string;
  entityName: string;
  consequence?: string;
  requireTypedDelete?: boolean;
  onCancel: () => void;
  onConfirm: (reason: string) => void;
}) {
  const [typed, setTyped] = useState("");
  const [reason, setReason] = useState("");
  const cardRef = useRef<HTMLDivElement>(null);
  const handleClose = () => {
    setTyped("");
    setReason("");
    onCancel();
  };

  useModalAccessibility(open, cardRef, handleClose);

  if (!open) return null;

  const canDelete = (!requireTypedDelete || typed.trim() === "DELETE") && reason.trim().length >= 3;

  return (
    <div role="dialog" aria-modal="true" className="fixed inset-0 z-[95] flex items-center justify-center p-4 bg-slate-900/50">
      <div ref={cardRef} className="w-full max-w-md bg-white rounded-lg border border-rpp-border shadow-lg overflow-hidden">
        <div className="px-5 py-4 border-b border-red-100 bg-rpp-red-soft flex items-center gap-3">
          <div className="w-8 h-8 rounded-md bg-red-100 text-rpp-red flex items-center justify-center shrink-0">
            <Trash2 className="w-4 h-4" />
          </div>
          <div className="flex-1 min-w-0">
            <h3 className="text-sm font-bold text-rpp-text truncate">{title}</h3>
            <p className="text-[11px] font-medium text-rpp-red truncate">{entityName}</p>
          </div>
          <button type="button" onClick={handleClose} aria-label="Close" className="p-1.5 rounded-lg text-rpp-muted hover:bg-white/70">
            <X className="w-4 h-4" />
          </button>
        </div>

        <div className="p-5 space-y-3">
          <p className="text-xs text-rpp-muted leading-relaxed">{consequence}</p>
          <div>
            <label className="block text-xs font-semibold text-rpp-text mb-1">
              Reason for removal *
            </label>
            <input
              type="text"
              value={reason}
              onChange={(e) => setReason(e.target.value)}
              placeholder="Minimum 3 characters..."
              className="w-full rounded border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-red"
            />
          </div>
          {requireTypedDelete && (
            <div>
              <label className="block text-xs font-semibold text-rpp-text mb-1">
                Type <span className="font-mono text-rpp-red">DELETE</span> to confirm *
              </label>
              <input
                type="text"
                value={typed}
                onChange={(e) => setTyped(e.target.value)}
                placeholder="DELETE"
                className="w-full rounded border border-rpp-border px-3 py-2 text-xs font-mono focus:outline-none focus:border-rpp-red"
              />
            </div>
          )}
        </div>

        <div className="px-5 py-3.5 border-t border-rpp-border-light bg-slate-50 flex justify-end gap-2">
          <button type="button" onClick={handleClose} className="px-3.5 py-2 rounded border border-rpp-border bg-white text-xs font-semibold text-rpp-text hover:bg-slate-50">
            Cancel
          </button>
          <button
            type="button"
            disabled={!canDelete}
            onClick={() => {
              const trimmed = reason.trim();
              setTyped("");
              setReason("");
              onConfirm(trimmed);
            }}
            className="px-4 py-2 rounded bg-rpp-red hover:bg-red-700 disabled:opacity-40 disabled:cursor-not-allowed text-xs font-semibold text-white"
          >
            Confirm Delete
          </button>
        </div>
      </div>
    </div>
  );
}

/* 4. Unsaved Changes Modal & Hook (LIMS UnsavedChangesModal pattern) */
export function UnsavedChangesModal({
  open,
  onSaveAndContinue,
  onDiscardChanges,
  onCancel,
}: {
  open: boolean;
  onSaveAndContinue: () => Promise<void> | void;
  onDiscardChanges: () => void;
  onCancel: () => void;
}) {
  const [saving, setSaving] = useState(false);
  const cardRef = useRef<HTMLDivElement>(null);
  useModalAccessibility(open, cardRef, onCancel);

  if (!open) return null;

  return (
    <div role="dialog" aria-modal="true" className="fixed inset-0 z-[100] flex items-center justify-center p-4 bg-slate-900/50">
      <div ref={cardRef} className="w-full max-w-md bg-white rounded-lg border border-rpp-border shadow-lg overflow-hidden">
        <div className="px-5 py-4 border-b border-amber-100 bg-amber-50/70 flex items-center gap-3">
          <div className="w-8 h-8 rounded-md bg-amber-100 text-amber-700 flex items-center justify-center shrink-0">
            <AlertTriangle className="w-4 h-4" />
          </div>
          <h3 className="text-sm font-bold text-rpp-text flex-1">Unsaved Changes</h3>
          <button type="button" onClick={onCancel} aria-label="Close" className="p-1.5 rounded-lg text-rpp-muted hover:bg-white/70">
            <X className="w-4 h-4" />
          </button>
        </div>
        <div className="p-5 text-xs text-rpp-muted leading-relaxed">
          You have unsaved edits on this form. Save your changes before leaving, or discard them.
        </div>
        <div className="px-5 py-3.5 border-t border-rpp-border-light bg-slate-50 flex flex-wrap justify-end gap-2">
          <button type="button" onClick={onCancel} className="px-3 py-2 rounded border border-rpp-border bg-white text-xs font-semibold text-rpp-text">
            Cancel
          </button>
          <button type="button" onClick={onDiscardChanges} className="px-3 py-2 rounded border border-red-200 bg-rpp-red-soft text-xs font-semibold text-rpp-red">
            Discard Changes
          </button>
          <button
            type="button"
            disabled={saving}
            onClick={async () => {
              setSaving(true);
              try {
                await onSaveAndContinue();
              } finally {
                setSaving(false);
              }
            }}
            className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded bg-rpp-green text-xs font-semibold text-white disabled:opacity-50"
          >
            {saving ? <Loader2 className="w-3.5 h-3.5 animate-spin" /> : <Save className="w-3.5 h-3.5" />}
            Save Draft & Continue
          </button>
        </div>
      </div>
    </div>
  );
}

export function useUnsavedGuard(isDirty: boolean, onSave: () => Promise<void> | void) {
  const [open, setOpen] = useState(false);
  const pendingRef = useRef<(() => void) | null>(null);

  const guardAction = useCallback(
    (action: () => void) => {
      if (isDirty) {
        pendingRef.current = action;
        setOpen(true);
      } else {
        action();
      }
    },
    [isDirty]
  );

  const modalProps = {
    open,
    onSaveAndContinue: async () => {
      await onSave();
      setOpen(false);
      pendingRef.current?.();
      pendingRef.current = null;
    },
    onDiscardChanges: () => {
      setOpen(false);
      pendingRef.current?.();
      pendingRef.current = null;
    },
    onCancel: () => {
      setOpen(false);
      pendingRef.current = null;
    },
  };

  return { guardAction, modalProps };
}

