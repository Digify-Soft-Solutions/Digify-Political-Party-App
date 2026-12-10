"use client";

import { BaseDropdown } from "./BaseDropdown";

export function DateFilterDropdown({
  value,
  onChange,
}: {
  value: string;
  onChange: (val: string) => void;
}) {
  return (
    <BaseDropdown
      ariaLabel="Filter by date range"
      value={value}
      onChange={onChange}
      options={[
        { value: "all", label: "All Dates" },
        { value: "today", label: "Today" },
        { value: "7d", label: "Last 7 Days" },
        { value: "30d", label: "Last 30 Days" },
      ]}
      className="min-w-[135px]"
    />
  );
}

