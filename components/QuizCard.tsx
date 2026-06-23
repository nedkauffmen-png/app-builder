"use client";

import { useState } from "react";
import { Check, X } from "lucide-react";
import { cn } from "@/lib/cn";
import { XPToast } from "./XPBar";
import type { Quiz } from "@/lib/lessons-shared";

export function QuizCard({
  quiz,
  onResult,
}: {
  quiz: Quiz;
  onResult?: (correct: boolean) => void;
}) {
  const [selected, setSelected] = useState<number | null>(null);
  const answered = selected !== null;
  const correct = selected === quiz.correctIndex;

  const handleSelect = (idx: number) => {
    if (answered) return;
    setSelected(idx);
    onResult?.(idx === quiz.correctIndex);
  };

  return (
    <div className="flex h-full flex-col gap-5 overflow-y-auto">
      <div className="flex items-center gap-2">
        <span className="rounded-full bg-violet-400/20 px-3 py-1 text-xs uppercase tracking-wider text-violet-200">
          Quick quiz
        </span>
        {answered && correct && <XPToast amount={25} />}
      </div>

      <h2 className="text-2xl font-semibold leading-tight text-white sm:text-3xl">
        {quiz.question}
      </h2>

      <div className="flex flex-col gap-2">
        {quiz.options.map((option, idx) => {
          const isSelected = selected === idx;
          const isCorrect = idx === quiz.correctIndex;
          let variant: "default" | "correct" | "wrong" | "reveal" = "default";
          if (answered) {
            if (isSelected && isCorrect) variant = "correct";
            else if (isSelected && !isCorrect) variant = "wrong";
            else if (!isSelected && isCorrect) variant = "reveal";
          }

          return (
            <button
              key={idx}
              type="button"
              disabled={answered}
              onClick={() => handleSelect(idx)}
              className={cn(
                "flex items-center gap-3 rounded-xl border p-3 text-left text-sm font-medium transition",
                variant === "default" &&
                  "border-white/10 bg-white/5 text-zinc-100 hover:border-white/25 hover:bg-white/10",
                variant === "correct" &&
                  "border-emerald-400/50 bg-emerald-400/15 text-emerald-100",
                variant === "wrong" && "border-red-400/50 bg-red-400/10 text-red-200",
                variant === "reveal" && "border-emerald-400/25 bg-emerald-400/8 text-emerald-200",
              )}
            >
              <span
                className={cn(
                  "grid h-6 w-6 flex-shrink-0 place-items-center rounded-full text-xs font-bold",
                  variant === "default" && "bg-white/10 text-zinc-300",
                  variant === "correct" && "bg-emerald-400 text-white",
                  variant === "wrong" && "bg-red-400 text-white",
                  variant === "reveal" && "bg-emerald-400/40 text-emerald-100",
                )}
              >
                {variant === "correct" ? (
                  <Check className="h-3.5 w-3.5" />
                ) : variant === "wrong" ? (
                  <X className="h-3.5 w-3.5" />
                ) : variant === "reveal" ? (
                  <Check className="h-3.5 w-3.5" />
                ) : (
                  String.fromCharCode(65 + idx)
                )}
              </span>
              {option}
            </button>
          );
        })}
      </div>

      {answered && quiz.explanation && (
        <div
          className={cn(
            "rounded-xl border p-3 text-sm",
            correct
              ? "border-emerald-400/25 bg-emerald-400/8 text-emerald-100"
              : "border-sky-400/25 bg-sky-400/8 text-sky-100",
          )}
        >
          <strong className="text-white">{correct ? "Correct! " : "Not quite — "}</strong>
          {quiz.explanation}
        </div>
      )}

      {answered && !quiz.explanation && (
        <p className={cn("text-sm", correct ? "text-emerald-300" : "text-zinc-300")}>
          {correct ? "Nice work! Swipe up for the finish line." : "Not quite — the right answer is highlighted above."}
        </p>
      )}
    </div>
  );
}
