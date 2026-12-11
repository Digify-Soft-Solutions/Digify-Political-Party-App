"use client";

import React, { useEffect, useRef, useState } from "react";
import Image from "next/image";
import { useRouter } from "next/navigation";
import gsap from "gsap";
import {
  AlertCircle,
  Eye,
  EyeOff,
  FileCheck2,
  Lock,
  Mail,
  ShieldCheck,
  Users,
} from "lucide-react";
import { isDemoAuthAllowed, useAdminData } from "@/contexts/AdminDataContext";
import { useToast } from "@/contexts/ToastContext";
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
  const [captchaToken, setCaptchaToken] = useState("");
  const [turnstileResetKey, setTurnstileResetKey] = useState(0);
  const [error, setError] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);

  const isProdMissingTurnstile =
    isLiveSupabase && process.env.NODE_ENV === "production" && !TURNSTILE_SITE_KEY;
  const requiresCaptcha = Boolean(TURNSTILE_SITE_KEY) || isProdMissingTurnstile;

  const rootRef = useRef<HTMLDivElement>(null);
  const brandRef = useRef<HTMLDivElement>(null);
  const cardRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (prefersReducedMotion()) return;
    const ctx = gsap.context(() => {
      gsap.fromTo(
        brandRef.current,
        { opacity: 0, y: 12 },
        { opacity: 1, y: 0, duration: 0.34, ease: "power3.out", clearProps: "transform" }
      );
      gsap.fromTo(
        cardRef.current,
        { opacity: 0, y: 12 },
        { opacity: 1, y: 0, duration: 0.34, delay: 0.08, ease: "power3.out", clearProps: "transform" }
      );
    }, rootRef);
    return () => ctx.revert();
  }, []);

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
      setError("Demonstration sign-in is disabled in this environment.");
      return;
    }
    if (isProdMissingTurnstile) {
      setError("Security verification is not configured for this environment.");
      return;
    }
    if (requiresCaptcha && !captchaToken) {
      setError("Please complete the security check before signing in.");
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
      isLiveSupabase
        ? "Authenticated via Supabase Auth."
        : "Signed in to development demonstration session.",
      "info"
    );
    router.replace("/dashboard");
  };

  return (
    <div
      ref={rootRef}
      className="min-h-[100dvh] bg-rpp-bg flex flex-col justify-between px-4 py-4 sm:px-6 lg:px-8"
    >
      {/* Top minimal institutional bar */}
      <header className="w-full max-w-5xl mx-auto flex flex-wrap items-center justify-between gap-2 text-xs text-rpp-muted border-b border-rpp-border-light pb-3">
        <div className="flex items-center gap-2">
          <span className="w-2 h-2 rounded-full bg-rpp-green" />
          <span className="font-bold text-rpp-text">RPP Akhand Bharat</span>
          <span className="text-rpp-border">|</span>
          <span>Administrative Console</span>
        </div>
        <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-md text-[10px] font-bold bg-white text-rpp-text border border-rpp-border">
          <span
            className={`w-1.5 h-1.5 rounded-full ${
              isLiveSupabase ? "bg-emerald-500" : "bg-amber-500"
            }`}
          />
          {isLiveSupabase ? "Connected" : "Demo Mode"}
        </span>
      </header>

      {/* Balanced split-screen desktop / stacked mobile */}
      <main className="w-full max-w-5xl mx-auto my-auto py-6">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 lg:gap-10 items-center">
          {/* Left Institutional Branding */}
          <div ref={brandRef} className="lg:col-span-6 space-y-5">
            <div className="flex items-center gap-4">
              <div className="w-16 h-16 sm:w-[72px] sm:h-[72px] rounded-lg bg-white border border-rpp-border p-2 flex items-center justify-center shrink-0">
                <Image
                  src="/assets/images/rpp_emblem.png"
                  alt="Rashtriya Parivartan Party Emblem"
                  width={56}
                  height={56}
                  className="object-contain"
                  priority
                />
              </div>
              <div className="space-y-0.5">
                <h1 className="text-xl sm:text-2xl font-extrabold text-rpp-text tracking-tight leading-snug">
                  राष्ट्रीय परिवर्तन पार्टी (अखंड भारत)
                </h1>
                <p className="text-xs sm:text-sm font-bold text-rpp-green">
                  Rashtriya Parivartan Party (Akhand Bharat)
                </p>
                <p className="text-xs font-bold text-rpp-red pt-0.5">
                  राष्ट्र प्रथम, जनहित सर्वोपरि
                </p>
              </div>
            </div>

            <p className="text-xs sm:text-sm text-rpp-muted leading-relaxed max-w-lg">
              Centralized institutional workspace for managing official announcements, public
              banners, party constitution documents, leadership directories, and platform support.
            </p>

            <div className="border-t border-rpp-border pt-4 space-y-2.5 max-w-md">
              <div className="flex items-start gap-2.5">
                <FileCheck2 className="w-4 h-4 text-rpp-green shrink-0 mt-0.5" />
                <div>
                  <div className="text-xs font-bold text-rpp-text">Bilingual Publishing</div>
                  <p className="text-[11px] text-rpp-muted leading-relaxed">
                    Structured Hindi & English workflows with pre-publish review modals.
                  </p>
                </div>
              </div>
              <div className="flex items-start gap-2.5">
                <Users className="w-4 h-4 text-rpp-green shrink-0 mt-0.5" />
                <div>
                  <div className="text-xs font-bold text-rpp-text">Role-Based Access</div>
                  <p className="text-[11px] text-rpp-muted leading-relaxed">
                    Scoped access for Super Admin, Content Editor, and Support Admin.
                  </p>
                </div>
              </div>
            </div>
          </div>

          {/* Right Auth Card */}
          <div ref={cardRef} className="lg:col-span-6">
            <div className="bg-white rounded-lg border border-rpp-border overflow-hidden max-w-md mx-auto lg:ml-auto lg:mr-0">
              <div className="h-[3px] bg-gradient-to-r from-rpp-green to-rpp-red/80" />
              <div className="p-6 sm:p-7 space-y-5">
                <div className="space-y-1">
                  <div className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-md text-[10px] font-bold bg-rpp-green-soft text-rpp-green border border-emerald-200">
                    <ShieldCheck className="w-3.5 h-3.5" />
                    {isLiveSupabase ? "Supabase Auth (Live)" : "Demo Sign-In (Simulated)"}
                  </div>
                  <h2 className="text-lg font-extrabold text-rpp-text pt-1">
                    Administrator Sign In
                  </h2>
                  <p className="text-xs text-rpp-muted">
                    {isLiveSupabase
                      ? "Sign in with your authorized administrator email and password."
                      : "Use the prefilled development account to preview the console."}
                  </p>
                </div>

                {error && (
                  <div
                    role="alert"
                    className="rounded-lg border border-red-200 bg-rpp-red-soft px-3 py-2.5 flex items-center gap-2 text-xs font-semibold text-rpp-red"
                  >
                    <AlertCircle className="w-4 h-4 shrink-0" />
                    <span>{error}</span>
                  </div>
                )}

                <form onSubmit={handleSubmit} className="space-y-4" noValidate>
                  <div>
                    <label htmlFor="admin-email" className="block text-xs font-bold text-rpp-text mb-1.5">
                      Administrator Email *
                    </label>
                    <div className="relative">
                      <Mail className="w-4 h-4 text-rpp-muted absolute left-3 top-1/2 -translate-y-1/2" />
                      <input
                        id="admin-email"
                        type="email"
                        value={email}
                        onChange={(e) => setEmail(e.target.value)}
                        className="w-full h-10 rounded-lg border border-rpp-border pl-9 pr-3 text-xs font-medium text-rpp-text focus:outline-none focus:ring-2 focus:ring-rpp-green/20 focus:border-rpp-green transition-colors"
                        placeholder="Enter administrator email"
                        autoComplete="username"
                      />
                    </div>
                  </div>

                  <div>
                    <label htmlFor="admin-password" className="block text-xs font-bold text-rpp-text mb-1.5">
                      Password *
                    </label>
                    <div className="relative">
                      <Lock className="w-4 h-4 text-rpp-muted absolute left-3 top-1/2 -translate-y-1/2" />
                      <input
                        id="admin-password"
                        type={showPassword ? "text" : "password"}
                        value={password}
                        onChange={(e) => setPassword(e.target.value)}
                        className="w-full h-10 rounded-lg border border-rpp-border pl-9 pr-10 text-xs font-medium text-rpp-text focus:outline-none focus:ring-2 focus:ring-rpp-green/20 focus:border-rpp-green transition-colors"
                        placeholder="Enter password"
                        autoComplete="current-password"
                      />
                      <button
                        type="button"
                        onClick={() => setShowPassword((v) => !v)}
                        aria-label={showPassword ? "Hide password" : "Show password"}
                        className="absolute right-2.5 top-1/2 -translate-y-1/2 p-1 rounded text-rpp-muted hover:text-rpp-text hover:bg-slate-100"
                      >
                        {showPassword ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                      </button>
                    </div>
                  </div>

                  {TURNSTILE_SITE_KEY ? (
                    <div className="pt-0.5">
                      <TurnstileWidget
                        siteKey={TURNSTILE_SITE_KEY}
                        resetKey={turnstileResetKey}
                        onToken={(token) => {
                          setCaptchaToken(token);
                          if (token) setError(null);
                        }}
                        onError={() =>
                          setError("Security check failed to load. Please refresh and try again.")
                        }
                      />
                    </div>
                  ) : isProdMissingTurnstile ? (
                    <div className="rounded border border-amber-200 bg-amber-50 px-3 py-2 text-[11px] font-semibold text-amber-900">
                      Security verification is required. Configure NEXT_PUBLIC_TURNSTILE_SITE_KEY.
                    </div>
                  ) : null}

                  <button
                    type="submit"
                    disabled={submitting || (requiresCaptcha && !captchaToken)}
                    className="w-full h-10 rounded-lg bg-rpp-green hover:bg-rpp-green-dark active:scale-[0.99] disabled:opacity-60 disabled:cursor-not-allowed text-xs font-bold text-white transition-all"
                  >
                    {submitting ? "Signing in..." : "Enter Admin Console"}
                  </button>
                </form>
              </div>
            </div>
          </div>
        </div>
      </main>

      <footer className="w-full max-w-5xl mx-auto border-t border-rpp-border-light pt-3 flex flex-wrap items-center justify-between gap-2 text-[11px] text-rpp-muted">
        <span>Rashtriya Parivartan Party (Akhand Bharat)</span>
        <span>
          {isLiveSupabase
            ? "Administrative Console • Authorized Access Only"
            : "Development Demonstration"}
        </span>
      </footer>
    </div>
  );
}
