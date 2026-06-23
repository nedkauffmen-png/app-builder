import Link from "next/link";
import { LessonCard } from "@/components/LessonCard";
import { CATEGORIES, getAllLessons } from "@/lib/lessons";

export const dynamic = "force-static";

export default async function HomePage() {
  const lessons = await getAllLessons();
  const featured = lessons[0];
  const rest = lessons.slice(1);

  return (
    <div className="px-4 py-6 sm:py-8">
      <section className="mb-8">
        <p className="text-xs uppercase tracking-[0.18em] text-pink-300">
          Adulting · micro-lessons
        </p>
        <h1 className="mt-2 text-3xl font-bold leading-tight tracking-tight sm:text-4xl">
          The stuff school didn&apos;t teach you.
        </h1>
        <p className="mt-2 max-w-xl text-zinc-300">
          Short, judgment-free cards on taxes, rent, paychecks, and doctors. One idea per
          screen. Built for the things you were too embarrassed to Google.
        </p>
      </section>

      <section className="mb-10">
        <h2 className="mb-3 text-xs font-medium uppercase tracking-wider text-zinc-400">
          Categories
        </h2>
        <div className="grid grid-cols-3 gap-2">
          {CATEGORIES.map((c) => (
            <Link
              key={c.slug}
              href={`/category/${c.slug}`}
              className="group flex flex-col items-start gap-1 rounded-2xl border border-white/5 bg-white/[0.03] p-4 transition hover:border-white/15 hover:bg-white/[0.06]"
            >
              <span className="text-2xl" aria-hidden>
                {c.emoji}
              </span>
              <span className="text-sm font-semibold">{c.title}</span>
              <span className="hidden text-xs text-zinc-400 sm:block">{c.blurb}</span>
            </Link>
          ))}
        </div>
      </section>

      {featured && (
        <section className="mb-10">
          <h2 className="mb-3 text-xs font-medium uppercase tracking-wider text-zinc-400">
            Start here
          </h2>
          <LessonCard lesson={featured} variant="featured" />
        </section>
      )}

      <section>
        <h2 className="mb-3 text-xs font-medium uppercase tracking-wider text-zinc-400">
          All lessons
        </h2>
        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
          {rest.map((l) => (
            <LessonCard key={l.slug} lesson={l} />
          ))}
        </div>
      </section>
    </div>
  );
}
