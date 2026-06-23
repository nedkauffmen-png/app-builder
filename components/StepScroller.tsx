"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { ChevronDown } from "lucide-react";
import { cn } from "@/lib/cn";
import { Markdown } from "./Markdown";
import { QuizCard } from "./QuizCard";
import { XPToast } from "./XPBar";
import { useCompleted } from "@/lib/library";
import { useXP, XP_REWARDS } from "@/lib/xp";
import { useStreak } from "@/lib/streak";
import type { Lesson, LessonStep } from "@/lib/lessons-shared";

type Card =
  | { kind: "intro"; lesson: Lesson }
  | { kind: "step"; step: LessonStep; index: number; total: number }
  | { kind: "quiz"; lesson: Lesson }
  | { kind: "checklist"; items: string[] }
  | { kind: "outro"; lesson: Lesson };

export function StepScroller({ lesson, slug }: { lesson: Lesson; slug?: string }) {
  const { markComplete } = useCompleted();
  const { award, alreadyAwarded } = useXP();
  const { recordActivity } = useStreak();
  const [xpToast, setXpToast] = useState<number | null>(null);

  const cards: Card[] = [
    { kind: "intro", lesson },
    ...lesson.steps.map<Card>((step, i) => ({
      kind: "step",
      step,
      index: i,
      total: lesson.steps.length,
    })),
    ...(lesson.quiz ? [{ kind: "quiz" as const, lesson }] : []),
    ...(lesson.checklist && lesson.checklist.length > 0
      ? [{ kind: "checklist" as const, items: lesson.checklist }]
      : []),
    { kind: "outro", lesson },
  ];

  const containerRef = useRef<HTMLDivElement>(null);
  const [active, setActive] = useState(0);
  const outroIndex = cards.length - 1;
  const lessonSlug = slug ?? lesson.slug;

  useEffect(() => {
    const el = containerRef.current;
    if (!el) return;
    const children = Array.from(el.querySelectorAll<HTMLElement>("[data-card]"));
    const observer = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting && entry.intersectionRatio > 0.6) {
            const idx = Number(entry.target.getAttribute("data-card"));
            if (!Number.isNaN(idx)) {
              setActive(idx);
              if (idx === outroIndex) {
                markComplete(lessonSlug);
                recordActivity();
                const xpKey = `lesson:${lessonSlug}`;
                if (!alreadyAwarded(xpKey)) {
                  const amount = lesson.xp ?? XP_REWARDS.LESSON_COMPLETE;
                  award(amount, xpKey);
                  setXpToast(amount);
                  setTimeout(() => setXpToast(null), 2500);
                }
              }
            }
          }
        });
      },
      { root: el, threshold: [0.6, 0.9] },
    );
    children.forEach((c) => observer.observe(c));
    return () => observer.disconnect();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [cards.length, outroIndex, lessonSlug]);

  const scrollTo = useCallback((idx: number) => {
    const el = containerRef.current;
    if (!el) return;
    const target = el.querySelector<HTMLElement>(`[data-card="${idx}"]`);
    target?.scrollIntoView({ behavior: "smooth", block: "start" });
  }, []);

  return (
    <div className="relative">
      {xpToast && (
        <div className="fixed bottom-6 left-1/2 z-50 -translate-x-1/2 animate-bounce">
          <XPToast amount={xpToast} />
        </div>
      )}
      {/* Progress bar */}
      <div className="sticky top-[57px] z-20 mx-4 -mb-1 flex gap-1 pt-2">
        {cards.map((_, i) => (
          <button
            key={i}
            type="button"
            aria-label={`Jump to card ${i + 1}`}
            onClick={() => scrollTo(i)}
            className={cn(
              "h-1 flex-1 rounded-full transition",
              i <= active ? "bg-pink-400" : "bg-white/10 hover:bg-white/20",
            )}
          />
        ))}
      </div>

      <div
        ref={containerRef}
        className="no-scrollbar h-[calc(100dvh-72px)] snap-y snap-mandatory overflow-y-scroll scroll-smooth"
      >
        {cards.map((card, i) => (
          <section
            key={i}
            data-card={i}
            className="flex h-[calc(100dvh-72px)] snap-start snap-always items-stretch px-4 pb-6 pt-4"
          >
            <CardShell variant={card.kind}>
              {card.kind === "intro" && <IntroCard lesson={card.lesson} />}
              {card.kind === "step" && (
                <StepCard step={card.step} index={card.index} total={card.total} />
              )}
              {card.kind === "quiz" && card.lesson.quiz && (
                <QuizCard
                  quiz={card.lesson.quiz}
                  onResult={(correct) => {
                    if (correct) {
                      const qKey = `quiz:${card.lesson.slug}`;
                      if (!alreadyAwarded(qKey)) {
                        award(XP_REWARDS.QUIZ_CORRECT, qKey);
                        setXpToast(XP_REWARDS.QUIZ_CORRECT);
                        setTimeout(() => setXpToast(null), 2500);
                      }
                    }
                  }}
                />
              )}
              {card.kind === "checklist" && <ChecklistCard items={card.items} />}
              {card.kind === "outro" && <OutroCard lesson={card.lesson} />}
            </CardShell>

            {i < cards.length - 1 && (
              <button
                type="button"
                onClick={() => scrollTo(i + 1)}
                aria-label="Next card"
                className="pointer-events-auto absolute bottom-6 left-1/2 -translate-x-1/2 rounded-full border border-white/10 bg-black/30 p-2 text-zinc-300 backdrop-blur transition hover:bg-black/50 hover:text-white"
              >
                <ChevronDown className="h-5 w-5 animate-bounce" />
              </button>
            )}
          </section>
        ))}
      </div>
    </div>
  );
}

