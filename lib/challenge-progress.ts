"use client";

import { useCallback } from "react";
import { useLocalState } from "./storage";

type ChallengeCompletion = {
  slug: string;
  completedAt: string;
};

const KEY = "adulting:challenge-progress:v1";

export function useChallengeProgress() {
  const [completions, setCompletions, hydrated] = useLocalState<ChallengeCompletion[]>(
    KEY,
    [],
  );

  const isCompleted = useCallback(
    (slug: string) => completions.some((c) => c.slug === slug),
    [completions],
  );

  const markDone = useCallback(
    (slug: string) => {
      setCompletions((prev) => {
        if (prev.some((c) => c.slug === slug)) return prev;
        return [{ slug, completedAt: new Date().toISOString() }, ...prev];
      });
    },
    [setCompletions],
  );

  const unmark = useCallback(
    (slug: string) => {
      setCompletions((prev) => prev.filter((c) => c.slug !== slug));
    },
    [setCompletions],
  );

  return { completions, isCompleted, markDone, unmark, hydrated };
}
