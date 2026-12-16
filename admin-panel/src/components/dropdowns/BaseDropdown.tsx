"use client";

import React, { useEffect, useRef, useState } from "react";
import { Check, ChevronDown } from "lucide-react";
import { animateDropdownOpen } from "@/lib/gsap";

export interface DropdownOption<T extends string = string> {
  value: T;
  label: string;
}

interface BaseDropdownProps<T extends string = string> {
  label?: string;
  ariaLabel: string;
  value: T;
  options: DropdownOption<T>[];
  onChange: (value: T) => void;
  disabled?: boolean;
  className?: string;
}

export function BaseDropdown<T extends string = string>({
  label,
  ariaLabel,
  value,
  options,
  onChange,
  disabled = false,
  className = "",
}: BaseDropdownProps<T>) {
  const [open, setOpen] = useState(false);
  const [openUpward, setOpenUpward] = useState(false);
  const [highlightedIdx, setHighlightedIdx] = useState(0);
  const rootRef = useRef<HTMLDivElement>(null);
  const menuRef = useRef<HTMLDivElement>(null);

  const selected = options.find((o) => o.value === value) || options[0];

  useEffect(() => {
    if (!open) return;
    if (rootRef.current) {
      const rect = rootRef.current.getBoundingClientRect();
      const spaceBelow = window.innerHeight - rect.bottom;
      setOpenUpward(spaceBelow < 220 && rect.top > 220);
    }
    const currentIdx = Math.max(0, options.findIndex((o) => o.value === value));
    setHighlightedIdx(currentIdx);
    animateDropdownOpen(menuRef.current);

    const onClickOutside = (e: MouseEvent) => {
      if (rootRef.current && !rootRef.current.contains(e.target as Node)) {
        setOpen(false);
      }
    };
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        e.preventDefault();
        setOpen(false);
      } else if (e.key === "ArrowDown") {
        e.preventDefault();
        setHighlightedIdx((i) => (i + 1) % options.length);
      } else if (e.key === "ArrowUp") {
        e.preventDefault();
        setHighlightedIdx((i) => (i - 1 + options.length) % options.length);
      } else if (e.key === "Home") {
        e.preventDefault();
        setHighlightedIdx(0);
      } else if (e.key === "End") {
        e.preventDefault();
        setHighlightedIdx(options.length - 1);
      } else if (e.key === "Enter" || e.key === " ") {
        e.preventDefault();
        const opt = options[highlightedIdx];
        if (opt) {
          onChange(opt.value);
          setOpen(false);
        }
      }
    };
    document.addEventListener("mousedown", onClickOutside);
    window.addEventListener("keydown", onKeyDown);
    return () => {
      document.removeEventListener("mousedown", onClickOutside);
      window.removeEventListener("keydown", onKeyDown);
    };
  }, [open, options, value, highlightedIdx, onChange]);

  return (
    <div ref={rootRef} className={`relative inline-block text-left ${className}`}>
      {label && (
        <span className="block text-[11px] font-semibold text-rpp-muted mb-1">{label}</span>
      )}
      <button
        type="button"
        disabled={disabled}
        aria-label={ariaLabel}
        aria-haspopup="listbox"
        aria-expanded={open}
        onClick={() => {
          if (!disabled) setOpen((v) => !v);
        }}
        className="w-full h-9 inline-flex items-center justify-between gap-2 rounded-md border border-rpp-border bg-white px-3 text-xs font-semibold text-rpp-text hover:border-slate-400 hover:bg-slate-50/70 focus:outline-none focus:ring-2 focus:ring-rpp-green/25 disabled:opacity-50 disabled:cursor-not-allowed transition-colors"
      >
        <span className="truncate">{selected?.label}</span>
        <ChevronDown
          className={`w-3.5 h-3.5 text-rpp-muted shrink-0 transition-transform duration-150 ${
            open ? "rotate-180" : ""
          }`}
        />
      </button>

      {open && (
        <div
          ref={menuRef}
          role="listbox"
          className={`absolute left-0 right-0 min-w-[164px] z-50 rounded-md border border-rpp-border bg-white shadow-md py-1 max-h-60 overflow-y-auto ${
            openUpward ? "bottom-full mb-1.5" : "top-full mt-1.5"
          }`}
        >
          {options.map((opt, idx) => {
            const active = opt.value === value;
            const highlighted = idx === highlightedIdx;
            return (
              <button
                key={opt.value}
                type="button"
                role="option"
                aria-selected={active}
                onMouseEnter={() => setHighlightedIdx(idx)}
                onClick={() => {
                  onChange(opt.value);
                  setOpen(false);
                }}
                className={`w-full px-3 py-2 text-left text-xs flex items-center justify-between gap-2 transition-colors ${
                  active
                    ? "bg-rpp-green-soft text-rpp-green font-bold"
                    : highlighted
                      ? "bg-slate-100 text-rpp-text font-semibold"
                      : "text-rpp-text hover:bg-slate-50 font-medium"
                }`}
              >
                <span className="truncate">{opt.label}</span>
                {active && <Check className="w-3.5 h-3.5 shrink-0" />}
              </button>
            );
          })}
        </div>
      )}
    </div>
  );
}
