import type { Metadata } from "next";
import { ProgressPageClient } from "./ProgressPageClient";

export const metadata: Metadata = {
  title: "Your progress",
  description: "XP, levels, streaks, and your 30-day bootcamp.",
  robots: { index: false, follow: false },
};

export default function ProgressPage() {
  return <ProgressPageClient />;
}
