"use client";

import { cn } from "@/lib/cn";
import { useXP, getNextLevel, getLevelForXP } from "@/lib/xp";

export function XPBar({ compact = false }: { compact?: boolean }) {
  const { xp, level, nextLevel, progressPercent } = useXP();

  if (!xp) return null;

  if (compact) {
    return (
      <div className="flex items-center gap-2">
        <span
          className={cn(
            "grid h-7 w-7 place-items-center rounded-full bg-gradient-to-br text-xs font-bold text-white",
            level.color,
          )}
        >
          {level.level}
        </span>
        <div className="flex min-w-[80px] flex-col gap-0.5">
          <div className="h-1.5 w-full overflow-hidden rounded-full bg-white/10">
            <div
              className="h-full rounded-full bg-gradient-to-r from-pink-400 to-violet-400 transition-all duration-700"
              style={{ width: `${progressPercent}%` }}
            />
          </div>
          <span className="text-[10px] text-zinc-400">{xp.total} XP</span>
        </div>
      </div>
    );
  }

  return (
    <div className="space-y-2">
      <div className="flex items-center justify-between text-sm">
        <span className="font-semibold text-white">
          Level {level.level} · {level.title}
        </span>
        <span className="text-zinc-400">
          {xp.total} XP
          {nextLevel && (
            <span className="text-zinc-500"> / {nextLevel.minXP} for Level {nextLevel.level}</span>
          )}
        </span>
      </div>
      <div className="h-3 w-full overflow-hidden rounded-full bg-white/10">
        <div
          className={cn(
            "h-full rounded-full bg-gradient-to-r transition-all duration-700",
            level.color,
          )}
          style={{ width: `${progressPercent}%` }}
        />
      </div>
      {nextLevel && (
        <p className="text-xs text-zinc-400">
          {nextLevel.minXP - xp.total} XP away from{" "}
          <span className="text-white">{nextLevel.title}</span> (Level {nextLevel.level} ·{" "}
          {nextLevel.track})
        </p>
      )}
    </div>
  );
}

export function XPToast({ amount, className }: { amount: number; className?: string }) {
  return (
    <span
      className={cn(
        "inline-flex items-center gap-1 rounded-full border border-violet-400/30 bg-violet-400/15 px-3 py-1 text-sm font-bold text-violet-200",
        className,
      )}
    >
      +{amount} XP
    </span>
  );
}

export function XPBadge({ xp }: { xp: number }) {
  const level = getLevelForXP(xp);
  const next = getNextLevel(xp);
  return (
    <span
      className={cn(
        "inline-flex items-center gap-1.5 rounded-full bg-gradient-to-r px-3 py-1 text-xs font-bold text-white",
        level.color,
      )}
      title={`${xp} XP${next ? ` · ${next.minXP - xp} to Level ${next.level}` : " · Max level!"}`}
    >
      Lv.{level.level} {level.title}
    </span>
  );
}
