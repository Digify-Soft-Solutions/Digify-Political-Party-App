import { NextRequest, NextResponse } from "next/server";
import {
  checkRateLimit,
  getClientIp,
  rateLimitResponse,
  verifySameOrigin,
} from "@/lib/security/rateLimit";
import {
  AdminConfigError,
  createSupabaseAdminClient,
  requireActiveSuperAdmin,
  validateOptionalMobile,
  validateStrongPassword,
} from "@/lib/supabase/admin";
import { AdminRole } from "@/types";

const ALLOWED_ROLES: AdminRole[] = ["super_admin", "content_editor", "support_admin"];

export async function POST(req: NextRequest) {
  try {
    const csrfError = verifySameOrigin(req);
    if (csrfError) return csrfError;

    const rl = checkRateLimit(`admin-create:${getClientIp(req)}`, 10, 60_000);
    if (!rl.allowed) return rateLimitResponse(rl.retryAfterSeconds);

    const authCheck = await requireActiveSuperAdmin();
    if (!authCheck.ok) {
      return NextResponse.json({ error: authCheck.error }, { status: authCheck.status });
    }

    const body = (await req.json()) as {
      fullName?: string;
      email?: string;
      mobileNumber?: string;
      password?: string;
      role?: AdminRole;
      isActive?: boolean;
    };

    const fullName = body.fullName?.trim() || "";
    const email = body.email?.trim().toLowerCase() || "";
    const mobileNumber = body.mobileNumber?.trim() || null;
    const password = body.password || "";
    const role = body.role;
    const isActive = body.isActive ?? true;

    if (fullName.length < 2) {
      return NextResponse.json(
        { error: "Full name must be at least 2 characters." },
        { status: 400 }
      );
    }
    if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      return NextResponse.json(
        { error: "Please enter a valid email address." },
        { status: 400 }
      );
    }
    if (!role || !ALLOWED_ROLES.includes(role)) {
      return NextResponse.json({ error: "Invalid administrator role." }, { status: 400 });
    }

    const mobileErr = validateOptionalMobile(mobileNumber);
    if (mobileErr) {
      return NextResponse.json({ error: mobileErr }, { status: 400 });
    }

    const pwErr = validateStrongPassword(password);
    if (pwErr) {
      return NextResponse.json({ error: pwErr }, { status: 400 });
    }

    const adminClient = createSupabaseAdminClient();

    // Check duplicate email in public.admin_users
    const { data: existingProfile } = await adminClient
      .from("admin_users")
      .select("id")
      .ilike("email", email)
      .maybeSingle();

    if (existingProfile) {
      return NextResponse.json(
        { error: "An administrator account with this email already exists." },
        { status: 409 }
      );
    }

    // 1. Create Supabase Auth account directly (no SMTP / email_confirm: true)
    const { data: createdAuth, error: createAuthError } =
      await adminClient.auth.admin.createUser({
        email,
        password,
        email_confirm: true,
        ban_duration: isActive ? "none" : "876000h",
        user_metadata: {
          full_name: fullName,
          ...(mobileNumber ? { mobile_number: mobileNumber } : {}),
        },
      });

    if (createAuthError || !createdAuth.user) {
      const msg = createAuthError?.message?.toLowerCase().includes("already")
        ? "An authentication account with this email already exists."
        : "Unable to create authentication account. Please try again.";
      return NextResponse.json({ error: msg }, { status: 400 });
    }

    const newUserId = createdAuth.user.id;

    // 2. Insert corresponding profile in public.admin_users
    const insertPayload: Record<string, unknown> = {
      id: newUserId,
      email,
      full_name: fullName,
      role,
      is_active: isActive,
    };
    if (mobileNumber) {
      insertPayload.mobile_number = mobileNumber;
    }

    let { error: insertError } = await adminClient
      .from("admin_users")
      .insert(insertPayload);

    // Graceful fallback if migration 0006 (mobile_number column) has not been executed yet
    if (insertError && mobileNumber && insertError.message?.toLowerCase().includes("mobile_number")) {
      const fallbackPayload = {
        id: newUserId,
        email,
        full_name: fullName,
        role,
        is_active: isActive,
      };
      const retry = await adminClient.from("admin_users").insert(fallbackPayload);
      insertError = retry.error;
    }

    if (insertError) {
      // Roll back Auth user so no orphaned authentication account remains
      await adminClient.auth.admin.deleteUser(newUserId);
      return NextResponse.json(
        { error: "Unable to save administrator profile. Account creation was rolled back." },
        { status: 500 }
      );
    }

    return NextResponse.json(
      {
        user: {
          id: newUserId,
          email,
          fullName,
          mobileNumber: mobileNumber || undefined,
          role,
          isActive,
        },
      },
      { status: 201 }
    );
  } catch (err) {
    if (err instanceof AdminConfigError) {
      return NextResponse.json({ error: err.message }, { status: 503 });
    }
    return NextResponse.json(
      { error: "Unable to create administrator account right now." },
      { status: 500 }
    );
  }
}

