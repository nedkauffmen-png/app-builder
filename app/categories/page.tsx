import Link from "next/link";
import type { Metadata } from "next";
import { getAllCategoriesWithCounts } from "@/lib/lessons";
import { ArrowUpRight } from "lucide-react";

export const metadata: Metadata = {
  title: "All categories",
  description: "Browse adulting lessons by topic — money, housing, work, health, legal, and life.",
};

export default function CategoriesPage() {
  const categories = getAllCategoriesWithCounts();
  return (
    <div className="container-app py-8 sm:py-12">
      <h1 className="text-3xl font-bold tracking-tight sm:text-4xl">
        Categories
      </h1>
      <p className="mt-2 max-w-2xl text-ink/70">
        Pick a corner of adulthood. Each one has bite-sized lessons you can
        finish on a coffee break.
      </p>
      <div className="mt-8 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {categories.map((c) => (
          <Link
            key={c.key}
            href={`/category/${c.key}`}
            className="card group p-5 transition hover:-translate-y-0.5 hover:shadow-pop"
          >
            <div className="flex items-start justify-between">
              <span className="text-3xl" aria-hidden>
                {c.emoji}
              </span>
              <ArrowUpRight className="h-5 w-5 text-ink/40 transition group-hover:translate-x-0.5 group-hover:-translate-y-0.5 group-hover:text-ink" />
            </div>
            <h2 className="mt-3 text-lg font-semibold">{c.label}</h2>
            <p className="mt-1 text-sm text-ink/70">{c.blurb}</p>
            <p className="mt-3 text-xs font-medium text-ink/50">
              {c.count} {c.count === 1 ? "lesson" : "lessons"}
            </p>
          </Link>
        ))}
      </div>
    </div>
  );
}
