"use client";

import Link from "next/link";
import { useXP, LEVELS } from "@/lib/xp";
import { useStreak } from "@/lib/streak";
import { useCompleted } from "@/lib/library";
import { useChallengeProgress } from "@/lib/challenge-progress";
import { XPBar } from "@/components/XPBar";
import { StreakBadge, StreakCalendar } from "@/components/StreakBadge";
import { LevelCard } from "@/components/LevelCard";
import { BootcampWidget } from "@/components/BootcampWidget";
import { getLevelForXP } from "@/lib/xp";

export function ProgressPageClient() {
  const { xp, hydrated: xpHydrated } = useXP();
  const { streak, hydrated: streakHydrated } = useStreak();
  const { completed, hydrated: completedHydrated } = useCompleted();
  const { completions, hydrated: challengeHydrated } = useChallengeProgress();

  const ready = xpHydrated && streakHydrated && completedHydrated && challengeHydrated;

  if (!ready) {
    return <div className="p-8 text-center text-zinc-400">Loading…</div>;
  }

  const currentLevel = getLevelForXP(xp.total);

  const recentXP = xp.log.slice(0, 5);

  return (
    <div className="px-4 py-6">
      <header className="mb-6">
        <p className="text-xs uppercase tracking-wider text-zinc-400">Your progress</p>
        <h1 className="mt-1 text-2xl font-bold tracking-tight text-white">
          Level {currentLevel.level} · {currentLevel.title}
        </h1>
        <p className="mt-1 text-sm text-zinc-300">{currentLevel.track}</p>
      </header>

      <section className="mb-6 rounded-2xl border border-white/10 bg-white/[0.04] p-5">
        <XPBar />
      </section>

      <div className="mb-6 grid grid-cols-3 gap-3 text-center">
        <StatBox value={xp.total} label="Total XP" color="text-violet-200" />
        <StatBox value={streak.currentStreak} label="Day streak" color="text-amber-200" suffix="🔥" />
        <StatBox value={completed.length + completions.length} label="Done" color="text-emerald-200" />
      </div>

      <section className="mb-6">
        <h2 className="mb-3 text-sm font-medium uppercase tracking-wider text-zinc-400">
          Streak — last 30 days
        </h2>
        <div className="rounded-2xl border border-white/10 bg-white/[0.04] p-4">
          <div className="mb-3 flex items-center justify-between">
            <div>
              <p className="text-2xl font-bold text-white">
                {streak.currentStreak}
                <span className="ml-1 text-lg" aria-hidden>🔥</span>
              </p>
              <p className="text-xs text-zinc-400">
                Current · Longest: {streak.longestStreak} days
              </p>
            </div>
            <StreakBadge />
          </div>
          <StreakCalendar days={30} />
          {streak.currentStreak === 0 && (
            <p className="mt-3 text-sm text-zinc-400">
              Complete a lesson today to start your streak.{" "}
              <Link href="/" className="text-pink-300 underline">
                Browse lessons →
              </Link>
            </p>
          )}
        </div>
      </section>

      <section className="mb-6">
        <h2 className="mb-3 text-sm font-medium uppercase tracking-wider text-zinc-400">
          Levels
        </h2>
        <div className="flex flex-col gap-2">
          {LEVELS.map((l) => (
            <LevelCard
              key={l.level}
              level={l}
              isUnlocked={xp.total >= l.minXP}
              isCurrent={l.level === currentLevel.level}
              xp={xp.total}
            />
          ))}
        </div>
      </section>

      <section className="mb-6">
        <h2 className="mb-3 text-sm font-medium uppercase tracking-wider text-zinc-400">
          Streak challenges
        </h2>
        <BootcampWidget />
      </section>

      {recentXP.length > 0 && (
        <section className="mb-6">
          <h2 className="mb-3 text-sm font-medium uppercase tracking-wider text-zinc-400">
            Recent XP
          </h2>
          <ul className="flex flex-col gap-2">
            {recentXP.map((e, i) => (
              <li
                key={i}
                className="flex items-center justify-between rounded-xl border border-white/5 bg-white/[0.03] px-3 py-2"
              >
                <span className="text-sm text-zinc-300">{formatReason(e.reason)}</span>
                <span className="text-sm font-semibold text-violet-300">+{e.amount} XP</span>
              </li>
            ))}
          </ul>
        </section>
      )}

      <section className="flex gap-3">
        <Link
          href="/challenges"
          className="flex-1 rounded-xl border border-white/10 bg-white/5 py-3 text-center text-sm font-medium text-zinc-100 hover:bg-white/10"
        >
          View challenges
        </Link>
        <Link
          href="/onboarding"
          className="flex-1 rounded-xl border border-white/10 bg-white/5 py-3 text-center text-sm font-medium text-zinc-100 hover:bg-white/10"
        >
          My plan
        </Link>
      </section>
    </div>
  );
}

function StatBox({
  value,
  label,
  color,
  suffix,
}: {
  value: number;
  label: string;
  color: string;
  suffix?: string;
}) {
  return (
    <div className="rounded-xl border border-white/10 bg-white/[0.04] p-3">
      <p className={`text-2xl font-bold ${color}`}>
        {value}
        {suffix && <span className="ml-0.5 text-base">{suffix}</span>}
      </p>
      <p className="mt-0.5 text-xs text-zinc-500">{label}</p>
    </div>
  );
}

function formatReason(reason: string): string {
  if (reason.startsWith("lesson:")) return `Finished lesson: ${reason.replace("lesson:", "").replace(/-/g, " ")}`;
  if (reason.startsWith("challenge:")) return `Completed challenge: ${reason.replace("challenge:", "").replace(/-/g, " ")}`;
  if (reason.startsWith("quiz:")) return `Quiz correct: ${reason.replace("quiz:", "").replace(/-/g, " ")}`;
  if (reason === "streak:7day") return "7-day streak bonus!";
  if (reason === "streak:30day") return "30-day bootcamp bonus!";
  if (reason === "onboarding") return "Completed onboarding quiz";
  if (reason.startsWith("bootcamp:")) return `Bootcamp daily check-in`;
  return reason.replace(/-/g, " ");
}
