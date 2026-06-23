import type { Metadata } from "next";
import { OnboardingPageClient } from "./OnboardingPageClient";
import { getAllLessons } from "@/lib/lessons";

export const metadata: Metadata = {
  title: "Personalize your plan",
  description: "Answer 4 quick questions and we'll build your personalized adulting plan.",
  robots: { index: false, follow: false },
};

export default async function OnboardingPage() {
  const lessons = await getAllLessons();
  return <OnboardingPageClient lessons={lessons} />;
}
