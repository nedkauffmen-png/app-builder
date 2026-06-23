import type { Metadata } from "next";
import { Search as SearchIcon } from "lucide-react";

import { searchLessons, getAllLessons } from "@/lib/lessons";
import { LessonCard } from "@/components/LessonCard";

export const metadata: Metadata = {
  title: "Search lessons",
  description: "Search adulting lessons by topic, keyword, or question.",
};

export default async function SearchPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string }>;
}) {
  const { q = "" } = await searchParams;
  const query = q.trim();
  const results = query ? searchLessons(query) : getAllLessons();

  return (
    <div className="container-app py-8 sm:py-12">
      <h1 className="text-3xl font-bold tracking-tight sm:text-4xl">Search</h1>
      <p className="mt-2 max-w-2xl text-ink/70">
        Try &ldquo;taxes&rdquo;, &ldquo;lease&rdquo;, or &ldquo;salary&rdquo;.
      </p>
      <form action="/search" method="GET" className="mt-6">
        <label className="card flex items-center gap-2 p-2 focus-within:ring-2 focus-within:ring-accent/50">
          <SearchIcon className="ml-2 h-5 w-5 text-ink/50" />
          <input
            type="search"
            name="q"
            defaultValue={query}
            placeholder="Search lessons…"
            autoFocus
            className="flex-1 bg-transparent px-1 py-2 text-base text-ink placeholder:text-ink/40 focus:outline-none"
          />
          <button
            type="submit"
            className="rounded-full bg-ink px-4 py-1.5 text-sm font-medium text-cream hover:bg-ink-soft"
          >
            Search
          </button>
        </label>
      </form>

      <div className="mt-8">
        {query && (
          <p className="mb-3 text-sm text-ink/60">
            {results.length} result{results.length === 1 ? "" : "s"} for
            &ldquo;{query}&rdquo;
          </p>
        )}
        {results.length === 0 ? (
          <p className="text-ink/60">No lessons match yet — try a broader word.</p>
        ) : (
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {results.map((l) => (
              <LessonCard key={l.slug} lesson={l} />
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
