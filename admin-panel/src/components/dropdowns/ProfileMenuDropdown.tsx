"use client";

import React, { useEffect, useRef, useState } from "react";
import { ChevronDown, LogOut, Settings, ShieldCheck, User } from "lucide-react";
import { animateDropdownOpen } from "@/lib/gsap";
import { AdminRole } from "@/types";

const ROLE_LABELS: Record<AdminRole, string> = {
  super_admin: "Super Admin",
  content_editor: "Content Editor",
  support_admin: "Support Admin",
};

export function ProfileMenuDropdown({
  email,
  fullName,
  role,
  isDemo = false,
  onOpenSettings,
  onSignOut,
}: {
  email: string;
  fullName: string;
  role: AdminRole;
  isDemo?: boolean;
  onOpenSettings: () => void;
  onSignOut: () => void;
}) {
  const [open, setOpen] = useState(false);
  const rootRef = useRef<HTMLDivElement>(null);
  const menuRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!open) return;
    animateDropdownOpen(menuRef.current);
    const onOutside = (e: MouseEvent) => {
      if (rootRef.current && !rootRef.current.contains(e.target as Node)) setOpen(false);
    };
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") setOpen(false);
    };
    document.addEventListener("mousedown", onOutside);
    window.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("mousedown", onOutside);
      window.removeEventListener("keydown", onKey);
    };
  }, [open]);

  return (
    <div ref={rootRef} className="relative">
      <button
        type="button"
        title={`${fullName} (${ROLE_LABELS[role]})`}
        aria-label="Open administrator profile menu"
        aria-expanded={open}
        onClick={() => setOpen((v) => !v)}
        className="h-9 inline-flex items-center gap-2 rounded-md border border-rpp-border bg-white px-2.5 hover:border-slate-400 hover:bg-slate-50 focus:outline-none focus:ring-2 focus:ring-rpp-green/25 transition-colors"
      >
        <div className="w-6 h-6 rounded-full bg-rpp-green-soft text-rpp-green flex items-center justify-center shrink-0">
          <User className="w-3.5 h-3.5" />
        </div>
        <div className="hidden sm:block text-left">
          <div className="text-xs font-bold text-rpp-text whitespace-nowrap leading-tight">
            {fullName}
          </div>
          <div className="text-[10px] font-semibold text-rpp-green leading-tight">
            {ROLE_LABELS[role]}
          </div>
        </div>
        <ChevronDown className="w-3.5 h-3.5 text-rpp-muted shrink-0" />
      </button>

      {open && (
        <div
          ref={menuRef}
          className="absolute right-0 mt-1.5 w-60 z-50 rounded-md border border-rpp-border bg-white shadow-md overflow-hidden"
        >
          <div className="px-3.5 py-2.5 border-b border-rpp-border-light bg-rpp-bg">
            <p className="text-xs font-bold text-rpp-text truncate">{fullName}</p>
            <p className="text-[11px] text-rpp-muted truncate">{email}</p>
            <span className="mt-1 inline-flex items-center gap-1 px-2 py-0.5 rounded text-[10px] font-bold bg-rpp-green-soft text-rpp-green">
              <ShieldCheck className="w-3 h-3" />
              {ROLE_LABELS[role]}
              {isDemo ? " (Demo)" : ""}
            </span>
          </div>
          <div className="p-1">
            <button
              type="button"
              onClick={() => {
                setOpen(false);
                onOpenSettings();
              }}
              className="w-full flex items-center gap-2 px-3 py-2 rounded text-xs font-semibold text-rpp-text hover:bg-slate-50"
            >
              <Settings className="w-3.5 h-3.5 text-rpp-muted" />
              Account & Settings
            </button>
            <button
              type="button"
              onClick={() => {
                setOpen(false);
                onSignOut();
              }}
              className="w-full flex items-center gap-2 px-3 py-2 rounded text-xs font-semibold text-rpp-red hover:bg-rpp-red-soft"
            >
              <LogOut className="w-3.5 h-3.5" />
              Sign Out
            </button>
          </div>
        </div>
      )}
    </div>
  );
}

