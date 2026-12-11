"use client";

import React, { useEffect, useRef, useState } from "react";
import { AlertCircle, Loader2 } from "lucide-react";

declare global {
  interface Window {
    turnstile?: {
      render: (
        container: HTMLElement,
        options: {
          sitekey: string;
          theme?: "light" | "dark" | "auto";
          size?: "normal" | "compact" | "flexible";
          callback: (token: string) => void;
          "expired-callback"?: () => void;
          "error-callback"?: () => void;
        }
      ) => string;
      reset: (widgetId: string) => void;
      remove: (widgetId: string) => void;
    };
  }
}

const TURNSTILE_SCRIPT_ID = "cf-turnstile-script";
const TURNSTILE_LOAD_TIMEOUT_MS = 10000;

export function TurnstileWidget({
  siteKey,
  resetKey,
  onToken,
  onError,
}: {
  siteKey: string;
  resetKey: number;
  onToken: (token: string) => void;
  onError?: () => void;
}) {
  const containerRef = useRef<HTMLDivElement>(null);
  const widgetIdRef = useRef<string | null>(null);
  const onTokenRef = useRef(onToken);
  const onErrorRef = useRef(onError);
  const [status, setStatus] = useState<"loading" | "ready" | "error">("loading");

  useEffect(() => {
    onTokenRef.current = onToken;
    onErrorRef.current = onError;
  });

  useEffect(() => {
    if (!siteKey || !containerRef.current) return;
    let cancelled = false;
    setStatus("loading");

    const mountWidget = () => {
      if (cancelled || !containerRef.current || !window.turnstile) return;
      if (widgetIdRef.current) {
        setStatus("ready");
        return;
      }
      try {
        widgetIdRef.current = window.turnstile.render(containerRef.current, {
          sitekey: siteKey,
          theme: "light",
          size: "flexible",
          callback: (token: string) => onTokenRef.current(token),
          "expired-callback": () => onTokenRef.current(""),
          "error-callback": () => {
            onTokenRef.current("");
            setStatus("error");
            onErrorRef.current?.();
          },
        });
        setStatus("ready");
      } catch {
        setStatus("error");
        onErrorRef.current?.();
      }
    };

    const handleScriptError = () => {
      if (cancelled) return;
      setStatus("error");
      onTokenRef.current("");
      onErrorRef.current?.();
    };

    if (window.turnstile) {
      mountWidget();
      return () => {
        cancelled = true;
        if (widgetIdRef.current && window.turnstile) {
          window.turnstile.remove(widgetIdRef.current);
          widgetIdRef.current = null;
        }
      };
    }

    let script = document.getElementById(TURNSTILE_SCRIPT_ID) as HTMLScriptElement | null;
    if (!script) {
      script = document.createElement("script");
      script.id = TURNSTILE_SCRIPT_ID;
      script.src = "https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit";
      script.async = true;
      script.defer = true;
      document.head.appendChild(script);
    }

    script.addEventListener("load", mountWidget);
    script.addEventListener("error", handleScriptError);

    const timeoutId = window.setTimeout(() => {
      if (!cancelled && !window.turnstile) {
        handleScriptError();
      }
    }, TURNSTILE_LOAD_TIMEOUT_MS);

    return () => {
      cancelled = true;
      window.clearTimeout(timeoutId);
      script?.removeEventListener("load", mountWidget);
      script?.removeEventListener("error", handleScriptError);
      if (widgetIdRef.current && window.turnstile) {
        window.turnstile.remove(widgetIdRef.current);
        widgetIdRef.current = null;
      }
    };
  }, [siteKey]);

  useEffect(() => {
    if (resetKey > 0 && widgetIdRef.current && window.turnstile) {
      window.turnstile.reset(widgetIdRef.current);
    }
  }, [resetKey]);

  return (
    <div className="w-full min-w-0">
      {status === "loading" && (
        <div className="h-[65px] w-full rounded-[4px] border border-[#D4DDD7] bg-white px-3.5 flex items-center gap-2.5 text-xs font-medium text-[#5F6D65]">
          <Loader2 className="w-4 h-4 animate-spin text-rpp-green shrink-0" />
          <span>Loading security verification...</span>
        </div>
      )}

      {status === "error" && (
        <div
          role="alert"
          className="min-h-[65px] w-full rounded-[4px] border border-amber-300 bg-amber-50 px-3.5 py-2.5 flex items-center gap-2.5 text-xs font-medium text-amber-900"
        >
          <AlertCircle className="w-4 h-4 shrink-0 text-amber-700" />
          <span>Security verification could not load. Please refresh the page to try again.</span>
        </div>
      )}

      <div
        ref={containerRef}
        className={status === "ready" ? "min-h-[65px] w-full" : "sr-only"}
      />
    </div>
  );
}
