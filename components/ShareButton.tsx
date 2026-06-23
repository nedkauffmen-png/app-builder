"use client";

import { useState } from "react";
import { Share2, Check } from "lucide-react";

export function ShareButton({
  title,
  text,
  url,
}: {
  title: string;
  text?: string;
  url: string;
}) {
  const [copied, setCopied] = useState(false);

  const onClick = async () => {
    const fullUrl = typeof window !== "undefined" ? new URL(url, window.location.origin).toString() : url;
    if (typeof navigator !== "undefined" && "share" in navigator) {
      try {
        await navigator.share({ title, text, url: fullUrl });
        return;
      } catch {
        /* fall through to clipboard */
      }
    }
    try {
      await navigator.clipboard.writeText(fullUrl);
      setCopied(true);
      setTimeout(() => setCopied(false), 1500);
    } catch {
      /* ignore */
    }
  };

  return (
    <button
      type="button"
      onClick={onClick}
      className="inline-flex items-center gap-1.5 rounded-full bg-accent px-4 py-2 text-sm font-semibold text-white shadow-card hover:brightness-105"
    >
      {copied ? (
        <>
          <Check className="h-4 w-4" /> Link copied
        </>
      ) : (
        <>
          <Share2 className="h-4 w-4" /> Share
        </>
      )}
    </button>
  );
}
