"use client";

import { useState } from "react";
import { Copy, Check } from "lucide-react";

export function ScriptCard({ when, say }: { when: string; say: string }) {
  const [copied, setCopied] = useState(false);

  const onCopy = async () => {
    try {
      await navigator.clipboard.writeText(say);
      setCopied(true);
      setTimeout(() => setCopied(false), 1500);
    } catch {
      /* ignore */
    }
  };

  return (
    <div className="card p-5">
      <p className="text-xs font-semibold uppercase tracking-wide text-ink/60">
        {when}
      </p>
      <blockquote className="mt-2 border-l-4 border-accent/60 bg-accent-soft/40 py-2 pl-3 text-[15px] italic text-ink">
        {say}
      </blockquote>
      <button
        type="button"
        onClick={onCopy}
        className="mt-3 inline-flex items-center gap-1.5 rounded-full bg-ink px-3 py-1.5 text-xs font-medium text-cream hover:bg-ink-soft"
      >
        {copied ? (
          <>
            <Check className="h-3.5 w-3.5" /> Copied
          </>
        ) : (
          <>
            <Copy className="h-3.5 w-3.5" /> Copy script
          </>
        )}
      </button>
    </div>
  );
}
