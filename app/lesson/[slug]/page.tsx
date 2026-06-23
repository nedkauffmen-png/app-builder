import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Clock, ArrowLeft } from "lucide-react";

import {
  getAllLessons,
  getLessonBySlug,
  getRelatedLessons,
} from "@/lib/lessons";
import { CATEGORIES } from "@/lib/schema";
import { CategoryPill } from "@/components/CategoryPill";
import { Checklist } from "@/components/Checklist";
import { LessonCard } from "@/components/LessonCard";
import { ScriptCard } from "@/components/ScriptCard";
import { ShareButton } from "@/components/ShareButton";
import { StepScroller } from "@/components/StepScroller";

export function generateStaticParams() {
  return getAllLessons().map((l) => ({ slug: l.slug }));
}

export async function generateMetadata({
  params,
}: {
  params: Promise<{ slug: string }>;
}): Promise<Metadata> {
  const { slug } = await params;
  const lesson = getLessonBySlug(slug);
  if (!lesson) return {};
  const url = lesson.href;
  return {
    title: lesson.title,
    description: lesson.summary,
    alternates: { canonical: url },
    openGraph: {
      type: "article",
      title: lesson.title,
      description: lesson.summary,
      url,
      tags: lesson.tags,
    },
    twitter: {
      card: "summary_large_image",
      title: lesson.title,
      description: lesson.summary,
    },
  };
}

export default async function LessonPage({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  const lesson = getLessonBySlug(slug);
  if (!lesson) notFound();

  const related = getRelatedLessons(lesson);

  return (
    <div className="container-app py-6 sm:py-10">
      <div className="mb-4">
        <Link
          href={`/category/${lesson.category}`}
          className="inline-flex items-center gap-1 text-sm font-medium text-ink/70 hover:text-ink"
        >
          <ArrowLeft className="h-4 w-4" />
          {CATEGORIES[lesson.category].label}
        </Link>
      </div>

      <header className="mb-6">
        <div className="mb-3 flex flex-wrap items-center gap-2">
          <CategoryPill category={lesson.category} />
          <span className="pill bg-ink/5 text-ink/70">
            <Clock className="h-3.5 w-3.5" />
            {lesson.durationMin} min read
          </span>
          <span className="pill bg-ink/5 text-ink/70 capitalize">
            {lesson.difficulty}
          </span>
        </div>
        <h1 className="text-balance text-3xl font-bold leading-tight tracking-tight sm:text-4xl">
          {lesson.title}
        </h1>
        <p className="mt-3 max-w-2xl text-pretty text-lg text-ink/70">
          {lesson.summary}
        </p>
        <div className="mt-5">
          <ShareButton
            title={lesson.title}
            text={lesson.summary}
            url={lesson.href}
          />
        </div>
      </header>

      <section className="mb-10">
        <StepScroller steps={lesson.steps} />
      </section>

      {lesson.scripts && lesson.scripts.length > 0 && (
        <section className="mb-10">
          <h2 className="mb-3 text-xl font-semibold sm:text-2xl">
            What to actually say
          </h2>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            {lesson.scripts.map((s, i) => (
              <ScriptCard key={i} when={s.when} say={s.say} />
            ))}
          </div>
        </section>
      )}

      {lesson.checklist && lesson.checklist.length > 0 && (
        <section className="mb-10">
          <Checklist
            items={lesson.checklist}
            storageKey={`adulting:checklist:${lesson.slug}`}
          />
        </section>
      )}

      {lesson.disclaimer && (
        <aside className="mb-10 rounded-xl2 border border-amber-300/60 bg-amber-50 p-4 text-sm text-amber-900">
          <strong className="font-semibold">Heads up: </strong>
          {lesson.disclaimer}
        </aside>
      )}

      {related.length > 0 && (
        <section className="mb-4">
          <h2 className="mb-3 text-xl font-semibold sm:text-2xl">
            Related lessons
          </h2>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {related.map((l) => (
              <LessonCard key={l.slug} lesson={l} />
            ))}
          </div>
        </section>
      )}
    </div>
  );
}
