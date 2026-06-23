"use client";

import { useState } from "react";
import { ChevronRight } from "lucide-react";
import { cn } from "@/lib/cn";
import { useOnboarding, type AgeRange, type UserStatus, type Goal, type Urgency } from "@/lib/onboarding";
import { useXP, XP_REWARDS } from "@/lib/xp";

type Step = 0 | 1 | 2 | 3;

export function OnboardingFlow({ onComplete }: { onComplete?: () => void }) {
  const { save } = useOnboarding();
  const { award, alreadyAwarded } = useXP();

  const [step, setStep] = useState<Step>(0);
  const [age, setAge] = useState<AgeRange | null>(null);
  const [status, setStatus] = useState<UserStatus | null>(null);
  const [goals, setGoals] = useState<Goal[]>([]);
  const [urgency, setUrgency] = useState<Urgency | null>(null);

  const toggleGoal = (g: Goal) =>
    setGoals((prev) => (prev.includes(g) ? prev.filter((x) => x !== g) : [...prev, g]));

  const handleFinish = () => {
    if (!age || !status || goals.length === 0 || !urgency) return;
    save({ age, status, goals, urgency });
    if (!alreadyAwarded("onboarding")) award(XP_REWARDS.ONBOARDING, "onboarding");
    onComplete?.();
  };

  return (
    <div className="flex min-h-[320px] flex-col gap-6">
      {step === 0 && (
        <QuestionStep
          label="How old are you?"
          sub="We use this to prioritize what's most relevant."
          options={[
            { value: "16-18", label: "16–18" },
            { value: "19-22", label: "19–22" },
            { value: "23-27", label: "23–27" },
            { value: "28+",   label: "28+" },
          ]}
          selected={age}
          onSelect={(v) => { setAge(v as AgeRange); setStep(1); }}
          progress={0}
        />
      )}
      {step === 1 && (
        <QuestionStep
          label="What describes you best?"
          sub="No right answer — helps us order your lessons."
          options={[
            { value: "student",  label: "Full-time student" },
            { value: "working",  label: "Working / employed" },
            { value: "both",     label: "Both (student + working)" },
            { value: "neither",  label: "In between right now" },
          ]}
          selected={status}
          onSelect={(v) => { setStatus(v as UserStatus); setStep(2); }}
          progress={1}
        />
      )}
      {step === 2 && (
        <MultiStep
          label="What do you want to get better at?"
          sub="Pick up to 3. We'll build your plan around these."
          options={[
            { value: "money",   label: "Money & finances", emoji: "💸" },
            { value: "housing", label: "Housing & renting",  emoji: "🏠" },
            { value: "health",  label: "Health & insurance", emoji: "🩺" },
            { value: "career",  label: "Career & work",      emoji: "💼" },
          ]}
          selected={goals}
          toggle={toggleGoal}
          onNext={() => goals.length > 0 && setStep(3)}
          progress={2}
        />
      )}
      {step === 3 && (
        <QuestionStep
          label="How urgent is this for you?"
          sub="This sets the pace of your plan."
          options={[
            { value: "curious",     label: "Just exploring — no rush" },
            { value: "have_a_goal", label: "I have a specific thing I want to fix" },
            { value: "urgent",      label: "I need to figure this out ASAP" },
          ]}
          selected={urgency}
          onSelect={(v) => { setUrgency(v as Urgency); }}
          progress={3}
        />
      )}
      {step === 3 && urgency && (
        <button
          type="button"
          onClick={handleFinish}
          className="inline-flex items-center justify-center gap-2 rounded-full bg-pink-500 py-3 text-sm font-bold text-white shadow-lg shadow-pink-500/20 hover:bg-pink-400"
        >
          Build my plan <ChevronRight className="h-4 w-4" />
        </button>
      )}
    </div>
  );
}

function ProgressDots({ current }: { current: number }) {
  return (
    <div className="flex items-center gap-1.5">
      {[0, 1, 2, 3].map((i) => (
        <div
          key={i}
          className={cn(
            "h-1.5 rounded-full transition-all",
            i === current ? "w-5 bg-pink-400" : i < current ? "w-1.5 bg-pink-400/50" : "w-1.5 bg-white/10",
          )}
        />
      ))}
    </div>
  );
}

function QuestionStep({
  label,
  sub,
  options,
  selected,
  onSelect,
  progress,
}: {
  label: string;
  sub?: string;
  options: { value: string; label: string }[];
  selected: string | null;
  onSelect: (v: string) => void;
  progress: number;
}) {
  return (
    <div className="flex flex-col gap-4">
      <ProgressDots current={progress} />
      <div>
        <h3 className="text-xl font-bold text-white">{label}</h3>
        {sub && <p className="mt-1 text-sm text-zinc-400">{sub}</p>}
      </div>
      <div className="flex flex-col gap-2">
        {options.map((o) => (
          <button
            key={o.value}
            type="button"
            onClick={() => onSelect(o.value)}
            className={cn(
              "rounded-xl border px-4 py-3 text-left text-sm font-medium transition",
              selected === o.value
                ? "border-pink-400/60 bg-pink-400/15 text-white"
                : "border-white/10 bg-white/5 text-zinc-100 hover:border-white/25 hover:bg-white/10",
            )}
          >
            {o.label}
          </button>
        ))}
      </div>
    </div>
  );
}

function MultiStep({
  label,
  sub,
  options,
  selected,
  toggle,
  onNext,
  progress,
}: {
  label: string;
  sub?: string;
  options: { value: string; label: string; emoji: string }[];
  selected: string[];
  toggle: (v: Goal) => void;
  onNext: () => void;
  progress: number;
}) {
  return (
    <div className="flex flex-col gap-4">
      <ProgressDots current={progress} />
      <div>
        <h3 className="text-xl font-bold text-white">{label}</h3>
        {sub && <p className="mt-1 text-sm text-zinc-400">{sub}</p>}
      </div>
      <div className="flex flex-col gap-2">
        {options.map((o) => {
          const on = selected.includes(o.value);
          return (
            <button
              key={o.value}
              type="button"
              onClick={() => toggle(o.value as Goal)}
              className={cn(
                "flex items-center gap-3 rounded-xl border px-4 py-3 text-left text-sm font-medium transition",
                on
                  ? "border-pink-400/60 bg-pink-400/15 text-white"
                  : "border-white/10 bg-white/5 text-zinc-100 hover:border-white/25 hover:bg-white/10",
              )}
            >
              <span aria-hidden className="text-lg">{o.emoji}</span>
              {o.label}
              {on && <span className="ml-auto text-pink-300">✓</span>}
            </button>
          );
        })}
      </div>
      <button
        type="button"
        onClick={onNext}
        disabled={selected.length === 0}
        className="inline-flex items-center justify-center gap-2 rounded-full bg-white/10 py-2.5 text-sm font-medium text-white hover:bg-white/20 disabled:opacity-40"
      >
        Next <ChevronRight className="h-4 w-4" />
      </button>
    </div>
  );
}
