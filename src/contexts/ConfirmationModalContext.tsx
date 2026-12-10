"use client";

import React, { createContext, useCallback, useContext, useRef, useState } from "react";
import { CentralConfirmationModal } from "@/components/modals/CentralConfirmationModal";

export type ConfirmationOperationType =
  | "create"
  | "update"
  | "publish"
  | "archive"
  | "delete"
  | "settings"
  | "error"
  | "default";

export interface ConfirmationOptions {
  type?: ConfirmationOperationType;
  title?: string;
  message?: string;
  description?: string;
  duration?: number;
  onRetry?: () => void;
  onDismiss?: () => void;
}

interface ConfirmationModalContextValue {
  showSuccess: (options?: ConfirmationOptions | string) => void;
  showError: (options?: ConfirmationOptions | string) => void;
  closeModal: () => void;
  isOpen: boolean;
}

const ConfirmationModalContext = createContext<ConfirmationModalContextValue | undefined>(
  undefined
);

export function ConfirmationModalProvider({ children }: { children: React.ReactNode }) {
  const [isOpen, setIsOpen] = useState(false);
  const [modalData, setModalData] = useState<{
    type: ConfirmationOperationType;
    title: string;
    message: string;
    description?: string;
    duration: number;
    onRetry?: () => void;
    onDismiss?: () => void;
  }>({
    type: "default",
    title: "Action Confirmed",
    message: "Demonstration update completed.",
    duration: 2800,
  });

  const timerRef = useRef<ReturnType<typeof setTimeout> | null>(null);

  const closeModal = useCallback(() => {
    if (timerRef.current) {
      clearTimeout(timerRef.current);
      timerRef.current = null;
    }
    setIsOpen(false);
    modalData.onDismiss?.();
  }, [modalData]);

  const showSuccess = useCallback((options?: ConfirmationOptions | string) => {
    if (timerRef.current) clearTimeout(timerRef.current);
    const opts: ConfirmationOptions =
      typeof options === "string" ? { message: options } : options || {};
    const opType = opts.type || "default";
    const defaultTitles: Record<ConfirmationOperationType, string> = {
      create: "Record Created",
      update: "Changes Saved",
      publish: "Published Successfully",
      archive: "Record Archived",
      delete: "Record Removed",
      settings: "Settings Updated",
      error: "Operation Failed",
      default: "Success Confirmed",
    };

    const duration = opts.duration ?? 2600;
    setModalData({
      type: opType,
      title: opts.title || defaultTitles[opType],
      message: opts.message || "Your demonstration update has been saved locally.",
      description: opts.description,
      duration,
      onDismiss: opts.onDismiss,
    });
    setIsOpen(true);

    if (duration > 0) {
      timerRef.current = setTimeout(() => {
        setIsOpen(false);
        opts.onDismiss?.();
      }, duration);
    }
  }, []);

  const showError = useCallback((options?: ConfirmationOptions | string) => {
    if (timerRef.current) clearTimeout(timerRef.current);
    const opts: ConfirmationOptions =
      typeof options === "string" ? { message: options } : options || {};
    setModalData({
      type: "error",
      title: opts.title || "Action Could Not Complete",
      message: opts.message || "Please review the fields and try again.",
      description: opts.description,
      duration: 0,
      onRetry: opts.onRetry,
      onDismiss: opts.onDismiss,
    });
    setIsOpen(true);
  }, []);

  return (
    <ConfirmationModalContext.Provider value={{ showSuccess, showError, closeModal, isOpen }}>
      {children}
      <CentralConfirmationModal
        isOpen={isOpen}
        onClose={closeModal}
        type={modalData.type}
        title={modalData.title}
        message={modalData.message}
        description={modalData.description}
        onRetry={modalData.onRetry}
      />
    </ConfirmationModalContext.Provider>
  );
}

export function useConfirmationModal() {
  const ctx = useContext(ConfirmationModalContext);
  if (!ctx) {
    throw new Error("useConfirmationModal must be used inside ConfirmationModalProvider");
  }
  return ctx;
}

