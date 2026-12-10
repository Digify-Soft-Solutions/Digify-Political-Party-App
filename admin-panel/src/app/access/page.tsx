"use client";

import React, { useState } from "react";
import { Plus, ShieldCheck, UserX, X } from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { StatusBadge } from "@/components/common/UiPrimitives";
import { RoleSelectDropdown } from "@/components/dropdowns/RoleSelectDropdown";
import { DeleteConfirmationModal, PublishConfirmationModal } from "@/components/modals/WorkflowModals";
import { AccessibleModalFrame } from "@/components/modals/CentralConfirmationModal";
import { useAdminData } from "@/contexts/AdminDataContext";
import { useConfirmationModal } from "@/contexts/ConfirmationModalContext";
import { formatRole } from "@/lib/formatters";
import { AdminRole, AdminUser } from "@/types";

export default function AccessPage() {
  const {
    isLiveSupabase,
    adminUsers,
    setAdminUsers,
    recordDemoAudit,
    updateAdminRoleDb,
    toggleAdminActiveDb,
  } = useAdminData();
  const { showSuccess, showError } = useConfirmationModal();

  const [createOpen, setCreateOpen] = useState(false);
  const [fullName, setFullName] = useState("");
  const [email, setEmail] = useState("");
  const [role, setRole] = useState<AdminRole>("content_editor");

  const [roleTarget, setRoleTarget] = useState<{ user: AdminUser; nextRole: AdminRole } | null>(null);
  const [deactivateTarget, setDeactivateTarget] = useState<AdminUser | null>(null);

  const handleCreate = (e: React.FormEvent) => {
    e.preventDefault();
    if (isLiveSupabase) {
      showError({
        title: "Manual Provisioning Required",
        message:
          "Public sign-ups are disabled. Create the user in Supabase Auth -> Users, then insert their row into public.admin_users.",
      });
      setCreateOpen(false);
      return;
    }
    if (fullName.trim().length < 2 || !email.includes("@")) {
      showError({ title: "Validation Error", message: "Valid name and synthetic demo email are required." });
      return;
    }
    const id = `adm-demo-${Date.now().toString().slice(-4)}`;
    const newUser: AdminUser = {
      id,
      fullName: fullName.trim(),
      email: email.trim(),
      role,
      isActive: true,
      lastLoginAt: "Never (Demo)",
      createdAt: "2026-12-10",
    };
    setAdminUsers((prev) => [newUser, ...prev]);
    recordDemoAudit("CREATE", "admin_users", id, `Added demo admin account (${role})`);
    setCreateOpen(false);
    setFullName("");
    setEmail("");
    showSuccess({ type: "create", message: "Demo administrator added locally (live provisioning disconnected)." });
  };

  return (
    <AdminShell title="Admin Users & Access" breadcrumb="Administration / Users & Access">
      <div className="space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3 pb-3 border-b border-rpp-border-light">
          <div>
            <h2 className="text-sm font-bold text-rpp-text">
              {isLiveSupabase ? "Administrative Roles" : "Administrative Roles (Frontend Demo)"}
            </h2>
            <p className="text-xs text-rpp-muted">
              {isLiveSupabase
                ? "Manage active Super Admin, Content Editor, and Support Admin permissions."
                : "Demonstrates Super Admin, Content Editor, and Support Admin roles. Live Supabase Auth provisioning is disconnected."}
            </p>
          </div>
          {!isLiveSupabase && (
            <button
              type="button"
              onClick={() => setCreateOpen(true)}
              className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-xs font-bold text-white"
            >
              <Plus className="w-4 h-4" />
              Add Demo Admin
            </button>
          )}
        </div>

        <div className="bg-white rounded border border-rpp-border overflow-hidden">
          {/* Mobile Cards (< 768px) */}
          <div className="md:hidden divide-y divide-rpp-border-light">
            {adminUsers.map((u) => (
              <div key={u.id} className="p-4 space-y-2.5">
                <div className="flex items-start justify-between gap-2">
                  <div className="min-w-0">
                    <div className="text-xs font-bold text-rpp-text truncate">{u.fullName}</div>
                    <div className="text-[11px] font-mono text-rpp-muted truncate">{u.email}</div>
                  </div>
                  <StatusBadge label={u.isActive ? "Active" : "Inactive"} tone={u.isActive ? "green" : "red"} />
                </div>
                <RoleSelectDropdown
                  value={u.role}
                  onChange={(nextRole) => {
                    if (nextRole !== u.role) setRoleTarget({ user: u, nextRole });
                  }}
                />
              </div>
            ))}
          </div>

          {/* Desktop Table (>= 768px) */}
          <div className="hidden md:block overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="border-b border-rpp-border bg-slate-50 text-[11px] font-bold uppercase tracking-wider text-rpp-muted">
                  <th className="py-3 px-4">Administrator</th>
                  <th className="py-3 px-4">Role</th>
                  <th className="py-3 px-4">State</th>
                  <th className="py-3 px-4">Last Sign-In</th>
                  <th className="py-3 px-4 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-rpp-border-light text-xs">
                {adminUsers.map((u) => (
                  <tr key={u.id} className="hover:bg-slate-50/80 transition-colors">
                    <td className="py-3 px-4">
                      <div className="font-bold text-rpp-text">{u.fullName}</div>
                      <div className="text-[11px] text-rpp-muted font-mono">{u.email}</div>
                    </td>
                    <td className="py-3 px-4 min-w-[165px]">
                      <RoleSelectDropdown
                        value={u.role}
                        onChange={(nextRole) => {
                          if (nextRole !== u.role) setRoleTarget({ user: u, nextRole });
                        }}
                      />
                    </td>
                    <td className="py-3 px-4">
                      <StatusBadge label={u.isActive ? "Active" : "Inactive"} tone={u.isActive ? "green" : "red"} />
                    </td>
                    <td className="py-3 px-4 text-rpp-muted whitespace-nowrap">{u.lastLoginAt}</td>
                    <td className="py-3 px-4 text-right">
                      {u.isActive ? (
                        <button
                          type="button"
                          onClick={() => setDeactivateTarget(u)}
                          className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-red-200 text-rpp-red text-[11px] font-semibold hover:bg-rpp-red-soft"
                        >
                          <UserX className="w-3.5 h-3.5" />
                          Deactivate
                        </button>
                      ) : (
                        <button
                          type="button"
                          onClick={async () => {
                            if (isLiveSupabase) {
                              const err = await toggleAdminActiveDb(u.id, true);
                              if (err) {
                                showError({ title: "Permission Error", message: err });
                                return;
                              }
                              showSuccess({ type: "update", message: "Administrator reactivated in Supabase." });
                              return;
                            }
                            setAdminUsers((prev) =>
                              prev.map((x) => (x.id === u.id ? { ...x, isActive: true } : x))
                            );
                            recordDemoAudit("ROLE_CHANGE", "admin_users", u.id, `Reactivated demo admin ${u.email}`);
                            showSuccess({ type: "update", message: "Demo admin reactivated." });
                          }}
                          className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded border border-rpp-border text-rpp-green text-[11px] font-semibold hover:bg-rpp-green-soft"
                        >
                          <ShieldCheck className="w-3.5 h-3.5" />
                          Reactivate
                        </button>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      <AccessibleModalFrame open={createOpen} onClose={() => setCreateOpen(false)} maxWidthClass="max-w-md">
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <h3 className="text-sm font-bold text-rpp-text">Create Demo Admin Account</h3>
          <button type="button" onClick={() => setCreateOpen(false)} aria-label="Close" className="p-1.5 rounded-lg hover:bg-slate-100">
            <X className="w-4 h-4" />
          </button>
        </div>
        <form onSubmit={handleCreate} className="p-5 space-y-3">
          <div>
            <label className="block text-xs font-semibold mb-1">Full Name *</label>
            <input type="text" value={fullName} onChange={(e) => setFullName(e.target.value)} className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs" />
          </div>
          <div>
            <label className="block text-xs font-semibold mb-1">Demo Email *</label>
            <input type="email" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="name@rpp-dev.example" className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs" />
          </div>
          <RoleSelectDropdown label="Assigned Role" value={role} onChange={setRole} />
          <div className="flex justify-end gap-2 pt-2">
            <button type="button" onClick={() => setCreateOpen(false)} className="px-4 py-2 rounded-lg border border-rpp-border text-xs font-semibold">Cancel</button>
            <button type="submit" className="px-4 py-2 rounded-lg bg-rpp-green text-white text-xs font-bold">Create Demo Admin</button>
          </div>
        </form>
      </AccessibleModalFrame>

      <PublishConfirmationModal
        open={Boolean(roleTarget)}
        isEdit
        title="Confirm Role Change"
        consequence={`Change ${roleTarget?.user.fullName} from ${formatRole(roleTarget?.user.role || "")} to ${formatRole(roleTarget?.nextRole || "")}?`}
        confirmLabel="Update Role"
        onCancel={() => setRoleTarget(null)}
        onConfirm={async () => {
          if (!roleTarget) return;
          if (isLiveSupabase) {
            const err = await updateAdminRoleDb(roleTarget.user.id, roleTarget.nextRole);
            if (err) {
              showError({ title: "Role Update Blocked", message: err });
              return;
            }
            setRoleTarget(null);
            showSuccess({ type: "update", message: "Administrator role updated in Supabase." });
            return;
          }
          setAdminUsers((prev) =>
            prev.map((u) => (u.id === roleTarget.user.id ? { ...u, role: roleTarget.nextRole } : u))
          );
          recordDemoAudit(
            "ROLE_CHANGE",
            "admin_users",
            roleTarget.user.id,
            `Changed role for ${roleTarget.user.email} to ${roleTarget.nextRole}`
          );
          setRoleTarget(null);
          showSuccess({ type: "update", message: "Administrator role updated in local demo store." });
        }}
      />

      <DeleteConfirmationModal
        open={Boolean(deactivateTarget)}
        title="Deactivate Administrator"
        entityName={deactivateTarget?.email || ""}
        consequence="Deactivated administrators immediately lose access in production RLS policies."
        requireTypedDelete={false}
        onCancel={() => setDeactivateTarget(null)}
        onConfirm={async (reason) => {
          if (!deactivateTarget) return;
          if (isLiveSupabase) {
            const err = await toggleAdminActiveDb(deactivateTarget.id, false);
            if (err) {
              showError({ title: "Deactivation Blocked", message: err });
              return;
            }
            setDeactivateTarget(null);
            showSuccess({ type: "archive", message: "Administrator deactivated in Supabase." });
            return;
          }
          setAdminUsers((prev) =>
            prev.map((u) => (u.id === deactivateTarget.id ? { ...u, isActive: false } : u))
          );
          recordDemoAudit("ROLE_CHANGE", "admin_users", deactivateTarget.id, `Deactivated ${deactivateTarget.email}: ${reason}`);
          setDeactivateTarget(null);
          showSuccess({ type: "archive", message: "Demo administrator deactivated." });
        }}
      />
    </AdminShell>
  );
}

