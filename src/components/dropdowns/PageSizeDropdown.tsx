"use client";

import { BaseDropdown } from "./BaseDropdown";

export function PageSizeDropdown({
  value,
  onChange,
}: {
  value: number;
  onChange: (size: number) => void;
}) {
  return (
    <BaseDropdown
      ariaLabel="Rows per page"
      value={String(value)}
      onChange={(v) => onChange(Number(v))}
      options={[
        { value: "10", label: "10 rows" },
        { value: "25", label: "25 rows" },
        { value: "50", label: "50 rows" },
      ]}
      className="min-w-[100px]"
    />
  );
}

