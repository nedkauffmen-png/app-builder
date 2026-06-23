"use client";

import { useLocalState } from "./storage";

export type BootcampType = "7day" | "30day";

export type ActiveBootcamp = {
  type: BootcampType;
  startDate: string;
  completedDays: number[];
};

const KEY = "adulting:bootcamp:v1";

const TITLES: Record<BootcampType, string> = {
  "7day":  "7-Day Challenge",
  "30day": "30-Day Adulting Bootcamp",
};

export function useBootcamp() {
  const [bootcamp, setBootcamp, hydrated] = useLocalState<ActiveBootcamp | null>(KEY, null);

  const start = (type: BootcampType) => {
    setBootcamp({ type, startDate: new Date().toISOString(), completedDays: [] });
  };

  const daysSinceStart = bootcamp
    ? Math.floor(
        (Date.now() - new Date(bootcamp.startDate).getTime()) / 86_400_000,
      ) + 1
    : 0;

  const totalDays = bootcamp?.type === "7day" ? 7 : 30;
  const currentDay = Math.min(daysSinceStart, totalDays);
  const isComplete = daysSinceStart > totalDays;

  const checkInToday = () => {
    if (!bootcamp) return;
    setBootcamp((prev) => {
      if (!prev) return prev;
      if (prev.completedDays.includes(currentDay)) return prev;
      return { ...prev, completedDays: [...prev.completedDays, currentDay] };
    });
  };

  const todayCheckedIn = bootcamp?.completedDays.includes(currentDay) ?? false;
  const completedCount = bootcamp?.completedDays.length ?? 0;
  const progressPercent = bootcamp ? Math.round((completedCount / totalDays) * 100) : 0;

  const quit = () => setBootcamp(null);

  return {
    bootcamp,
    start,
    quit,
    daysSinceStart,
    currentDay,
    totalDays,
    isComplete,
    checkInToday,
    todayCheckedIn,
    completedCount,
    progressPercent,
    title: bootcamp ? TITLES[bootcamp.type] : null,
    hydrated,
  };
}
