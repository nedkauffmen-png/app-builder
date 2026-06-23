"use client";

import { useState } from "react";
import { Trophy } from "lucide-react";
import { ChallengeCard } from "@/components/ChallengeCard";
import { useChallengeProgress } from "@/lib/challenge-progress";
import { getAllChallenges } from "@/lib/challenges";
import { CATEGORIES } from "@/lib/lessons-shared";
import { cn } from "@/lib/cn";

const ALL_CHALLENGES = getAllChallenges();

type Filter = "all" | string;

export function ChallengesPageClient() {
  const [filter, setFilter] = useState<Filter>("all");
  const { completions, hydrated } = useChallengeProgress();

  const visible =
    filter === "all"
      ? ALL_CHALLENGES
      : ALL_CHALLENGES.filter((c) => c.category === filter);

  const doneCount = completions.length;
  const totalXPEarned = completions.reduce((sum, cp) => {
    const c = ALL_CHALLENGES.find((ch) => ch.slug === cp.slug);
    return sum + (c?.xp ?? 0);
  }, 0);

  return (
    <div className="px-4 py-6">
      <header className="mb-6">
        <div className="flex items-center gap-2">
          <Trophy className="h-5 w-5 text-amber-300" />
          <p className="text-xs uppercase tracking-wider text-amber-300">Real-world challenges</p>
        </div>
        <h1 className="mt-1 text-2xl font-bold tracking-tight text-white">
          Don&apos;t just learn it — do it.
        </h1>
        <p className="mt-1 text-sm text-zinc-300">
          Each challenge is a real action that makes your life tangibly better.
          Complete challenges to earn XP and build momentum.
        </p>
        {hydrated && doneCount > 0 && (
          <p className="mt-2 text-sm font-medium text-emerald-300">
            {doneCount} of {ALL_CHALLENGES.length} completed · {totalXPEarned} XP earned
          </p>
        )}
      </header>

      <div className="mb-5 flex flex-wrap gap-2">
        <FilterButton active={filter === "all"} onClick={() => setFilter("all")}>
          All
        </FilterButton>
        {CATEGORIES.filter((c) => ALL_CHALLENGES.some((ch) => ch.category === c.slug)).map(
          (cat) => (
            <FilterButton
              key={cat.slug}
              active={filter === cat.slug}
              onClick={() => setFilter(cat.slug)}
            >
              {cat.emoji} {cat.title}
            </FilterButton>
          ),
        )}
      </div>

      <div className="flex flex-col gap-3">
        {visible.map((c) => (
          <ChallengeCard key={c.slug} challenge={c} />
        ))}
      </div>
    </div>
  );
}

function FilterButton({
  active,
  onClick,
  children,
}: {
  active: boolean;
  onClick: () => void;
  children: React.ReactNode;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={cn(
        "rounded-full border px-3 py-1.5 text-sm font-medium transition",
        active
          ? "border-pink-400/60 bg-pink-400/15 text-white"
          : "border-white/10 bg-white/5 text-zinc-300 hover:border-white/25 hover:text-white",
      )}
    >
      {children}
    </button>
  );
}
