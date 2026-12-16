import type { Metadata } from "next";
import { Inter } from "next/font/google";
import localFont from "next/font/local";
import "./globals.css";
import { AdminDataProvider } from "@/contexts/AdminDataContext";
import { ConfirmationModalProvider } from "@/contexts/ConfirmationModalContext";
import { Phase1DemoProvider } from "@/contexts/Phase1DemoContext";
import { ToastProvider } from "@/contexts/ToastContext";

const inter = Inter({
  subsets: ["latin"],
  variable: "--font-inter",
  display: "swap",
});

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
  title: "RPP Akhand Bharat — Admin Console",
  description: "Administrative management portal for Rashtriya Parivartan Party (Akhand Bharat).",
  icons: {
    icon: [
      { url: "/favicon.ico", sizes: "32x32" },
      { url: "/icon.png", type: "image/png", sizes: "192x192" },
    ],
    shortcut: "/favicon.ico",
    apple: "/apple-icon.png",
  },
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={`${jakarta.variable} ${devanagari.variable} ${inter.variable}`}>
      <body className="antialiased">
        <AdminDataProvider>
          <Phase1DemoProvider>
            <ToastProvider>
              <ConfirmationModalProvider>{children}</ConfirmationModalProvider>
            </ToastProvider>
          </Phase1DemoProvider>
        </AdminDataProvider>
      </body>
    </html>
  );
}
