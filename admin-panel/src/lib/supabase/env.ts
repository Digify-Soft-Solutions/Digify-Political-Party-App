export interface SupabaseEnvConfig {
  url: string;
  publishableKey: string;
}

/**
 * Returns true only when both public Supabase environment variables are set
 * and are not placeholder values.
 */
export function isSupabaseConfigured(): boolean {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL?.trim() ?? "";
  const key = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY?.trim() ?? "";
  return (
    url.startsWith("https://") &&
    !url.includes("YOUR_PROJECT_REF") &&
    key.length > 0 &&
    !key.includes("YOUR_PUBLISHABLE_KEY_HERE")
  );
}

/**
 * Returns validated Supabase environment variables or throws a clear error
 * without exposing secret credentials.
 */
export function getSupabaseEnv(): SupabaseEnvConfig {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL?.trim();
  const publishableKey = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY?.trim();

  if (!url || !publishableKey || !isSupabaseConfigured()) {
    throw new Error(
      "Supabase environment variables (NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY) are missing or unconfigured."
    );
  }

  return { url, publishableKey };
}

