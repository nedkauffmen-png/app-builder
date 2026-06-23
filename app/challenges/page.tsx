import type { Metadata } from "next";
import { ChallengesPageClient } from "./ChallengesPageClient";

export const metadata: Metadata = {
  title: "Real-world challenges",
  description: "Put your lessons into practice. Complete a challenge this week.",
};

export default function ChallengesPage() {
  return <ChallengesPageClient />;
}
