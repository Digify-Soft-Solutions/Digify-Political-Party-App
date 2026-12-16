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
      { opacity: 0, y: 6 },
      { opacity: 1, y: 0, duration: 0.28, ease: "power2.out", clearProps: "transform" }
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
      { opacity: 0, y: 8 },
      {
        opacity: 1,
        y: 0,
        duration: 0.32,
        stagger: 0.045,
        ease: "power2.out",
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
    { opacity: 0, scale: 0.98 },
    { opacity: 1, scale: 1, duration: 0.2, ease: "power2.out", clearProps: "transform" }
  );
}

export function animateDrawerEnter(el: HTMLElement | null) {
  if (!el || prefersReducedMotion()) return;
  gsap.fromTo(
    el,
    { opacity: 0, x: 24 },
    { opacity: 1, x: 0, duration: 0.28, ease: "power2.out", clearProps: "transform" }
  );
}

export function animateDrawerExit(el: HTMLElement | null, onComplete?: () => void) {
  if (!el || prefersReducedMotion()) {
    onComplete?.();
    return;
  }
  gsap.to(el, {
    opacity: 0,
    x: 20,
    duration: 0.2,
    ease: "power2.in",
    onComplete,
  });
}

export function animateDropdownOpen(el: HTMLElement | null) {
  if (!el || prefersReducedMotion()) return;
  gsap.fromTo(
    el,
    { opacity: 0, scale: 0.98, y: -4 },
    { opacity: 1, scale: 1, y: 0, duration: 0.16, ease: "power2.out", clearProps: "transform" }
  );
}

export function animateToastEnter(el: HTMLElement | null) {
  if (!el || prefersReducedMotion()) return;
  gsap.fromTo(
    el,
    { opacity: 0, y: 8 },
    { opacity: 1, y: 0, duration: 0.2, ease: "power2.out", clearProps: "transform" }
  );
}

export function animateTabContent(el: HTMLElement | null) {
  if (!el || prefersReducedMotion()) return;
  gsap.fromTo(
    el,
    { opacity: 0 },
    { opacity: 1, duration: 0.2, ease: "power2.out" }
  );
}

export function animateFilterPanel(el: HTMLElement | null) {
  if (!el || prefersReducedMotion()) return;
  gsap.fromTo(
    el,
    { opacity: 0, y: -4 },
    { opacity: 1, y: 0, duration: 0.22, ease: "power2.out", clearProps: "transform" }
  );
}

export function animateCounterValue(
  el: HTMLElement | null,
  from: number,
  to: number,
  formatter: (val: number) => string
) {
  if (!el) return;
  if (prefersReducedMotion() || from === to) {
    el.textContent = formatter(to);
    return;
  }
  const obj = { val: from };
  gsap.to(obj, {
    val: to,
    duration: 0.35,
    ease: "power2.out",
    onUpdate: () => {
      el.textContent = formatter(Math.round(obj.val));
    },
    onComplete: () => {
      el.textContent = formatter(to);
    },
  });
}
