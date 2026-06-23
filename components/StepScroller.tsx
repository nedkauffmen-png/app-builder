"use client";

import { useState } from "react";
import { Copy, Check, ChevronDown, ChevronUp } from "lucide-react";
import type { Step } from "@/lib/types";
import { cn } from "@/lib/utils";

type Props = {
  steps: Step[];
};

function ScriptBlock({ script }: { script: string }) {
  const [copied, setCopied] = useState(false);

  async function handleCopy() {
    await navigator.clipboard.writeText(script);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  }

  return (
    <div className="mt-3 rounded-xl bg-indigo-950 text-indigo-100 text-sm p-4 relative">
      <div className="flex items-center justify-between mb-2">
        <span className="text-xs font-semibold text-indigo-400 uppercase tracking-wider">
          What to say
        </span>
        <button
          onClick={handleCopy}
          className="flex items-center gap-1 text-xs text-indigo-300 hover:text-white transition-colors"
          aria-label="Copy script"
        >
          {copied ? (
            <Check className="w-3.5 h-3.5 text-emerald-400" />
          ) : (
            <Copy className="w-3.5 h-3.5" />
          )}
          {copied ? "Copied!" : "Copy"}
        </button>
      </div>
      <p className="leading-relaxed italic">{script}</p>
    </div>
  );
}

export function StepScroller({ steps }: Props) {
  const [openIndex, setOpenIndex] = useState<number | null>(0);

  function toggle(i: number) {
    setOpenIndex(openIndex === i ? null : i);
  }

  return (
    <ol className="space-y-3">
      {steps.map((step, i) => {
        const isOpen = openIndex === i;
        return (
          <li key={i} className="rounded-2xl border border-neutral-200 bg-white overflow-hidden">
            <button
              onClick={() => toggle(i)}
              className={cn(
                "w-full flex items-center gap-4 p-4 text-left transition-colors",
                isOpen ? "bg-indigo-50" : "hover:bg-neutral-50"
              )}
              aria-expanded={isOpen}
            >
              <span
                className={cn(
                  "flex-shrink-0 w-8 h-8 rounded-full flex items-center justify-center text-sm font-bold transition-colors",
                  isOpen
                    ? "bg-indigo-600 text-white"
                    : "bg-neutral-100 text-neutral-500"
                )}
              >
                {i + 1}
              </span>
              <span className={cn("flex-1 font-semibold text-sm leading-snug", isOpen ? "text-indigo-900" : "text-neutral-800")}>
                {step.title}
              </span>
              {isOpen ? (
                <ChevronUp className="w-4 h-4 text-indigo-500 flex-shrink-0" />
              ) : (
                <ChevronDown className="w-4 h-4 text-neutral-400 flex-shrink-0" />
              )}
            </button>

            {isOpen && (
              <div className="px-4 pb-4 pt-1">
                <p className="text-sm text-neutral-700 leading-relaxed">{step.body}</p>
                {step.script && <ScriptBlock script={step.script} />}
              </div>
            )}
          </li>
        );
      })}
    </ol>
  );
}
