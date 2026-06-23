import type { Metadata, Viewport } from "next";
import "./globals.css";
import { SiteHeader } from "@/components/SiteHeader";
import { SiteFooter } from "@/components/SiteFooter";

const siteUrl =
  process.env.NEXT_PUBLIC_SITE_URL ?? "https://adulting.example.com";

export const metadata: Metadata = {
  metadataBase: new URL(siteUrl),
  title: {
    default: "Adulting — 3-minute lessons for stuff school skipped",
    template: "%s · Adulting",
  },
  description:
    "Tiny, embarrassment-safe lessons on taxes, leases, jobs, and health. Read one in 3 minutes.",
  keywords: [
    "how to do taxes",
    "how to read a lease",
    "adulting lessons",
    "personal finance basics",
    "first apartment checklist",
  ],
  openGraph: {
    type: "website",
    siteName: "Adulting",
    title: "Adulting — 3-minute lessons for stuff school skipped",
    description:
      "Tiny, embarrassment-safe lessons on taxes, leases, jobs, and health.",
    url: siteUrl,
  },
  twitter: {
    card: "summary_large_image",
    title: "Adulting — 3-minute lessons for stuff school skipped",
    description:
      "Tiny, embarrassment-safe lessons on taxes, leases, jobs, and health.",
  },
  robots: { index: true, follow: true },
};

export const viewport: Viewport = {
  themeColor: "#fbf8f3",
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body className="min-h-screen flex flex-col">
        <SiteHeader />
        <main className="flex-1">{children}</main>
        <SiteFooter />
      </body>
    </html>
  );
}
