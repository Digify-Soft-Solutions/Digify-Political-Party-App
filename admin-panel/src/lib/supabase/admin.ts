import { createClient } from "@supabase/supabase-js";
import { createSupabaseServerClient } from "./server";
import { getSupabaseEnv } from "./env";
import { AdminRole } from "@/types";

export class AdminConfigError extends Error {
  constructor(message: string) {
    super(message);
    this.name = "AdminConfigError";
  }
}

/**
 * Server-only Supabase Admin client using SUPABASE_SECRET_KEY.
 * Never import this module from client components or expose SUPABASE_SECRET_KEY to the browser.
 */
export function createSupabaseAdminClient() {
  const { url } = getSupabaseEnv();
  const secretKey = process.env.SUPABASE_SECRET_KEY?.trim();

  if (!secretKey || secretKey.includes("YOUR_SECRET_KEY_HERE")) {
    throw new AdminConfigError(
      "Server-side account management is not configured. Set SUPABASE_SECRET_KEY in your server environment variables."
    );
  }

  return createClient(url, secretKey, {
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  });
}

export interface VerifiedSuperAdmin {
  id: string;
  email: string;
  fullName: string;
  role: AdminRole;
}

/**
 * Verifies the requesting user's authenticated session and confirms
 * their live active Super Admin status from public.admin_users.
 */
export async function requireActiveSuperAdmin(): Promise<
  { ok: true; actor: VerifiedSuperAdmin } | { ok: false; status: number; error: string }
> {
  const supabase = await createSupabaseServerClient();
  const {
    data: { user },
    error: authError,
  } = await supabase.auth.getUser();

  if (authError || !user) {
    return { ok: false, status: 401, error: "Authentication required. Please sign in again." };
  }

  const { data: profile, error: profileError } = await supabase
    .from("admin_users")
    .select("id, email, full_name, role, is_active")
    .eq("id", user.id)
    .maybeSingle();

  if (profileError || !profile) {
    return { ok: false, status: 403, error: "Administrator profile not found." };
  }

  if (!profile.is_active) {
    return { ok: false, status: 403, error: "Your administrator account is inactive." };
  }

  if (profile.role !== "super_admin") {
    return {
      ok: false,
      status: 403,
      error: "Only an active Super Admin can perform account management operations.",
    };
  }

  return {
    ok: true,
    actor: {
      id: profile.id,
      email: profile.email,
      fullName: profile.full_name,
      role: profile.role as AdminRole,
    },
  };
}

/**
 * Re-authenticates an administrator's password via Supabase Auth without persisting session state.
 */
export async function verifyPasswordReauth(
  email: string,
  password: string,
  captchaToken?: string
): Promise<{ ok: true } | { ok: false; error: string }> {
  const { url, publishableKey } = getSupabaseEnv();
  const verifier = createClient(url, publishableKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });

  const { error } = await verifier.auth.signInWithPassword({
    email,
    password,
    options: captchaToken ? { captchaToken } : undefined,
  });

  if (error) {
    return {
      ok: false,
      error: "Password verification failed. Please check your current password and security check.",
    };
  }

  return { ok: true };
}

export function validateStrongPassword(password: string): string | null {
  if (password.length < 10) {
    return "Password must be at least 10 characters long.";
  }
  if (!/[A-Z]/.test(password)) {
    return "Password must include at least one uppercase letter.";
  }
  if (!/[a-z]/.test(password)) {
    return "Password must include at least one lowercase letter.";
  }
  if (!/[0-9]/.test(password)) {
    return "Password must include at least one number.";
  }
  if (!/[^A-Za-z0-9]/.test(password)) {
    return "Password must include at least one special character.";
  }
  return null;
}

export function validateOptionalMobile(mobile?: string | null): string | null {
  if (!mobile || !mobile.trim()) return null;
  const cleaned = mobile.trim();
  if (!/^\+?[0-9\s\-()]{7,20}$/.test(cleaned)) {
    return "Please enter a valid mobile number with country code (e.g. +91 9876543210).";
  }
  return null;
}

export async function countOtherActiveSuperAdmins(
  adminClient: ReturnType<typeof createSupabaseAdminClient>,
  excludeUserId: string
): Promise<number> {
  const { count, error } = await adminClient
    .from("admin_users")
    .select("id", { count: "exact", head: true })
    .eq("role", "super_admin")
    .eq("is_active", true)
    .neq("id", excludeUserId);

  if (error) {
    throw new Error("Unable to verify active Super Admin safeguards.");
  }
  return count ?? 0;
}

