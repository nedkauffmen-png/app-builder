import Link from "next/link";
import { Clock, ArrowUpRight } from "lucide-react";
import type { Lesson } from "@/lib/schema";
import { CategoryPill } from "./CategoryPill";
import { cn } from "@/lib/utils";

export function LessonCard({
  lesson,
  size = "md",
  className,
}: {
  lesson: Lesson;
  size?: "sm" | "md" | "lg";
  className?: string;
}) {
  const isLarge = size === "lg";
  return (
    <Link
      href={lesson.href}
      className={cn(
        "group card flex h-full flex-col gap-3 p-5 transition hover:-translate-y-0.5 hover:shadow-pop",
        isLarge && "sm:p-6",
        className,
      )}
    >
      <div className="flex items-center justify-between gap-3">
        <CategoryPill category={lesson.category} as="span" />
        <span className="inline-flex items-center gap-1 text-xs text-ink/60">
          <Clock className="h-3.5 w-3.5" />
          {lesson.durationMin} min
        </span>
      </div>
      <h3
        className={cn(
          "font-semibold leading-snug text-ink",
          size === "sm" && "text-base",
          size === "md" && "text-lg",
          isLarge && "text-xl sm:text-2xl",
        )}
      >
        {lesson.title}
      </h3>
      <p className="line-clamp-3 text-sm text-ink/70">{lesson.summary}</p>
      <div className="mt-auto flex items-center justify-between pt-2 text-sm">
        <span className="text-ink/60">{lesson.steps.length} steps</span>
        <span className="inline-flex items-center gap-1 font-medium text-accent">
          Read
          <ArrowUpRight className="h-4 w-4 transition group-hover:translate-x-0.5 group-hover:-translate-y-0.5" />
        </span>
      </div>
    </Link>
  );
}
