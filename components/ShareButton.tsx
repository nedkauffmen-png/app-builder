"use client";

import { useState } from "react";
import { Share2, Check, Copy } from "lucide-react";

export function ShareButton({
  title,
  text,
  url,
  className,
}: {
  title: string;
  text?: string;
  url?: string;
  className?: string;
}) {
  const [state, setState] = useState<"idle" | "copied" | "shared">("idle");

  const handleClick = async () => {
    const shareUrl = url ?? (typeof window !== "undefined" ? window.location.href : "");
    if (typeof navigator !== "undefined" && "share" in navigator) {
      try {
        await navigator.share({ title, text, url: shareUrl });
        setState("shared");
        setTimeout(() => setState("idle"), 1500);
        return;
      } catch {
        // user cancelled or share failed — fall through to copy
      }
    }
    try {
      await navigator.clipboard.writeText(shareUrl);
      setState("copied");
      setTimeout(() => setState("idle"), 1500);
    } catch {
      // ignore
    }
  };

  return (
    <button
      type="button"
      onClick={handleClick}
      className={
        "inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/5 px-4 py-2 text-sm font-medium text-zinc-100 transition hover:bg-white/10 " +
        (className ?? "")
      }
      aria-label="Share this lesson"
    >
      {state === "copied" ? (
        <>
          <Check className="h-4 w-4" /> Copied
        </>
      ) : state === "shared" ? (
        <>
          <Check className="h-4 w-4" /> Shared
        </>
      ) : (
        <>
          {typeof navigator !== "undefined" && "share" in navigator ? (
            <Share2 className="h-4 w-4" />
          ) : (
            <Copy className="h-4 w-4" />
          )}
          Share
        </>
      )}
    </button>
  );
}
