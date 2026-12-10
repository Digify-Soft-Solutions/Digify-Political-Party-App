"use client";

import { BaseDropdown } from "./BaseDropdown";

export function StatusFilterDropdown({
  value,
  onChange,
  options = [
    { value: "all", label: "All Statuses" },
    { value: "published", label: "Published" },
    { value: "draft", label: "Draft" },
    { value: "archived", label: "Archived" },
  ],
}: {
  value: string;
  onChange: (val: string) => void;
  options?: { value: string; label: string }[];
}) {
  return (
    <BaseDropdown
      ariaLabel="Filter by status"
      value={value}
      onChange={onChange}
      options={options}
      className="min-w-[140px]"
    />
  );
}

