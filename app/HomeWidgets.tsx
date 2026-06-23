"use client";

import Link from "next/link";
import { useXP } from "@/lib/xp";
import { useStreak } from "@/lib/streak";
import { useOnboarding } from "@/lib/onboarding";

export function HomeWidgets() {
  const { xp, level, hydrated: xpHydrated } = useXP();
  const { streak, isActiveToday, hydrated: streakHydrated } = useStreak();
  const { answers, hydrated: onboardingHydrated } = useOnboarding();

  if (!xpHydrated || !streakHydrated || !onboardingHydrated) return null;

  const showStreak = streak.currentStreak > 0 && !isActiveToday;
  const showXP = xp.total > 0;
  const showOnboardingNudge = !answers;

  if (!showStreak && !showXP && !showOnboardingNudge) return null;

  return (
    <div className="mb-6 flex flex-col gap-2">
      {showStreak && (
        <div className="flex items-center justify-between rounded-xl border border-amber-400/25 bg-amber-400/8 px-4 py-2.5">
          <span className="text-sm text-amber-100">
            🔥 <strong>{streak.currentStreak}-day streak</strong> — do a lesson today to keep it going!
          </span>
          <Link
            href="/progress"
            className="text-xs text-amber-200 underline hover:text-white"
          >
            View
          </Link>
        </div>
      )}
      {showXP && (
        <div className="flex items-center justify-between rounded-xl border border-violet-400/20 bg-violet-400/8 px-4 py-2.5">
          <span className="text-sm text-violet-100">
            Level {level.level} · <strong>{level.title}</strong> · {xp.total} XP
          </span>
          <Link
            href="/progress"
            className="text-xs text-violet-200 underline hover:text-white"
          >
            Progress →
          </Link>
        </div>
      )}
      {showOnboardingNudge && (
        <div className="flex items-center justify-between rounded-xl border border-pink-400/25 bg-pink-400/8 px-4 py-2.5">
          <span className="text-sm text-pink-100">
            ✨ New here? Get a personalized 90-day plan.
          </span>
          <Link
            href="/onboarding"
            className="text-xs text-pink-200 underline hover:text-white"
          >
            Start →
          </Link>
        </div>
      )}
    </div>
  );
}
