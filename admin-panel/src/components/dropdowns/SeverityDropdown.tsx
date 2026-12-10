"use client";

import { BaseDropdown } from "./BaseDropdown";

export function SeverityDropdown({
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
    { value: "low", label: "Low" },
    { value: "medium", label: "Medium" },
    { value: "high", label: "High" },
    { value: "critical", label: "Critical" },
  ];
  return (
    <BaseDropdown
      label={label}
      ariaLabel="Select severity"
      value={value}
      onChange={onChange}
      options={includeAll ? [{ value: "all", label: "All Severities" }, ...base] : base}
      className="min-w-[140px]"
    />
  );
}

