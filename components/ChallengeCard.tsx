"use client";

import { useState } from "react";
import { Check, ChevronDown, ChevronUp, Trophy } from "lucide-react";
import { CategoryPill } from "./CategoryPill";
import { cn } from "@/lib/cn";
import { useChallengeProgress } from "@/lib/challenge-progress";
import { useXP } from "@/lib/xp";
import type { Challenge } from "@/lib/challenges";

export function ChallengeCard({ challenge }: { challenge: Challenge }) {
  const [expanded, setExpanded] = useState(false);
  const { isCompleted, markDone, unmark } = useChallengeProgress();
  const { award, alreadyAwarded } = useXP();

  const done = isCompleted(challenge.slug);

  const handleMarkDone = () => {
    markDone(challenge.slug);
    const xpKey = `challenge:${challenge.slug}`;
    if (!alreadyAwarded(xpKey)) {
      award(challenge.xp, xpKey);
    }
  };

  return (
    <div
      className={cn(
        "overflow-hidden rounded-[var(--radius-card)] border transition",
        done
          ? "border-emerald-400/30 bg-gradient-to-br from-emerald-400/10 to-emerald-400/5"
          : "border-white/10 bg-gradient-to-br from-white/[0.06] to-white/[0.02]",
      )}
    >
      <div className="p-4">
        <div className="flex items-start gap-3">
          <div
            className={cn(
              "mt-0.5 grid h-10 w-10 flex-shrink-0 place-items-center rounded-xl text-lg",
              done
                ? "bg-emerald-400/20 text-emerald-300"
                : "bg-white/10 text-zinc-300",
            )}
          >
            {done ? <Check className="h-5 w-5" /> : <Trophy className="h-5 w-5" />}
          </div>
          <div className="min-w-0 flex-1">
            <div className="flex flex-wrap items-center gap-1.5">
              <CategoryPill slug={challenge.category} asLink={false} />
              <span className="rounded-full bg-violet-400/15 px-2 py-0.5 text-xs font-medium text-violet-200">
                +{challenge.xp} XP
              </span>
              <span className="text-xs text-zinc-400">{challenge.durationLabel}</span>
            </div>
            <h3 className={cn("mt-2 font-semibold", done ? "text-emerald-100" : "text-white")}>
              {challenge.title}
            </h3>
            <p className="mt-1 text-sm text-zinc-400">{challenge.description}</p>
          </div>
        </div>

        <div className="mt-3 flex items-center gap-2">
          <button
            type="button"
            onClick={() => setExpanded((v) => !v)}
            className="inline-flex items-center gap-1 text-xs text-zinc-400 hover:text-white"
          >
            {expanded ? (
              <>
                <ChevronUp className="h-3.5 w-3.5" /> Hide steps
              </>
            ) : (
              <>
                <ChevronDown className="h-3.5 w-3.5" /> See how ({challenge.steps.length} steps)
              </>
            )}
          </button>

          <div className="ml-auto">
            {done ? (
              <button
                type="button"
                onClick={() => unmark(challenge.slug)}
                className="text-xs text-zinc-500 hover:text-zinc-300 underline"
              >
                Mark undone
              </button>
            ) : (
              <button
                type="button"
                onClick={handleMarkDone}
                className="inline-flex items-center gap-1.5 rounded-full bg-emerald-500 px-3 py-1.5 text-xs font-semibold text-white hover:bg-emerald-400"
              >
                <Check className="h-3.5 w-3.5" /> I did this
              </button>
            )}
          </div>
        </div>
      </div>

      {expanded && (
        <div className="border-t border-white/5 p-4 pb-5">
          <ol className="space-y-2">
            {challenge.steps.map((step, i) => (
              <li key={i} className="flex items-start gap-3 text-sm">
                <span className="mt-0.5 grid h-5 w-5 flex-shrink-0 place-items-center rounded-full bg-white/10 text-[10px] font-bold text-zinc-400">
                  {i + 1}
                </span>
                <span className="text-zinc-200">{step}</span>
              </li>
            ))}
          </ol>
          <div className="mt-4 rounded-lg border border-white/10 bg-black/20 p-3 text-xs text-zinc-400">
            <strong className="text-zinc-200">How you know you&apos;re done: </strong>
            {challenge.verificationHint}
          </div>
        </div>
      )}
    </div>
  );
}
