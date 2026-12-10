import { AdminRole, IssuePlatform, IssueStatus } from "@/types";

export function formatPlatform(platform: IssuePlatform | string): string {
  const map: Record<string, string> = {
    mobile_android: "Android Application",
    mobile_ios: "iOS Application",
    admin_web: "Admin Portal",
    website: "Public Website",
    backend: "Backend / Database",
  };
  return map[platform] || platform;
}

export function formatRole(role: AdminRole | string): string {
  const map: Record<string, string> = {
    super_admin: "Super Admin",
    content_editor: "Content Editor",
    support_admin: "Support Admin",
  };
  return map[role] || role;
}

export function formatIssueStatus(status: IssueStatus | string): string {
  const map: Record<string, string> = {
    open: "Open",
    in_progress: "In Progress",
    resolved: "Resolved",
    closed: "Closed",
  };
  return map[status] || status;
}

export function formatVertical(vertical: "national" | "mens" | "womens" | string): string {
  const map: Record<string, string> = {
    national: "National Leadership",
    mens: "Men's Wing",
    womens: "Women's Wing",
  };
  return map[vertical] || vertical;
}

export function formatDocCategory(category: string): string {
  const map: Record<string, string> = {
    constitution: "Constitution",
    circular: "Official Circular",
    policy: "Policy",
    general: "General Document",
  };
  return map[category] || category;
}

export function getTodayIstDateString(): string {
  return new Date().toLocaleDateString("en-CA", { timeZone: "Asia/Kolkata" });
}

export function formatNowIstTimestamp(): string {
  const now = new Date();
  const datePart = now.toLocaleDateString("en-CA", { timeZone: "Asia/Kolkata" });
  const timePart = now.toLocaleTimeString("en-GB", {
    timeZone: "Asia/Kolkata",
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  });
  return `${datePart} ${timePart} IST`;
}

/**
 * Evaluates date filter ('all' | 'today' | '7d' | '30d') against ISO YYYY-MM-DD
 * or 'YYYY-MM-DD HH:mm IST' timestamps using Indian Standard Time (Asia/Kolkata).
 */
export function matchesDateFilter(dateStr: string | null | undefined, filter: string): boolean {
  if (!filter || filter === "all") return true;
  if (!dateStr) return false;
  const isoPart = dateStr.slice(0, 10);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(isoPart)) return false;

  const target = new Date(`${isoPart}T00:00:00+05:30`);
  if (Number.isNaN(target.getTime())) return false;

  const todayIso = getTodayIstDateString();
  const today = new Date(`${todayIso}T00:00:00+05:30`);
  const diffDays = Math.floor((today.getTime() - target.getTime()) / (1000 * 60 * 60 * 24));

  if (filter === "today") return diffDays === 0;
  if (filter === "7d") return diffDays >= 0 && diffDays <= 7;
  if (filter === "30d") return diffDays >= 0 && diffDays <= 30;
  return true;
}

