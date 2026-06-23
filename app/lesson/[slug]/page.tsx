import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronLeft } from "lucide-react";
import { BookmarkButton } from "@/components/BookmarkButton";
import { CategoryPill } from "@/components/CategoryPill";
import { LessonCard } from "@/components/LessonCard";
import { SendToFriend } from "@/components/SendToFriend";
import { StepScroller } from "@/components/StepScroller";
import {
  getAllLessons,
  getLessonBySlug,
  getRelatedLessons,
} from "@/lib/lessons";

type Params = { slug: string };

export async function generateStaticParams(): Promise<Params[]> {
  const lessons = await getAllLessons();
  return lessons.map((l) => ({ slug: l.slug }));
}

export async function generateMetadata({
  params,
}: {
  params: Promise<Params>;
}): Promise<Metadata> {
  const { slug } = await params;
  const lesson = await getLessonBySlug(slug);
  if (!lesson) return { title: "Lesson not found" };

  const description = lesson.summary;
  return {
    title: lesson.title,
    description,
    alternates: { canonical: `/lesson/${lesson.slug}` },
    openGraph: {
      title: lesson.title,
      description,
      type: "article",
      url: `/lesson/${lesson.slug}`,
    },
    twitter: {
      card: "summary_large_image",
      title: lesson.title,
      description,
    },
    keywords: lesson.tags,
  };
}

export default async function LessonPage({
  params,
}: {
  params: Promise<Params>;
}) {
  const { slug } = await params;
  const lesson = await getLessonBySlug(slug);
  if (!lesson) notFound();

  const related = await getRelatedLessons(lesson, 3);

  const jsonLd = {
    "@context": "https://schema.org",
    "@type": "HowTo",
    name: lesson.title,
    description: lesson.summary,
    totalTime: `PT${lesson.durationMin}M`,
    step: lesson.steps.map((s, i) => ({
      "@type": "HowToStep",
      position: i + 1,
      name: s.title,
      text: s.body.replace(/[*_`>#-]/g, "").slice(0, 500),
    })),
  };

  return (
    <>
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }}
      />

      <div className="flex items-center justify-between gap-2 border-b border-white/5 px-4 py-2">
        <Link
          href="/"
          className="inline-flex items-center gap-1 text-sm text-zinc-300 hover:text-white"
        >
          <ChevronLeft className="h-4 w-4" /> Home
        </Link>
        <CategoryPill slug={lesson.category} />
        <div className="flex items-center gap-2">
          <BookmarkButton slug={lesson.slug} />
          <SendToFriend
            slug={lesson.slug}
            title={lesson.title}
            summary={lesson.summary}
          />
        </div>
      </div>

      <StepScroller lesson={lesson} slug={lesson.slug} />

      {related.length > 0 && (
        <section className="border-t border-white/5 px-4 py-8">
          <h2 className="mb-3 text-xs font-medium uppercase tracking-wider text-zinc-400">
            Related lessons
          </h2>
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            {related.map((l) => (
              <LessonCard key={l.slug} lesson={l} />
            ))}
          </div>
        </section>
      )}
    </>
  );
}
