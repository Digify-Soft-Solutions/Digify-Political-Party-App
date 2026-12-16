import { NextRequest, NextResponse } from "next/server";
import {
  checkRateLimit,
  getClientIp,
  rateLimitResponse,
  verifySameOrigin,
} from "@/lib/security/rateLimit";
import {
  AdminConfigError,
  countOtherActiveSuperAdmins,
  createSupabaseAdminClient,
  requireActiveSuperAdmin,
  validateOptionalMobile,
  verifyPasswordReauth,
} from "@/lib/supabase/admin";
import { AdminRole } from "@/types";

const ALLOWED_ROLES: AdminRole[] = ["super_admin", "content_editor", "support_admin"];

export async function PATCH(
  req: NextRequest,
  context: { params: Promise<{ id: string }> }
) {
  try {
    const csrfError = verifySameOrigin(req);
    if (csrfError) return csrfError;

    const rl = checkRateLimit(`admin-patch:${getClientIp(req)}`, 20, 60_000);
    if (!rl.allowed) return rateLimitResponse(rl.retryAfterSeconds);

    const authCheck = await requireActiveSuperAdmin();
    if (!authCheck.ok) {
      return NextResponse.json({ error: authCheck.error }, { status: authCheck.status });
    }

    const { id: targetId } = await context.params;
    const body = (await req.json()) as {
      fullName?: string;
      mobileNumber?: string | null;
      role?: AdminRole;
      isActive?: boolean;
    };

    const adminClient = createSupabaseAdminClient();

    const { data: target, error: targetError } = await adminClient
      .from("admin_users")
      .select("id, email, full_name, role, is_active")
      .eq("id", targetId)
      .maybeSingle();

    if (targetError || !target) {
      return NextResponse.json({ error: "Administrator account not found." }, { status: 404 });
    }

    const nextRole = body.role ?? (target.role as AdminRole);
    const nextActive = body.isActive ?? Boolean(target.is_active);
    const nextFullName = body.fullName !== undefined ? body.fullName.trim() : target.full_name;
    const nextMobile =
      body.mobileNumber !== undefined ? (body.mobileNumber?.trim() || null) : undefined;

    if (!ALLOWED_ROLES.includes(nextRole)) {
      return NextResponse.json({ error: "Invalid administrator role." }, { status: 400 });
    }
    if (nextFullName.length < 2) {
      return NextResponse.json(
        { error: "Full name must be at least 2 characters." },
        { status: 400 }
      );
    }
    if (nextMobile !== undefined) {
      const mobileErr = validateOptionalMobile(nextMobile);
      if (mobileErr) {
        return NextResponse.json({ error: mobileErr }, { status: 400 });
      }
    }

    // Super Admin safety rules
    if (targetId === authCheck.actor.id) {
      if (!nextActive) {
        return NextResponse.json(
          { error: "You cannot deactivate your own account." },
          { status: 400 }
        );
      }
      if (nextRole !== target.role) {
        return NextResponse.json(
          { error: "You cannot change or demote your own role." },
          { status: 400 }
        );
      }
    }

    if (
      target.role === "super_admin" &&
      target.is_active &&
      (nextRole !== "super_admin" || !nextActive)
    ) {
      const otherSupers = await countOtherActiveSuperAdmins(adminClient, targetId);
      if (otherSupers === 0) {
        return NextResponse.json(
          { error: "Cannot demote or deactivate the last active Super Admin." },
          { status: 400 }
        );
      }
    }

    // Update public.admin_users
    const updatePayload: Record<string, unknown> = {
      full_name: nextFullName,
      role: nextRole,
      is_active: nextActive,
    };
    if (nextMobile !== undefined) {
      updatePayload.mobile_number = nextMobile;
    }

    let { error: updateErr } = await adminClient
      .from("admin_users")
      .update(updatePayload)
      .eq("id", targetId);

    if (
      updateErr &&
      nextMobile !== undefined &&
      updateErr.message?.toLowerCase().includes("mobile_number")
    ) {
      const retry = await adminClient
        .from("admin_users")
        .update({ full_name: nextFullName, role: nextRole, is_active: nextActive })
        .eq("id", targetId);
      updateErr = retry.error;
    }

    if (updateErr) {
      return NextResponse.json(
        { error: updateErr.message || "Unable to update administrator account." },
        { status: 400 }
      );
    }

    // Sync Auth ban/metadata & revoke active sessions when deactivated
    await adminClient.auth.admin.updateUserById(targetId, {
      ban_duration: nextActive ? "none" : "876000h",
      user_metadata: {
        full_name: nextFullName,
        ...(nextMobile !== undefined ? { mobile_number: nextMobile } : {}),
      },
    });

    if (!nextActive && target.is_active) {
      try {
        await adminClient.auth.admin.signOut(targetId, "global");
      } catch {
        // Ban duration already blocks refresh/access; continue cleanly
      }
    }

    return NextResponse.json({ ok: true });
  } catch (err) {
    if (err instanceof AdminConfigError) {
      return NextResponse.json({ error: err.message }, { status: 503 });
    }
    return NextResponse.json(
      { error: "Unable to update administrator account right now." },
      { status: 500 }
    );
  }
}

export async function DELETE(
  req: NextRequest,
  context: { params: Promise<{ id: string }> }
) {
  try {
    const csrfError = verifySameOrigin(req);
    if (csrfError) return csrfError;

    const rl = checkRateLimit(`admin-delete:${getClientIp(req)}`, 5, 60_000);
    if (!rl.allowed) return rateLimitResponse(rl.retryAfterSeconds);

    const authCheck = await requireActiveSuperAdmin();
    if (!authCheck.ok) {
      return NextResponse.json({ error: authCheck.error }, { status: authCheck.status });
    }

    const { id: targetId } = await context.params;
    const body = (await req.json().catch(() => ({}))) as {
      currentPassword?: string;
      captchaToken?: string;
    };

    if (!body.currentPassword) {
      return NextResponse.json(
        { error: "Super Admin password verification is required for permanent deletion." },
        { status: 400 }
      );
    }

    if (targetId === authCheck.actor.id) {
      return NextResponse.json(
        { error: "You cannot permanently delete your own account." },
        { status: 400 }
      );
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

    const { data: target, error: targetError } = await adminClient
      .from("admin_users")
      .select("id, role, is_active")
      .eq("id", targetId)
      .maybeSingle();

    if (targetError || !target) {
      return NextResponse.json({ error: "Administrator account not found." }, { status: 404 });
    }

    if (target.role === "super_admin" && target.is_active) {
      const otherSupers = await countOtherActiveSuperAdmins(adminClient, targetId);
      if (otherSupers === 0) {
        return NextResponse.json(
          { error: "Cannot delete the last active Super Admin." },
          { status: 400 }
        );
      }
    }

    // Delete Auth user (ON DELETE CASCADE removes public.admin_users; organizational records use ON DELETE SET NULL)
    const { error: deleteErr } = await adminClient.auth.admin.deleteUser(targetId);
    if (deleteErr) {
      return NextResponse.json(
        { error: "Unable to delete administrator account. Consider deactivating instead." },
        { status: 400 }
      );
    }

    return NextResponse.json({ ok: true });
  } catch (err) {
    if (err instanceof AdminConfigError) {
      return NextResponse.json({ error: err.message }, { status: 503 });
    }
    return NextResponse.json(
      { error: "Unable to delete administrator account right now." },
      { status: 500 }
    );
  }
}

