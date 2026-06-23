import Link from "next/link";
import { getAllCategoriesWithCounts, getAllLessons } from "@/lib/lessons";
import { LessonCard } from "@/components/LessonCard";
import { CategoryPill } from "@/components/CategoryPill";
import { ArrowRight } from "lucide-react";

export default function HomePage() {
  const lessons = getAllLessons();
  const featured = lessons[0];
  const rest = lessons.slice(1);
  const categories = getAllCategoriesWithCounts().filter((c) => c.count > 0);

  return (
    <div className="container-app py-8 sm:py-12">
      <section className="mb-10 sm:mb-14">
        <p className="mb-3 text-sm font-semibold uppercase tracking-wider text-accent">
          Stuff school skipped
        </p>
        <h1 className="text-balance text-3xl font-bold leading-tight tracking-tight sm:text-5xl">
          3-minute lessons for taxes, leases, jobs, and other things you
          shouldn&apos;t have to Google at 2 a.m.
        </h1>
        <p className="mt-4 max-w-2xl text-pretty text-base text-ink/70 sm:text-lg">
          Plain English, copy-paste scripts, and short checklists. No course,
          no signup, no judgment.
        </p>
        <div className="mt-6 flex flex-wrap gap-2">
          {categories.map((c) => (
            <CategoryPill key={c.key} category={c.key} />
          ))}
        </div>
      </section>

      {featured && (
        <section className="mb-10">
          <div className="mb-3 flex items-end justify-between">
            <h2 className="text-xl font-semibold sm:text-2xl">Start here</h2>
            <Link
              href="/categories"
              className="inline-flex items-center gap-1 text-sm font-medium text-accent hover:underline"
            >
              All categories <ArrowRight className="h-4 w-4" />
            </Link>
          </div>
          <LessonCard lesson={featured} size="lg" />
        </section>
      )}

      {rest.length > 0 && (
        <section>
          <h2 className="mb-3 text-xl font-semibold sm:text-2xl">
            More lessons
          </h2>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {rest.map((lesson) => (
              <LessonCard key={lesson.slug} lesson={lesson} />
            ))}
          </div>
        </section>
      )}
    </div>
  );
}
