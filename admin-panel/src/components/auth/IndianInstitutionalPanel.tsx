"use client";

import React, { useEffect, useRef } from "react";
import Image from "next/image";
import gsap from "gsap";
import { ShieldCheck } from "lucide-react";
import { prefersReducedMotion } from "@/lib/gsap";

export function IndianInstitutionalPanel({ isLiveSupabase }: { isLiveSupabase: boolean }) {
  const panelRef = useRef<HTMLElement>(null);
  const horizonGlowRef = useRef<HTMLDivElement>(null);
  const hazeLayerRef = useRef<HTMLDivElement>(null);
  const silhouetteRef = useRef<SVGSVGElement>(null);
  const emblemRef = useRef<HTMLDivElement>(null);
  const hairlineRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const panel = panelRef.current;
    if (!panel || prefersReducedMotion()) return;

    const ctx = gsap.context(() => {
      const tl = gsap.timeline({ defaults: { ease: "power3.out" } });

      tl.fromTo(
        panel,
        { x: -12 },
        { x: 0, duration: 0.45, clearProps: "transform" }
      );

      if (hairlineRef.current) {
        tl.fromTo(
          hairlineRef.current,
          { scaleX: 0, transformOrigin: "left center" },
          { scaleX: 1, duration: 0.65, ease: "power2.out", clearProps: "transform" },
          0.08
        );
      }

      tl.fromTo(
        emblemRef.current,
        { scale: 0.92, y: 8 },
        { scale: 1, y: 0, duration: 0.5, ease: "power3.out", clearProps: "transform" },
        0.1
      ).fromTo(
        "[data-brand-stagger]",
        { y: 10 },
        { y: 0, duration: 0.36, stagger: 0.055, clearProps: "transform" },
        0.14
      );

      // Slow, ambient sunset horizon glow breathing
      if (horizonGlowRef.current) {
        gsap.to(horizonGlowRef.current, {
          scale: 1.08,
          opacity: 0.85,
          duration: 7,
          ease: "sine.inOut",
          repeat: -1,
          yoyo: true,
          force3D: true,
        });
      }

      // Extremely subtle drifting warm atmospheric haze
      if (hazeLayerRef.current) {
        gsap.to(hazeLayerRef.current, {
          x: 18,
          y: -8,
          duration: 11,
          ease: "sine.inOut",
          repeat: -1,
          yoyo: true,
          force3D: true,
        });
      }

      // Restrained desktop pointer parallax
      const handlePointerMove = (e: PointerEvent) => {
        if (e.pointerType !== "mouse") return;
        const rect = panel.getBoundingClientRect();
        const nx = (e.clientX - rect.left) / rect.width - 0.5;
        const ny = (e.clientY - rect.top) / rect.height - 0.5;
        if (silhouetteRef.current) {
          gsap.to(silhouetteRef.current, {
            x: nx * -8,
            y: ny * -4,
            duration: 0.8,
            ease: "power2.out",
            overwrite: "auto",
          });
        }
        if (horizonGlowRef.current) {
          gsap.to(horizonGlowRef.current, {
            x: nx * 12,
            y: ny * 8,
            duration: 1.0,
            ease: "power2.out",
            overwrite: "auto",
          });
        }
      };

      panel.addEventListener("pointermove", handlePointerMove, { passive: true });
      return () => {
        panel.removeEventListener("pointermove", handlePointerMove);
      };
    }, panel);

    return () => ctx.revert();
  }, []);

  return (
    <aside
      ref={panelRef}
      className="relative min-w-0 text-[#FAF8F3] flex flex-col justify-between px-5 py-6 sm:px-10 sm:py-8 lg:px-14 lg:py-11 overflow-hidden border-b lg:border-b-0 lg:border-r border-[#2B273A]"
      style={{
        background:
          "linear-gradient(172deg, #0D1628 0%, #1B243B 32%, #3E2A3C 58%, #8B4635 80%, #C9763D 94%, #DF9B5A 100%)",
      }}
    >
      {/* Ambient Sunset Horizon Glow */}
      <div
        ref={horizonGlowRef}
        aria-hidden="true"
        className="pointer-events-none absolute -bottom-24 left-1/2 -translate-x-1/2 w-[135%] h-[340px] rounded-full opacity-70 blur-3xl"
        style={{
          background:
            "radial-gradient(ellipse at center, rgba(247, 189, 118, 0.52) 0%, rgba(214, 108, 56, 0.28) 42%, rgba(27, 36, 59, 0) 74%)",
        }}
      />

      {/* Subtle Atmospheric Haze Layer */}
      <div
        ref={hazeLayerRef}
        aria-hidden="true"
        className="pointer-events-none absolute inset-0 opacity-45"
        style={{
          background:
            "radial-gradient(circle at 24% 62%, rgba(242, 166, 102, 0.16) 0%, transparent 52%), radial-gradient(circle at 78% 22%, rgba(114, 134, 178, 0.12) 0%, transparent 45%)",
        }}
      />

      {/* Fine Noise/Grain Texture Overlay for Executive Depth */}
      <div
        aria-hidden="true"
        className="pointer-events-none absolute inset-0 opacity-[0.035]"
        style={{
          backgroundImage:
            "repeating-linear-gradient(0deg, rgba(255,255,255,0.4) 0px, transparent 1px, transparent 3px)",
        }}
      />

      {/* Subtle Civic / Architectural Horizon Silhouette */}
      <svg
        ref={silhouetteRef}
        aria-hidden="true"
        viewBox="0 0 800 220"
        preserveAspectRatio="xMidYMax slice"
        className="pointer-events-none absolute bottom-0 left-0 right-0 w-full h-36 sm:h-44 lg:h-52 opacity-[0.34]"
      >
        <path
          d="M0 220 L0 165 L52 165 L52 142 L94 142 L94 165 L138 165 L138 134 L162 118 L186 134 L186 165 L240 165 L240 148 L292 148 L292 126 C292 104, 326 90, 356 82 L356 68 L368 68 L368 52 L374 44 L380 52 L380 68 L392 68 L392 82 C422 90, 456 104, 456 126 L456 148 L516 148 L516 165 L574 165 L574 136 L608 122 L642 136 L642 165 L704 165 L704 145 L752 145 L752 165 L800 165 L800 220 Z"
          fill="#0B1220"
        />
        <rect x="0" y="184" width="800" height="36" fill="#080E1A" />
      </svg>

      {/* Subtle Warm Saffron-to-Gold Top Accent */}
      <div
        ref={hairlineRef}
        aria-hidden="true"
        className="absolute top-0 left-0 right-0 h-[2.5px] z-20"
        style={{
          background: "linear-gradient(90deg, #E8852B 0%, #F2C382 55%, rgba(250,248,243,0.35) 100%)",
        }}
      />

      {/* Top Institutional Label */}
      <div className="relative z-10 flex items-center justify-between gap-3">
        <div className="flex items-center gap-2.5">
          <span className="w-2 h-2 rounded-full bg-[#F2A65A]" />
          <span className="text-[11px] font-bold uppercase tracking-[0.16em] text-[#F5E6D3]">
            Administrative Console
          </span>
        </div>
        <span className="lg:hidden inline-flex items-center gap-1.5 text-[11px] font-medium text-[#E5E7EB]">
          <span
            className={`w-1.5 h-1.5 rounded-full ${
              isLiveSupabase ? "bg-emerald-400" : "bg-amber-400"
            }`}
          />
          {isLiveSupabase ? "Online" : "Dev"}
        </span>
      </div>

      {/* Main Institutional Brand Block */}
      <div className="relative z-10 my-auto py-7 lg:py-0 max-w-md space-y-6">
        <div className="flex items-center gap-4 sm:gap-5 lg:block lg:space-y-6">
          <div
            ref={emblemRef}
            className="w-16 h-16 sm:w-20 sm:h-20 lg:w-24 lg:h-24 rounded-full bg-[#FAF8F3] p-2.5 lg:p-3 flex items-center justify-center shrink-0 ring-2 ring-[#F2C382]/75 shadow-[0_12px_32px_rgba(11,18,32,0.45)]"
          >
            <Image
              src="/assets/images/rpp_emblem.png"
              alt="Rashtriya Parivartan Party Emblem"
              width={72}
              height={72}
              className="object-contain"
              priority
            />
          </div>

          <div className="space-y-1.5 min-w-0">
            <h1
              data-brand-stagger
              className="text-lg sm:text-2xl lg:text-[30px] font-extrabold tracking-tight leading-snug text-[#FAF8F3] break-words"
            >
              राष्ट्रीय परिवर्तन पार्टी (अखंड भारत)
            </h1>
            <p
              data-brand-stagger
              className="text-xs sm:text-sm lg:text-[15px] font-semibold text-[#F4DFC8]"
            >
              Rashtriya Parivartan Party (Akhand Bharat)
            </p>
            <div data-brand-stagger className="pt-1.5 flex items-center gap-2.5">
              <span className="h-[1.5px] w-7 bg-[#F2A65A]" />
              <p className="text-[11px] sm:text-xs font-bold tracking-wider text-[#F9E7D2]">
                राष्ट्र प्रथम, जनहित सर्वोपरि
              </p>
            </div>
            <p
              data-brand-stagger
              className="hidden sm:block text-xs text-[#E8D9CA]/90 leading-relaxed pt-2 max-w-sm"
            >
              Centralized administrative portal for authorized party governance and official
              communications.
            </p>
          </div>
        </div>
      </div>

      {/* Bottom Restricted Access Strip */}
      <div
        data-brand-stagger
        className="relative z-10 pt-4 border-t border-white/20 flex items-center gap-2.5 text-xs text-[#F5E6D3]"
      >
        <ShieldCheck className="w-4 h-4 text-[#F2C382] shrink-0" />
        <span>
          <strong className="font-semibold text-white">Authorized Access Only</strong>
          <span className="hidden sm:inline"> — Restricted to designated party administrators.</span>
        </span>
      </div>
    </aside>
  );
}
