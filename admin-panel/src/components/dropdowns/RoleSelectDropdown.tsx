"use client";

import { AdminRole } from "@/types";
import { BaseDropdown } from "./BaseDropdown";

export function RoleSelectDropdown({
  label,
  value,
  onChange,
}: {
  label?: string;
  value: AdminRole;
  onChange: (val: AdminRole) => void;
}) {
  return (
    <BaseDropdown<AdminRole>
      label={label}
      ariaLabel="Select admin role"
      value={value}
      onChange={onChange}
      options={[
        { value: "super_admin", label: "Super Admin" },
        { value: "content_editor", label: "Content Editor" },
        { value: "support_admin", label: "Support Admin" },
      ]}
      className="w-full"
    />
  );
}

