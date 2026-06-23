import Link from "next/link";
import { ArrowRight } from "lucide-react";
import { getAllLessons } from "@/lib/lessons";
import { ALL_CATEGORIES, CATEGORY_META } from "@/lib/constants";
import { LessonCard } from "@/components/LessonCard";

export default function HomePage() {
  const allLessons = getAllLessons();
  const featured = allLessons.slice(0, 2);
  const recent = allLessons.slice(2, 8);

  return (
    <div className="max-w-2xl mx-auto px-4 py-6 space-y-10">
      {/* Hero */}
      <section className="text-center space-y-3 pt-2">
        <div className="text-5xl">🧑‍💼</div>
        <h1 className="text-3xl font-extrabold text-neutral-900 leading-tight">
          Adulting 101
        </h1>
        <p className="text-neutral-500 text-base leading-relaxed max-w-md mx-auto">
          Short, embarrassment-free lessons on the stuff no one taught you —
          taxes, leases, health insurance, and more.
        </p>
        <Link
          href="/search"
          className="inline-flex items-center gap-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 active:scale-95 transition-all px-5 py-2.5 text-sm font-semibold text-white shadow-sm"
        >
          Find a lesson
          <ArrowRight className="w-4 h-4" />
        </Link>
      </section>

      {/* Featured lessons */}
      <section className="space-y-3">
        <h2 className="text-lg font-bold text-neutral-900">Featured</h2>
        <div className="space-y-3">
          {featured.map((lesson) => (
            <LessonCard key={lesson.slug} lesson={lesson} featured />
          ))}
        </div>
      </section>

      {/* Category grid */}
      <section className="space-y-3">
        <h2 className="text-lg font-bold text-neutral-900">Browse by topic</h2>
        <div className="grid grid-cols-2 gap-3 sm:grid-cols-3">
          {ALL_CATEGORIES.map((cat) => {
            const meta = CATEGORY_META[cat];
            const count = allLessons.filter((l) => l.category === cat).length;
            return (
              <Link
                key={cat}
                href={`/category/${cat.toLowerCase().replace(" ", "-")}`}
                className={`rounded-2xl border ${meta.border} ${meta.bg} p-4 hover:shadow-md hover:-translate-y-0.5 active:translate-y-0 transition-all duration-200 flex flex-col gap-2`}
              >
                <span className="text-3xl">{meta.emoji}</span>
                <div>
                  <p className={`font-bold text-sm ${meta.color}`}>{cat}</p>
                  <p className="text-xs text-neutral-500">{count} lessons</p>
                </div>
              </Link>
            );
          })}
        </div>
      </section>

      {/* More lessons */}
      <section className="space-y-3">
        <div className="flex items-center justify-between">
          <h2 className="text-lg font-bold text-neutral-900">All lessons</h2>
          <Link
            href="/search"
            className="text-sm text-indigo-600 font-semibold hover:text-indigo-700 flex items-center gap-1"
          >
            See all
            <ArrowRight className="w-3.5 h-3.5" />
          </Link>
        </div>
        <div className="space-y-3">
          {recent.map((lesson) => (
            <LessonCard key={lesson.slug} lesson={lesson} />
          ))}
        </div>
        <Link
          href="/search"
          className="block text-center w-full rounded-xl border border-neutral-200 bg-white hover:bg-neutral-50 transition-colors px-4 py-3 text-sm font-semibold text-neutral-600"
        >
          Load all {allLessons.length} lessons →
        </Link>
      </section>

      {/* Disclaimer */}
      <p className="text-xs text-neutral-400 text-center leading-relaxed pb-2">
        Adulting 101 provides general educational information only — not legal,
        tax, medical, or financial advice. When in doubt, consult a licensed
        professional.
      </p>
    </div>
  );
}
