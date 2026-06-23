"use client";

import { useCallback } from "react";
import { useLocalState } from "./storage";

export type XPEvent = {
  amount: number;
  reason: string;
  at: string;
};

export type XPState = {
  total: number;
  log: XPEvent[];
};

export const XP_REWARDS = {
  LESSON_COMPLETE: 50,
  QUIZ_CORRECT: 25,
  CHALLENGE_COMPLETE: 100,
  STREAK_7_DAY: 150,
  STREAK_30_DAY: 500,
  ONBOARDING: 25,
} as const;

export type XPRewardKey = keyof typeof XP_REWARDS;

const KEY = "adulting:xp:v1";
const LOG_CAP = 100;

export type Level = {
  level: number;
  title: string;
  track: string;
  minXP: number;
  maxXP: number;
  color: string;
};

export const LEVELS: Level[] = [
  { level: 1, title: "Starter",       track: "Personal Finance",  minXP: 0,    maxXP: 299,   color: "from-zinc-400   to-zinc-500" },
  { level: 2, title: "Hustler",       track: "Job Skills",        minXP: 300,  maxXP: 699,   color: "from-emerald-400 to-emerald-600" },
  { level: 3, title: "Connector",     track: "Relationships",     minXP: 700,  maxXP: 1499,  color: "from-sky-400    to-sky-600" },
  { level: 4, title: "Homebody",      track: "Housing & Renting", minXP: 1500, maxXP: 2999,  color: "from-pink-400   to-pink-600" },
  { level: 5, title: "Boss",          track: "Entrepreneurship",  minXP: 3000, maxXP: 99999, color: "from-violet-400 to-violet-600" },
];

export function getLevelForXP(xp: number): Level {
  return LEVELS.slice().reverse().find((l) => xp >= l.minXP) ?? LEVELS[0];
}

export function getNextLevel(xp: number): Level | null {
  const current = getLevelForXP(xp);
  return LEVELS.find((l) => l.level === current.level + 1) ?? null;
}

export function getXPProgressPercent(xp: number): number {
  const current = getLevelForXP(xp);
  const next = getNextLevel(xp);
  if (!next) return 100;
  const span = next.minXP - current.minXP;
  const progress = xp - current.minXP;
  return Math.min(100, Math.round((progress / span) * 100));
}

export function useXP() {
  const [state, setState, hydrated] = useLocalState<XPState>(KEY, { total: 0, log: [] });

  const award = useCallback(
    (amount: number, reason: string) => {
      setState((prev) => {
        const event: XPEvent = { amount, reason, at: new Date().toISOString() };
        const log = [event, ...prev.log].slice(0, LOG_CAP);
        return { total: prev.total + amount, log };
      });
    },
    [setState],
  );

  const alreadyAwarded = useCallback(
    (reason: string) => state.log.some((e) => e.reason === reason),
    [state.log],
  );

  const level = getLevelForXP(state.total);
  const nextLevel = getNextLevel(state.total);
  const progressPercent = getXPProgressPercent(state.total);

  return { xp: state, award, alreadyAwarded, level, nextLevel, progressPercent, hydrated };
}
