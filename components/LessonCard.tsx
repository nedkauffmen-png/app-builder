import Link from "next/link";
import { Clock } from "lucide-react";
import { CategoryPill } from "./CategoryPill";
import { cn } from "@/lib/cn";
import type { Lesson } from "@/lib/lessons-shared";

export function LessonCard({
  lesson,
  variant = "default",
  className,
}: {
  lesson: Lesson;
  variant?: "default" | "featured" | "compact";
  className?: string;
}) {
  const isFeatured = variant === "featured";
  const isCompact = variant === "compact";

  return (
    <Link
      href={`/lesson/${lesson.slug}`}
      className={cn(
        "group relative block overflow-hidden rounded-[var(--radius-card)] border border-white/5 bg-gradient-to-br from-white/[0.06] to-white/[0.02] p-5 transition",
        "hover:border-white/15 hover:from-white/[0.10] hover:to-white/[0.04] focus:outline-none focus:ring-2 focus:ring-pink-400/60",
        isFeatured && "p-6 sm:p-7",
        className,
      )}
    >
      {isFeatured && (
        <div
          aria-hidden
          className="pointer-events-none absolute -right-16 -top-16 h-48 w-48 rounded-full bg-gradient-to-br from-pink-500/30 to-violet-500/20 blur-2xl"
        />
      )}

      <div className="flex items-center gap-2">
        <CategoryPill slug={lesson.category} asLink={false} />
        <span className="inline-flex items-center gap-1 text-xs text-zinc-400">
          <Clock className="h-3 w-3" aria-hidden />
          {lesson.durationMin} min
        </span>
      </div>

      <h3
        className={cn(
          "mt-3 font-semibold tracking-tight text-white",
          isFeatured ? "text-2xl sm:text-3xl" : isCompact ? "text-base" : "text-lg",
        )}
      >
        {lesson.title}
      </h3>

      {!isCompact && (
        <p className="mt-2 line-clamp-3 text-sm text-zinc-300/90">{lesson.summary}</p>
      )}

      <div className="mt-4 flex items-center gap-2 text-xs text-zinc-400">
        <span>{lesson.steps.length} steps</span>
        <span aria-hidden>·</span>
        <span className="capitalize">{lesson.difficulty}</span>
        <span className="ml-auto text-pink-300 opacity-0 transition group-hover:opacity-100">
          Open →
        </span>
      </div>
    </Link>
  );
}
