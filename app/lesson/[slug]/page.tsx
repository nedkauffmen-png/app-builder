import { notFound } from "next/navigation";
import Link from "next/link";
import type { Metadata } from "next";
import { Clock, ChevronLeft, AlertCircle } from "lucide-react";
import {
  getAllLessons,
  getLessonBySlug,
  getRelatedLessons,
} from "@/lib/lessons";
import { CategoryBadge } from "@/components/CategoryBadge";
import { StepScroller } from "@/components/StepScroller";
import { Checklist } from "@/components/Checklist";
import { LessonCard } from "@/components/LessonCard";
import { ShareButton } from "@/components/ShareButton";
import { absoluteUrl, readingTimeLabel } from "@/lib/utils";

type Props = {
  params: Promise<{ slug: string }>;
};

export async function generateStaticParams() {
  const lessons = getAllLessons();
  return lessons.map((l) => ({ slug: l.slug }));
}

export const dynamicParams = false;

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { slug } = await params;
  const lesson = getLessonBySlug(slug);
  if (!lesson) return {};

  const url = absoluteUrl(`/lesson/${slug}`);

  return {
    title: lesson.title,
    description: lesson.summary,
    openGraph: {
      title: lesson.title,
      description: lesson.summary,
      url,
      type: "article",
    },
    twitter: {
      card: "summary_large_image",
      title: lesson.title,
      description: lesson.summary,
    },
  };
}

export default async function LessonPage({ params }: Props) {
  const { slug } = await params;
  const lesson = getLessonBySlug(slug);
  if (!lesson) notFound();

  const related = getRelatedLessons(lesson);
  const lessonUrl = absoluteUrl(`/lesson/${slug}`);

  return (
    <div className="max-w-2xl mx-auto px-4 py-6 space-y-6">
      {/* Back nav */}
      <Link
        href="/"
        className="inline-flex items-center gap-1 text-sm text-neutral-500 hover:text-neutral-800 transition-colors"
      >
        <ChevronLeft className="w-4 h-4" />
        All lessons
      </Link>

      {/* Header */}
      <header className="space-y-3">
        <div className="text-6xl">{lesson.emoji}</div>
        <div className="flex flex-wrap items-center gap-2">
          <CategoryBadge category={lesson.category} asLink />
          <span className="flex items-center gap-1 text-sm text-neutral-400">
            <Clock className="w-3.5 h-3.5" />
            {readingTimeLabel(lesson.durationMin)} read
          </span>
          <span className="text-xs text-neutral-400 bg-neutral-100 rounded-full px-2 py-0.5 capitalize">
            {lesson.difficulty}
          </span>
        </div>
        <h1 className="text-2xl font-extrabold text-neutral-900 leading-tight">
          {lesson.title}
        </h1>
        <p className="text-neutral-600 leading-relaxed">{lesson.summary}</p>

        <div className="flex gap-2">
          <ShareButton
            title={lesson.title}
            text={lesson.summary}
            url={lessonUrl}
          />
        </div>
      </header>

      {/* Steps */}
      <section className="space-y-3">
        <h2 className="text-base font-bold text-neutral-900">
          {lesson.steps.length} steps to get there
        </h2>
        <StepScroller steps={lesson.steps} />
      </section>

      {/* Checklist */}
      {lesson.checklist && lesson.checklist.length > 0 && (
        <section>
          <Checklist items={lesson.checklist} />
        </section>
      )}

      {/* Disclaimer */}
      {lesson.disclaimer && (
        <aside className="flex gap-3 rounded-2xl bg-amber-50 border border-amber-200 p-4">
          <AlertCircle className="w-5 h-5 text-amber-600 flex-shrink-0 mt-0.5" />
          <p className="text-sm text-amber-800 leading-relaxed">
            {lesson.disclaimer}
          </p>
        </aside>
      )}

      {/* Related lessons */}
      {related.length > 0 && (
        <section className="space-y-3 border-t border-neutral-200 pt-6">
          <h2 className="text-base font-bold text-neutral-900">
            Related lessons
          </h2>
          <div className="space-y-3">
            {related.map((r) => (
              <LessonCard key={r.slug} lesson={r} />
            ))}
          </div>
        </section>
      )}

      {/* Share again at the bottom */}
      <div className="border-t border-neutral-200 pt-6 text-center space-y-3">
        <p className="text-sm text-neutral-500">
          Found this useful? Share it with someone who needs it.
        </p>
        <ShareButton
          title={lesson.title}
          text={lesson.summary}
          url={lessonUrl}
        />
      </div>
    </div>
  );
}
