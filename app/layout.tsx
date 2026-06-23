import type { Metadata } from "next";
import { Geist } from "next/font/google";
import "./globals.css";
import { Navbar } from "@/components/Navbar";

const geist = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: {
    default: "Adulting 101 — Micro-lessons for real life",
    template: "%s | Adulting 101",
  },
  description:
    "Short, embarrassment-free lessons on taxes, leases, health insurance, salary negotiation, and everything else no one taught you.",
  metadataBase: new URL(
    process.env.NEXT_PUBLIC_SITE_URL ||
      (process.env.VERCEL_URL
        ? `https://${process.env.VERCEL_URL}`
        : "http://localhost:3000")
  ),
  openGraph: {
    siteName: "Adulting 101",
    type: "website",
  },
  twitter: {
    card: "summary_large_image",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en" className={`${geist.variable} h-full antialiased`}>
      <body className="min-h-full flex flex-col bg-[--color-background]">
        <Navbar />
        <main className="flex-1 pb-20 sm:pb-0">{children}</main>
        <footer className="hidden sm:block border-t border-neutral-200 bg-white py-6 text-center text-xs text-neutral-400">
          © {new Date().getFullYear()} Adulting 101 · Educational content only, not professional advice ·{" "}
          <a
            href="https://github.com"
            className="underline hover:text-neutral-600"
            target="_blank"
            rel="noopener noreferrer"
          >
            GitHub
          </a>
        </footer>
      </body>
    </html>
  );
}
