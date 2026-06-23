import type { Metadata } from "next";
import { MePageClient } from "./MePageClient";
import { getAllLessons } from "@/lib/lessons";

export const metadata: Metadata = {
  title: "Your library",
  description: "Your saved lessons, completed lessons, and lessons friends sent you.",
  robots: { index: false, follow: false },
};

export default async function MePage() {
  const lessons = await getAllLessons();
  return <MePageClient lessons={lessons} />;
}
