"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { ChevronDown, ChevronUp } from "lucide-react";
import type { Step } from "@/lib/schema";
import { Markdown } from "./Markdown";
import { cn } from "@/lib/utils";

/**
 * TikTok-style vertical step scroller for mobile, with a clean stacked
 * layout on larger screens. Each step is one screen on phones.
 */
export function StepScroller({ steps }: { steps: Step[] }) {
  const containerRef = useRef<HTMLDivElement | null>(null);
  const stepRefs = useRef<Array<HTMLElement | null>>([]);
  const [active, setActive] = useState(0);

  useEffect(() => {
    const container = containerRef.current;
    if (!container) return;
    const observer = new IntersectionObserver(
      (entries) => {
        const visible = entries
          .filter((e) => e.isIntersecting)
          .sort((a, b) => b.intersectionRatio - a.intersectionRatio)[0];
        if (visible) {
          const idx = stepRefs.current.findIndex((el) => el === visible.target);
          if (idx >= 0) setActive(idx);
        }
      },
      { root: container, threshold: [0.4, 0.6, 0.8] },
    );
    stepRefs.current.forEach((el) => el && observer.observe(el));
    return () => observer.disconnect();
  }, [steps.length]);

  const scrollTo = useCallback((idx: number) => {
    const target = stepRefs.current[idx];
    if (target) {
      target.scrollIntoView({ behavior: "smooth", block: "start" });
    }
  }, []);

  return (
    <div className="relative">
      {/* Progress rail (mobile) */}
      <div className="sm:hidden sticky top-14 z-10 -mx-4 mb-2 bg-cream/90 px-4 py-2 backdrop-blur">
        <div className="flex gap-1">
          {steps.map((_, i) => (
            <button
              key={i}
              onClick={() => scrollTo(i)}
              aria-label={`Jump to step ${i + 1}`}
              className={cn(
                "h-1.5 flex-1 rounded-full transition",
                i <= active ? "bg-ink" : "bg-ink/15",
              )}
            />
          ))}
        </div>
        <p className="mt-1.5 text-center text-xs font-medium text-ink/60">
          Step {active + 1} of {steps.length}
        </p>
      </div>

      <div
        ref={containerRef}
        className={cn(
          // mobile: snap-scrolling vertical reel
          "snap-y snap-mandatory overflow-y-auto",
          "h-[calc(100dvh-8rem)] hide-scrollbar",
          // desktop: just a normal flowing column
          "sm:h-auto sm:overflow-visible sm:snap-none",
        )}
      >
        {steps.map((step, i) => (
          <section
            key={i}
            ref={(el) => {
              stepRefs.current[i] = el;
            }}
            className={cn(
              "snap-section",
              "flex min-h-full flex-col justify-center py-6",
              "sm:min-h-0 sm:py-0 sm:mb-10",
            )}
            aria-label={`Step ${i + 1}: ${step.title}`}
          >
            <div className="card animate-fade-in-up p-5 sm:p-7">
              <div className="mb-3 flex items-center gap-3">
                <span className="inline-flex h-8 min-w-8 items-center justify-center rounded-full bg-ink px-2.5 text-sm font-semibold text-cream">
                  {i + 1}
                </span>
                <h2 className="text-xl font-semibold leading-snug text-ink sm:text-2xl">
                  {step.title}
                </h2>
              </div>
              <Markdown>{step.body}</Markdown>
            </div>

            {/* Mobile-only step nav */}
            <div className="mt-3 flex justify-between sm:hidden">
              <button
                onClick={() => scrollTo(Math.max(0, i - 1))}
                disabled={i === 0}
                className="inline-flex items-center gap-1 rounded-full bg-white px-3 py-1.5 text-sm font-medium text-ink shadow-card ring-1 ring-black/5 disabled:opacity-40"
              >
                <ChevronUp className="h-4 w-4" />
                Prev
              </button>
              <button
                onClick={() => scrollTo(Math.min(steps.length - 1, i + 1))}
                disabled={i === steps.length - 1}
                className="inline-flex items-center gap-1 rounded-full bg-ink px-3 py-1.5 text-sm font-medium text-cream shadow-card disabled:opacity-40"
              >
                Next
                <ChevronDown className="h-4 w-4" />
              </button>
            </div>
          </section>
        ))}
      </div>
    </div>
  );
}
