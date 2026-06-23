import Link from "next/link";
import { LessonCard } from "@/components/LessonCard";
import { CATEGORIES, getAllLessons } from "@/lib/lessons";
import { HomeWidgets } from "./HomeWidgets";

export const dynamic = "force-static";

export default async function HomePage() {
  const lessons = await getAllLessons();

  const moneyLessons = lessons.filter((l) => l.category === "money").slice(0, 2);
  const housingLessons = lessons.filter((l) => l.category === "housing").slice(0, 2);
  const careerLessons = lessons.filter((l) => l.category === "career").slice(0, 2);
  const featured = lessons.find((l) => l.slug === "file-taxes-first-time") ?? lessons[0];
  const all = lessons;

  return (
    <div className="px-4 py-6 sm:py-8">
      <section className="mb-6">
        <p className="text-xs uppercase tracking-[0.18em] text-pink-300">
          Adulting · micro-lessons
        </p>
        <h1 className="mt-2 text-3xl font-bold leading-tight tracking-tight sm:text-4xl">
          The stuff school didn&apos;t teach you.
        </h1>
        <p className="mt-2 max-w-xl text-zinc-300">
          Short, judgment-free cards on taxes, rent, salary, and doctors. Earn XP, build a streak,
          and tackle real-world challenges.
        </p>
        <div className="mt-4 flex flex-wrap gap-2">
          <Link
            href="/onboarding"
            className="inline-flex items-center gap-2 rounded-full bg-gradient-to-r from-pink-500 to-violet-500 px-4 py-2 text-sm font-semibold text-white shadow-lg shadow-pink-500/20 hover:from-pink-400 hover:to-violet-400"
          >
            Build my 90-day plan
          </Link>
          <Link
            href="/challenges"
            className="inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/5 px-4 py-2 text-sm font-medium text-zinc-100 hover:bg-white/10"
          >
            🏆 Challenges
          </Link>
          <Link
            href="/progress"
            className="inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/5 px-4 py-2 text-sm font-medium text-zinc-100 hover:bg-white/10"
          >
            📈 My progress
          </Link>
        </div>
      </section>

      {/* Client-side widgets: streak/XP nudge */}
      <HomeWidgets />

      <section className="mb-8">
        <h2 className="mb-3 text-xs font-medium uppercase tracking-wider text-zinc-400">
          Categories
        </h2>
        <div className="grid grid-cols-3 gap-2 sm:grid-cols-5">
          {CATEGORIES.map((c) => (
            <Link
              key={c.slug}
              href={`/category/${c.slug}`}
              className="group flex flex-col items-start gap-1 rounded-2xl border border-white/5 bg-white/[0.03] p-3 transition hover:border-white/15 hover:bg-white/[0.06] sm:p-4"
            >
              <span className="text-2xl" aria-hidden>
                {c.emoji}
              </span>
              <span className="text-sm font-semibold leading-tight">{c.title}</span>
            </Link>
          ))}
        </div>
      </section>

      {featured && (
        <section className="mb-8">
          <h2 className="mb-3 text-xs font-medium uppercase tracking-wider text-zinc-400">
            Start here
          </h2>
          <LessonCard lesson={featured} variant="featured" />
        </section>
      )}

      {careerLessons.length > 0 && (
        <section className="mb-8">
          <div className="mb-3 flex items-center justify-between">
            <h2 className="text-xs font-medium uppercase tracking-wider text-zinc-400">
              💼 Career
            </h2>
            <Link href="/category/career" className="text-xs text-zinc-400 hover:text-white">
              See all →
            </Link>
          </div>
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            {careerLessons.map((l) => (
              <LessonCard key={l.slug} lesson={l} />
            ))}
          </div>
        </section>
      )}

      {moneyLessons.length > 0 && (
        <section className="mb-8">
          <div className="mb-3 flex items-center justify-between">
            <h2 className="text-xs font-medium uppercase tracking-wider text-zinc-400">
              💸 Money
            </h2>
            <Link href="/category/money" className="text-xs text-zinc-400 hover:text-white">
              See all →
            </Link>
          </div>
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            {moneyLessons.map((l) => (
              <LessonCard key={l.slug} lesson={l} />
            ))}
          </div>
        </section>
      )}

      {housingLessons.length > 0 && (
        <section className="mb-8">
          <div className="mb-3 flex items-center justify-between">
            <h2 className="text-xs font-medium uppercase tracking-wider text-zinc-400">
              🏠 Housing
            </h2>
            <Link href="/category/housing" className="text-xs text-zinc-400 hover:text-white">
              See all →
            </Link>
          </div>
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            {housingLessons.map((l) => (
              <LessonCard key={l.slug} lesson={l} />
            ))}
          </div>
        </section>
      )}

      <section>
        <div className="mb-3 flex items-center justify-between">
          <h2 className="text-xs font-medium uppercase tracking-wider text-zinc-400">
            All lessons ({all.length})
          </h2>
        </div>
        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
          {all.map((l) => (
            <LessonCard key={l.slug} lesson={l} variant="compact" />
          ))}
        </div>
      </section>
    </div>
  );
}
