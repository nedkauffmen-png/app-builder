import type { Metadata } from "next";
import Link from "next/link";
import { getAllLessons, ALL_CATEGORIES, CATEGORY_META } from "@/lib/lessons";
import { ArrowRight } from "lucide-react";

export const metadata: Metadata = {
  title: "Browse Categories",
  description:
    "Explore adulting lessons by topic: money, housing, health, work, and life admin.",
};

export default function CategoryIndexPage() {
  const allLessons = getAllLessons();

  return (
    <div className="max-w-2xl mx-auto px-4 py-6 space-y-6">
      <header>
        <h1 className="text-2xl font-extrabold text-neutral-900">
          Browse by topic
        </h1>
        <p className="text-neutral-500 text-sm mt-1">
          {allLessons.length} lessons across {ALL_CATEGORIES.length} categories
        </p>
      </header>

      <div className="space-y-4">
        {ALL_CATEGORIES.map((cat) => {
          const meta = CATEGORY_META[cat];
          const lessons = allLessons.filter((l) => l.category === cat);
          const href = `/category/${cat.toLowerCase().replace(" ", "-")}`;

          return (
            <Link
              key={cat}
              href={href}
              className={`block rounded-2xl border ${meta.border} ${meta.bg} p-5 hover:shadow-md hover:-translate-y-0.5 active:translate-y-0 transition-all duration-200`}
            >
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <span className="text-3xl">{meta.emoji}</span>
                  <div>
                    <p className={`font-bold ${meta.color}`}>{cat}</p>
                    <p className="text-xs text-neutral-500 mt-0.5">
                      {meta.description}
                    </p>
                  </div>
                </div>
                <div className="flex items-center gap-1 text-sm text-neutral-400">
                  <span className="font-semibold">{lessons.length}</span>
                  <ArrowRight className="w-4 h-4" />
                </div>
              </div>

              {/* Preview of lesson titles */}
              <div className="mt-3 flex flex-wrap gap-1.5">
                {lessons.slice(0, 4).map((l) => (
                  <span
                    key={l.slug}
                    className="text-xs bg-white/70 border border-neutral-200 rounded-full px-2 py-0.5 text-neutral-600"
                  >
                    {l.emoji} {l.title.replace(/^How do I |^What |^Do I |^Can I /, "").split("?")[0].trim()}…
                  </span>
                ))}
                {lessons.length > 4 && (
                  <span className="text-xs text-neutral-400 px-2 py-0.5">
                    +{lessons.length - 4} more
                  </span>
                )}
              </div>
            </Link>
          );
        })}
      </div>
    </div>
  );
}
