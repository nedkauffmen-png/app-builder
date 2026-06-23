"use client";

import Link from "next/link";
import { useMemo, useState } from "react";
import { ChevronRight } from "lucide-react";
import { OnboardingFlow } from "@/components/OnboardingFlow";
import { LessonCard } from "@/components/LessonCard";
import { ChallengeCard } from "@/components/ChallengeCard";
import { useOnboarding, buildLearningPath, getPlanTitle } from "@/lib/onboarding";
import { getAllChallenges } from "@/lib/challenges";
import type { Lesson } from "@/lib/lessons-shared";

export function OnboardingPageClient({ lessons }: { lessons: Lesson[] }) {
  const { answers, reset, hydrated } = useOnboarding();
  const [showReset, setShowReset] = useState(false);

  const lessonBySlug = useMemo(() => new Map(lessons.map((l) => [l.slug, l])), [lessons]);
  const challenges = useMemo(() => getAllChallenges(), []);
  const challengeBySlug = useMemo(
    () => new Map(challenges.map((c) => [c.slug, c])),
    [challenges],
  );

  if (!hydrated) {
    return <div className="p-8 text-center text-zinc-400">Loading…</div>;
  }

  if (!answers) {
    return (
      <div className="px-4 py-8">
        <p className="text-xs uppercase tracking-wider text-pink-300">Get started</p>
        <h1 className="mt-2 text-2xl font-bold tracking-tight text-white">
          Let&apos;s build your plan
        </h1>
        <p className="mt-1 text-sm text-zinc-300">
          4 quick questions. Takes 30 seconds. +25 XP for finishing.
        </p>
        <div className="mt-6 rounded-2xl border border-white/10 bg-white/[0.04] p-5">
          <OnboardingFlow />
        </div>
      </div>
    );
  }

  const path = buildLearningPath(answers);
  const planTitle = getPlanTitle(answers.goals);

  return (
    <div className="px-4 py-6">
      <div className="mb-6 rounded-2xl border border-pink-400/25 bg-gradient-to-br from-pink-500/15 via-fuchsia-500/10 to-violet-500/15 p-5">
        <p className="text-xs uppercase tracking-wider text-pink-200">Your personalized plan</p>
        <h1 className="mt-1 text-xl font-bold text-white">{planTitle}</h1>
        <p className="mt-1 text-sm text-zinc-300">
          {path.length} items · ends around day {path[path.length - 1]?.day ?? 90}
        </p>
        <div className="mt-2 flex flex-wrap gap-2 text-xs text-zinc-400">
          {answers.goals.map((g) => (
            <span key={g} className="capitalize rounded-full bg-white/10 px-2 py-0.5">
              {g}
            </span>
          ))}
        </div>
        <button
          type="button"
          onClick={() => setShowReset(true)}
          className="mt-3 text-xs text-zinc-500 underline hover:text-zinc-300"
        >
          Re-do the quiz
        </button>
        {showReset && (
          <div className="mt-3 flex items-center gap-3">
            <span className="text-xs text-zinc-300">Reset your plan?</span>
            <button
              type="button"
              onClick={() => { reset(); setShowReset(false); }}
              className="rounded-full bg-red-500/20 px-3 py-1 text-xs font-medium text-red-300 hover:bg-red-500/30"
            >
              Yes, reset
            </button>
            <button
              type="button"
              onClick={() => setShowReset(false)}
              className="text-xs text-zinc-400 underline"
            >
              Cancel
            </button>
          </div>
        )}
      </div>

      <section>
        <h2 className="mb-4 text-sm font-medium uppercase tracking-wider text-zinc-400">
          Your recommended order
        </h2>
        <ol className="space-y-3">
          {path.map((item, i) => {
            if (item.type === "lesson") {
              const lesson = lessonBySlug.get(item.slug);
              if (!lesson) return null;
              return (
                <li key={`${item.type}-${item.slug}`} className="flex items-start gap-3">
                  <DayBadge day={item.day} index={i} />
                  <div className="min-w-0 flex-1">
                    <p className="mb-1.5 text-xs text-zinc-500">{item.reason}</p>
                    <LessonCard lesson={lesson} variant="compact" />
                  </div>
                </li>
              );
            }
            const challenge = challengeBySlug.get(item.slug);
            if (!challenge) return null;
            return (
              <li key={`${item.type}-${item.slug}`} className="flex items-start gap-3">
                <DayBadge day={item.day} index={i} label="challenge" />
                <div className="min-w-0 flex-1">
                  <p className="mb-1.5 text-xs text-zinc-500">{item.reason}</p>
                  <ChallengeCard challenge={challenge} />
                </div>
              </li>
            );
          })}
        </ol>
      </section>

      <div className="mt-8 flex items-center justify-between">
        <Link
          href="/"
          className="inline-flex items-center gap-1 text-sm text-zinc-300 hover:text-white"
        >
          Browse all lessons
        </Link>
        <Link
          href="/challenges"
          className="inline-flex items-center gap-2 rounded-full bg-pink-500 px-4 py-2 text-sm font-semibold text-white hover:bg-pink-400"
        >
          View challenges <ChevronRight className="h-4 w-4" />
        </Link>
      </div>
    </div>
  );
}

function DayBadge({
  day,
  index,
  label,
}: {
  day: number;
  index: number;
  label?: string;
}) {
  const isFirst = index === 0;
  return (
    <div className="flex flex-col items-center gap-1 pt-1">
      <div
        className={`grid h-8 w-8 flex-shrink-0 place-items-center rounded-full text-xs font-bold text-white ${isFirst ? "bg-pink-500" : "bg-white/10"}`}
      >
        {day}
      </div>
      {label && (
        <span className="text-[9px] uppercase tracking-wide text-zinc-500">{label}</span>
      )}
      <div className="h-full w-px bg-white/5" />
    </div>
  );
}
