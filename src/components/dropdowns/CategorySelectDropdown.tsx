"use client";

import { BaseDropdown } from "./BaseDropdown";

export function CategorySelectDropdown({
  label,
  value,
  onChange,
  includeAll = true,
}: {
  label?: string;
  value: string;
  onChange: (val: string) => void;
  includeAll?: boolean;
}) {
  const base = [
    { value: "constitution", label: "Constitution" },
    { value: "circular", label: "Circular" },
    { value: "policy", label: "Policy" },
    { value: "general", label: "General" },
  ];
  return (
    <BaseDropdown
      label={label}
      ariaLabel="Select category"
      value={value}
      onChange={onChange}
      options={includeAll ? [{ value: "all", label: "All Categories" }, ...base] : base}
      className="min-w-[150px]"
    />
  );
}

