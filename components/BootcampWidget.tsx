"use client";

import { cn } from "@/lib/cn";
import { useBootcamp, type BootcampType } from "@/lib/bootcamp";
import { useXP, XP_REWARDS } from "@/lib/xp";
import { useStreak } from "@/lib/streak";

export function BootcampWidget() {
  const bc = useBootcamp();
  const { award, alreadyAwarded } = useXP();
  const { streak } = useStreak();

  if (!bc.hydrated) return null;

  const handleStart = (type: BootcampType) => bc.start(type);

  const handleCheckIn = () => {
    bc.checkInToday();
    const xpKey = `bootcamp:${bc.bootcamp?.type}:day${bc.currentDay}`;
    if (!alreadyAwarded(xpKey)) {
      award(XP_REWARDS.LESSON_COMPLETE, xpKey);
    }
    if (streak.currentStreak >= 7 && !alreadyAwarded("streak:7day")) {
      award(XP_REWARDS.STREAK_7_DAY, "streak:7day");
    }
    if (streak.currentStreak >= 30 && !alreadyAwarded("streak:30day")) {
      award(XP_REWARDS.STREAK_30_DAY, "streak:30day");
    }
  };

  if (!bc.bootcamp) {
    return (
      <div className="rounded-2xl border border-white/10 bg-gradient-to-br from-pink-500/10 via-fuchsia-500/5 to-violet-500/10 p-5">
        <p className="text-xs uppercase tracking-wider text-pink-200">Start a challenge</p>
        <h3 className="mt-1 text-lg font-bold text-white">Pick your commitment level</h3>
        <p className="mt-1 text-sm text-zinc-300">
          Streak bonuses: 7 days = +150 XP · 30 days = +500 XP
        </p>
        <div className="mt-4 grid grid-cols-2 gap-3">
          <BootcampOption
            type="7day"
            label="7-Day Challenge"
            sub="One lesson daily for a week"
            emoji="⚡"
            bonus="+150 XP"
            onClick={() => handleStart("7day")}
          />
          <BootcampOption
            type="30day"
            label="30-Day Bootcamp"
            sub="Full Adulting foundation"
            emoji="🚀"
            bonus="+500 XP"
            onClick={() => handleStart("30day")}
          />
        </div>
      </div>
    );
  }

  const { title, currentDay, totalDays, completedCount, progressPercent, todayCheckedIn, isComplete } = bc;

  if (isComplete) {
    return (
      <div className="rounded-2xl border border-emerald-400/30 bg-emerald-400/10 p-5">
        <p className="text-xs uppercase tracking-wider text-emerald-200">Completed 🎉</p>
        <h3 className="mt-1 text-lg font-bold text-white">{title}</h3>
        <p className="mt-1 text-sm text-zinc-300">
          You finished! {completedCount} days checked in.
        </p>
        <button
          type="button"
          onClick={bc.quit}
          className="mt-3 text-xs text-zinc-500 underline hover:text-zinc-300"
        >
          Start a new challenge
        </button>
      </div>
    );
  }

  return (
    <div className="rounded-2xl border border-white/10 bg-white/[0.04] p-5">
      <div className="flex items-start justify-between">
        <div>
          <p className="text-xs uppercase tracking-wider text-zinc-400">{title}</p>
          <h3 className="mt-1 text-lg font-bold text-white">
            Day {currentDay} of {totalDays}
          </h3>
          <p className="text-sm text-zinc-400">
            {completedCount} days done · {progressPercent}% complete
          </p>
        </div>
        <button
          type="button"
          onClick={bc.quit}
          className="rounded-full border border-white/10 px-2 py-1 text-xs text-zinc-500 hover:text-zinc-300"
        >
          Quit
        </button>
      </div>

      <div className="mt-3 h-2.5 w-full overflow-hidden rounded-full bg-white/10">
        <div
          className="h-full rounded-full bg-gradient-to-r from-pink-400 to-violet-400 transition-all duration-700"
          style={{ width: `${progressPercent}%` }}
        />
      </div>

      <div className="mt-3 flex flex-wrap gap-1">
        {Array.from({ length: totalDays }, (_, i) => i + 1).map((day) => (
          <div
            key={day}
            className={cn(
              "h-5 w-5 rounded-sm text-[8px] grid place-items-center font-bold",
              bc.bootcamp!.completedDays.includes(day)
                ? "bg-gradient-to-br from-pink-400 to-violet-400 text-white"
                : day === currentDay
                  ? "bg-white/20 text-white ring-1 ring-pink-400"
                  : "bg-white/8 text-zinc-600",
            )}
          >
            {day}
          </div>
        ))}
      </div>

      <div className="mt-4">
        {todayCheckedIn ? (
          <p className="text-sm font-medium text-emerald-300">
            ✓ Day {currentDay} checked in — nice work! Come back tomorrow.
          </p>
        ) : (
          <button
            type="button"
            onClick={handleCheckIn}
            className="inline-flex w-full items-center justify-center rounded-full bg-pink-500 py-2.5 text-sm font-semibold text-white hover:bg-pink-400"
          >
            Check in today +50 XP
          </button>
        )}
      </div>
    </div>
  );
}

function BootcampOption({
  label,
  sub,
  emoji,
  bonus,
  onClick,
}: {
  type: BootcampType;
  label: string;
  sub: string;
  emoji: string;
  bonus: string;
  onClick: () => void;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      className="group flex flex-col items-start gap-1 rounded-xl border border-white/10 bg-white/5 p-3 text-left hover:border-pink-400/40 hover:bg-white/10"
    >
      <span className="text-2xl">{emoji}</span>
      <span className="font-semibold text-white text-sm leading-tight">{label}</span>
      <span className="text-xs text-zinc-400">{sub}</span>
      <span className="mt-1 rounded-full bg-violet-400/20 px-2 py-0.5 text-[10px] font-bold text-violet-200">
        {bonus}
      </span>
    </button>
  );
}
