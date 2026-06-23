import { cn } from "@/lib/cn";
import { LEVELS, type Level } from "@/lib/xp";

const TRACK_BLURBS: Record<string, string> = {
  "Personal Finance":  "Taxes, paychecks, savings, and debt.",
  "Job Skills":        "Resumes, salary, and workplace navigation.",
  "Relationships":     "Communication, conflict, and boundaries.",
  "Housing & Renting": "Leases, deposits, and renter rights.",
  "Entrepreneurship":  "Side hustles, contracts, and going solo.",
};

export function LevelCard({
  level,
  isUnlocked,
  isCurrent,
  xp,
}: {
  level: Level;
  isUnlocked: boolean;
  isCurrent: boolean;
  xp: number;
}) {
  return (
    <div
      className={cn(
        "relative flex items-start gap-4 rounded-2xl border p-4 transition",
        isCurrent
          ? "border-white/20 bg-gradient-to-br from-white/10 to-white/[0.03]"
          : isUnlocked
            ? "border-white/10 bg-white/[0.04]"
            : "border-white/5 bg-white/[0.02] opacity-60",
      )}
    >
      <div
        className={cn(
          "grid h-12 w-12 flex-shrink-0 place-items-center rounded-xl bg-gradient-to-br text-xl font-black text-white shadow",
          isUnlocked ? level.color : "from-zinc-600 to-zinc-700",
        )}
      >
        {isUnlocked ? level.level : "🔒"}
      </div>
      <div className="min-w-0 flex-1">
        <div className="flex flex-wrap items-center gap-2">
          <span
            className={cn(
              "text-base font-semibold",
              isCurrent ? "text-white" : isUnlocked ? "text-zinc-100" : "text-zinc-500",
            )}
          >
            Level {level.level} · {level.title}
          </span>
          {isCurrent && (
            <span className="rounded-full bg-pink-400/20 px-2 py-0.5 text-xs font-medium text-pink-200">
              You are here
            </span>
          )}
          {!isUnlocked && (
            <span className="rounded-full bg-white/5 px-2 py-0.5 text-xs text-zinc-500">
              Unlocks at {level.minXP} XP
            </span>
          )}
        </div>
        <p className="mt-0.5 text-sm font-medium text-zinc-300">{level.track}</p>
        <p className="mt-0.5 text-xs text-zinc-400">
          {TRACK_BLURBS[level.track] ?? ""}
        </p>
        {isCurrent && (
          <div className="mt-2 h-1.5 w-full overflow-hidden rounded-full bg-white/10">
            <div
              className={cn("h-full rounded-full bg-gradient-to-r transition-all duration-700", level.color)}
              style={{
                width: `${Math.min(100, Math.round(
                  ((xp - level.minXP) / (LEVELS.find((l) => l.level === level.level + 1)?.minXP ?? level.minXP + 1 - level.minXP) - level.minXP) * 100,
                ))}%`,
              }}
            />
          </div>
        )}
      </div>
    </div>
  );
}
