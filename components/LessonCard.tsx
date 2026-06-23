import Link from "next/link";
import { Clock, ChevronRight } from "lucide-react";
import type { Lesson } from "@/lib/types";
import { CategoryBadge } from "./CategoryBadge";
import { readingTimeLabel } from "@/lib/utils";

type Props = {
  lesson: Lesson;
  featured?: boolean;
};

export function LessonCard({ lesson, featured = false }: Props) {
  return (
    <Link
      href={`/lesson/${lesson.slug}`}
      className={`group block rounded-2xl border border-neutral-200 bg-white shadow-sm hover:shadow-md hover:-translate-y-0.5 active:translate-y-0 transition-all duration-200 overflow-hidden ${
        featured ? "sm:flex" : ""
      }`}
    >
      {/* Emoji header strip */}
      <div
        className={`flex items-center justify-center bg-gradient-to-br from-neutral-50 to-neutral-100 text-5xl ${
          featured
            ? "sm:w-36 sm:min-h-full min-h-28 h-28 sm:h-auto"
            : "h-24"
        }`}
      >
        {lesson.emoji}
      </div>

      {/* Content */}
      <div className="flex flex-col gap-2 p-4 flex-1">
        <div className="flex items-center justify-between gap-2">
          <CategoryBadge category={lesson.category} size="sm" />
          <span className="flex items-center gap-1 text-xs text-neutral-400">
            <Clock className="w-3 h-3" />
            {readingTimeLabel(lesson.durationMin)}
          </span>
        </div>

        <h3
          className={`font-bold text-neutral-900 group-hover:text-indigo-700 transition-colors leading-snug ${
            featured ? "text-lg" : "text-base"
          }`}
        >
          {lesson.title}
        </h3>

        <p className="text-sm text-neutral-500 leading-relaxed line-clamp-2">
          {lesson.summary}
        </p>

        <div className="flex items-center gap-1 mt-1 text-sm font-semibold text-indigo-600 group-hover:text-indigo-700">
          Start lesson
          <ChevronRight className="w-4 h-4 group-hover:translate-x-0.5 transition-transform" />
        </div>
      </div>
    </Link>
  );
}
