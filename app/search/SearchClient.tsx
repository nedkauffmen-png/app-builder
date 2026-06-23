"use client";

import { useState, useMemo } from "react";
import { Search, X } from "lucide-react";
import type { Lesson, Category } from "@/lib/types";
import { ALL_CATEGORIES, CATEGORY_META } from "@/lib/constants";
import { LessonCard } from "@/components/LessonCard";
import { cn } from "@/lib/utils";

type Props = {
  initialLessons: Lesson[];
};

export function SearchClient({ initialLessons }: Props) {
  const [query, setQuery] = useState("");
  const [activeCategory, setActiveCategory] = useState<Category | null>(null);

  const filtered = useMemo(() => {
    const q = query.toLowerCase().trim();
    return initialLessons.filter((l) => {
      const matchesQuery =
        !q ||
        l.title.toLowerCase().includes(q) ||
        l.summary.toLowerCase().includes(q) ||
        l.category.toLowerCase().includes(q) ||
        l.steps.some(
          (s) =>
            s.title.toLowerCase().includes(q) ||
            s.body.toLowerCase().includes(q)
        );
      const matchesCategory = !activeCategory || l.category === activeCategory;
      return matchesQuery && matchesCategory;
    });
  }, [query, activeCategory, initialLessons]);

  return (
    <div className="space-y-5">
      <h1 className="text-2xl font-extrabold text-neutral-900">
        Find a lesson
      </h1>

      {/* Search input */}
      <div className="relative">
        <Search className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4.5 h-4.5 text-neutral-400 pointer-events-none" />
        <input
          type="search"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Search: taxes, lease, health insurance…"
          className="w-full rounded-xl border border-neutral-200 bg-white pl-10 pr-10 py-3 text-sm placeholder:text-neutral-400 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent shadow-sm"
          autoFocus
        />
        {query && (
          <button
            onClick={() => setQuery("")}
            className="absolute right-3.5 top-1/2 -translate-y-1/2 text-neutral-400 hover:text-neutral-700"
            aria-label="Clear search"
          >
            <X className="w-4 h-4" />
          </button>
        )}
      </div>

      {/* Category filter pills */}
      <div className="flex gap-2 overflow-x-auto pb-1 -mx-4 px-4 scrollbar-hide">
        <button
          onClick={() => setActiveCategory(null)}
          className={cn(
            "flex-shrink-0 rounded-full border text-sm font-semibold px-3 py-1 transition-colors",
            !activeCategory
              ? "bg-neutral-900 text-white border-neutral-900"
              : "bg-white text-neutral-600 border-neutral-200 hover:border-neutral-400"
          )}
        >
          All
        </button>
        {ALL_CATEGORIES.map((cat) => {
          const meta = CATEGORY_META[cat];
          const isActive = activeCategory === cat;
          return (
            <button
              key={cat}
              onClick={() => setActiveCategory(isActive ? null : cat)}
              className={cn(
                "flex-shrink-0 flex items-center gap-1 rounded-full border text-sm font-semibold px-3 py-1 transition-colors",
                isActive
                  ? `${meta.bg} ${meta.color} ${meta.border}`
                  : "bg-white text-neutral-600 border-neutral-200 hover:border-neutral-400"
              )}
            >
              {meta.emoji} {cat}
            </button>
          );
        })}
      </div>

      {/* Results */}
      <div>
        <p className="text-xs text-neutral-400 mb-3">
          {filtered.length} lesson{filtered.length !== 1 ? "s" : ""}
          {query && ` for "${query}"`}
          {activeCategory && ` in ${activeCategory}`}
        </p>

        {filtered.length > 0 ? (
          <div className="space-y-3">
            {filtered.map((lesson) => (
              <LessonCard key={lesson.slug} lesson={lesson} />
            ))}
          </div>
        ) : (
          <div className="text-center py-16 space-y-2">
            <p className="text-4xl">🤔</p>
            <p className="font-semibold text-neutral-700">Nothing found</p>
            <p className="text-sm text-neutral-400">
              Try a different search — or suggest a lesson topic!
            </p>
            <button
              onClick={() => {
                setQuery("");
                setActiveCategory(null);
              }}
              className="mt-2 text-sm text-indigo-600 font-semibold hover:text-indigo-700"
            >
              Clear filters
            </button>
          </div>
        )}
      </div>
    </div>
  );
}
