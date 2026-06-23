import type { Metadata } from "next";
import { getAllLessons } from "@/lib/lessons";
import { SearchClient } from "./SearchClient";

export const metadata: Metadata = {
  title: "Search lessons",
  description:
    "Search all adulting lessons — taxes, leases, health insurance, salary negotiation, and more.",
};

export default function SearchPage() {
  const lessons = getAllLessons();
  return (
    <div className="max-w-2xl mx-auto px-4 py-6">
      <SearchClient initialLessons={lessons} />
    </div>
  );
}
