"use client";

import React, { useEffect, useRef } from "react";
import { AlertTriangle, RotateCcw, ShieldCheck, X } from "lucide-react";
import { ConfirmationOperationType } from "@/contexts/ConfirmationModalContext";
import { animateModalEnter } from "@/lib/gsap";

let activeModalCount = 0;

export function useModalAccessibility(
  isOpen: boolean,
  containerRef: React.RefObject<HTMLElement | null>,
  onClose: () => void
) {
  const prevFocusRef = useRef<HTMLElement | null>(null);
  const onCloseRef = useRef(onClose);

  useEffect(() => {
    onCloseRef.current = onClose;
  }, [onClose]);

  useEffect(() => {
    if (!isOpen) return;
    prevFocusRef.current = document.activeElement as HTMLElement | null;
    activeModalCount += 1;
    document.body.style.overflow = "hidden";
    animateModalEnter(containerRef.current);

    const timer = setTimeout(() => {
      const focusables = containerRef.current?.querySelectorAll<HTMLElement>(
        'input:not([disabled]), textarea:not([disabled]), select:not([disabled]), button:not([disabled]), [tabindex]:not([tabindex="-1"])'
      );
      if (focusables && focusables.length > 0) {
        focusables[0].focus();
      }
    }, 10);

    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        e.preventDefault();
        onCloseRef.current();
        return;
      }
      if (e.key === "Tab" && containerRef.current) {
        const focusables = Array.from(
          containerRef.current.querySelectorAll<HTMLElement>(
            'button:not([disabled]), input:not([disabled]), textarea:not([disabled]), select:not([disabled]), [tabindex]:not([tabindex="-1"])'
          )
        );
        if (focusables.length === 0) return;
        const first = focusables[0];
        const last = focusables[focusables.length - 1];
        if (e.shiftKey && document.activeElement === first) {
          e.preventDefault();
          last.focus();
        } else if (!e.shiftKey && document.activeElement === last) {
          e.preventDefault();
          first.focus();
        }
      }
    };

    window.addEventListener("keydown", onKeyDown);
    return () => {
      clearTimeout(timer);
      activeModalCount = Math.max(0, activeModalCount - 1);
      if (activeModalCount === 0) {
        document.body.style.overflow = "";
      }
      window.removeEventListener("keydown", onKeyDown);
      prevFocusRef.current?.focus();
    };
  }, [isOpen, containerRef]);
}

export function AccessibleModalFrame({
  open,
  onClose,
  zIndexClass = "z-[80]",
  maxWidthClass = "max-w-lg",
  align = "center",
  children,
}: {
  open: boolean;
  onClose: () => void;
  zIndexClass?: string;
  maxWidthClass?: string;
  align?: "center" | "right";
  children: React.ReactNode;
}) {
  const containerRef = useRef<HTMLDivElement>(null);
  useModalAccessibility(open, containerRef, onClose);

  if (!open) return null;

  if (align === "right") {
    return (
      <div role="dialog" aria-modal="true" className={`fixed inset-0 ${zIndexClass} flex justify-end`}>
        <div onClick={onClose} className="fixed inset-0 bg-slate-900/40" />
        <div
          ref={containerRef}
          className={`relative z-10 w-full ${maxWidthClass} bg-white h-full border-l border-rpp-border shadow-elevated overflow-y-auto`}
        >
          {children}
        </div>
      </div>
    );
  }

  return (
    <div
      role="dialog"
      aria-modal="true"
      className={`fixed inset-0 ${zIndexClass} flex items-center justify-center p-4`}
    >
      <div onClick={onClose} className="fixed inset-0 bg-slate-900/45" />
      <div
        ref={containerRef}
        className={`relative z-10 w-full ${maxWidthClass} max-h-[90dvh] overflow-y-auto bg-white rounded-lg border border-rpp-border shadow-lg`}
      >
        {children}
      </div>
    </div>
  );
}

interface CentralConfirmationModalProps {
  isOpen: boolean;
  onClose: () => void;
  type: ConfirmationOperationType;
  title: string;
  message: string;
  description?: string;
  onRetry?: () => void;
}

