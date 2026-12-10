import type { Metadata } from "next";
import localFont from "next/font/local";
import "./globals.css";
import { AdminDataProvider } from "@/contexts/AdminDataContext";
import { ConfirmationModalProvider } from "@/contexts/ConfirmationModalContext";
import { ToastProvider } from "@/contexts/ToastContext";

const jakarta = localFont({
  src: "../fonts/PlusJakartaSans-Variable.ttf",
  variable: "--font-jakarta",
  weight: "400 800",
  display: "swap",
});

const devanagari = localFont({
  src: "../fonts/NotoSansDevanagari-Variable.ttf",
  variable: "--font-devanagari",
  weight: "400 800",
  display: "swap",
});

export const metadata: Metadata = {
  title: "RPP Akhand Bharat — Admin Console (Dev Demo)",
  description: "Administrative management portal for Rashtriya Parivartan Party (Akhand Bharat).",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={`${jakarta.variable} ${devanagari.variable}`}>
      <body className="antialiased">
        <AdminDataProvider>
          <ToastProvider>
            <ConfirmationModalProvider>{children}</ConfirmationModalProvider>
          </ToastProvider>
        </AdminDataProvider>
      </body>
    </html>
  );
}
