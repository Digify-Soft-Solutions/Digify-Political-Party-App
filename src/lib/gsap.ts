"use client";

import gsap from "gsap";

export function prefersReducedMotion(): boolean {
  if (typeof window === "undefined") return false;
  return window.matchMedia("(prefers-reduced-motion: reduce)").matches;
}

export function animatePageEntrance(container: HTMLElement | null) {
  if (!container || prefersReducedMotion()) return () => {};
  const ctx = gsap.context(() => {
    gsap.fromTo(
      container,
      { opacity: 0, y: 10 },
      { opacity: 1, y: 0, duration: 0.28, ease: "power3.out", clearProps: "transform" }
    );
  }, container);
  return () => ctx.revert();
}

export function animateCardStagger(container: HTMLElement | null, selector = "[data-gsap-card]") {
  if (!container || prefersReducedMotion()) return () => {};
  const ctx = gsap.context(() => {
    const targets = container.querySelectorAll(selector);
    if (!targets.length) return;
    gsap.fromTo(
      targets,
      { opacity: 0, y: 10 },
      {
        opacity: 1,
        y: 0,
        duration: 0.3,
        stagger: 0.045,
        ease: "power3.out",
        clearProps: "transform",
      }
    );
  }, container);
  return () => ctx.revert();
}

export function animateModalEnter(el: HTMLElement | null) {
  if (!el || prefersReducedMotion()) return;
  gsap.fromTo(
    el,
    { opacity: 0, scale: 0.96, y: 8 },
    { opacity: 1, scale: 1, y: 0, duration: 0.22, ease: "power3.out", clearProps: "transform" }
  );
}

export function animateDropdownOpen(el: HTMLElement | null) {
  if (!el || prefersReducedMotion()) return;
  gsap.fromTo(
    el,
    { opacity: 0, y: -6, scale: 0.98 },
    { opacity: 1, y: 0, scale: 1, duration: 0.16, ease: "power2.out", clearProps: "transform" }
  );
}

export function animateToastEnter(el: HTMLElement | null) {
  if (!el || prefersReducedMotion()) return;
  gsap.fromTo(
    el,
    { opacity: 0, x: 18 },
    { opacity: 1, x: 0, duration: 0.22, ease: "power3.out", clearProps: "transform" }
  );
}

