import { cn } from "@/lib/cn";

const SIZE: Record<string, string> = {
  sm: "h-7 w-7 text-sm",
  md: "h-9 w-9 text-base",
  lg: "h-12 w-12 text-xl",
  xl: "h-20 w-20 text-4xl",
};

export function Avatar({
  emoji,
  size = "md",
  className,
}: {
  emoji: string;
  size?: "sm" | "md" | "lg" | "xl";
  className?: string;
}) {
  return (
    <span
      aria-hidden
      className={cn(
        "grid place-items-center rounded-full border border-white/10 bg-gradient-to-br from-white/15 to-white/[0.02] leading-none shadow-inner",
        SIZE[size],
        className,
      )}
    >
      {emoji}
    </span>
  );
}
