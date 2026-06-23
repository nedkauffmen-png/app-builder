"use client";

import { useState } from "react";
import { Share2, Link2, Check } from "lucide-react";

type Props = {
  title: string;
  text: string;
  url: string;
};

export function ShareButton({ title, text, url }: Props) {
  const [copied, setCopied] = useState(false);

  async function handleShare() {
    if (typeof navigator !== "undefined" && navigator.share) {
      try {
        await navigator.share({ title, text, url });
        return;
      } catch {
        // fell through to clipboard fallback
      }
    }
    // Clipboard fallback
    try {
      await navigator.clipboard.writeText(url);
      setCopied(true);
      setTimeout(() => setCopied(false), 2500);
    } catch {
      // nothing we can do
    }
  }

  return (
    <button
      onClick={handleShare}
      className="flex items-center gap-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 active:scale-95 transition-all px-4 py-2.5 text-sm font-semibold text-white shadow-sm"
    >
      {copied ? (
        <>
          <Check className="w-4 h-4" />
          Link copied!
        </>
      ) : navigator && "share" in navigator ? (
        <>
          <Share2 className="w-4 h-4" />
          Share
        </>
      ) : (
        <>
          <Link2 className="w-4 h-4" />
          Copy link
        </>
      )}
    </button>
  );
}
