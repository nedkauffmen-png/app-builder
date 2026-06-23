"use client";

import { cn } from "@/lib/cn";
import { useStreak } from "@/lib/streak";

export function StreakBadge({ className }: { className?: string }) {
  const { streak, isActiveToday, hydrated } = useStreak();

  if (!hydrated || streak.currentStreak === 0) return null;

  return (
    <span
      title={`${streak.currentStreak}-day streak${isActiveToday ? " (active today!)" : " — do a lesson today to keep it going!"}`}
      className={cn(
        "inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-xs font-semibold ring-1 ring-inset",
        isActiveToday
          ? "bg-amber-400/15 text-amber-200 ring-amber-400/30"
          : "bg-white/5 text-zinc-400 ring-white/10",
        className,
      )}
    >
      <span aria-hidden>🔥</span>
      {streak.currentStreak}
    </span>
  );
}

export function StreakCalendar({ days = 30 }: { days?: number }) {
  const { getCalendar, hydrated } = useStreak();

  if (!hydrated) return null;

  const calendar = getCalendar(days);

  return (
    <div className="flex flex-wrap gap-1">
      {calendar.map(({ date, active }) => (
        <div
          key={date}
          title={date}
          className={cn(
            "h-5 w-5 rounded-sm transition",
            active
              ? "bg-gradient-to-br from-pink-400 to-violet-400 shadow-sm shadow-pink-400/30"
              : "bg-white/8",
          )}
        />
      ))}
    </div>
  );
}