export const CentralConfirmationModal: React.FC<CentralConfirmationModalProps> = ({
  isOpen,
  onClose,
  type,
  title,
  message,
  description,
  onRetry,
}) => {
  const cardRef = useRef<HTMLDivElement>(null);
  const isError = type === "error";

  useModalAccessibility(isOpen, cardRef, onClose);

  if (!isOpen) return null;

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-labelledby="rpp-confirmation-title"
      aria-describedby="rpp-confirmation-message"
      className="fixed inset-0 z-[9999] flex items-center justify-center p-4"
    >
      <div
        onClick={onClose}
        className="fixed inset-0 bg-slate-900/45 backdrop-blur-[1px]"
      />
      <div
        ref={cardRef}
        className="relative z-10 w-full max-w-sm bg-white rounded-lg border border-rpp-border shadow-lg p-6 text-center"
      >
        <button
          type="button"
          onClick={onClose}
          aria-label="Close dialog"
          className="absolute top-3.5 right-3.5 p-1.5 rounded text-rpp-muted hover:text-rpp-text hover:bg-slate-100"
        >
          <X className="w-4 h-4" />
        </button>

        <div className="flex justify-center mb-4">
          {isError ? (
            <div className="relative flex items-center justify-center w-16 h-16 rounded-full bg-rpp-red-soft border border-red-200 text-rpp-red">
              <AlertTriangle className="w-8 h-8 stroke-[2.2]" />
            </div>
          ) : (
            <div className="relative flex items-center justify-center w-16 h-16 rounded-full bg-rpp-green-soft border border-emerald-200 text-rpp-green">
              <span className="absolute inset-0 rounded-full bg-emerald-400/20 rpp-success-glow pointer-events-none" />
              <svg className="w-10 h-10 text-rpp-green relative z-10" viewBox="0 0 52 52" fill="none">
                <circle
                  className="rpp-circle-draw"
                  cx="26"
                  cy="26"
                  r="24"
                  stroke="currentColor"
                  strokeWidth="3.2"
                  strokeLinecap="round"
                />
                <path
                  className="rpp-check-draw"
                  d="M15 27L23 35L37 19"
                  stroke="currentColor"
                  strokeWidth="3.6"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                />
              </svg>
            </div>
          )}
        </div>

        <div className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded text-[11px] font-bold uppercase tracking-wider mb-2 bg-slate-50 border border-rpp-border-light">
          <ShieldCheck className={`w-3.5 h-3.5 ${isError ? "text-rpp-red" : "text-rpp-green"}`} />
          <span className={isError ? "text-rpp-red" : "text-rpp-green"}>
            {isError ? "Action Error" : "Action Confirmed"}
          </span>
        </div>

        <h3 id="rpp-confirmation-title" className="text-lg font-bold text-rpp-text">
          {title}
        </h3>
        <p id="rpp-confirmation-message" className="text-xs font-medium text-rpp-muted mt-1.5 leading-relaxed">
          {message}
        </p>

        {description && (
          <p className="mt-2 text-[11px] font-mono text-rpp-muted bg-slate-50 border border-rpp-border-light rounded px-2.5 py-1 truncate">
            {description}
          </p>
        )}

        <div className="mt-5 flex items-center justify-center gap-2">
          {isError && onRetry && (
            <button
              type="button"
              onClick={() => {
                onClose();
                onRetry();
              }}
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-md text-xs font-semibold border border-rpp-border bg-white text-rpp-text hover:bg-slate-50"
            >
              <RotateCcw className="w-3.5 h-3.5" />
              Retry
            </button>
          )}
          <button
            type="button"
            onClick={onClose}
            className={`px-5 py-2 rounded-md text-xs font-semibold text-white ${
              isError ? "bg-rpp-red hover:bg-red-700" : "bg-rpp-green hover:bg-rpp-green-dark"
            }`}
          >
            {isError ? "Close" : "Continue"}
          </button>
        </div>
      </div>
    </div>
  );
};

export const SuccessOverlay = CentralConfirmationModal;
export const ErrorModal = CentralConfirmationModal;
