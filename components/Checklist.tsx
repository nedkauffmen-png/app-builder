"use client";

import { useState } from "react";
import { CheckSquare, Square } from "lucide-react";
import { cn } from "@/lib/utils";

type Props = {
  items: string[];
};

export function Checklist({ items }: Props) {
  const [checked, setChecked] = useState<Set<number>>(new Set());

  function toggle(i: number) {
    setChecked((prev) => {
      const next = new Set(prev);
      if (next.has(i)) next.delete(i);
      else next.add(i);
      return next;
    });
  }

  const allDone = checked.size === items.length;

  return (
    <div className="rounded-2xl border border-neutral-200 bg-white overflow-hidden">
      <div className="px-4 py-3 border-b border-neutral-100 flex items-center justify-between">
        <h3 className="font-bold text-neutral-900 text-sm">Your checklist</h3>
        {allDone && (
          <span className="text-xs font-semibold text-emerald-600 bg-emerald-50 rounded-full px-2 py-0.5">
            ✓ Done!
          </span>
        )}
        {!allDone && (
          <span className="text-xs text-neutral-400">
            {checked.size}/{items.length}
          </span>
        )}
      </div>
      <ul className="divide-y divide-neutral-100">
        {items.map((item, i) => (
          <li key={i}>
            <button
              onClick={() => toggle(i)}
              className="w-full flex items-start gap-3 px-4 py-3 text-left hover:bg-neutral-50 transition-colors"
            >
              <span className="mt-0.5 flex-shrink-0">
                {checked.has(i) ? (
                  <CheckSquare className="w-5 h-5 text-emerald-500" />
                ) : (
                  <Square className="w-5 h-5 text-neutral-300" />
                )}
              </span>
              <span
                className={cn(
                  "text-sm leading-relaxed transition-colors",
                  checked.has(i)
                    ? "text-neutral-400 line-through"
                    : "text-neutral-700"
                )}
              >
                {item}
              </span>
            </button>
          </li>
        ))}
      </ul>
    </div>
  );
}
