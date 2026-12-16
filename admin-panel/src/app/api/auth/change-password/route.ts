import { NextRequest, NextResponse } from "next/server";
import {
  checkRateLimit,
  getClientIp,
  rateLimitResponse,
  verifySameOrigin,
} from "@/lib/security/rateLimit";
import { createSupabaseServerClient } from "@/lib/supabase/server";
import { validateStrongPassword, verifyPasswordReauth } from "@/lib/supabase/admin";

export async function POST(req: NextRequest) {
  try {
    const csrfError = verifySameOrigin(req);
    if (csrfError) return csrfError;

    const rl = checkRateLimit(`change-pw:${getClientIp(req)}`, 5, 60_000);
    if (!rl.allowed) return rateLimitResponse(rl.retryAfterSeconds);

    const supabase = await createSupabaseServerClient();
    const {
      data: { user },
      error: authError,
    } = await supabase.auth.getUser();

    if (authError || !user || !user.email) {
      return NextResponse.json(
        { error: "Authentication required. Please sign in again." },
        { status: 401 }
      );
    }

    const body = (await req.json()) as {
      currentPassword?: string;
      newPassword?: string;
      captchaToken?: string;
    };

    if (!body.currentPassword) {
      return NextResponse.json(
        { error: "Please enter your current password." },
        { status: 400 }
      );
    }

    const pwErr = validateStrongPassword(body.newPassword || "");
    if (pwErr) {
      return NextResponse.json({ error: pwErr }, { status: 400 });
    }

    if (body.currentPassword === body.newPassword) {
      return NextResponse.json(
        { error: "New password must be different from your current password." },
        { status: 400 }
      );
    }

    const reauth = await verifyPasswordReauth(
      user.email,
      body.currentPassword,
      body.captchaToken
    );
    if (!reauth.ok) {
      return NextResponse.json({ error: reauth.error }, { status: 401 });
    }

    const { error: updateErr } = await supabase.auth.updateUser({
      password: body.newPassword,
    });

    if (updateErr) {
      return NextResponse.json(
        { error: "Unable to update your password. Please try again." },
        { status: 400 }
      );
    }

    return NextResponse.json({ ok: true });
  } catch {
    return NextResponse.json(
      { error: "Unable to update your password right now." },
      { status: 500 }
    );
  }
}

