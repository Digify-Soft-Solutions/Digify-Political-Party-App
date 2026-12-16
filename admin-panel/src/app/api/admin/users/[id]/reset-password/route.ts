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
  validateStrongPassword,
  verifyPasswordReauth,
} from "@/lib/supabase/admin";

export async function POST(
  req: NextRequest,
  context: { params: Promise<{ id: string }> }
) {
  try {
    const csrfError = verifySameOrigin(req);
    if (csrfError) return csrfError;

    const rl = checkRateLimit(`admin-reset-pw:${getClientIp(req)}`, 5, 60_000);
    if (!rl.allowed) return rateLimitResponse(rl.retryAfterSeconds);

    const authCheck = await requireActiveSuperAdmin();
    if (!authCheck.ok) {
      return NextResponse.json({ error: authCheck.error }, { status: authCheck.status });
    }

    const { id: targetId } = await context.params;
    const body = (await req.json()) as {
      newPassword?: string;
      currentPassword?: string;
      captchaToken?: string;
    };

    if (!body.currentPassword) {
      return NextResponse.json(
        { error: "Your Super Admin password is required to authorize a password reset." },
        { status: 400 }
      );
    }

    const pwErr = validateStrongPassword(body.newPassword || "");
    if (pwErr) {
      return NextResponse.json({ error: pwErr }, { status: 400 });
    }

    const reauth = await verifyPasswordReauth(
      authCheck.actor.email,
      body.currentPassword,
      body.captchaToken
    );
    if (!reauth.ok) {
      return NextResponse.json({ error: reauth.error }, { status: 401 });
    }

    const adminClient = createSupabaseAdminClient();

    const { data: target } = await adminClient
      .from("admin_users")
      .select("id")
      .eq("id", targetId)
      .maybeSingle();

    if (!target) {
      return NextResponse.json({ error: "Administrator account not found." }, { status: 404 });
    }

    const { error: updateErr } = await adminClient.auth.admin.updateUserById(targetId, {
      password: body.newPassword,
    });

    if (updateErr) {
      return NextResponse.json(
        { error: "Unable to reset password. Please try again." },
        { status: 400 }
      );
    }

    try {
      await adminClient.auth.admin.signOut(targetId, "global");
    } catch {
      // Session revocation is best-effort if no active session exists
    }

    return NextResponse.json({ ok: true });
  } catch (err) {
    if (err instanceof AdminConfigError) {
      return NextResponse.json({ error: err.message }, { status: 503 });
    }
    return NextResponse.json(
      { error: "Unable to reset administrator password right now." },
      { status: 500 }
    );
  }
}

