"use client";

import React, { useState } from "react";
import { useRouter } from "next/navigation";
import { Save } from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { BaseDropdown } from "@/components/dropdowns/BaseDropdown";
import { UnsavedChangesModal, useUnsavedGuard } from "@/components/modals/WorkflowModals";
import { useAdminData } from "@/contexts/AdminDataContext";
import { useConfirmationModal } from "@/contexts/ConfirmationModalContext";

export default function SettingsPage() {
  const router = useRouter();
  const { isLiveSupabase, settings, setSettings, saveSettingsDb } = useAdminData();
  const { showSuccess, showError } = useConfirmationModal();

  const [prevSettings, setPrevSettings] = useState(settings);
  const [form, setForm] = useState(settings);
  if (prevSettings !== settings) {
    setPrevSettings(settings);
    setForm(settings);
  }
  const isDirty = JSON.stringify(form) !== JSON.stringify(settings);

  const saveSettings = async () => {
    if (isLiveSupabase) {
      const err = await saveSettingsDb(form);
      if (err) {
        showError({ title: "Settings Save Failed", message: err });
        return;
      }
      showSuccess({
        type: "settings",
        message: "Settings saved to Supabase.",
      });
      return;
    }
    setSettings({ ...form, updatedAt: "2026-12-10" });
    showSuccess({
      type: "settings",
      message: "Settings updated locally. Unapproved legal text remains in draft state.",
    });
  };

  const { guardAction, modalProps } = useUnsavedGuard(isDirty, saveSettings);

  return (
    <AdminShell
      title="Settings & Privacy"
      breadcrumb="Administration / Settings & Privacy"
      onGuardedNavigate={(href) => guardAction(() => router.push(href))}
    >
      <div className="max-w-4xl bg-white rounded border border-rpp-border divide-y divide-rpp-border-light">
        <div className="p-5 space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2 border-b border-rpp-border-light pb-3">
            <div>
              <h2 className="text-sm font-bold text-rpp-text">General & Contact Configuration</h2>
              <p className="text-xs text-rpp-muted">Last updated: {settings.updatedAt}</p>
            </div>
            {isDirty && (
              <span className="px-2 py-0.5 rounded text-[11px] font-bold bg-amber-50 text-amber-800 border border-amber-200">
                Unsaved edits
              </span>
            )}
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3.5 text-xs">
            <div>
              <label className="block font-semibold mb-1">Official Website</label>
              <input
                type="text"
                value={form.officialWebsite}
                onChange={(e) => setForm({ ...form, officialWebsite: e.target.value })}
                className="w-full rounded border border-rpp-border px-3 py-2"
              />
            </div>
            <div>
              <label className="block font-semibold mb-1">Contact Mobile</label>
              <input
                type="text"
                value={form.contactMobile}
                onChange={(e) => setForm({ ...form, contactMobile: e.target.value })}
                className="w-full rounded border border-rpp-border px-3 py-2"
              />
            </div>
            <div>
              <label className="block font-semibold mb-1">Official Email (Pending Confirmation)</label>
              <input
                type="text"
                value={form.officialEmail}
                onChange={(e) => setForm({ ...form, officialEmail: e.target.value })}
                className="w-full rounded border border-rpp-border px-3 py-2"
              />
            </div>
            <BaseDropdown<"en" | "hi">
              label="Default Portal Language"
              ariaLabel="Default portal language"
              value={form.defaultLanguage}
              onChange={(lang) => setForm({ ...form, defaultLanguage: lang })}
              options={[
                { value: "en", label: "English" },
                { value: "hi", label: "हिन्दी (Hindi)" },
              ]}
            />
          </div>
        </div>

        <div className="p-5 space-y-3.5 text-xs">
          <h2 className="text-sm font-bold text-rpp-text border-b border-rpp-border-light pb-2">
            Privacy Policy & Terms Draft Editors
          </h2>
          <div>
            <label className="block font-semibold mb-1">Privacy Policy (English Draft)</label>
            <textarea
              rows={2}
              value={form.privacyPolicyEn}
              onChange={(e) => setForm({ ...form, privacyPolicyEn: e.target.value })}
              className="w-full rounded border border-rpp-border px-3 py-2"
            />
          </div>
          <div>
            <label className="block font-semibold mb-1">गोपनीयता नीति (हिन्दी प्रारूप)</label>
            <textarea
              rows={2}
              value={form.privacyPolicyHi}
              onChange={(e) => setForm({ ...form, privacyPolicyHi: e.target.value })}
              className="w-full rounded border border-rpp-border px-3 py-2"
            />
          </div>
          <div>
            <label className="block font-semibold mb-1">Terms & Conditions (English Draft)</label>
            <textarea
              rows={2}
              value={form.termsEn}
              onChange={(e) => setForm({ ...form, termsEn: e.target.value })}
              className="w-full rounded border border-rpp-border px-3 py-2"
            />
          </div>

          <div className="pt-2 flex justify-end">
            <button
              type="button"
              onClick={saveSettings}
              className="inline-flex items-center gap-1.5 px-5 py-2 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-xs font-bold text-white"
            >
              <Save className="w-4 h-4" />
              {isLiveSupabase ? "Save Settings" : "Save Settings (Demo)"}
            </button>
          </div>
        </div>
      </div>

      <UnsavedChangesModal {...modalProps} />
    </AdminShell>
  );
}

