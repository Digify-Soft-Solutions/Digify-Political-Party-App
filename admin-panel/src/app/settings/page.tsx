"use client";

import React, { useState } from "react";
import { useRouter } from "next/navigation";
import { Eye, EyeOff, KeyRound, Save } from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { PageHeader } from "@/components/common/UiPrimitives";
import { BaseDropdown } from "@/components/dropdowns/BaseDropdown";
import { TurnstileWidget } from "@/components/auth/TurnstileWidget";
import { UnsavedChangesModal, useUnsavedGuard } from "@/components/modals/WorkflowModals";
import { useAdminData } from "@/contexts/AdminDataContext";
import { useConfirmationModal } from "@/contexts/ConfirmationModalContext";

const RAW_SITE_KEY = process.env.NEXT_PUBLIC_TURNSTILE_SITE_KEY?.trim() || "";
const TURNSTILE_SITE_KEY =
  RAW_SITE_KEY && !RAW_SITE_KEY.includes("YOUR_CLOUDFLARE_TURNSTILE_SITE_KEY_HERE")
    ? RAW_SITE_KEY
    : "";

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

  const [currentPassword, setCurrentPassword] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmNewPassword, setConfirmNewPassword] = useState("");
  const [showPasswords, setShowPasswords] = useState(false);
  const [pwCaptchaToken, setPwCaptchaToken] = useState("");
  const [pwTurnstileKey, setPwTurnstileKey] = useState(0);
  const [pwSaving, setPwSaving] = useState(false);

  const handleChangeOwnPassword = async (e: React.FormEvent) => {
    e.preventDefault();
    if (pwSaving) return;

    if (!currentPassword) {
      showError({ title: "Validation Error", message: "Please enter your current password." });
      return;
    }
    if (
      newPassword.length < 10 ||
      !/[A-Z]/.test(newPassword) ||
      !/[a-z]/.test(newPassword) ||
      !/[0-9]/.test(newPassword) ||
      !/[^A-Za-z0-9]/.test(newPassword)
    ) {
      showError({
        title: "Password Requirements",
        message:
          "New password must be at least 10 characters and include uppercase, lowercase, number, and special character.",
      });
      return;
    }
    if (newPassword !== confirmNewPassword) {
      showError({
        title: "Password Mismatch",
        message: "New Password and Confirm New Password do not match.",
      });
      return;
    }
    if (!isLiveSupabase) {
      showError({
        title: "Live Connection Required",
        message: "Password updates require an active Supabase session.",
      });
      return;
    }
    if (TURNSTILE_SITE_KEY && !pwCaptchaToken) {
      showError({
        title: "Security Check Required",
        message: "Please complete the security verification first.",
      });
      return;
    }

    setPwSaving(true);
    try {
      const res = await fetch("/api/auth/change-password", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          currentPassword,
          newPassword,
          captchaToken: pwCaptchaToken || undefined,
        }),
      });
      const payload = (await res.json()) as { error?: string };
      if (!res.ok) {
        setPwCaptchaToken("");
        setPwTurnstileKey((k) => k + 1);
        showError({
          title: "Password Update Failed",
          message: payload.error || "Unable to update your password.",
        });
        return;
      }

      setCurrentPassword("");
      setNewPassword("");
      setConfirmNewPassword("");
      setPwCaptchaToken("");
      setPwTurnstileKey((k) => k + 1);
      showSuccess({
        type: "settings",
        message: "Your administrator password has been updated.",
      });
    } catch {
      showError({ title: "Network Error", message: "Unable to reach the server." });
    } finally {
      setPwSaving(false);
    }
  };

  return (
    <AdminShell
      title="Settings & Privacy"
      breadcrumb="Administration / Settings & Privacy"
      onGuardedNavigate={(href) => guardAction(() => router.push(href))}
    >
      <div className="space-y-5">
        <PageHeader
          title="Settings & Privacy"
          description="Configure official contact details, privacy policy and administrator security."
          accent="slate"
        />
        <div className="max-w-4xl ent-card divide-y divide-[#E2E8F0]">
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

        {/* Administrator Self-Service Change Password (No SMTP) */}
        <form onSubmit={handleChangeOwnPassword} className="p-5 space-y-4 text-xs">
          <div className="flex items-center justify-between border-b border-rpp-border-light pb-2.5">
            <div className="flex items-center gap-2">
              <KeyRound className="w-4 h-4 text-rpp-green" />
              <div>
                <h2 className="text-sm font-bold text-rpp-text">Change Your Password</h2>
                <p className="text-[11px] text-rpp-muted">
                  Verify your current password to set a new password. Contact a Super Admin if you forget your password.
                </p>
              </div>
            </div>
            <button
              type="button"
              onClick={() => setShowPasswords((v) => !v)}
              className="inline-flex items-center gap-1 text-[11px] font-semibold text-rpp-muted hover:text-rpp-text"
            >
              {showPasswords ? <EyeOff className="w-3.5 h-3.5" /> : <Eye className="w-3.5 h-3.5" />}
              {showPasswords ? "Hide" : "Show"}
            </button>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3.5">
            <div>
              <label className="block font-semibold mb-1">Current Password *</label>
              <input
                type={showPasswords ? "text" : "password"}
                value={currentPassword}
                onChange={(e) => setCurrentPassword(e.target.value)}
                placeholder="Enter current password"
                autoComplete="current-password"
                className="w-full rounded border border-rpp-border px-3 py-2"
              />
            </div>
            <div>
              <label className="block font-semibold mb-1">New Password *</label>
              <input
                type={showPasswords ? "text" : "password"}
                value={newPassword}
                onChange={(e) => setNewPassword(e.target.value)}
                placeholder="Min 10 chars (A-z, 0-9, symbol)"
                autoComplete="new-password"
                className="w-full rounded border border-rpp-border px-3 py-2"
              />
            </div>
            <div>
              <label className="block font-semibold mb-1">Confirm New Password *</label>
              <input
                type={showPasswords ? "text" : "password"}
                value={confirmNewPassword}
                onChange={(e) => setConfirmNewPassword(e.target.value)}
                placeholder="Confirm new password"
                autoComplete="new-password"
                className="w-full rounded border border-rpp-border px-3 py-2"
              />
            </div>
          </div>

          {isLiveSupabase && TURNSTILE_SITE_KEY && (
            <div className="max-w-sm">
              <TurnstileWidget
                siteKey={TURNSTILE_SITE_KEY}
                resetKey={pwTurnstileKey}
                onToken={setPwCaptchaToken}
              />
            </div>
          )}

          <div className="flex justify-end">
            <button
              type="submit"
              disabled={pwSaving}
              className="inline-flex items-center gap-1.5 px-5 py-2 rounded-md bg-rpp-green hover:bg-rpp-green-dark disabled:opacity-60 text-xs font-bold text-white"
            >
              <KeyRound className="w-4 h-4" />
              {pwSaving ? "Updating..." : "Update Password"}
            </button>
          </div>
        </form>
      </div>
      </div>

      <UnsavedChangesModal {...modalProps} />
    </AdminShell>
  );
}