function CardShell({
  children,
  variant,
}: {
  children: React.ReactNode;
  variant: Card["kind"];
}) {
  return (
    <div
      className={cn(
        "relative flex w-full flex-col justify-between overflow-hidden rounded-[var(--radius-card)] border border-white/10 p-6 sm:p-8",
        variant === "intro" &&
          "bg-gradient-to-br from-pink-500/25 via-fuchsia-500/10 to-violet-500/25",
        variant === "step" && "bg-gradient-to-br from-white/[0.08] to-white/[0.02]",
        variant === "checklist" &&
          "bg-gradient-to-br from-emerald-500/20 via-emerald-500/5 to-sky-500/15",
        variant === "outro" &&
          "bg-gradient-to-br from-violet-500/25 via-fuchsia-500/10 to-pink-500/25",
      )}
    >
      {children}
    </div>
  );
}

function IntroCard({ lesson }: { lesson: Lesson }) {
  return (
    <div className="flex h-full flex-col justify-end gap-4">
      <span className="inline-flex w-fit rounded-full bg-white/10 px-3 py-1 text-xs uppercase tracking-wider text-white/80">
        {lesson.durationMin} min · {lesson.steps.length} steps
      </span>
      <h1 className="text-3xl font-bold leading-tight tracking-tight text-white sm:text-4xl">
        {lesson.title}
      </h1>
      <p className="text-base text-white/85 sm:text-lg">{lesson.summary}</p>
      <p className="text-xs text-white/70">Swipe up to start →</p>
    </div>
  );
}

function StepCard({
  step,
  index,
  total,
}: {
  step: LessonStep;
  index: number;
  total: number;
}) {
  return (
    <div className="flex h-full flex-col gap-4 overflow-y-auto">
      <div className="flex items-center gap-3">
        <span className="grid h-9 w-9 place-items-center rounded-full bg-pink-500/20 text-sm font-bold text-pink-200 ring-1 ring-pink-400/40">
          {index + 1}
        </span>
        <span className="text-xs uppercase tracking-wider text-zinc-400">
          Step {index + 1} of {total}
        </span>
      </div>
      <h2 className="text-2xl font-semibold leading-tight text-white sm:text-3xl">
        {step.title}
      </h2>
      <div className="text-zinc-100">
        <Markdown>{step.body}</Markdown>
      </div>
    </div>
  );
}

function ChecklistCard({ items }: { items: string[] }) {
  return (
    <div className="flex h-full flex-col gap-4 overflow-y-auto">
      <span className="inline-flex w-fit rounded-full bg-emerald-400/20 px-3 py-1 text-xs uppercase tracking-wider text-emerald-200">
        Quick checklist
      </span>
      <h2 className="text-2xl font-semibold leading-tight text-white sm:text-3xl">
        Did you do these?
      </h2>
      <ChecklistInteractive items={items} />
    </div>
  );
}

function ChecklistInteractive({ items }: { items: string[] }) {
  const [done, setDone] = useState<boolean[]>(() => items.map(() => false));
  return (
    <ul className="flex flex-col gap-2">
      {items.map((item, i) => (
        <li key={i}>
          <label
            className={cn(
              "flex cursor-pointer items-start gap-3 rounded-xl border border-white/10 bg-black/20 p-3 transition hover:border-white/20",
              done[i] && "border-emerald-400/40 bg-emerald-400/10",
            )}
          >
            <input
              type="checkbox"
              checked={done[i]}
              onChange={(e) =>
                setDone((prev) => prev.map((v, j) => (j === i ? e.target.checked : v)))
              }
              className="mt-0.5 h-5 w-5 accent-emerald-400"
            />
            <span
              className={cn(
                "text-sm leading-snug text-zinc-100",
                done[i] && "text-zinc-300 line-through",
              )}
            >
              {item}
            </span>
          </label>
        </li>
      ))}
    </ul>
  );
}

function OutroCard({ lesson }: { lesson: Lesson }) {
  return (
    <div className="flex h-full flex-col justify-between gap-6">
      <div>
        <span className="inline-flex w-fit rounded-full bg-white/15 px-3 py-1 text-xs uppercase tracking-wider text-white/90">
          You finished
        </span>
        <h2 className="mt-4 text-3xl font-bold leading-tight text-white">
          Nice — you know how to {lesson.title.replace(/\?$/, "").toLowerCase()}.
        </h2>
        <p className="mt-3 text-white/85">
          Save this lesson, send it to a friend who needs it, or check out a related one.
        </p>
      </div>

      {lesson.disclaimer && (
        <p className="rounded-lg border border-white/10 bg-black/30 p-3 text-xs text-white/80">
          <strong className="text-white">Heads up: </strong>
          {lesson.disclaimer}
        </p>
      )}
    </div>
  );
}
