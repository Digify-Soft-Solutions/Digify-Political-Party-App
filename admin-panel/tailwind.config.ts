import path from "path";
import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    path.join(__dirname, "src/pages/**/*.{js,ts,jsx,tsx,mdx}"),
    path.join(__dirname, "src/components/**/*.{js,ts,jsx,tsx,mdx}"),
    path.join(__dirname, "src/contexts/**/*.{js,ts,jsx,tsx,mdx}"),
    path.join(__dirname, "src/app/**/*.{js,ts,jsx,tsx,mdx}"),
  ],
  theme: {
    extend: {
      colors: {
        rpp: {
          green: "#006400",
          "green-dark": "#004B00",
          "green-soft": "#E8F5E9",
          red: "#D50000",
          "red-soft": "#FEF2F2",
          bg: "#F5F7F6",
          card: "#FFFFFF",
          text: "#17211B",
          muted: "#64748B",
          border: "#CBD5E1",
          "border-light": "#E2E8F0",
        },
      },
      fontFamily: {
        sans: ["var(--font-jakarta)", "var(--font-devanagari)", "system-ui", "sans-serif"],
        hindi: ["var(--font-devanagari)", "var(--font-jakarta)", "sans-serif"],
      },
      boxShadow: {
        subtle: "0 1px 2px 0 rgba(23, 33, 27, 0.05)",
        card: "0 2px 6px -1px rgba(23, 33, 27, 0.05), 0 1px 3px -1px rgba(23, 33, 27, 0.04)",
        elevated: "0 12px 24px -6px rgba(23, 33, 27, 0.12), 0 4px 8px -4px rgba(23, 33, 27, 0.06)",
      },
    },
  },
  plugins: [],
};

export default config;

