"use client";

import React, { useMemo, useState } from "react";
import {
  AlertTriangle,
  Eye,
  EyeOff,
  KeyRound,
  Pencil,
  Plus,
  RefreshCw,
  Search,
  ShieldCheck,
  Trash2,
  UserCheck,
  UserX,
  X,
} from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { EmptyState, StatusBadge } from "@/components/common/UiPrimitives";
import { BaseDropdown } from "@/components/dropdowns/BaseDropdown";
import { RoleSelectDropdown } from "@/components/dropdowns/RoleSelectDropdown";
import { TurnstileWidget } from "@/components/auth/TurnstileWidget";
import { DeleteConfirmationModal, PublishConfirmationModal } from "@/components/modals/WorkflowModals";
import { AccessibleModalFrame } from "@/components/modals/CentralConfirmationModal";
import { useAdminData } from "@/contexts/AdminDataContext";
import { useConfirmationModal } from "@/contexts/ConfirmationModalContext";
import { formatRole } from "@/lib/formatters";
import { AdminRole, AdminUser } from "@/types";

const RAW_SITE_KEY = process.env.NEXT_PUBLIC_TURNSTILE_SITE_KEY?.trim() || "";
const TURNSTILE_SITE_KEY =
  RAW_SITE_KEY && !RAW_SITE_KEY.includes("YOUR_CLOUDFLARE_TURNSTILE_SITE_KEY_HERE")
    ? RAW_SITE_KEY
    : "";

function generateStrongPassword(length = 14): string {
  const upper = "ABCDEFGHJKLMNPQRSTUVWXYZ";
  const lower = "abcdefghijkmnopqrstuvwxyz";
  const digits = "23456789";
  const symbols = "!@#$%&*_-";
  const all = upper + lower + digits + symbols;

  const pick = (charset: string) => {
    const arr = new Uint32Array(1);
    window.crypto.getRandomValues(arr);
    return charset[arr[0] % charset.length];
  };

  const chars = [pick(upper), pick(lower), pick(digits), pick(symbols)];
  for (let i = chars.length; i < length; i++) {
    chars.push(pick(all));
  }
  for (let i = chars.length - 1; i > 0; i--) {
    const arr = new Uint32Array(1);
    window.crypto.getRandomValues(arr);
    const j = arr[0] % (i + 1);
    [chars[i], chars[j]] = [chars[j], chars[i]];
  }
  return chars.join("");
}

function validatePasswordClient(pw: string): string | null {
  if (pw.length < 10) return "Password must be at least 10 characters.";
  if (!/[A-Z]/.test(pw)) return "Include at least one uppercase letter.";
  if (!/[a-z]/.test(pw)) return "Include at least one lowercase letter.";
  if (!/[0-9]/.test(pw)) return "Include at least one number.";
  if (!/[^A-Za-z0-9]/.test(pw)) return "Include at least one special character.";
  return null;
}

