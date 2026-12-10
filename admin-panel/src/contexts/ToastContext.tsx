"use client";

import React, { createContext, useCallback, useContext, useEffect, useRef, useState } from "react";
import { AlertCircle, CheckCircle2, Info, X } from "lucide-react";
import { animateToastEnter } from "@/lib/gsap";

export type ToastVariant = "success" | "error" | "info";

interface ToastItem {
  id: string;
  title: string;
  message?: string;
  variant: ToastVariant;
}

interface ToastContextValue {
  pushToast: (title: string, message?: string, variant?: ToastVariant) => void;
}

const ToastContext = createContext<ToastContextValue | undefined>(undefined);

function ToastCard({ item, onClose }: { item: ToastItem; onClose: (id: string) => void }) {
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    animateToastEnter(ref.current);
  }, []);

  const icon =
    item.variant === "error" ? (
      <AlertCircle className="w-4 h-4 text-rpp-red shrink-0" />
    ) : item.variant === "info" ? (
      <Info className="w-4 h-4 text-rpp-green shrink-0" />
    ) : (
      <CheckCircle2 className="w-4 h-4 text-emerald-700 shrink-0" />
    );

  return (
    <div
      ref={ref}
      role="status"
      className="w-full max-w-sm bg-white border border-rpp-border rounded-xl shadow-elevated px-3.5 py-3 flex items-start gap-2.5"
    >
      <div className="mt-0.5">{icon}</div>
      <div className="flex-1 min-w-0">
        <p className="text-xs font-bold text-rpp-text">{item.title}</p>
        {item.message && <p className="text-[11px] text-rpp-muted mt-0.5">{item.message}</p>}
      </div>
      <button
        type="button"
        onClick={() => onClose(item.id)}
        aria-label="Dismiss notification"
        className="p-1 rounded-md text-rpp-muted hover:text-rpp-text hover:bg-slate-100"
      >
        <X className="w-3.5 h-3.5" />
      </button>
    </div>
  );
}

export function ToastProvider({ children }: { children: React.ReactNode }) {
  const [toasts, setToasts] = useState<ToastItem[]>([]);

  const dismiss = useCallback((id: string) => {
    setToasts((prev) => prev.filter((t) => t.id !== id));
  }, []);

  const pushToast = useCallback(
    (title: string, message?: string, variant: ToastVariant = "success") => {
      const id = `toast-${Date.now()}-${Math.random().toString(36).slice(2, 6)}`;
      setToasts((prev) => [...prev.slice(-3), { id, title, message, variant }]);
      setTimeout(() => dismiss(id), 3200);
    },
    [dismiss]
  );

  return (
    <ToastContext.Provider value={{ pushToast }}>
      {children}
      <div
        aria-live="polite"
        className="fixed top-4 right-4 z-[9500] flex flex-col gap-2 pointer-events-none w-[calc(100%-2rem)] max-w-sm"
      >
        {toasts.map((item) => (
          <div key={item.id} className="pointer-events-auto">
            <ToastCard item={item} onClose={dismiss} />
          </div>
        ))}
      </div>
    </ToastContext.Provider>
  );
}

export function useToast() {
  const ctx = useContext(ToastContext);
  if (!ctx) throw new Error("useToast must be used inside ToastProvider");
  return ctx;
}

