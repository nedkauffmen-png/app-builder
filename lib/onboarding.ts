"use client";

import { useCallback } from "react";
import { useLocalState } from "./storage";
import type { CategorySlug } from "./lessons-shared";

export type AgeRange = "16-18" | "19-22" | "23-27" | "28+";
export type UserStatus = "student" | "working" | "both" | "neither";
export type Goal = Extract<CategorySlug, "money" | "housing" | "health" | "career">;
export type Urgency = "curious" | "have_a_goal" | "urgent";

export type OnboardingAnswers = {
  age: AgeRange;
  status: UserStatus;
  goals: Goal[];
  urgency: Urgency;
  completedAt: string;
};

const KEY = "adulting:onboarding:v1";

export function useOnboarding() {
  const [answers, setAnswers, hydrated] = useLocalState<OnboardingAnswers | null>(KEY, null);

  const save = useCallback(
    (data: Omit<OnboardingAnswers, "completedAt">) => {
      setAnswers({ ...data, completedAt: new Date().toISOString() });
    },
    [setAnswers],
  );

  const reset = useCallback(() => setAnswers(null), [setAnswers]);

  return { answers, save, reset, hydrated };
}

export type RecommendedItem = {
  type: "lesson" | "challenge";
  slug: string;
  day: number;
  reason: string;
};

const LESSON_CATEGORY_MAP: Record<string, Goal[]> = {
  "file-taxes-first-time": ["money"],
  "read-pay-stub":         ["money"],
  "read-a-lease":          ["housing"],
  "negotiate-rent":        ["housing"],
  "schedule-doctor-appointment": ["health"],
  "write-a-resume":        ["career"],
  "negotiate-your-salary": ["career", "money"],
  "build-your-credit":     ["money"],
};

const CHALLENGE_CATEGORY_MAP: Record<string, Goal[]> = {
  "create-a-budget":        ["money"],
  "negotiate-a-bill":       ["money"],
  "open-savings-account":   ["money"],
  "build-your-resume":      ["career"],
  "find-three-apartments":  ["housing"],
  "schedule-annual-checkup": ["health"],
};

export function buildLearningPath(answers: OnboardingAnswers): RecommendedItem[] {
  const { goals, urgency } = answers;

  type ScoredItem = { type: "lesson" | "challenge"; slug: string; score: number };

  const items: ScoredItem[] = [];

  for (const [slug, cats] of Object.entries(LESSON_CATEGORY_MAP)) {
    const score = cats.filter((c) => goals.includes(c)).length * 2 + (urgency === "urgent" ? 1 : 0);
    items.push({ type: "lesson", slug, score });
  }

  for (const [slug, cats] of Object.entries(CHALLENGE_CATEGORY_MAP)) {
    const score = cats.filter((c) => goals.includes(c)).length * 2 + 1;
    items.push({ type: "challenge", slug, score });
  }

  items.sort((a, b) => b.score - a.score || a.slug.localeCompare(b.slug));

  const lessonLabels: Record<string, string> = {
    "file-taxes-first-time": "Tackle tax season with confidence",
    "read-pay-stub": "Understand your paycheck",
    "read-a-lease": "Know what you're signing",
    "negotiate-rent": "Keep more money in your pocket",
    "schedule-doctor-appointment": "Build your healthcare routine",
    "write-a-resume": "Open more doors",
    "negotiate-your-salary": "Earn what you're worth",
    "build-your-credit": "Build your financial foundation",
  };
  const challengeLabels: Record<string, string> = {
    "create-a-budget": "See where your money actually goes",
    "negotiate-a-bill": "Put negotiation into practice",
    "open-savings-account": "Make your money work for you",
    "build-your-resume": "Land the next opportunity",
    "find-three-apartments": "Know your market",
    "schedule-annual-checkup": "Take care of yourself",
  };

  const path: RecommendedItem[] = [];
  let day = 1;

  for (const item of items) {
    const label =
      item.type === "lesson"
        ? lessonLabels[item.slug] ?? "Learn something useful"
        : challengeLabels[item.slug] ?? "Take action";

    path.push({ type: item.type, slug: item.slug, day, reason: label });
    day += item.type === "lesson" ? 3 : 7;
    if (day > 90) break;
  }

  return path;
}

export const PLAN_TITLE: Record<Goal, string> = {
  money: "Your 90-Day Financial Independence Plan",
  housing: "Your 90-Day Housing Confidence Plan",
  health: "Your 90-Day Health Basics Plan",
  career: "Your 90-Day Career Launch Plan",
};

export function getPlanTitle(goals: Goal[]): string {
  const primary = goals[0];
  return primary ? PLAN_TITLE[primary] : "Your 90-Day Adulting Plan";
}