export default function AccessPage() {
  const {
    isLiveSupabase,
    sessionUser,
    adminUsers,
    setAdminUsers,
    refreshData,
  } = useAdminData();
  const { showSuccess, showError } = useConfirmationModal();

  const isSuperAdmin = sessionUser?.role === "super_admin";

  // Search & filters
  const [query, setQuery] = useState("");
  const [roleFilter, setRoleFilter] = useState<"all" | AdminRole>("all");
  const [statusFilter, setStatusFilter] = useState<"all" | "active" | "inactive">("all");

  // Create administrator modal + review modal
  const [createOpen, setCreateOpen] = useState(false);
  const [reviewOpen, setReviewOpen] = useState(false);
  const [createSaving, setCreateSaving] = useState(false);
  const [fullName, setFullName] = useState("");
  const [email, setEmail] = useState("");
  const [mobileNumber, setMobileNumber] = useState("");
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showCreatePassword, setShowCreatePassword] = useState(false);
  const [role, setRole] = useState<AdminRole>("content_editor");
  const [initialActive, setInitialActive] = useState<"active" | "inactive">("active");

  // Edit profile & role modal
  const [editTarget, setEditTarget] = useState<AdminUser | null>(null);
  const [editName, setEditName] = useState("");
  const [editMobile, setEditMobile] = useState("");
  const [editRole, setEditRole] = useState<AdminRole>("content_editor");
  const [editSaving, setEditSaving] = useState(false);

  // Quick role change confirmation
  const [roleTarget, setRoleTarget] = useState<{ user: AdminUser; nextRole: AdminRole } | null>(null);

  // Deactivate / Reactivate confirmation
  const [deactivateTarget, setDeactivateTarget] = useState<AdminUser | null>(null);
  const [reactivateTarget, setReactivateTarget] = useState<AdminUser | null>(null);

  // Password Reset modal (Super Admin re-auth, NO SMTP)
  const [resetTarget, setResetTarget] = useState<AdminUser | null>(null);
  const [resetNewPassword, setResetNewPassword] = useState("");
  const [resetConfirmPassword, setResetConfirmPassword] = useState("");
  const [showResetPassword, setShowResetPassword] = useState(false);
  const [resetAdminPassword, setResetAdminPassword] = useState("");
  const [resetCaptchaToken, setResetCaptchaToken] = useState("");
  const [resetTurnstileKey, setResetTurnstileKey] = useState(0);
  const [resetSaving, setResetSaving] = useState(false);

  // Permanent Delete modal (Super Admin re-auth)
  const [deleteTarget, setDeleteTarget] = useState<AdminUser | null>(null);
  const [deleteAdminPassword, setDeleteAdminPassword] = useState("");
  const [deleteConfirmText, setDeleteConfirmText] = useState("");
  const [deleteCaptchaToken, setDeleteCaptchaToken] = useState("");
  const [deleteTurnstileKey, setDeleteTurnstileKey] = useState(0);
  const [deleteSaving, setDeleteSaving] = useState(false);

  const activeSuperAdminCount = useMemo(
    () => adminUsers.filter((u) => u.role === "super_admin" && u.isActive).length,
    [adminUsers]
  );

  const filteredUsers = useMemo(() => {
    const q = query.trim().toLowerCase();
    return adminUsers.filter((u) => {
      if (roleFilter !== "all" && u.role !== roleFilter) return false;
      if (statusFilter === "active" && !u.isActive) return false;
      if (statusFilter === "inactive" && u.isActive) return false;
      if (!q) return true;
      return (
        u.fullName.toLowerCase().includes(q) ||
        u.email.toLowerCase().includes(q) ||
        (u.mobileNumber || "").toLowerCase().includes(q)
      );
    });
  }, [adminUsers, query, roleFilter, statusFilter]);

  const isLastActiveSuper = (u: AdminUser) =>
    u.role === "super_admin" && u.isActive && activeSuperAdminCount <= 1;

  const isSelf = (u: AdminUser) => sessionUser?.id === u.id;

  const resetCreateForm = () => {
    setFullName("");
    setEmail("");
    setMobileNumber("");
    setPassword("");
    setConfirmPassword("");
    setShowCreatePassword(false);
    setRole("content_editor");
    setInitialActive("active");
  };

  const handleOpenReview = (e: React.FormEvent) => {
    e.preventDefault();
    const cleanName = fullName.trim();
    const cleanEmail = email.trim().toLowerCase();
    const cleanMobile = mobileNumber.trim();

    if (cleanName.length < 2) {
      showError({ title: "Validation Error", message: "Full name must be at least 2 characters." });
      return;
    }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(cleanEmail)) {
      showError({ title: "Validation Error", message: "Please enter a valid email address." });
      return;
    }
    if (adminUsers.some((u) => u.email.toLowerCase() === cleanEmail)) {
      showError({
        title: "Duplicate Account",
        message: "An administrator with this email address already exists.",
      });
      return;
    }
    if (cleanMobile && !/^\+?[0-9\s\-()]{7,20}$/.test(cleanMobile)) {
      showError({
        title: "Validation Error",
        message: "Please enter a valid mobile number with country code (e.g. +91 9876543210).",
      });
      return;
    }
    const pwErr = validatePasswordClient(password);
    if (pwErr) {
      showError({ title: "Password Requirements", message: pwErr });
      return;
    }
    if (password !== confirmPassword) {
      showError({ title: "Password Mismatch", message: "Password and Confirm Password do not match." });
      return;
    }

    setCreateOpen(false);
    setReviewOpen(true);
  };

  const handleConfirmCreate = async () => {
    if (createSaving) return;
    setCreateSaving(true);

    try {
      if (!isLiveSupabase) {
        const newUser: AdminUser = {
          id: `adm-demo-${Date.now().toString().slice(-4)}`,
          fullName: fullName.trim(),
          email: email.trim().toLowerCase(),
          mobileNumber: mobileNumber.trim() || undefined,
          role,
          isActive: initialActive === "active",
          lastLoginAt: "Never",
          createdAt: new Date().toISOString().slice(0, 10),
        };
        setAdminUsers((prev) => [newUser, ...prev]);
        setReviewOpen(false);
        resetCreateForm();
        showSuccess({
          type: "create",
          message: "Administrator account created in local preview session.",
        });
        return;
      }

      const res = await fetch("/api/admin/users", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          fullName: fullName.trim(),
          email: email.trim().toLowerCase(),
          mobileNumber: mobileNumber.trim() || undefined,
          password,
          role,
          isActive: initialActive === "active",
        }),
      });
      const payload = (await res.json()) as { error?: string };

      if (!res.ok) {
        showError({
          title: "Account Creation Failed",
          message: payload.error || "Unable to create administrator account.",
        });
        return;
      }

      await refreshData();
      setReviewOpen(false);
      resetCreateForm();
      showSuccess({
        type: "create",
        message:
          "Administrator account created. Share the assigned email and password securely with the administrator.",
      });
    } catch {
      showError({
        title: "Network Error",
        message: "Unable to reach the server. Please try again.",
      });
    } finally {
      setCreateSaving(false);
    }
  };

  const handlePatchUser = async (
    userId: string,
    patch: { fullName?: string; mobileNumber?: string | null; role?: AdminRole; isActive?: boolean },
    successMessage: string
  ): Promise<boolean> => {
    if (!isLiveSupabase) {
      setAdminUsers((prev) =>
        prev.map((u) =>
          u.id === userId
            ? {
                ...u,
                ...(patch.fullName !== undefined ? { fullName: patch.fullName } : {}),
                ...(patch.mobileNumber !== undefined
                  ? { mobileNumber: patch.mobileNumber || undefined }
                  : {}),
                ...(patch.role !== undefined ? { role: patch.role } : {}),
                ...(patch.isActive !== undefined ? { isActive: patch.isActive } : {}),
              }
            : u
        )
      );
      showSuccess({ type: "update", message: successMessage });
      return true;
    }

    const res = await fetch(`/api/admin/users/${encodeURIComponent(userId)}`, {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(patch),
    });
    const payload = (await res.json()) as { error?: string };
    if (!res.ok) {
      showError({
        title: "Update Blocked",
        message: payload.error || "Unable to update administrator account.",
      });
      return false;
    }
    await refreshData();
    showSuccess({ type: "update", message: successMessage });
    return true;
  };

  const handleSaveEdit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!editTarget || editSaving) return;
    const cleanName = editName.trim();
    const cleanMobile = editMobile.trim();

    if (cleanName.length < 2) {
      showError({ title: "Validation Error", message: "Full name must be at least 2 characters." });
      return;
    }
    if (cleanMobile && !/^\+?[0-9\s\-()]{7,20}$/.test(cleanMobile)) {
      showError({
        title: "Validation Error",
        message: "Please enter a valid mobile number with country code.",
      });
      return;
    }

    setEditSaving(true);
    const ok = await handlePatchUser(
      editTarget.id,
      {
        fullName: cleanName,
        mobileNumber: cleanMobile || null,
        role: editRole,
      },
      "Administrator details updated."
    );
    setEditSaving(false);
    if (ok) setEditTarget(null);
  };

  const handleResetPasswordSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!resetTarget || resetSaving) return;

    const pwErr = validatePasswordClient(resetNewPassword);
    if (pwErr) {
      showError({ title: "Password Requirements", message: pwErr });
      return;
    }
    if (resetNewPassword !== resetConfirmPassword) {
      showError({ title: "Password Mismatch", message: "New passwords do not match." });
      return;
    }
    if (!resetAdminPassword) {
      showError({
        title: "Re-Authentication Required",
        message: "Enter your Super Admin password to authorize this reset.",
      });
      return;
    }
    if (isLiveSupabase && TURNSTILE_SITE_KEY && !resetCaptchaToken) {
      showError({
        title: "Security Check Required",
        message: "Please complete the security verification first.",
      });
      return;
    }

    setResetSaving(true);
    try {
      const res = await fetch(
        `/api/admin/users/${encodeURIComponent(resetTarget.id)}/reset-password`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            newPassword: resetNewPassword,
            currentPassword: resetAdminPassword,
            captchaToken: resetCaptchaToken || undefined,
          }),
        }
      );
      const payload = (await res.json()) as { error?: string };
      if (!res.ok) {
        setResetCaptchaToken("");
        setResetTurnstileKey((k) => k + 1);
        showError({
          title: "Password Reset Failed",
          message: payload.error || "Unable to reset administrator password.",
        });
        return;
      }

      setResetTarget(null);
      setResetNewPassword("");
      setResetConfirmPassword("");
      setResetAdminPassword("");
      setResetCaptchaToken("");
      showSuccess({
        type: "update",
        message:
          "Password updated and active sessions revoked. Share the new password securely with the administrator.",
      });
    } catch {
      showError({ title: "Network Error", message: "Unable to reach the server." });
    } finally {
      setResetSaving(false);
    }
  };

  const handlePermanentDeleteSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!deleteTarget || deleteSaving) return;

    if (deleteConfirmText.trim().toUpperCase() !== "DELETE") {
      showError({
        title: "Confirmation Required",
        message: 'Please type "DELETE" to confirm permanent account removal.',
      });
      return;
    }
    if (!deleteAdminPassword) {
      showError({
        title: "Re-Authentication Required",
        message: "Enter your Super Admin password to authorize permanent deletion.",
      });
      return;
    }
    if (isLiveSupabase && TURNSTILE_SITE_KEY && !deleteCaptchaToken) {
      showError({
        title: "Security Check Required",
        message: "Please complete the security verification first.",
      });
      return;
    }

    setDeleteSaving(true);
    try {
      const res = await fetch(`/api/admin/users/${encodeURIComponent(deleteTarget.id)}`, {
        method: "DELETE",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          currentPassword: deleteAdminPassword,
          captchaToken: deleteCaptchaToken || undefined,
        }),
      });
      const payload = (await res.json()) as { error?: string };
      if (!res.ok) {
        setDeleteCaptchaToken("");
        setDeleteTurnstileKey((k) => k + 1);
        showError({
          title: "Deletion Blocked",
          message: payload.error || "Unable to delete administrator account.",
        });
        return;
      }

      await refreshData();
      setDeleteTarget(null);
      setDeleteAdminPassword("");
      setDeleteConfirmText("");
      setDeleteCaptchaToken("");
      showSuccess({
        type: "delete",
        message: "Administrator account permanently deleted.",
      });
    } catch {
      showError({ title: "Network Error", message: "Unable to reach the server." });
    } finally {
      setDeleteSaving(false);
    }
  };

  return (
    <AdminShell title="Users & Access" breadcrumb="Administration / Users & Access">
      <div className="space-y-4">
        {/* Header & Primary Action */}
        <div className="flex flex-wrap items-center justify-between gap-3 pb-3 border-b border-rpp-border-light">
          <div>
            <h2 className="text-sm font-bold text-rpp-text">Administrator Accounts</h2>
            <p className="text-xs text-rpp-muted">
              Manage Super Admin, Content Editor, and Support Admin access for the console.
            </p>
          </div>
          {isSuperAdmin && (
            <button
              type="button"
              onClick={() => {
                resetCreateForm();
                setCreateOpen(true);
              }}
              className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-xs font-bold text-white shadow-subtle transition-colors"
            >
              <Plus className="w-4 h-4" />
              Create Administrator
            </button>
          )}
        </div>

        {/* Search & Filter Toolbar */}
        <div className="flex flex-col md:flex-row md:items-center gap-2.5">
          <div className="relative flex-1 min-w-0">
            <Search className="w-4 h-4 text-rpp-muted absolute left-3 top-1/2 -translate-y-1/2" />
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Search by name, email, or mobile number..."
              className="w-full h-9 rounded-md border border-rpp-border bg-white pl-9 pr-3 text-xs text-rpp-text placeholder:text-rpp-muted focus:outline-none focus:border-rpp-green"
            />
          </div>
          <div className="flex flex-wrap items-center gap-2">
            <div className="w-44">
              <BaseDropdown<"all" | AdminRole>
                ariaLabel="Filter by role"
                value={roleFilter}
                onChange={setRoleFilter}
                options={[
                  { value: "all", label: "All Roles" },
                  { value: "super_admin", label: "Super Admin" },
                  { value: "content_editor", label: "Content Editor" },
                  { value: "support_admin", label: "Support Admin" },
                ]}
              />
            </div>
            <div className="w-40">
              <BaseDropdown<"all" | "active" | "inactive">
                ariaLabel="Filter by status"
                value={statusFilter}
                onChange={setStatusFilter}
                options={[
                  { value: "all", label: "All Statuses" },
                  { value: "active", label: "Active Only" },
                  { value: "inactive", label: "Inactive Only" },
                ]}
              />
            </div>
          </div>
        </div>

        {/* Directory Table / Mobile Cards */}
        <div className="bg-white rounded border border-rpp-border overflow-visible">
          {filteredUsers.length === 0 ? (
            <EmptyState
              title="No administrator accounts found"
              description="Try adjusting your search or role filters."
            />
          ) : (
            <>
              {/* Mobile Cards (< 768px) */}
              <div className="md:hidden divide-y divide-rpp-border-light">
                {filteredUsers.map((u) => {
                  const selfAccount = isSelf(u);
                  const lastSuper = isLastActiveSuper(u);
                  return (
                    <div key={u.id} className="p-4 space-y-3">
                      <div className="flex items-start justify-between gap-2">
                        <div className="min-w-0">
                          <div className="text-xs font-bold text-rpp-text truncate">
                            {u.fullName} {selfAccount && <span className="text-rpp-green">(You)</span>}
                          </div>
                          <div className="text-[11px] text-rpp-muted truncate">{u.email}</div>
                          {u.mobileNumber && (
                            <div className="text-[11px] text-rpp-muted">{u.mobileNumber}</div>
                          )}
                        </div>
                        <StatusBadge
                          label={u.isActive ? "Active" : "Inactive"}
                          tone={u.isActive ? "green" : "red"}
                        />
                      </div>

                      {isSuperAdmin ? (
                        <RoleSelectDropdown
                          value={u.role}
                          onChange={(nextRole) => {
                            if (nextRole === u.role) return;
                            if (selfAccount) {
                              showError({
                                title: "Action Not Allowed",
                                message: "You cannot change or demote your own role.",
                              });
                              return;
                            }
                            if (lastSuper && nextRole !== "super_admin") {
                              showError({
                                title: "Safeguard Active",
                                message: "Cannot demote the last active Super Admin.",
                              });
                              return;
                            }
                            setRoleTarget({ user: u, nextRole });
                          }}
                        />
                      ) : (
                        <div className="text-[11px] font-semibold text-rpp-text">
                          Role: {formatRole(u.role)}
                        </div>
                      )}

                      {isSuperAdmin && (
                        <div className="flex flex-wrap items-center gap-2 pt-1">
                          <button
                            type="button"
                            onClick={() => {
                              setEditTarget(u);
                              setEditName(u.fullName);
                              setEditMobile(u.mobileNumber || "");
                              setEditRole(u.role);
                            }}
                            className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border text-[11px] font-semibold text-rpp-text hover:bg-slate-50"
                          >
                            <Pencil className="w-3 h-3" />
                            Edit
                          </button>
                          <button
                            type="button"
                            onClick={() => {
                              setResetTarget(u);
                              setResetNewPassword("");
                              setResetConfirmPassword("");
                              setResetAdminPassword("");
                              setResetCaptchaToken("");
                            }}
                            className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border text-[11px] font-semibold text-rpp-text hover:bg-slate-50"
                          >
                            <KeyRound className="w-3 h-3" />
                            Reset Password
                          </button>
                          {u.isActive ? (
                            <button
                              type="button"
                              disabled={selfAccount || lastSuper}
                              onClick={() => setDeactivateTarget(u)}
                              className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-amber-200 text-amber-800 text-[11px] font-semibold hover:bg-amber-50 disabled:opacity-40 disabled:cursor-not-allowed"
                            >
                              <UserX className="w-3 h-3" />
                              Deactivate
                            </button>
                          ) : (
                            <button
                              type="button"
                              onClick={() => setReactivateTarget(u)}
                              className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border text-rpp-green text-[11px] font-semibold hover:bg-rpp-green-soft"
                            >
                              <UserCheck className="w-3 h-3" />
                              Reactivate
                            </button>
                          )}
                          <button
                            type="button"
                            disabled={selfAccount || lastSuper}
                            onClick={() => {
                              setDeleteTarget(u);
                              setDeleteAdminPassword("");
                              setDeleteConfirmText("");
                              setDeleteCaptchaToken("");
                            }}
                            className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-red-200 text-rpp-red text-[11px] font-semibold hover:bg-rpp-red-soft disabled:opacity-40 disabled:cursor-not-allowed"
                          >
                            <Trash2 className="w-3 h-3" />
                            Delete
                          </button>
                        </div>
                      )}
                    </div>
                  );
                })}
              </div>

              {/* Desktop Table (>= 768px) */}
              <div className="hidden md:block overflow-x-auto lg:overflow-visible">
                <table className="w-full text-left border-collapse">
                  <thead>
                    <tr className="border-b border-rpp-border bg-slate-50 text-[11px] font-bold uppercase tracking-wider text-rpp-muted">
                      <th className="py-3 px-4">Administrator</th>
                      <th className="py-3 px-4">Role</th>
                      <th className="py-3 px-4">Status</th>
                      <th className="py-3 px-4">Updated</th>
                      {isSuperAdmin && <th className="py-3 px-4 text-right">Actions</th>}
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-rpp-border-light text-xs">
                    {filteredUsers.map((u) => {
                      const selfAccount = isSelf(u);
                      const lastSuper = isLastActiveSuper(u);
                      return (
                        <tr key={u.id} className="hover:bg-slate-50/80 transition-colors">
                          <td className="py-3 px-4">
                            <div className="font-bold text-rpp-text">
                              {u.fullName}{" "}
                              {selfAccount && (
                                <span className="ml-1 text-[10px] font-semibold text-rpp-green">
                                  (You)
                                </span>
                              )}
                            </div>
                            <div className="text-[11px] text-rpp-muted">{u.email}</div>
                            {u.mobileNumber && (
                              <div className="text-[11px] text-rpp-muted">{u.mobileNumber}</div>
                            )}
                          </td>
                          <td className="py-3 px-4 min-w-[165px]">
                            {isSuperAdmin ? (
                              <RoleSelectDropdown
                                value={u.role}
                                onChange={(nextRole) => {
                                  if (nextRole === u.role) return;
                                  if (selfAccount) {
                                    showError({
                                      title: "Action Not Allowed",
                                      message: "You cannot change or demote your own role.",
                                    });
                                    return;
                                  }
                                  if (lastSuper && nextRole !== "super_admin") {
                                    showError({
                                      title: "Safeguard Active",
                                      message: "Cannot demote the last active Super Admin.",
                                    });
                                    return;
                                  }
                                  setRoleTarget({ user: u, nextRole });
                                }}
                              />
                            ) : (
                              <span className="font-semibold text-rpp-text">
                                {formatRole(u.role)}
                              </span>
                            )}
                          </td>
                          <td className="py-3 px-4">
                            <StatusBadge
                              label={u.isActive ? "Active" : "Inactive"}
                              tone={u.isActive ? "green" : "red"}
                            />
                          </td>
                          <td className="py-3 px-4 text-rpp-muted whitespace-nowrap">
                            {u.lastLoginAt}
                          </td>
                          {isSuperAdmin && (
                            <td className="py-3 px-4 text-right whitespace-nowrap">
                              <div className="inline-flex items-center justify-end gap-1.5">
                                <button
                                  type="button"
                                  onClick={() => {
                                    setEditTarget(u);
                                    setEditName(u.fullName);
                                    setEditMobile(u.mobileNumber || "");
                                    setEditRole(u.role);
                                  }}
                                  className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border text-[11px] font-semibold text-rpp-text hover:bg-slate-50"
                                >
                                  <Pencil className="w-3.5 h-3.5" />
                                  Edit
                                </button>
                                <button
                                  type="button"
                                  onClick={() => {
                                    setResetTarget(u);
                                    setResetNewPassword("");
                                    setResetConfirmPassword("");
                                    setResetAdminPassword("");
                                    setResetCaptchaToken("");
                                  }}
                                  className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border text-[11px] font-semibold text-rpp-text hover:bg-slate-50"
                                >
                                  <KeyRound className="w-3.5 h-3.5" />
                                  Reset Password
                                </button>
                                {u.isActive ? (
                                  <button
                                    type="button"
                                    disabled={selfAccount || lastSuper}
                                    title={
                                      selfAccount
                                        ? "You cannot deactivate your own account"
                                        : lastSuper
                                          ? "Cannot deactivate the last active Super Admin"
                                          : "Deactivate administrator"
                                    }
                                    onClick={() => setDeactivateTarget(u)}
                                    className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-amber-200 text-amber-800 text-[11px] font-semibold hover:bg-amber-50 disabled:opacity-40 disabled:cursor-not-allowed"
                                  >
                                    <UserX className="w-3.5 h-3.5" />
                                    Deactivate
                                  </button>
                                ) : (
                                  <button
                                    type="button"
                                    onClick={() => setReactivateTarget(u)}
                                    className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border text-rpp-green text-[11px] font-semibold hover:bg-rpp-green-soft"
                                  >
                                    <ShieldCheck className="w-3.5 h-3.5" />
                                    Reactivate
                                  </button>
                                )}
                                <button
                                  type="button"
                                  disabled={selfAccount || lastSuper}
                                  title={
                                    selfAccount
                                      ? "You cannot delete your own account"
                                      : lastSuper
                                        ? "Cannot delete the last active Super Admin"
                                        : "Permanently delete administrator"
                                  }
                                  onClick={() => {
                                    setDeleteTarget(u);
                                    setDeleteAdminPassword("");
                                    setDeleteConfirmText("");
                                    setDeleteCaptchaToken("");
                                  }}
                                  className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-red-200 text-rpp-red text-[11px] font-semibold hover:bg-rpp-red-soft disabled:opacity-40 disabled:cursor-not-allowed"
                                >
                                  <Trash2 className="w-3.5 h-3.5" />
                                  Delete
                                </button>
                              </div>
                            </td>
                          )}
                        </tr>
                      );
                    })}
                  </tbody>
                </table>
              </div>
            </>
          )}
        </div>
      </div>

      {/* Create Administrator Form Modal */}
      <AccessibleModalFrame
        open={createOpen}
        onClose={() => setCreateOpen(false)}
        maxWidthClass="max-w-lg"
      >
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <div>
            <h3 className="text-sm font-bold text-rpp-text">Create Administrator</h3>
            <p className="text-[11px] text-rpp-muted">
              Provision a new administrator account directly without email invitations.
            </p>
          </div>
          <button
            type="button"
            onClick={() => setCreateOpen(false)}
            aria-label="Close"
            className="p-1.5 rounded-lg hover:bg-slate-100"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        <form onSubmit={handleOpenReview} className="p-5 space-y-3.5 text-xs">
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block font-semibold mb-1">Full Name *</label>
              <input
                type="text"
                required
                value={fullName}
                onChange={(e) => setFullName(e.target.value)}
                placeholder="e.g. Rajesh Sharma"
                className="w-full rounded-md border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-green"
              />
            </div>
            <div>
              <label className="block font-semibold mb-1">Email Address *</label>
              <input
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="name@organization.org"
                className="w-full rounded-md border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-green"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block font-semibold mb-1">Mobile Number (Optional)</label>
              <input
                type="tel"
                value={mobileNumber}
                onChange={(e) => setMobileNumber(e.target.value)}
                placeholder="+91 9876543210"
                className="w-full rounded-md border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-green"
              />
            </div>
            <RoleSelectDropdown label="Administrator Role *" value={role} onChange={setRole} />
          </div>

          <BaseDropdown<"active" | "inactive">
            label="Initial Account Status *"
            ariaLabel="Initial account status"
            value={initialActive}
            onChange={setInitialActive}
            options={[
              { value: "active", label: "Active (Can sign in immediately)" },
              { value: "inactive", label: "Inactive (Access suspended)" },
            ]}
          />

          <div className="pt-1 border-t border-rpp-border-light space-y-2.5">
            <div className="flex items-center justify-between gap-2">
              <label className="font-semibold text-rpp-text">Initial Password *</label>
              <button
                type="button"
                onClick={() => {
                  const generated = generateStrongPassword();
                  setPassword(generated);
                  setConfirmPassword(generated);
                  setShowCreatePassword(true);
                }}
                className="inline-flex items-center gap-1 text-[11px] font-bold text-rpp-green hover:underline"
              >
                <RefreshCw className="w-3 h-3" />
                Generate Strong Password
              </button>
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div className="relative">
                <input
                  type={showCreatePassword ? "text" : "password"}
                  required
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="Min 10 chars (A-z, 0-9, symbol)"
                  className="w-full rounded-md border border-rpp-border px-3 pr-9 py-2 text-xs focus:outline-none focus:border-rpp-green"
                  autoComplete="new-password"
                />
                <button
                  type="button"
                  onClick={() => setShowCreatePassword((v) => !v)}
                  aria-label={showCreatePassword ? "Hide password" : "Show password"}
                  className="absolute right-2 top-1/2 -translate-y-1/2 p-1 text-rpp-muted hover:text-rpp-text"
                >
                  {showCreatePassword ? <EyeOff className="w-3.5 h-3.5" /> : <Eye className="w-3.5 h-3.5" />}
                </button>
              </div>
              <input
                type={showCreatePassword ? "text" : "password"}
                required
                value={confirmPassword}
                onChange={(e) => setConfirmPassword(e.target.value)}
                placeholder="Confirm password"
                className="w-full rounded-md border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-green"
                autoComplete="new-password"
              />
            </div>
            <p className="text-[11px] text-rpp-muted">
              Share the credentials securely with the new administrator. Passwords are never stored in plain text.
            </p>
          </div>

          <div className="flex justify-end gap-2 pt-2">
            <button
              type="button"
              onClick={() => setCreateOpen(false)}
              className="px-4 py-2 rounded-md border border-rpp-border text-xs font-semibold hover:bg-slate-50"
            >
              Cancel
            </button>
            <button
              type="submit"
              className="px-4 py-2 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-white text-xs font-bold"
            >
              Review & Continue
            </button>
          </div>
        </form>
      </AccessibleModalFrame>

      {/* Mandatory Review & Confirmation Modal (Never displays password) */}
      <AccessibleModalFrame
        open={reviewOpen}
        onClose={() => !createSaving && setReviewOpen(false)}
        maxWidthClass="max-w-md"
      >
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <div>
            <h3 className="text-sm font-bold text-rpp-text">Review Administrator Account</h3>
            <p className="text-[11px] text-rpp-muted">
              Confirm the details below before creating this account.
            </p>
          </div>
          <button
            type="button"
            disabled={createSaving}
            onClick={() => setReviewOpen(false)}
            aria-label="Close"
            className="p-1.5 rounded-lg hover:bg-slate-100"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        <div className="p-5 space-y-4 text-xs">
          <div className="rounded-md border border-rpp-border-light bg-slate-50 divide-y divide-rpp-border-light">
            <div className="px-3.5 py-2.5 flex justify-between gap-3">
              <span className="text-rpp-muted">Full Name</span>
              <span className="font-bold text-rpp-text text-right">{fullName.trim()}</span>
            </div>
            <div className="px-3.5 py-2.5 flex justify-between gap-3">
              <span className="text-rpp-muted">Email Address</span>
              <span className="font-semibold text-rpp-text text-right break-all">
                {email.trim().toLowerCase()}
              </span>
            </div>
            <div className="px-3.5 py-2.5 flex justify-between gap-3">
              <span className="text-rpp-muted">Mobile Number</span>
              <span className="font-semibold text-rpp-text text-right">
                {mobileNumber.trim() || "Not provided"}
              </span>
            </div>
            <div className="px-3.5 py-2.5 flex justify-between gap-3">
              <span className="text-rpp-muted">Administrator Role</span>
              <span className="font-bold text-rpp-green text-right">{formatRole(role)}</span>
            </div>
            <div className="px-3.5 py-2.5 flex justify-between gap-3">
              <span className="text-rpp-muted">Account Status</span>
              <span className="font-semibold text-rpp-text text-right">
                {initialActive === "active" ? "Active" : "Inactive"}
              </span>
            </div>
          </div>

          <div className="flex flex-wrap justify-end gap-2 pt-1">
            <button
              type="button"
              disabled={createSaving}
              onClick={() => {
                setReviewOpen(false);
                setCreateOpen(true);
              }}
              className="px-3.5 py-2 rounded-md border border-rpp-border text-xs font-semibold hover:bg-slate-50"
            >
              Back to Edit
            </button>
            <button
              type="button"
              disabled={createSaving}
              onClick={() => {
                setReviewOpen(false);
                resetCreateForm();
              }}
              className="px-3.5 py-2 rounded-md border border-rpp-border text-xs font-semibold hover:bg-slate-50"
            >
              Cancel
            </button>
            <button
              type="button"
              disabled={createSaving}
              onClick={handleConfirmCreate}
              className="px-4 py-2 rounded-md bg-rpp-green hover:bg-rpp-green-dark disabled:opacity-60 text-white text-xs font-bold"
            >
              {createSaving ? "Creating..." : "Confirm & Create Account"}
            </button>
          </div>
        </div>
      </AccessibleModalFrame>

      {/* Edit Details & Role Modal */}
      <AccessibleModalFrame
        open={Boolean(editTarget)}
        onClose={() => !editSaving && setEditTarget(null)}
        maxWidthClass="max-w-md"
      >
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <h3 className="text-sm font-bold text-rpp-text">Edit Administrator Details</h3>
          <button
            type="button"
            disabled={editSaving}
            onClick={() => setEditTarget(null)}
            aria-label="Close"
            className="p-1.5 rounded-lg hover:bg-slate-100"
          >
            <X className="w-4 h-4" />
          </button>
        </div>
        <form onSubmit={handleSaveEdit} className="p-5 space-y-3.5 text-xs">
          <div>
            <label className="block font-semibold mb-1">Email Address</label>
            <input
              type="email"
              disabled
              value={editTarget?.email || ""}
              className="w-full rounded-md border border-rpp-border-light bg-slate-50 px-3 py-2 text-xs text-rpp-muted"
            />
          </div>
          <div>
            <label className="block font-semibold mb-1">Full Name *</label>
            <input
              type="text"
              required
              value={editName}
              onChange={(e) => setEditName(e.target.value)}
              className="w-full rounded-md border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-green"
            />
          </div>
          <div>
            <label className="block font-semibold mb-1">Mobile Number (Optional)</label>
            <input
              type="tel"
              value={editMobile}
              onChange={(e) => setEditMobile(e.target.value)}
              placeholder="+91 9876543210"
              className="w-full rounded-md border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-green"
            />
          </div>
          {editTarget && !isSelf(editTarget) && (
            <RoleSelectDropdown
              label="Administrator Role"
              value={editRole}
              onChange={(nextRole) => {
                if (isLastActiveSuper(editTarget) && nextRole !== "super_admin") {
                  showError({
                    title: "Safeguard Active",
                    message: "Cannot demote the last active Super Admin.",
                  });
                  return;
                }
                setEditRole(nextRole);
              }}
            />
          )}
          <div className="flex justify-end gap-2 pt-2">
            <button
              type="button"
              disabled={editSaving}
              onClick={() => setEditTarget(null)}
              className="px-4 py-2 rounded-md border border-rpp-border text-xs font-semibold"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={editSaving}
              className="px-4 py-2 rounded-md bg-rpp-green hover:bg-rpp-green-dark disabled:opacity-60 text-white text-xs font-bold"
            >
              {editSaving ? "Saving..." : "Save Changes"}
            </button>
          </div>
        </form>
      </AccessibleModalFrame>

      {/* Quick Role Change Confirmation */}
      <PublishConfirmationModal
        open={Boolean(roleTarget)}
        isEdit
        title="Confirm Role Change"
        consequence={`Change ${roleTarget?.user.fullName} from ${formatRole(roleTarget?.user.role || "")} to ${formatRole(roleTarget?.nextRole || "")}?`}
        confirmLabel="Update Role"
        onCancel={() => setRoleTarget(null)}
        onConfirm={async () => {
          if (!roleTarget) return;
          const ok = await handlePatchUser(
            roleTarget.user.id,
            { role: roleTarget.nextRole },
            "Administrator role updated."
          );
          if (ok) setRoleTarget(null);
        }}
      />

      {/* Deactivate Confirmation */}
      <DeleteConfirmationModal
        open={Boolean(deactivateTarget)}
        title="Deactivate Administrator"
        entityName={deactivateTarget?.email || ""}
        consequence="This administrator will immediately lose access to the Admin Panel and active sessions will be signed out. Account details are preserved and can be reactivated later."
        requireTypedDelete={false}
        onCancel={() => setDeactivateTarget(null)}
        onConfirm={async () => {
          if (!deactivateTarget) return;
          const ok = await handlePatchUser(
            deactivateTarget.id,
            { isActive: false },
            "Administrator account deactivated."
          );
          if (ok) setDeactivateTarget(null);
        }}
      />

      {/* Reactivate Confirmation */}
      <PublishConfirmationModal
        open={Boolean(reactivateTarget)}
        title="Reactivate Administrator"
        consequence={`Restore Admin Panel access for ${reactivateTarget?.fullName} (${reactivateTarget?.email})?`}
        confirmLabel="Reactivate Account"
        onCancel={() => setReactivateTarget(null)}
        onConfirm={async () => {
          if (!reactivateTarget) return;
          const ok = await handlePatchUser(
            reactivateTarget.id,
            { isActive: true },
            "Administrator account reactivated."
          );
          if (ok) setReactivateTarget(null);
        }}
      />

      {/* Super Admin Password Reset Modal (NO SMTP) */}
      <AccessibleModalFrame
        open={Boolean(resetTarget)}
        onClose={() => !resetSaving && setResetTarget(null)}
        maxWidthClass="max-w-md"
      >
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <div>
            <h3 className="text-sm font-bold text-rpp-text">Reset Administrator Password</h3>
            <p className="text-[11px] text-rpp-muted">{resetTarget?.email}</p>
          </div>
          <button
            type="button"
            disabled={resetSaving}
            onClick={() => setResetTarget(null)}
            aria-label="Close"
            className="p-1.5 rounded-lg hover:bg-slate-100"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        <form onSubmit={handleResetPasswordSubmit} className="p-5 space-y-3.5 text-xs">
          <div className="flex items-center justify-between">
            <label className="font-semibold">New Password *</label>
            <button
              type="button"
              onClick={() => {
                const generated = generateStrongPassword();
                setResetNewPassword(generated);
                setResetConfirmPassword(generated);
                setShowResetPassword(true);
              }}
              className="inline-flex items-center gap-1 text-[11px] font-bold text-rpp-green hover:underline"
            >
              <RefreshCw className="w-3 h-3" />
              Generate Strong Password
            </button>
          </div>

          <div className="relative">
            <input
              type={showResetPassword ? "text" : "password"}
              required
              value={resetNewPassword}
              onChange={(e) => setResetNewPassword(e.target.value)}
              placeholder="Min 10 chars (A-z, 0-9, symbol)"
              className="w-full rounded-md border border-rpp-border px-3 pr-9 py-2 text-xs focus:outline-none focus:border-rpp-green"
              autoComplete="new-password"
            />
            <button
              type="button"
              onClick={() => setShowResetPassword((v) => !v)}
              aria-label={showResetPassword ? "Hide password" : "Show password"}
              className="absolute right-2 top-1/2 -translate-y-1/2 p-1 text-rpp-muted hover:text-rpp-text"
            >
              {showResetPassword ? <EyeOff className="w-3.5 h-3.5" /> : <Eye className="w-3.5 h-3.5" />}
            </button>
          </div>

          <div>
            <label className="block font-semibold mb-1">Confirm New Password *</label>
            <input
              type={showResetPassword ? "text" : "password"}
              required
              value={resetConfirmPassword}
              onChange={(e) => setResetConfirmPassword(e.target.value)}
              placeholder="Confirm new password"
              className="w-full rounded-md border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-green"
              autoComplete="new-password"
            />
          </div>

          <div className="pt-2 border-t border-rpp-border-light space-y-2.5">
            <label className="block font-semibold">
              Your Super Admin Password (Re-authentication) *
            </label>
            <input
              type="password"
              required
              value={resetAdminPassword}
              onChange={(e) => setResetAdminPassword(e.target.value)}
              placeholder="Enter your current Super Admin password"
              className="w-full rounded-md border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-green"
              autoComplete="current-password"
            />
            {isLiveSupabase && TURNSTILE_SITE_KEY && (
              <TurnstileWidget
                siteKey={TURNSTILE_SITE_KEY}
                resetKey={resetTurnstileKey}
                onToken={setResetCaptchaToken}
              />
            )}
          </div>

          <div className="flex justify-end gap-2 pt-2">
            <button
              type="button"
              disabled={resetSaving}
              onClick={() => setResetTarget(null)}
              className="px-4 py-2 rounded-md border border-rpp-border text-xs font-semibold"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={resetSaving}
              className="px-4 py-2 rounded-md bg-rpp-green hover:bg-rpp-green-dark disabled:opacity-60 text-white text-xs font-bold"
            >
              {resetSaving ? "Updating..." : "Reset Password"}
            </button>
          </div>
        </form>
      </AccessibleModalFrame>

      {/* Permanent Account Deletion Modal (Super Admin Re-Auth + Warning) */}
      <AccessibleModalFrame
        open={Boolean(deleteTarget)}
        onClose={() => !deleteSaving && setDeleteTarget(null)}
        maxWidthClass="max-w-md"
      >
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <div className="flex items-center gap-2 text-rpp-red">
            <AlertTriangle className="w-4 h-4" />
            <h3 className="text-sm font-bold">Permanently Delete Administrator</h3>
          </div>
          <button
            type="button"
            disabled={deleteSaving}
            onClick={() => setDeleteTarget(null)}
            aria-label="Close"
            className="p-1.5 rounded-lg hover:bg-slate-100"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        <form onSubmit={handlePermanentDeleteSubmit} className="p-5 space-y-3.5 text-xs">
          <div className="rounded-md border border-red-200 bg-rpp-red-soft px-3.5 py-2.5 text-rpp-red space-y-1">
            <p className="font-bold">This action is permanent and cannot be undone.</p>
            <p>
              Account <strong>{deleteTarget?.email}</strong> will be permanently removed. Published
              content and organizational records will be preserved. For routine access removal,
              prefer Deactivate instead.
            </p>
          </div>

          <div>
            <label className="block font-semibold mb-1">Type DELETE to confirm *</label>
            <input
              type="text"
              required
              value={deleteConfirmText}
              onChange={(e) => setDeleteConfirmText(e.target.value)}
              placeholder="DELETE"
              className="w-full rounded-md border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-red"
            />
          </div>

          <div>
            <label className="block font-semibold mb-1">
              Your Super Admin Password (Re-authentication) *
            </label>
            <input
              type="password"
              required
              value={deleteAdminPassword}
              onChange={(e) => setDeleteAdminPassword(e.target.value)}
              placeholder="Enter your current Super Admin password"
              className="w-full rounded-md border border-rpp-border px-3 py-2 text-xs focus:outline-none focus:border-rpp-red"
              autoComplete="current-password"
            />
          </div>

          {isLiveSupabase && TURNSTILE_SITE_KEY && (
            <TurnstileWidget
              siteKey={TURNSTILE_SITE_KEY}
              resetKey={deleteTurnstileKey}
              onToken={setDeleteCaptchaToken}
            />
          )}

          <div className="flex justify-end gap-2 pt-2">
            <button
              type="button"
              disabled={deleteSaving}
              onClick={() => setDeleteTarget(null)}
              className="px-4 py-2 rounded-md border border-rpp-border text-xs font-semibold"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={deleteSaving}
              className="px-4 py-2 rounded-md bg-rpp-red hover:bg-red-700 disabled:opacity-60 text-white text-xs font-bold"
            >
              {deleteSaving ? "Deleting..." : "Permanently Delete"}
            </button>
          </div>
        </form>
      </AccessibleModalFrame>
    </AdminShell>
  );
}
