"use client";

import { useCallback } from "react";
import { useLocalState } from "./storage";

type StreakState = {
  currentStreak: number;
  longestStreak: number;
  lastActivityDate: string | null;
  completedDates: string[];
};

const KEY = "adulting:streak:v1";

function toDateStr(d: Date): string {
  return d.toISOString().slice(0, 10);
}

function daysBetween(a: string, b: string): number {
  const diff = new Date(b).getTime() - new Date(a).getTime();
  return Math.round(diff / 86_400_000);
}

export function useStreak() {
  const [state, setState, hydrated] = useLocalState<StreakState>(KEY, {
    currentStreak: 0,
    longestStreak: 0,
    lastActivityDate: null,
    completedDates: [],
  });

  const recordActivity = useCallback(() => {
    const today = toDateStr(new Date());
    setState((prev) => {
      if (prev.lastActivityDate === today) return prev;

      let newStreak = 1;
      if (prev.lastActivityDate) {
        const gap = daysBetween(prev.lastActivityDate, today);
        if (gap === 1) newStreak = prev.currentStreak + 1;
      }

      const completedDates = prev.completedDates.includes(today)
        ? prev.completedDates
        : [today, ...prev.completedDates].slice(0, 365);

      return {
        currentStreak: newStreak,
        longestStreak: Math.max(prev.longestStreak, newStreak),
        lastActivityDate: today,
        completedDates,
      };
    });
  }, [setState]);

  const isActiveToday = state.lastActivityDate === toDateStr(new Date());

  const getCalendar = useCallback(
    (days = 30): { date: string; active: boolean }[] => {
      const result = [];
      const set = new Set(state.completedDates);
      for (let i = days - 1; i >= 0; i--) {
        const d = new Date();
        d.setDate(d.getDate() - i);
        const s = toDateStr(d);
        result.push({ date: s, active: set.has(s) });
      }
      return result;
    },
    [state.completedDates],
  );

  return {
    streak: state,
    recordActivity,
    isActiveToday,
    getCalendar,
    hydrated,
  };
}
