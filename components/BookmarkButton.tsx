"use client";

import { Bookmark, BookmarkCheck } from "lucide-react";
import { useBookmarks } from "@/lib/library";
import { cn } from "@/lib/cn";

export function BookmarkButton({
  slug,
  className,
}: {
  slug: string;
  className?: string;
}) {
  const { has, toggle, hydrated } = useBookmarks();
  const saved = hydrated && has(slug);
  return (
    <button
      type="button"
      onClick={() => toggle(slug)}
      aria-pressed={saved}
      aria-label={saved ? "Remove bookmark" : "Save lesson"}
      className={cn(
        "inline-flex items-center gap-2 rounded-full border px-4 py-2 text-sm font-medium transition",
        saved
          ? "border-pink-400/40 bg-pink-400/15 text-pink-200 hover:bg-pink-400/20"
          : "border-white/10 bg-white/5 text-zinc-100 hover:bg-white/10",
        className,
      )}
    >
      {saved ? (
        <>
          <BookmarkCheck className="h-4 w-4" /> Saved
        </>
      ) : (
        <>
          <Bookmark className="h-4 w-4" /> Save
        </>
      )}
    </button>
  );
}
