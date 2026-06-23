import type { Metadata, Viewport } from "next";
import Link from "next/link";
import { Suspense } from "react";
import { AttributionHandler } from "@/components/AttributionHandler";
import { HeaderProfile } from "@/components/HeaderProfile";
import { StreakBadge } from "@/components/StreakBadge";
import { XPBar } from "@/components/XPBar";
import "./globals.css";

const siteUrl = process.env.NEXT_PUBLIC_SITE_URL ?? "https://adulting.example.com";

export const metadata: Metadata = {
  metadataBase: new URL(siteUrl),
  title: {
    default: "Adulting — the stuff school didn't teach you",
    template: "%s · Adulting",
  },
  description:
    "Short, judgment-free lessons on taxes, rent, health, and money. One idea per card. Built for the things you were too embarrassed to Google.",
  applicationName: "Adulting",
  keywords: [
    "adulting",
    "how to do taxes",
    "how to read a lease",
    "first apartment",
    "personal finance basics",
    "life skills",
  ],
  openGraph: {
    type: "website",
    siteName: "Adulting",
    title: "Adulting — the stuff school didn't teach you",
    description:
      "Short, judgment-free lessons on the things you were too embarrassed to Google.",
    url: siteUrl,
  },
  twitter: {
    card: "summary_large_image",
    title: "Adulting — the stuff school didn't teach you",
    description:
      "Short, judgment-free lessons on the things you were too embarrassed to Google.",
  },
  robots: { index: true, follow: true },
};

export const viewport: Viewport = {
  themeColor: "#0b0b10",
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>
        <div className="mx-auto flex min-h-dvh w-full max-w-screen-md flex-col">
          <header className="pt-safe sticky top-0 z-30 flex items-center justify-between gap-2 border-b border-white/5 bg-[color:var(--color-bg)]/80 px-4 py-3 backdrop-blur">
            <Link href="/" className="flex items-center gap-2">
              <span
                aria-hidden
                className="grid h-8 w-8 place-items-center rounded-xl bg-gradient-to-br from-pink-500 to-violet-500 text-sm font-black text-white shadow-lg shadow-pink-500/20"
              >
                A
              </span>
              <span className="text-base font-semibold tracking-tight">Adulting</span>
            </Link>
            <nav className="flex items-center gap-2 text-sm text-zinc-300">
              <StreakBadge />
              <XPBar compact />
              <Link
                href="/progress"
                className="hidden rounded-full px-2.5 py-1.5 hover:bg-white/5 sm:inline-flex"
                aria-label="Progress"
              >
                📈
              </Link>
              <Link
                href="/friends"
                className="hidden rounded-full px-3 py-1.5 hover:bg-white/5 sm:inline-flex"
              >
                Friends
              </Link>
              <HeaderProfile />
            </nav>
          </header>

          <Suspense fallback={null}>
            <AttributionHandler />
          </Suspense>

          <main className="flex-1">{children}</main>

          <footer className="pb-safe mt-12 border-t border-white/5 px-4 py-6 text-xs text-zinc-500">
            <p>
              Educational only. Nothing here is legal, tax, or medical advice. For big
              decisions, talk to a licensed professional.
            </p>
            <p className="mt-1 flex flex-wrap gap-x-3 gap-y-1">
              <Link className="underline" href="/">Home</Link>
              <Link className="underline" href="/challenges">Challenges</Link>
              <Link className="underline" href="/progress">Progress</Link>
              <Link className="underline" href="/onboarding">My Plan</Link>
              <Link className="underline" href="/friends">Friends</Link>
            </p>
          </footer>
        </div>
      </body>
    </html>
  );
}
