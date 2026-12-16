"use client";

import React, { useEffect, useRef, useState } from "react";
import { useRouter } from "next/navigation";
import gsap from "gsap";
import { AlertCircle, ArrowRight, Eye, EyeOff, Loader2, Lock, Mail, ShieldCheck } from "lucide-react";
import { isDemoAuthAllowed, useAdminData } from "@/contexts/AdminDataContext";
import { useToast } from "@/contexts/ToastContext";
import { IndianInstitutionalPanel } from "@/components/auth/IndianInstitutionalPanel";
import { TurnstileWidget } from "@/components/auth/TurnstileWidget";
import { prefersReducedMotion } from "@/lib/gsap";

const RAW_SITE_KEY = process.env.NEXT_PUBLIC_TURNSTILE_SITE_KEY?.trim() || "";
const TURNSTILE_SITE_KEY =
  RAW_SITE_KEY && !RAW_SITE_KEY.includes("YOUR_CLOUDFLARE_TURNSTILE_SITE_KEY_HERE")
    ? RAW_SITE_KEY
    : "";

export default function LoginPage() {
  const router = useRouter();
  const { isLiveSupabase, loginWithPassword } = useAdminData();
  const { pushToast } = useToast();

  const [email, setEmail] = useState(isLiveSupabase ? "" : "superadmin.demo@rpp-dev.example");
  const [password, setPassword] = useState(isLiveSupabase ? "" : "DemoAdmin@2026");
  const [showPassword, setShowPassword] = useState(false);
  const [focusedField, setFocusedField] = useState<"email" | "password" | null>(null);
  const [captchaToken, setCaptchaToken] = useState("");
  const [turnstileResetKey, setTurnstileResetKey] = useState(0);
  const [error, setError] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);

  const isProdMissingTurnstile =
    isLiveSupabase && process.env.NODE_ENV === "production" && !TURNSTILE_SITE_KEY;
  const requiresCaptcha = Boolean(TURNSTILE_SITE_KEY) || isProdMissingTurnstile;

  const rootRef = useRef<HTMLDivElement>(null);
  const rightPanelRef = useRef<HTMLElement>(null);
  const errorRef = useRef<HTMLDivElement>(null);
  const submitBtnRef = useRef<HTMLButtonElement>(null);

  // Coordinated GSAP right-panel entrance
  useEffect(() => {
    if (prefersReducedMotion()) return;

    const ctx = gsap.context(() => {
      const tl = gsap.timeline({ defaults: { ease: "power3.out" } });

      tl.fromTo(
        rightPanelRef.current,
        { opacity: 0.35, x: 12 },
        { opacity: 1, x: 0, duration: 0.38, clearProps: "transform,opacity" }
      ).fromTo(
        "[data-form-stagger]",
        { y: 8 },
        { y: 0, duration: 0.3, stagger: 0.04, clearProps: "transform" },
        0.12
      );
    }, rootRef);

    return () => ctx.revert();
  }, []);

  // Animated validation / error banner entrance
  useEffect(() => {
    if (!error || !errorRef.current || prefersReducedMotion()) return;
    const ctx = gsap.context(() => {
      gsap.fromTo(
        errorRef.current,
        { opacity: 0, y: -6 },
        { opacity: 1, y: 0, duration: 0.24, ease: "power2.out", clearProps: "transform" }
      );
    }, errorRef);
    return () => ctx.revert();
  }, [error]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);

    const trimmedEmail = email.trim();
    if (!trimmedEmail || !trimmedEmail.includes("@")) {
      setError("Please enter a valid administrator email address.");
      return;
    }
    if (password.length < 6) {
      setError("Password must be at least 6 characters.");
      return;
    }
    if (!isLiveSupabase && !isDemoAuthAllowed()) {
      setError("Administrator sign-in requires live Supabase configuration.");
      return;
    }
    if (isProdMissingTurnstile) {
      setError("Security verification is not configured for this environment.");
      return;
    }
    if (requiresCaptcha && !captchaToken) {
      setError("Please complete the security verification before signing in.");
      return;
    }
    if (submitting) return;

    setSubmitting(true);
    const res = await loginWithPassword(
      trimmedEmail,
      password,
      TURNSTILE_SITE_KEY ? captchaToken : undefined
    );

    if (!res.ok) {
      setSubmitting(false);
      setCaptchaToken("");
      setTurnstileResetKey((k) => k + 1);
      setError(res.error || "Sign-in failed.");
      return;
    }

    pushToast(
      isLiveSupabase ? "Signed In" : "Demo Sign-In Active",
      isLiveSupabase ? "Welcome to the Administrative Console." : "Signed in to development session.",
      "info"
    );

    if (!prefersReducedMotion() && rootRef.current) {
      await new Promise<void>((resolve) => {
        gsap.to(rootRef.current, {
          opacity: 0,
          y: -8,
          duration: 0.22,
          ease: "power2.in",
          onComplete: resolve,
        });
      });
    }

    router.replace("/dashboard");
  };

  const handleButtonMouseEnter = () => {
    if (prefersReducedMotion() || !submitBtnRef.current || submitBtnRef.current.disabled) return;
    gsap.to(submitBtnRef.current, { y: -1, duration: 0.16, ease: "power2.out" });
  };

  const handleButtonMouseLeave = () => {
    if (prefersReducedMotion() || !submitBtnRef.current) return;
    gsap.to(submitBtnRef.current, { y: 0, scale: 1, duration: 0.16, ease: "power2.out" });
  };

  const handleButtonMouseDown = () => {
    if (prefersReducedMotion() || !submitBtnRef.current || submitBtnRef.current.disabled) return;
    gsap.to(submitBtnRef.current, { scale: 0.985, duration: 0.1, ease: "power2.out" });
  };

  const handleButtonMouseUp = () => {
    if (prefersReducedMotion() || !submitBtnRef.current) return;
    gsap.to(submitBtnRef.current, { scale: 1, duration: 0.14, ease: "power2.out" });
  };

  const isSubmitDisabled = submitting || (requiresCaptcha && !captchaToken);

  return (
    <div
      ref={rootRef}
      className="min-h-[100dvh] grid grid-cols-1 lg:grid-cols-[48%_52%] bg-[#FAF8F3] text-[#17211B] overflow-x-hidden"
    >
      {/* Left Branding Panel — Indian Institutional Identity */}
      <IndianInstitutionalPanel isLiveSupabase={isLiveSupabase} />

      {/* Right Authentication Workspace — 52% Desktop */}
      <section
        ref={rightPanelRef}
        className="relative flex flex-col justify-between px-5 py-7 sm:px-10 sm:py-9 lg:px-16 lg:py-11 bg-[#FAF8F3] min-w-0"
      >
        {/* Top Bar (Desktop Status) */}
        <header className="hidden lg:flex items-center justify-end text-xs text-[#5F6D65]">
          <span className="inline-flex items-center gap-2 font-semibold text-[#3C4B43]">
            <span
              className={`w-2 h-2 rounded-full ${
                isLiveSupabase ? "bg-emerald-600" : "bg-amber-500"
              }`}
            />
            {isLiveSupabase ? "System Online" : "Development Session"}
          </span>
        </header>

        {/* Centered Editorial Form Workspace (No Floating Card Box) */}
        <main className="my-auto w-full max-w-[420px] mx-auto py-2 lg:py-0 min-w-0">
          <div className="space-y-6">
            <div data-form-stagger className="space-y-2">
              <div className="h-[2px] w-10 bg-[#0C1B33]" />
              <h2 className="text-2xl sm:text-[26px] font-extrabold text-[#17211B] tracking-tight pt-1">
                Welcome back
              </h2>
              <p className="text-[13px] text-[#5F6D65] leading-relaxed">
                Sign in with your assigned administrator email and password.
              </p>
            </div>

            {error && (
              <div
                ref={errorRef}
                role="alert"
                className="rounded-[4px] border border-red-300 bg-[#FEF2F2] px-3.5 py-2.5 flex items-start gap-2.5 text-xs font-semibold text-rpp-red"
              >
                <AlertCircle className="w-4 h-4 shrink-0 mt-0.5" />
                <span>{error}</span>
              </div>
            )}

            <form onSubmit={handleSubmit} className="space-y-4" noValidate>
              <div data-form-stagger className="space-y-1.5">
                <label
                  htmlFor="admin-email"
                  className="block text-xs font-bold text-[#17211B] tracking-wide"
                >
                  Administrator Email
                </label>
                <div className="relative">
                  <Mail
                    className={`w-4 h-4 absolute left-3.5 top-1/2 -translate-y-1/2 transition-colors duration-150 ${
                      focusedField === "email" ? "text-rpp-green" : "text-[#7A8780]"
                    }`}
                  />
                  <input
                    id="admin-email"
                    type="email"
                    value={email}
                    onFocus={() => setFocusedField("email")}
                    onBlur={() => setFocusedField(null)}
                    onChange={(e) => setEmail(e.target.value)}
                    className="w-full h-11 rounded-[4px] border border-[#C6D0CA] bg-white pl-10 pr-3.5 text-[13px] font-medium text-[#17211B] placeholder:text-[#94A39B] focus:outline-none focus:border-rpp-green focus:ring-2 focus:ring-rpp-green/15 transition-all duration-150"
                    placeholder="Enter administrator email"
                    autoComplete="username"
                  />
                </div>
              </div>

              <div data-form-stagger className="space-y-1.5">
                <label
                  htmlFor="admin-password"
                  className="block text-xs font-bold text-[#17211B] tracking-wide"
                >
                  Password
                </label>
                <div className="relative">
                  <Lock
                    className={`w-4 h-4 absolute left-3.5 top-1/2 -translate-y-1/2 transition-colors duration-150 ${
                      focusedField === "password" ? "text-rpp-green" : "text-[#7A8780]"
                    }`}
                  />
                  <input
                    id="admin-password"
                    type={showPassword ? "text" : "password"}
                    value={password}
                    onFocus={() => setFocusedField("password")}
                    onBlur={() => setFocusedField(null)}
                    onChange={(e) => setPassword(e.target.value)}
                    className="w-full h-11 rounded-[4px] border border-[#C6D0CA] bg-white pl-10 pr-11 text-[13px] font-medium text-[#17211B] placeholder:text-[#94A39B] focus:outline-none focus:border-rpp-green focus:ring-2 focus:ring-rpp-green/15 transition-all duration-150"
                    placeholder="Enter password"
                    autoComplete="current-password"
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword((v) => !v)}
                    aria-label={showPassword ? "Hide password" : "Show password"}
                    className="absolute right-2.5 top-1/2 -translate-y-1/2 p-1.5 rounded text-[#64748B] hover:text-[#17211B] hover:bg-[#F1F5F3] transition-colors"
                  >
                    {showPassword ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                  </button>
                </div>
              </div>

              {TURNSTILE_SITE_KEY ? (
                <div data-form-stagger className="pt-0.5">
                  <TurnstileWidget
                    siteKey={TURNSTILE_SITE_KEY}
                    resetKey={turnstileResetKey}
                    onToken={(token) => {
                      setCaptchaToken(token);
                      if (token) setError(null);
                    }}
                    onError={() =>
                      setError("Security verification failed to load. Please refresh and try again.")
                    }
                  />
                </div>
              ) : isProdMissingTurnstile ? (
                <div
                  data-form-stagger
                  className="rounded-[4px] border border-amber-300 bg-amber-50 px-3 py-2 text-[11px] font-semibold text-amber-900"
                >
                  Security verification is required before sign-in.
                </div>
              ) : null}

              <div data-form-stagger className="pt-1">
                <button
                  ref={submitBtnRef}
                  type="submit"
                  disabled={isSubmitDisabled}
                  onMouseEnter={handleButtonMouseEnter}
                  onMouseLeave={handleButtonMouseLeave}
                  onMouseDown={handleButtonMouseDown}
                  onMouseUp={handleButtonMouseUp}
                  className="w-full h-11 rounded-[4px] bg-[#0C1B33] hover:bg-[#091528] disabled:opacity-55 disabled:cursor-not-allowed text-[13px] font-bold text-white flex items-center justify-center gap-2 transition-colors duration-150"
                >
                  {submitting ? (
                    <>
                      <Loader2 className="w-4 h-4 animate-spin" />
                      <span>Signing in...</span>
                    </>
                  ) : (
                    <>
                      <span>Sign In</span>
                      <ArrowRight className="w-4 h-4" />
                    </>
                  )}
                </button>
              </div>
            </form>

            <div
              data-form-stagger
              className="pt-2 flex items-start gap-2 text-[11px] text-[#5F6D65] leading-relaxed"
            >
              <ShieldCheck className="w-3.5 h-3.5 text-rpp-green shrink-0 mt-0.5" />
              <span>
                Administrator accounts are provisioned internally. Contact a Super Admin for
                account access.
              </span>
            </div>
          </div>
        </main>

        {/* Minimal Institutional Footer */}
        <footer className="border-t border-[#DCE2DE] pt-3.5 flex flex-wrap items-center justify-between gap-2 text-[11px] text-[#5F6D65]">
          <span>Rashtriya Parivartan Party (Akhand Bharat)</span>
          <span>Administrative Console</span>
        </footer>
      </section>
    </div>
  );
}
